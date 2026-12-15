<h1 align="center">
  个人 Neovim 配置
</h1>

<p align="center">
  <a href="README.md">English</a> | 简体中文
</p>

一个精简、优先使用 Neovim 原生能力的个人配置。

- 需要 **Neovim ≥ 0.13**（依赖 `vim.pack`、`vim.lsp.enable` / `vim.lsp.config`）
- 使用内置的 `vim.pack` 安装插件，通过 `nvim-pack-lock.json` 锁定版本。
  `lua/modules/` 支持按事件、命令或文件类型加载插件，本地插件在启动时加载。
- 仅 8 个插件；配色、状态栏、状态列均为手写
- 对中文 / 输入法友好：CJK 光标词高亮、自动切换输入法、markdown 表格格式化

## 目录结构

| 路径              | 说明                                                   |
|-------------------|--------------------------------------------------------|
| `init.lua`        | 入口（`vim.loader` + `core` + `internal`）             |
| `lua/core/`       | 选项、全局变量、键位 DSL（`core.keymap`）              |
| `lua/modules/`    | 插件列表、懒加载、各插件配置                           |
| `lua/internal/`   | 自研功能（状态栏、环绕、跳转、wiki 等）                |
| `lsp/`            | 每个语言服务器一个配置文件，由 `vim.lsp.enable()` 加载 |
| `snippets/`       | `blink.cmp` 使用的自定义 VSCode 风格代码片段           |
| `template/`       | 项目模板（`c`、`cpp`、`lua`、`python`）                |
| `after/`          | 文件类型配置与键位、Tree-sitter 查询、语法高亮         |
| `colors/`         | `gruvbox` 配色                                         |

## 快捷键

`<leader> = 空格`

### 1 基础

| 快捷键             | 功能                                            | 模式    |
|--------------------|-------------------------------------------------|---------|
| `W`                | 保存文件                                        | n       |
| `Q`                | 退出                                            | n       |
| `B`                | 删除当前 buffer                                 | n       |
| `Y`                | 复制到系统剪贴板                                | n, x, o |
| `ca`               | 复制整个 buffer 到系统剪贴板                    | n       |
| `M`                | 映射至 `Q`（多光标等原生操作）                  | n       |
| `<Esc>`            | 清除搜索高亮、`diffupdate`、清除多光标          | n       |
| `<leader>sc`       | 切换拼写检查                                    | n       |
| `<leader>sw`       | 切换自动换行                                    | n       |
| `<leader><leader>` | 跳到下一个 `<++>` 占位符（插入模式仅 markdown） | n, i    |
| `<leader>vim`      | 打开本配置                                      | n       |
| `<C-o>`            | 退出终端插入模式                                | t       |

### 2 移动

| 快捷键         | 功能                                       | 模式    |
|----------------|--------------------------------------------|---------|
| `j` / `k`      | `gj` / `gk`（按显示行移动）                | n       |
| `H` / `L`      | 跳到行首 / 行尾                            | n, x, o |
| `J` / `K`      | 向下 / 向上滚动半屏（`<C-d>` / `<C-u>`）   | n       |
| `s`            | 按行号快速跳转                             | n, v, o |
| `<C-t>`        | 打标记 / 跳回标记                          | n, i    |
| `<C-h/j/k/l>`  | 左 / 下 / 上 / 右方向键                    | i, c    |
| `<C-a>`        | 行首                                       | i, c    |
| `<C-e>`        | 行尾                                       | i, c    |
| `<up/down>`    | 增加 / 减少窗口高度                        | n       |
| `<left/right>` | 减少 / 增加窗口宽度                        | n       |

### 3 窗口与分屏

| 快捷键        | 功能                          | 模式 |
|---------------|-------------------------------|------|
| `<leader>sh`  | 在左侧新建垂直分屏            | n    |
| `<leader>sj`  | 在下方新建分屏                | n    |
| `<leader>sk`  | 在上方新建分屏                | n    |
| `<leader>sl`  | 在右侧新建垂直分屏            | n    |
| `<leader>smv` | 旋转分屏并改为垂直排列        | n    |
| `<leader>smh` | 旋转分屏并改为水平排列        | n    |
| `<leader>W`   | 切换到下一个窗口              | n    |
| `<C-h/j/k/l>` | 光标移到左 / 下 / 上 / 右窗口 | n    |

### 4 编辑

