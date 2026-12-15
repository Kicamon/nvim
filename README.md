<h1 align="center">
  Personal Neovim Config
</h1>

<p align="center">
  English | <a href="README_ZH.md">简体中文</a>
</p>

A small, native-first Neovim configuration.

- **Neovim ≥ 0.13** required (`vim.pack`, `vim.lsp.enable` / `vim.lsp.config`)
- Neovim's built-in `vim.pack` installs plugins pinned in `nvim-pack-lock.json`.
  `lua/modules/` supports lazy loading by event, command or filetype. Local
  plugins load at startup.
- Only 8 plugins; colorscheme, statusline and statuscolumn are hand-written
- CJK / IME friendly: CJK-aware cursor-word highlight, automatic IME switching,
  markdown table formatter

## Layout

| Path            | Contents                                                    |
|-----------------|-------------------------------------------------------------|
| `init.lua`      | entry point (`vim.loader` + `core` + `internal`)            |
| `lua/core/`     | options, globals, keymap DSL (`core.keymap`)                |
| `lua/modules/`  | plugin list, lazy loading, per-plugin setup                 |
| `lua/internal/` | self-written features (statusline, surround, jump, wiki, …) |
| `lsp/`          | one config file per server, picked up by `vim.lsp.enable()` |
| `snippets/`     | custom VSCode-style snippets for `blink.cmp`                |
| `template/`     | project templates (`c`, `cpp`, `lua`, `python`)             |
| `after/`        | filetype settings, mappings, Tree-sitter queries and syntax |
| `colors/`       | `gruvbox` colorscheme                                       |

## Keyboard Shortcuts

`<leader> = <space>`

### 1 Base

| Shortcut           | Action                                                      | Mode    |
|--------------------|-------------------------------------------------------------|---------|
| `W`                | save file                                                   | n       |
| `Q`                | quit                                                        | n       |
| `B`                | delete current buffer                                       | n       |
| `Y`                | yank to system clipboard                                    | n, x, o |
| `ca`               | copy whole buffer to system clipboard                       | n       |
| `M`                | enter multicursor / Ex-mapped `Q`                           | n       |
| `<Esc>`            | clear search highlight, `diffupdate`, clear multicursors    | n       |
| `<leader>sc`       | toggle spell check                                          | n       |
| `<leader>sw`       | toggle wrap                                                 | n       |
| `<leader><leader>` | jump to the next `<++>` placeholder (insert: markdown only) | n, i    |
| `<leader>vim`      | open this config                                            | n       |
| `<C-o>`            | leave terminal insert mode                                  | t       |

### 2 Move

| Shortcut       | Action                                        | Mode    |
|----------------|-----------------------------------------------|---------|
| `j` / `k`      | `gj` / `gk` (screen line)                     | n       |
| `H` / `L`      | go to start / end of line                     | n, x, o |
| `J` / `K`      | half a page down / up (`<C-d>` / `<C-u>`)     | n       |
| `s`            | quick jump by line number                     | n, v, o |
| `<C-t>`        | toggle a mark and jump back to it             | n, i    |
| `<C-h/j/k/l>`  | `<left>` / `<down>` / `<up>` / `<right>`      | i, c    |
| `<C-a>`        | `<home>`                                      | i, c    |
| `<C-e>`        | `<end>`                                       | i, c    |
| `<up/down>`    | increase / decrease window height             | n       |
| `<left/right>` | decrease / increase window width              | n       |

### 3 Windows & Panes

| Shortcut      | Action                                             | Mode |
|---------------|----------------------------------------------------|------|
| `<leader>sh`  | new vertical split on the left                     | n    |
| `<leader>sj`  | new split below                                    | n    |
| `<leader>sk`  | new split above                                    | n    |
| `<leader>sl`  | new vertical split on the right                    | n    |
| `<leader>smv` | rotate splits and arrange them vertically          | n    |
| `<leader>smh` | rotate splits and arrange them horizontally        | n    |
| `<leader>W`   | move to the next window                            | n    |
| `<C-h/j/k/l>` | move cursor to the left / down / up / right window | n    |

### 4 Edit

