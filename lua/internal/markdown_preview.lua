local api = vim.api
local markdown_preview = false

local function debounce(fn, delay)
  local timer = nil
  return function()
    if timer then
      timer:stop()
      timer:close()
    end
    timer = vim.defer_fn(function()
      timer = nil
      fn()
    end, delay)
  end
end

local function set_au(bufnr)
  api.nvim_create_autocmd('CursorMoved', {
    buffer = bufnr,
    callback = debounce(function()
      if markdown_preview then
        vim.system({
          'mdr',
          '--remote',
          'preview',
          '--line',
          tostring(api.nvim_win_get_cursor(0)[1]),
        })
      end
    end, 30),
  })
  api.nvim_create_autocmd('BufWritePost', {
    buffer = bufnr,
    callback = function()
      if markdown_preview then
        vim.system({
          'mdr',
          '--remote',
          'preview',
          '--reload',
          '--line',
          tostring(api.nvim_win_get_cursor(0)[1]),
        })
      end
    end,
  })
end

local function preview(status)
  markdown_preview = status
  if status then
    set_au(api.nvim_get_current_buf())
  end
end

local function on_start()
  preview(true)
end

local function on_exit()
  preview(false)
end

return {
  preview = preview,
  on_start = on_start,
  on_exit = on_exit,
}
