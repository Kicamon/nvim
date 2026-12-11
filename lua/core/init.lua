local g = vim.g
g.mapleader = ' '
g.loaded_gzip = 1
g.loaded_tar = 1
g.loaded_tarPlugin = 1
g.loaded_zip = 1
g.loaded_zipPlugin = 1
g.loaded_getscript = 1
g.loaded_getscriptPlugin = 1
g.loaded_vimball = 1
g.loaded_vimballPlugin = 1
g.loaded_2html_plugin = 1
g.loaded_logiPat = 1
g.loaded_rrhelper = 1
g.loaded_netrwPlugin = 1
g.c_syntax_for_h = 1
g.browser = 'chromium'
g.workspace = ''
_G.lsp_fts = {
  'c',
  'cpp',
  'go',
  'lua',
  'python',
  'javascript',
  'typescript',
  'json',
  'html',
  'css',
  'vim',
  'sh',
  'zsh',
}
_G.ts_fts = {
  'bash',
  'c',
  'cpp',
  'go',
  'html',
  'javascript',
  'json',
  'lua',
  'markdown',
  'markdown_inline',
  'python',
  'typescript',
  'vim',
  'vimdoc',
}
_G.icons = {
  Text = ' 󰉿 ',
  Method = ' 󰆧 ',
  Function = ' 󰡱 ',
  Constructor = '  ',
  Field = ' 󰜢 ',
  Variable = ' 󰀫 ',
  Class = ' 󰠱 ',
  Interface = '  ',
  Module = '  ',
  Property = ' 󰜢 ',
  Unit = ' 󰑭 ',
  Value = ' 󰎠 ',
  Enum = '  ',
  Keyword = ' 󰌋 ',
  Snippet = '  ',
  Color = ' 󰏘 ',
  File = ' 󰈙 ',
  Reference = ' 󰈇 ',
  Folder = ' 󰉋 ',
  EnumMember = '  ',
  Constant = ' 󰏿 ',
  Struct = ' 󰙅 ',
  Event = '  ',
  Operator = ' 󰆕 ',
  TypeParameter = ' 󰅲 ',
}
_G.diagnostic_signs = { 'E', 'W', 'I', 'H' }
_G.stc = require('internal.status.stc').stc

require('core.options')
require('modules')