| 快捷键       | 功能                             | 模式 |
|--------------|----------------------------------|------|
| `S`          | 添加环绕字符                     | v    |
| `cs`         | 修改环绕字符                     | n    |
| `rs`         | 删除环绕字符                     | n    |
| `<leader>cc` | 切换注释                         | n, x |
| `<leader>P`  | 把剪贴板图片粘贴为 markdown 链接 | n    |

> `S` / `cs` / `rs` 支持 `( [ { <`（紧凑）、`) ] } >`（带空格）、引号和反引号。

### 5 编程

#### 5.1 编辑 / 补全

| 快捷键      | 功能                                         | 模式 |
|-------------|----------------------------------------------|------|
| `;f`        | 格式化当前 buffer（`:Guard fmt`）            | n, x |
| `<Tab>`     | 选择下一个补全项 / 跳到下一个 snippet 占位符 | i    |
| `<S-Tab>`   | 选择上一个补全项 / 回到上一个 snippet 占位符 | i    |
| `<CR>`      | 接受补全                                     | i    |
| `<C-o>`     | 触发 / 显示补全                              | i    |
| `if` / `af` | 选择函数内部 / 整个函数                      | x, o |
| `ic` / `ac` | 选择类内部 / 整个类                          | x, o |
| `as`        | 选择所在作用域                               | x, o |

#### 5.2 LSP

| 快捷键                         | 功能                                       | 模式 |
|--------------------------------|--------------------------------------------|------|
| `<leader>pd`                   | 预览定义                                   | n    |
| `<leader>pr`                   | 查找引用（lspsaga finder）                 | n    |
| `<leader>K`                    | 查看文档                                   | n    |
| `<leader>rn`                   | 重命名符号                                 | n    |
| `<leader>ca`                   | 代码操作                                   | n    |
| `<leader>dw`                   | 整个工作区的诊断                           | n    |
| `<leader>db`                   | 当前 buffer 的诊断                         | n    |
| `d[` / `d]`                    | 跳到上 / 下一个诊断                        | n    |
| `<C-o>`                        | （finder 中）编辑选中项                    | n    |
| `<C-v>`                        | （finder 中）垂直分屏编辑选中项            | n    |
| `:LspClangdSwitchSourceHeader` | 在源文件 / 头文件之间切换（C/C++，clangd） | cmd  |
| `:LspClangdShowSymbolInfo`     | 显示 clangd 符号信息                       | cmd  |

#### 5.3 运行代码

| 快捷键        | 功能                                   | 模式 |
|---------------|----------------------------------------|------|
| `<F5>`        | 运行当前文件                           | n    |
| `<F10>`       | 在居中浮窗中运行当前文件               | n    |
| `:Run`        | 运行（按文件类型自动识别）             | cmd  |
| `:Run make`   | 在项目根目录执行 `make test`           | cmd  |
| `:Run center` | 在居中浮窗中运行                       | cmd  |

`:Run` 会先保存当前文件。`:Run <name>` 支持 `c`、`cpp`、`c_lib`、`cpp_lib`、
`go`、`python`、`lua`、`sh`、`html`、`markdown` 和 `make`。
`center` 只影响在浮动终端中运行的命令。
可在 `lua/internal/code_running/code_running_commands.lua` 中覆盖默认命令。

### 6 文件浏览与模糊查找

| 快捷键       | 功能                        | 模式 |
|--------------|-----------------------------|------|
| `<leader>ra` | 用 yazi 打开文件（edit）    | n    |
| `<leader>rh` | 用 yazi 打开，左侧分屏      | n    |
| `<leader>rj` | 用 yazi 打开，下方分屏      | n    |
| `<leader>rk` | 用 yazi 打开，上方分屏      | n    |
| `<leader>rl` | 用 yazi 打开，右侧分屏      | n    |
| `<leader>ff` | 按文件名查找文件            | n    |
| `<leader>fw` | 全项目内容搜索（live grep） | n    |
| `<leader>fb` | 查找已打开的 buffer         | n    |
| `<leader>fo` | 查找最近文件                | n    |
| `<leader>fh` | 查找帮助标签                | n    |
| `<leader>fk` | 查找键位                    | n    |

### 7 Git

| 快捷键       | 功能                           | 模式 |
|--------------|--------------------------------|------|
| `g[` / `g]`  | 上 / 下一个 hunk               | n    |
| `<leader>H`  | 行内预览 hunk                  | n    |
| `<leader>gd` | 与上一个提交对比（`diffthis`） | n    |
| `<leader>gr` | 重置 hunk                      | n    |

