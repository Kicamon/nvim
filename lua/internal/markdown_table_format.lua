local api, fn, ffi = vim.api, vim.fn, require('ffi')
local align_pos = {}

ffi.cdef([[
  typedef int32_t linenr_T;
  char *ml_get(linenr_T lnum);
]])

local function table_insert(tab, cell, num)
  for _ = 1, num do
    table.insert(tab, cell)
  end
  return tab
end

local function check_line_is_table(line_number)
  local line = ffi.string(ffi.C.ml_get(line_number))
  return string.match(line, '^%s*|(.*)|%s*$')
end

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

local function table_to_cells(tab)
  local cells = {}
  for i = 1, #tab do
    table.insert(cells, line_to_cells(tab[i]))
  end
  return cells
end

local function get_max_cells_width(cells)
  local width = {}
  for _ = 1, #cells[1], 1 do
    table.insert(width, 0)
  end

  for i = 1, #cells, 1 do
    if i == 2 then
      goto continue
    end

    if #cells[i] > #width then
      table_insert(width, 0, #cells[i] - #width)
    end
    for _, cell in ipairs(cells[i]) do
      width[_] = math.max(width[_], cell and fn.strdisplaywidth(cell) or 0)
    end

    ::continue::
  end
  return width
end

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

local function align_init(cells, width)
  align_pos = {}
  for i = 1, #width do
    local cell = cells[i] or '--'
    local left_char, right_char = cell:sub(1, 1), cell:sub(#cell)
    align_pos[i] = (left_char == ':' and 1 or 0) + (right_char == ':' and 2 or 0)
  end
end

local function cells_to_table(cells, max_cells_width, indent)
  local lines = {}
  align_init(cells[2], max_cells_width)
  for i = 1, #cells do
    local line = indent .. '|'
    if i == 2 then
      line = format_separator_line(cells[i], max_cells_width, indent)
    else
      for j = 1, #cells[i] do
        line = line .. format_cell(cells[i][j], max_cells_width[j] or 0, j) .. '|'
      end
    end
    table.insert(lines, line)
  end
  align_pos = nil
  return lines
end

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

local function format_markdown_table(line)
  line = line or fn.line('.')
  if not check_line_is_table(line) then
    return
  end
  local table_infos = get_table_infos(line)
  if not table_infos or not is_separator(table_infos.cells[2]) then
    return
  end

  local lines = cells_to_table(table_infos.cells, table_infos.max_cells_width, table_infos.indent)
  api.nvim_buf_set_lines(0, table_infos.table_start_row - 1, table_infos.table_end_row, true, lines)
end

local function format_markdown_table_lines()
  local current_line = api.nvim_get_current_line()
  local cursor_pos = api.nvim_win_get_cursor(0)

  if current_line:sub(cursor_pos[2], cursor_pos[2]) == '\\' then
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

local function format_markdown_table_all()
  local ok, parser = pcall(vim.treesitter.get_parser, 0, 'markdown')
  if not ok or not parser then
    return
  end

  local query = vim.treesitter.query.parse('markdown', '(pipe_table) @table')
  local starts = {}

  for _, tree in ipairs(parser:parse()) do
    for _, node in query:iter_captures(tree:root(), 0) do
      local start_row = node:start() + 1
      table.insert(starts, start_row)
    end
  end

  for _, lnum in ipairs(starts) do
    format_markdown_table(lnum)
  end
end

return {
  format_markdown_table = format_markdown_table,
  format_markdown_table_lines = format_markdown_table_lines,
  format_markdown_table_all = format_markdown_table_all,
}
