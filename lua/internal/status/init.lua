local co, api, iter, au = coroutine, vim.api, vim.iter, vim.api.nvim_create_autocmd

local function stl_format(name, val)
  return '%#Status' .. name .. '#' .. val .. '%*'
end

local function default()
  local p = require('internal.status.stl')
  local comps = {
    --left
    p.sep(),
    p.mode(),
    p.sepl(),
    p.fileinfo(),
    p.modified(),
    p.readonly(),
    p.sepl(),
    p.gitinfo('head'),
    p.gitinfo('added'),
    p.gitinfo('changed'),
    p.gitinfo('removed'),
    --center
    p.pad(),
    p.progress(),
    p.lsp(),
    p.pad(),
    --right
    p.search(),
    p.diagnostic(vim.diagnostic.severity.E),
    p.diagnostic(vim.diagnostic.severity.W),
    p.diagnostic(vim.diagnostic.severity.I),
    p.diagnostic(vim.diagnostic.severity.N),
    p.recording(),
    p.vnumber(),
    p.sepr(),
    p.filesize(),
    p.sepr(),
    p.encoding(),
    p.sepr(),
    p.lnumcol(),
    p.sep(),
  }

  local e, pieces = {}, {}
  iter(ipairs(comps))
    :map(function(key, item)
      if type(item) == 'string' then
        pieces[#pieces + 1] = stl_format('Padding', item)
      elseif type(item.stl) == 'string' then
        pieces[#pieces + 1] = stl_format(item.name, item.stl)
      else
        pieces[#pieces + 1] = item.default and stl_format(item.name, item.default) or ''
        for _, event in ipairs({ unpack(item.event or {}) }) do
          if not e[event] then
            e[event] = {}
          end
          e[event][#e[event] + 1] = key
        end
      end
      if item.attr and item.name then
        api.nvim_set_hl(0, ('Status%s'):format(item.name), item.attr)
      end
    end)
    :totable()

  return comps, e, pieces
end

local function render(comps, events, pieces)
  return co.create(function(args)
    while true do
      local event = args.event
      if args.event == 'User' or args.event == 'OptionSet' then
        event = event .. ' ' .. args.match
      end
      for _, idx in ipairs(events[event] or {}) do
        pieces[idx] = stl_format(comps[idx].name, comps[idx].stl(args))
      end
      vim.opt.stl = table.concat(pieces)
      args = co.yield()
    end
  end)
end

vim.defer_fn(function()
  -- statuscolumn
  au({ 'DiagnosticChanged', 'BufReadPost' }, {
    callback = function(ev)
      diagnostic_flag[ev.buf] = true
    end,
  })
  au({ 'BufDelete', 'BufWipeout' }, {
    callback = function(ev)
      diagnostic_flag[ev.buf], diagnostic_cache[ev.buf] = nil, nil
    end,
  })
  vim.opt.stc = '%!v:lua.stc()'
  -- statusline
  local comps, events, pieces = default()
  local stl_render = render(comps, events, pieces)
  for _, e in ipairs(vim.tbl_keys(events)) do
    local tmp, pattern = e:match('^(%S+)%s+(.+)$')
    tmp = tmp or e
    au(tmp, {
      pattern = pattern,
      callback = function(args)
        vim.schedule(function()
          local ok, res = co.resume(stl_render, args)
          if not ok then
            vim.notify('[StatusLine] render failed ' .. res, vim.log.levels.ERROR)
          end
        end)
      end,
    })
  end
end, 0)
