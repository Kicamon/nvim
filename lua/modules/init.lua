local api = vim.api
local conf = require('modules.config')

local function is_local(s)
  return s:match('^[/~.]') ~= nil
end

local function to_url(s)
  return s:match('^https?://') and s or 'https://github.com/' .. s
end

local function to_name(s)
  return vim.fs.basename(s)
end

local function load(pkg_name, events, cmd, config)
  if not (events or cmd or config) then
    return false
  end
  return function()
    if events then
      api.nvim_create_autocmd(events, {
        once = true,
        callback = function()
          vim.cmd.packadd(pkg_name)
          if config then
            config()
          end
        end,
      })
    end
    if cmd then
      api.nvim_create_user_command(cmd, function(data)
        api.nvim_del_user_command(cmd)
        vim.cmd.packadd(pkg_name)
        if config then
          config()
        end
        vim.cmd(('%s %s'):format(cmd, data.args))
      end, { nargs = '*' })
    end
  end
end

local function local_load(pkg_name, events, cmd, config)
  local dir = vim.fn.expand(pkg_name)
  local function activate()
    vim.opt.rtp:prepend(dir)
    if config then
      config()
    end
  end
  if cmd then
    api.nvim_create_user_command(cmd, function(data)
      api.nvim_del_user_command(cmd)
      activate()
      vim.cmd(('%s %s'):format(cmd, data.args))
    end, { nargs = '*' })
  elseif events then
    api.nvim_create_autocmd(events, { once = true, callback = activate })
  else
    activate()
  end
end

local function get_pack_info(info, version)
  local pkg_name = to_name(info)
  local pkg_url
  if version then
    pkg_url = { {
      src = to_url(info),
      version = version,
    } }
  else
    pkg_url = { to_url(info) }
  end
  return pkg_name, pkg_url
end

local function packadd(info)
  local pkg_name, pkg_url = get_pack_info(info[1], info.version)
  if is_local(info[1]) then
    local_load(info[1], info.events, info.cmd, info.config)
  else
    vim.pack.add(
      pkg_url,
      vim.tbl_extend(
        'keep',
        { load = load(pkg_name, info.events, info.cmd, info.config) } or {},
        { confirm = false }
      )
    )
  end
end

packadd({
  'nvimdev/lspsaga.nvim',
  events = 'BufReadPre',
  config = conf.lspsaga,
})

packadd({
  'saghen/blink.cmp',
  version = vim.version.range('^1'),
  events = 'LspAttach',
  config = conf.blink,
})

packadd({
  'nvim-treesitter/nvim-treesitter',
  version = 'main',
  config = conf.treesitter,
})

packadd({
  'nvim-treesitter/nvim-treesitter-textobjects',
  version = 'main',
})

packadd({
  'ibhagwan/fzf-lua',
  cmd = 'FzfLua',
})

packadd({
  'nvimdev/guard.nvim',
  cmd = 'Guard',
  config = conf.guard,
})

packadd({
  'lewis6991/gitsigns.nvim',
  events = 'BufRead',
  config = conf.gitsigens,
})

packadd({
  'nvimdev/indentmini.nvim',
  events = 'BufReadPre',
  config = conf.indentmini,
})