| Shortcut     | Action                                      | Mode |
|--------------|---------------------------------------------|------|
| `S`          | add surround chars                          | v    |
| `cs`         | change surround chars                       | n    |
| `rs`         | remove surround chars                       | n    |
| `<leader>cc` | toggle comment                              | n, x |
| `<leader>P`  | paste image from clipboard as markdown link | n    |

> `S` / `cs` / `rs` support `( [ { <` (compact), `) ] } >` (padded), quotes and backtick.

### 5 Coding

#### 5.1 Editing / completion

| Shortcut    | Action                                    | Mode |
|-------------|-------------------------------------------|------|
| `;f`        | format buffer (`:Guard fmt`)              | n, x |
| `<Tab>`     | select next completion item / snippet fwd | i    |
| `<S-Tab>`   | select previous item / snippet back       | i    |
| `<CR>`      | accept completion                         | i    |
| `<C-o>`     | trigger / show completion                 | i    |
| `if` / `af` | select inner / outer function             | x, o |
| `ic` / `ac` | select inner / outer class                | x, o |
| `as`        | select enclosing scope                    | x, o |

#### 5.2 LSP

| Shortcut                       | Action                                         | Mode |
|--------------------------------|------------------------------------------------|------|
| `<leader>pd`                   | peek definition                                | n    |
| `<leader>pr`                   | finder: references (lspsaga)                   | n    |
| `<leader>K`                    | hover documentation                            | n    |
| `<leader>rn`                   | rename symbol                                  | n    |
| `<leader>ca`                   | code action                                    | n    |
| `<leader>dw`                   | diagnostics of the whole workspace             | n    |
| `<leader>db`                   | diagnostics of the current buffer              | n    |
| `d[` / `d]`                    | jump to previous / next diagnostic             | n    |
| `<C-o>`                        | (inside finder) edit the selected entry        | n    |
| `<C-v>`                        | (inside finder) vsplit and edit the entry      | n    |
| `:LspClangdSwitchSourceHeader` | switch between source / header (C/C++, clangd) | cmd  |
| `:LspClangdShowSymbolInfo`     | show clangd symbol info                        | cmd  |

#### 5.3 Running code

| Shortcut      | Action                                      | Mode |
|---------------|---------------------------------------------|------|
| `<F5>`        | run current file                            | n    |
| `<F10>`       | run current file in a centered float window | n    |
| `:Run`        | run (auto-detect by filetype)               | cmd  |
| `:Run make`   | run in project root with `make test`        | cmd  |
| `:Run center` | run in a centered float window              | cmd  |

`:Run` saves the current file first. Built-in targets for `:Run <name>` are
`c`, `cpp`, `c_lib`, `cpp_lib`, `go`, `python`, `lua`, `sh`, `html`, `markdown`
and `make`. `center` only affects commands that run in a floating terminal.
Defaults are overridable in `lua/internal/code_running/code_running_commands.lua`.

### 6 File Explorer & Fuzzy Find

| Shortcut     | Action                       | Mode |
|--------------|------------------------------|------|
| `<leader>ra` | open file with yazi (edit)   | n    |
| `<leader>rh` | open with yazi, split left   | n    |
| `<leader>rj` | open with yazi, split bottom | n    |
| `<leader>rk` | open with yazi, split top    | n    |
| `<leader>rl` | open with yazi, split right  | n    |
| `<leader>ff` | find files by name           | n    |
| `<leader>fw` | live grep file contents      | n    |
| `<leader>fb` | find open buffers            | n    |
| `<leader>fo` | find old files               | n    |
| `<leader>fh` | find help tags               | n    |
| `<leader>fk` | find keymaps                 | n    |

### 7 Git

| Shortcut     | Action                                        | Mode |
|--------------|-----------------------------------------------|------|
| `g[` / `g]`  | previous / next hunk                          | n    |
| `<leader>H`  | preview hunk inline                           | n    |
| `<leader>gd` | diff against the previous commit (`diffthis`) | n    |
| `<leader>gr` | reset hunk                                    | n    |

### 8 Notes (wiki & markdown)

| Shortcut     | Action                                                                       | Mode |
|--------------|------------------------------------------------------------------------------|------|
| `<leader>ww` | open the note index (`~/Documents/study/Note`)                               | n    |
| `<cr>`       | in markdown: open the link under cursor, or create a note from the selection | n, x |
| `<leader>P`  | paste an image from clipboard as `![name](./img/name.png)`                   | n    |
| `\|`         | align the table; type in the header to add a column                          | i    |
| `:Mtm`       | in markdown: format all tables in the current buffer                         | cmd  |

