local api = vim.api
local diagnostic_cache = {}
local diagnostic_flag = {}

api.nvim_create_autocmd({ 'DiagnosticChanged', 'BufReadPost' }, {
  callback = function(ev)
    diagnostic_flag[ev.buf] = true
  end,
})
api.nvim_create_autocmd({ 'BufDelete', 'BufWipeout' }, {
  callback = function(ev)
    diagnostic_flag[ev.buf], diagnostic_cache[ev.buf] = nil, nil
  end,
})

local function build_diagnostic_list(bufnr)
  local map = {}
  if vim.diagnostic.is_enabled({ bufnr = bufnr }) then
    for _, d in ipairs(vim.diagnostic.get(bufnr)) do
      local cur = map[d.lnum]
      if not cur or d.severity < cur then
        map[d.lnum] = d.severity
      end
    end
  end
  diagnostic_cache[bufnr] = map
  diagnostic_flag[bufnr] = false
end

local function get_diagnostic_signs(bufnr, lnum)
  if diagnostic_flag[bufnr] == nil or diagnostic_flag[bufnr] then
    build_diagnostic_list(bufnr)
  end
  local diagnostic = diagnostic_cache[bufnr][lnum]
  if diagnostic == nil then
    return '  '
  end
  return ('%%#Diagnostic%s#%s%%*'):format(
    vim.diagnostic.severity[diagnostic] or 'Hint',
    diagnostic_signs[diagnostic] or '?'
  )
end

local function show_break(lnum, virtnum)
  if virtnum > 0 then
    return (' '):rep(math.floor(math.ceil(math.log10(lnum))) - 1) .. '┆'
  end
  return virtnum < 0 and '' or lnum
end

local function get_git_signs(bufnr, lnum)
  if not package.loaded['gitsigns'] then
    return '  '
  end
  local ok, s = pcall(require('gitsigns').statuscolumn, bufnr, lnum)
  return ok and s or '  '
end

local function stc()
  local bufnr = api.nvim_win_get_buf(vim.g.statusline_winid)
  local lnum, virtnum = vim.v.lnum, vim.v.virtnum
  return ('%s%%=%s%s'):format(
    get_diagnostic_signs(bufnr, lnum - 1),
    show_break(lnum, virtnum),
    get_git_signs(bufnr, lnum)
  )
end

return { stc = stc }
