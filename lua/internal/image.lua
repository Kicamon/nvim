-- NOTE: only available under x11
---check if the clipboard contains an imageq
---@return boolean
local function check_have_img()
  local has_image = vim.fn.system('xclip -selection clipboard -t TARGETS -o')
  if has_image == nil then
    return false
  end
  local val = string.find(has_image, 'image/png')
  if val == nil then
    return false
  end
  return true
end

local function paste()
  local path = vim.fn.expand('%:p:~:h') .. '/img/'

  -- if there is no img folder here, create it
  if vim.fn.isdirectory(path) == 0 then
    vim.cmd('silent !mkdir -p ' .. path)
  end

  if check_have_img() then
    local imagename = vim.fn.input('Enter image name: ')
    if imagename == '' then
      return
    end
    vim.fn.system('xclip -selection clipboard -t image/png -o > ' .. path .. imagename .. '.png')

    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.api.nvim_get_current_line()
    local line_before = string.sub(line, 0, col)
    local line_end = string.sub(line, col + 1)
    line = ('%s![%s](./img/%s.png)%s'):format(line_before, imagename, imagename, line_end)
    vim.api.nvim_set_current_line(line)
    vim.api.nvim_win_set_cursor(0, { row, col + 2 })
    vim.cmd(('normal! v%dl\7'):format(vim.fn.strchars(imagename) - 1))
  else
    return
  end
end

return { paste = paste }