In a Markdown buffer, press `<F5>` or run `:Run markdown` to open `mdr` at the
current line. Saving the file reloads the preview.

Markdown insert-mode helpers (both `·` and `,` prefixes work):

| Keys                  | Action                          |
|-----------------------|---------------------------------|
| `·b` / `,b`           | **bold**                        |
| `·i` / `,i`           | *italic*                        |
| `·s` / `,s`           | ~~strikethrough~~               |
| `·h` / `,h`           | ==highlight==                   |
| `·d` / `,d`           | `inline code`                   |
| `·c` / `,c`           | fenced code block               |
| `·m` / `,m`           | task list item                  |
| `·a` / `,a`           | link                            |
| `·p` / `,p`           | image                           |
| `·l` / `,l`           | horizontal rule                 |
| `·t` / `,t`           | `[toc]`                         |
| `·1`–`·6`, `,1`–`,6`  | heading 1 … 6                   |
| `》`                  | blockquote (`> `)               |
| `《`, `（`, `“` / `”` | auto pair, cursor in the middle |

Leaving insert mode realigns the current table, preserves column alignment and
fills missing cells. Use `\|` for a literal pipe in a cell. `:Mtm` uses the
`markdown` Tree-sitter parser to find tables.

In `.md` files, entering insert mode inside a fenced code block skips the
automatic switch back to Chinese input.

### 9 Terminal

| Shortcut | Action                                                 | Mode |
|----------|--------------------------------------------------------|------|
| `<C-f>`  | toggle the floating terminal (create it on first use)  | n, t |
| `<C-r>`  | toggle the floating terminal position (center / right) | t    |

### 10 Commands

| Command                  | Action                                                      |
|--------------------------|-------------------------------------------------------------|
| `:Chdir`                 | `lcd` to the current buffer's directory and notify          |
| `:Chdir silent`          | same, without notification                                  |
| `:Run`                   | run the current file (see 5.3)                              |
| `:Mtm`                   | format all markdown tables in the buffer (markdown only)    |
| `:Getnode`               | show Tree-sitter node types from the cursor to the root     |
| `:Guard fmt`             | format the current buffer with guard.nvim                   |
| `:FzfLua …`              | fzf-lua pickers                                             |
| `:PackU`                 | sync plugins to `nvim-pack-lock.json` (`target="lockfile"`) |
| `:lua vim.pack.update()` | update plugins and review changes in a split                |

## Plugin list

```shell
nvimdev/lspsaga.nvim
saghen/blink.cmp
nvim-treesitter/nvim-treesitter
nvim-treesitter/nvim-treesitter-textobjects
ibhagwan/fzf-lua
nvimdev/guard.nvim
lewis6991/gitsigns.nvim
nvimdev/indentmini.nvim
```

Versions are pinned in `nvim-pack-lock.json`.

## Dependencies

```shell
# LSP
bash-language-server
clangd
lua-language-server
pyright
typescript-language-server
vim-language-server
vscode-css-language-server
vscode-html-language-server
vscode-json-language-server

# formatters (`;f`)
clang-format
black
stylua
shfmt

# Tree-sitter parser installation (also requires a C compiler)
tree-sitter-cli
curl
tar

# `:Run`
gcc
g++
make
python3
luajit
go
node + live-server   # optional, `:Run html`
mdr                  # optional, `:Run markdown` (requires --listen and --remote)

# explorer / pickers
yazi
fzf
ripgrep

# clipboard & image paste (X11)
xclip

# IME (one of)
fcitx5-remote   # Linux
im-select       # WSL
```

## Tree-sitter highlighting

`ts_fts` in `lua/core/init.lua` lists the filetypes that use Tree-sitter.
To install missing parsers for that list, run this in Neovim:

```vim
:lua require('nvim-treesitter').install(ts_fts)
```

## Thanks

- [glepnir](https://github.com/glepnir/nvim)
- [theniceboy](https://github.com/theniceboy/nvim/tree/lua-migration)

## License

MIT
