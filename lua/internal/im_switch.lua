local input_toggle = 0

local switch = vim.fn.has('wsl') == 1
    and {
      en = { '/mnt/c/Windows/im-select.exe', '1033' },
      zh = { '/mnt/c/Windows/im-select.exe', '2052' },
      check = { '/mnt/c/Windows/im-select.exe' },
    }
  or {
    en = { 'fcitx5-remote', '-c' },
    zh = { 'fcitx5-remote', '-o' },
    check = { 'fcitx5-remote' },
  }

local function get_input_status()
  local status = tonumber(vim.system(switch.check, { text = true }):wait().stdout)
  if status == 1033 then
    status = 1
  elseif status == 2052 then
    status = 2
  end
  return status
end

local function change_to_en()
  local input_status = get_input_status()
  if input_status == 2 then
    input_toggle = 1
    vim.system(switch.en, nil, function(porc)
      if porc.code ~= 0 then
        vim.notify('Failed to switch input source: ' .. porc.stderr, vim.log.levels.WARN)
      end
    end)
  end
end

local function change_to_zh()
  local input_status = get_input_status()
  if input_status ~= 2 and input_toggle == 1 then
    input_toggle = 0
    vim.system(switch.zh, nil, function(porc)
      if porc.code ~= 0 then
        vim.notify('Failed to switch input source: ' .. porc.stderr, vim.log.levels.WARN)
      end
    end)
  end
end

local function not_in_code_block()
  local node = vim.treesitter.get_node({ lang = 'markdown' })

  while node do
    local t = node:type()
    if t == 'code_fence_content' or t:match('^code_block') then
      return false
    end
    node = node:parent()
  end
  return true
end

local function filetype_checke()
  if vim.bo.filetype == 'markdown' then
    return not_in_code_block()
  else
    return true
  end
end

return {
  change_to_en = change_to_en,
  change_to_zh = change_to_zh,
  filetype_checke = filetype_checke,
}