### 8 笔记（wiki 与 markdown）

| 快捷键       | 功能                                                     | 模式 |
|--------------|----------------------------------------------------------|------|
| `<leader>ww` | 打开笔记索引（`~/Documents/study/Note`）                 | n    |
| `<cr>`       | 在 markdown 中：打开光标下的链接，或把选中文本创建为笔记 | n, x |
| `<leader>P`  | 把剪贴板图片粘贴为 `![name](./img/name.png)`             | n    |
| `\|`         | 对齐当前表格，在表头输入时可新增一列                     | i    |
| `:Mtm`       | 在 markdown 中：格式化当前 buffer 的所有表格             | cmd  |

在 Markdown 文件中按 `<F5>` 或执行 `:Run markdown`，即可用 `mdr` 从光标所在行开始预览。
预览窗口打开时，保存文件会刷新预览。

Markdown 插入模式快捷输入（`·` 和 `,` 两种前缀均可）：

| 按键                  | 功能                 |
|-----------------------|----------------------|
| `·b` / `,b`           | **加粗**             |
| `·i` / `,i`           | *斜体*               |
| `·s` / `,s`           | ~~删除线~~           |
| `·h` / `,h`           | ==高亮==             |
| `·d` / `,d`           | `行内代码`           |
| `·c` / `,c`           | 围栏代码块           |
| `·m` / `,m`           | 任务列表项           |
| `·a` / `,a`           | 链接                 |
| `·p` / `,p`           | 图片                 |
| `·l` / `,l`           | 分隔线               |
| `·t` / `,t`           | `[toc]`              |
| `·1`–`·6`, `,1`–`,6`  | 一到六级标题         |
| `》`                  | 引用块（`> `）       |
| `《`, `（`, `“` / `”` | 自动成对，光标在中间 |

退出插入模式时会自动对齐当前表格，保留列对齐方式并补齐缺少的单元格。
在单元格中输入 `\|` 可保留竖线。`:Mtm` 依赖 Tree-sitter 的 `markdown` 解析器查找表格。

在 `.md` 文件的围栏代码块内进入插入模式时，不会自动切回中文输入法。

### 9 终端

| 快捷键  | 功能                               | 模式 |
|---------|------------------------------------|------|
| `<C-f>` | 开关浮动终端（首次使用时自动创建） | n, t |
| `<C-r>` | 切换浮动终端位置（居中 / 右侧）    | t    |

### 10 命令

| 命令                     | 功能                                              |
|--------------------------|---------------------------------------------------|
| `:Chdir`                 | 切换到当前 buffer 所在目录并提示                  |
| `:Chdir silent`          | 同上，但不提示                                    |
| `:Run`                   | 运行当前文件（见 5.3）                            |
| `:Mtm`                   | 格式化当前 buffer 的所有表格（仅 markdown）       |
| `:Getnode`               | 显示光标所在的 Tree-sitter 节点及各级父节点的类型 |
| `:Guard fmt`             | 用 guard.nvim 格式化当前 buffer                   |
| `:FzfLua …`              | fzf-lua 选择器                                    |
| `:PackU`                 | 按 `nvim-pack-lock.json` 同步插件（`lockfile`）   |
| `:lua vim.pack.update()` | 更新插件并在分屏中查看改动                        |

## 插件列表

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

版本锁定在 `nvim-pack-lock.json`。

## 依赖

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

# 格式化（`;f`）
clang-format
black
stylua
shfmt

# 安装 Tree-sitter 解析器（还需要 C 编译器）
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
node + live-server   # 可选，`:Run html`
mdr                  # 可选，`:Run markdown`，需支持 --listen 和 --remote

# 文件浏览 / 选择器
yazi
fzf
ripgrep

# 剪贴板与图片粘贴（X11）
xclip

# 输入法（二选一）
fcitx5-remote   # Linux
im-select       # WSL
```

## Tree-sitter 高亮

`lua/core/init.lua` 中的 `ts_fts` 列出了启用 Tree-sitter 的文件类型。
在 Neovim 中执行以下命令可安装列表中缺少的解析器：

```vim
:lua require('nvim-treesitter').install(ts_fts)
```

## 致谢

- [glepnir](https://github.com/glepnir/nvim)
- [theniceboy](https://github.com/theniceboy/nvim/tree/lua-migration)

## 许可证

MIT
