local api, fn, ffi = vim.api, vim.fn, require('ffi')
local align_pos = {}

ffi.cdef([[
  typedef int32_t linenr_T;
  char *ml_get(linenr_T lnum);
]])

---check the given line is a row of a markdown table, e.g. `| a | b |`
---@param line_number integer line number of the current buffer
---@return boolean
local function check_line_is_table(line_number)
  local line = ffi.string(ffi.C.ml_get(line_number))
  return string.match(line, '^%s*|(.*)|%s*$')
end

---check the cells come from a separator line, e.g. `|---|:--:|---:|`
---@param cells table cells of the line
---@return boolean
local function is_separator(cells)
  if not cells or #cells == 0 then
    return false
  end
  for _, c in ipairs(cells) do
    if c == '' or not (c:match('^:?%-*:?$') or c == '::') then
      return false
    end
  end
  return true
end

---split a table line into trimmed cells, `\|` keeps a pipe inside a cell
---@param line string raw line of the table
---@return table
local function line_to_cells(line)
  local body = line:match('^%s*|(.*)|%s*$') or line

  local cells, start, i = {}, 1, 1
  while i <= #body do
    local char = body:sub(i, i)
    if char == '\\' then
      i = i + 2
    elseif char == '|' then
      cells[#cells + 1] = body:sub(start, i - 1):match('^%s*(.-)%s*$')
      start, i = i + 1, i + 1
    else
      i = i + 1
    end
  end
  cells[#cells + 1] = body:sub(start):match('^%s*(.-)%s*$')

  return cells
end

---pad one cell to the column width, the padding side follows its alignment
---@param cell string content of the cell
---@param width integer display width of the column
---@param index integer column index, used to look up the alignment
---@return string
local function format_cell(cell, width, index)
  width = width - fn.strdisplaywidth(cell)
  cell = ' ' .. cell .. ' '
  local pos = align_pos and align_pos[index] or 0
  if pos <= 1 then
    cell = cell .. string.rep(' ', width)
  elseif pos == 2 then
    cell = string.rep(' ', width) .. cell
  else
    cell = string.rep(' ', math.floor(width / 2)) .. cell .. string.rep(' ', math.ceil(width / 2))
  end
  return cell
end

---find the first and the last line number of the table around the cursor line
---@param cursor_pos integer[] cursor position, { line, col }
---@param range integer -1 to search upward, 1 to search downward
---@return integer
local function find_table_range(cursor_pos, range)
  local start_row, end_row = cursor_pos[1], range == -1 and 1 or fn.line('$')

  for i = start_row, end_row, range do
    if not check_line_is_table(i) then
      return i - range
    end
    if i == end_row then
      return i
    end
  end

  return -1
end

---convert a list of table lines to a list of cell lists
---@param tab string[] raw markdown table lines
---@return table
local function table_to_cells(tab)
  local cells = {}
  for i = 1, #tab do
    table.insert(cells, line_to_cells(tab[i]))
  end
  return cells
end

---calculate the display width of every column, the separator line is skipped
---@param cells table cells of the table
---@return integer[]
local function get_max_cells_width(cells)
  local width = {}
  for _ = 1, #cells[1] do
    table.insert(width, 0)
  end

  for i = 1, #cells do
    if i == 2 then
      goto continue
    end

    if #cells[i] > #width then
      for _ = 1, #cells[i] - #width do
        table.insert(width, 0)
      end
    end
    for _, cell in ipairs(cells[i]) do
      width[_] = math.max(width[_], cell and fn.strdisplaywidth(cell) or 0)
    end

    ::continue::
  end
  return width
end

---collect everything needed to format the table at `line`, or at the cursor line
---@param line integer|nil line number inside the table
---@return table
local function get_table_infos(line)
  local table_infos = {}
  local cursor_pos = line and { line, 0 } or api.nvim_win_get_cursor(0)
  table_infos.table_start_row, table_infos.table_end_row =
    find_table_range(cursor_pos, -1), find_table_range(cursor_pos, 1)
  table_infos.current_table =
    api.nvim_buf_get_lines(0, table_infos.table_start_row - 1, table_infos.table_end_row, true)
  table_infos.indent = table_infos.current_table[1]:match('^(%s*)') or ''
  table_infos.cells = table_to_cells(table_infos.current_table)
  table_infos.max_cells_width = get_max_cells_width(table_infos.cells)
  return table_infos
end

---render the separator line, keeping the `:` alignment markers of every cell
---@param cells string[] cells of the separator line
---@param width integer[] display width of every column
---@param indent string leading whitespace of the table
---@return string
local function format_separator_line(cells, width, indent)
  local line = indent .. '|'
  for i = 1, #width do
    local cell = cells[i] or '--'
    local left_char, right_char = cell:sub(1, 1), cell:sub(#cell)
    local num = width[i]
    line = line .. left_char .. string.rep('-', num) .. right_char .. '|'
  end
  return line
end

---read the alignment of every column from the separator line, 0 means default
---or left, 1 left, 2 right, 3 center; missing columns use `align_style`
---@param cells string[] cells of the separator line
---@param width integer column count of the table
local function align_init(cells, width)
  align_pos = {}
  for i = 1, width do
    local cell = cells[i] or '--'
    local left_char, right_char = cell:sub(1, 1), cell:sub(#cell)
    align_pos[i] = (left_char == ':' and 1 or 0) + (right_char == ':' and 2 or 0)
  end
end

---render the cells back to formatted markdown table lines
---@param cells table cells of the table
---@param max_cells_width integer[] display width of every column
---@param indent string leading whitespace of the table
---@return string[]
local function cells_to_table(cells, max_cells_width, indent, table_start_row)
  local lines, width = {}, #max_cells_width
  align_init(cells[2], width)
  for i = 1, #cells do
    local line = indent .. '|'
    if i == 2 then
      line = format_separator_line(cells[i], max_cells_width, indent)
    else
      width = table_start_row + i - 1 == fn.line('.') and math.min(#cells[i], #max_cells_width)
        or #max_cells_width
      for j = 1, width do
        line = line .. format_cell(cells[i][j] or '', max_cells_width[j] or 0, j) .. '|'
      end
    end
    table.insert(lines, line)
  end
  align_pos = nil
  return lines
end

---append an empty column to the separator and to the body rows, then write the
---whole table back to the buffer
---@param table_infos table table infos returned by `get_table_infos`
local function add_new_col(table_infos)
  if #table_infos.current_table == 1 then
    table.insert(table_infos.current_table, table_infos.indent .. '|')
  end

  if #table_infos.cells == 1 or #table_infos.cells[2] < #table_infos.cells[1] then
    table_infos.current_table[2] = table_infos.current_table[2] .. '--|'
    for i = 3, #table_infos.current_table do
      table_infos.current_table[i] = table_infos.current_table[i] .. '  |'
    end
  end

  api.nvim_buf_set_lines(
    0,
    table_infos.table_start_row - 1,
    table_infos.table_end_row,
    true,
    table_infos.current_table
  )
end

---format the table at `line`, `line` defaults to the cursor line
---@param line integer|nil line number inside the table
---@return integer|nil line number of the last line of the formatted table
local function format_markdown_table(line)
  line = line or fn.line('.')
  if not check_line_is_table(line) then
    return
  end
  local table_infos = get_table_infos(line)
  if not table_infos or not is_separator(table_infos.cells[2]) then
    return
  end

  local lines = cells_to_table(
    table_infos.cells,
    table_infos.max_cells_width,
    table_infos.indent,
    table_infos.table_start_row
  )
  api.nvim_buf_set_lines(0, table_infos.table_start_row - 1, table_infos.table_end_row, true, lines)
end

---handle the `|` typed in insert mode: align the whole table and move the cursor
---past the inserted pipe, an escaped pipe (`\|`) is only moved over
local function format_markdown_table_lines()
  local current_line = api.nvim_get_current_line()
  local cursor_pos = api.nvim_win_get_cursor(0)

  if current_line:sub(cursor_pos[2] - 1, cursor_pos[2] - 1) == '\\' then
    api.nvim_win_set_cursor(0, { cursor_pos[1], cursor_pos[2] + 1 })
    return
  end

  if check_line_is_table(fn.line('.')) then
    local table_infos = get_table_infos()
    if cursor_pos[1] == table_infos.table_start_row and is_separator(table_infos.cells[2]) then
      add_new_col(table_infos)
    end
    format_markdown_table()
    local length = string.len(api.nvim_get_current_line())
    api.nvim_win_set_cursor(0, { cursor_pos[1], length })
  else
    api.nvim_win_set_cursor(0, { cursor_pos[1], cursor_pos[2] + 1 })
  end
end

---format every table of the buffer, prefer the Treesitter `pipe_table` node and
---fall back to the line scanner when the parser or the query is not available
local format_markdown_table_all = coroutine.create(function()
  while true do
    local ok, parser = pcall(vim.treesitter.get_parser, 0, 'markdown')

    if ok and parser then
      local query = vim.treesitter.query.parse('markdown', '(pipe_table) @table')
      for _, tree in ipairs(parser:parse()) do
        for _, node in query:iter_captures(tree:root(), 0) do
          format_markdown_table(node:start() + 1)
        end
      end
    end

    coroutine.yield()
  end
end)

return {
  format_markdown_table = format_markdown_table,
  format_markdown_table_lines = format_markdown_table_lines,
  format_markdown_table_all = function()
    coroutine.resume(format_markdown_table_all)
  end,
}
