local running_commands = {}
local markdown = require('internal.markdown_preview')

local commands = {
  ['c'] = {
    command = {
      'gcc "$filename" -o "$runfile"',
      './"$runfile"',
      'rm -f "$runfile"',
    },
  },
  ['cpp'] = {
    command = {
      'g++ "$filename" -std=c++20 -O2 -g -Wall -o "$runfile"',
      './"$runfile"',
      'rm -rf "$runfile"',
    },
  },
  ['make'] = {
    command = {
      'cd $workspace',
      'make test',
    },
    modus = 'center',
  },
  ['c_lib'] = {
    command = 'gcc -c -fPIC -shared "$filename" -o lib"$runfile".so',
    modus = 'job',
  },
  ['cpp_lib'] = {
    command = 'g++ -c -fPIC -shared "$filename" -o lib"$runfile".so',
    modus = 'job',
  },
  ['go'] = {
    command = 'go run "$filename"',
  },
  ['python'] = {
    command = 'python3 "$filename"',
  },
  ['lua'] = {
    command = 'luajit "$filename"',
  },
  ['sh'] = {
    command = 'bash "$filename"',
  },
  ['html'] = {
    command = 'live-server --browser=' .. vim.g.browser,
    modus = 'job',
  },
  ['markdown'] = {
    command = 'mdr "$filename" --listen preview --line $args',
    modus = 'job',
    on_start = markdown.on_start,
    on_exit = markdown.on_exit,
    args = function()
      return vim.api.nvim_win_get_cursor(0)[1]
    end,
  },
}

function running_commands.get_commands()
  return commands
end

function running_commands.commands_list()
  return vim.tbl_keys(commands)
end

return running_commands
