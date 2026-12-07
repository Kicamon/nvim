<h1 align="center">
  个人 Neovim 配置
</h1>

<p align="center">
  <a href="README.md">English</a> | 简体中文
</p>

一个精简、优先使用 Neovim 原生能力的个人配置。

- 需要 **Neovim ≥ 0.12**（依赖 `vim.pack`、`vim.lsp.enable` / `vim.lsp.config`）
- 不使用插件管理器：插件通过 `vim.pack` 安装并锁定版本
  （`nvim-pack-lock.json`），由 `lua/modules/` 中约 50 行的懒加载层按需加载
- 仅 8 个插件；配色、状态栏、状态列均为手写
- 对中文 / 输入法友好：CJK 光标词高亮、自动切换输入法、markdown 表格格式化

## 目录结构

| 路径              | 说明                                                          |
|-------------------|---------------------------------------------------------------|
| `init.lua`        | 入口（`vim.loader` + `core` + `internal`）                     |
| `lua/core/`       | 选项、全局变量、键位 DSL（`core.keymap`）                      |
| `lua/modules/`    | 插件列表、懒加载、各插件配置                                   |
| `lua/internal/`   | 自研功能（状态栏、环绕、跳转、wiki 等）                        |
| `lsp/`            | 每个语言服务器一个配置文件，由 `vim.lsp.enable()` 加载          |
| `after/ftplugin/` | 文件类型局部键位（markdown）                                   |
| `colors/`         | `gruvbox` 配色                                                 |

## 快捷键

`<leader> = 空格`

### 1 基础

| 快捷键             | 功能                                         | 模式 |
|--------------------|----------------------------------------------|------|
| `W`                | 保存文件                                     | n    |
| `Q`                | 退出                                         | n    |
| `B`                | 删除当前 buffer                              | n    |
| `Y`                | 复制到系统剪贴板                             | n, v |
| `ca`               | 复制整个 buffer 到系统剪贴板                  | n    |
| `<leader>sc`       | 切换拼写检查                                 | n    |
| `<leader>sw`       | 切换自动换行                                 | n    |
| `<leader><leader>` | 跳到下一个 `<++>` 占位符（插入模式仅 markdown） | n, i |
| `<leader>vim`      | 打开本配置                                   | n    |
| `<C-o>`            | 退出终端插入模式                             | t    |

### 2 移动

| 快捷键        | 功能                                          | 模式    |
|---------------|-----------------------------------------------|---------|
| `j` / `k`     | `gj` / `gk`（按显示行移动）                   | n       |
| `H` / `L`     | 跳到行首 / 行尾                               | n, v, o |
| `J` / `K`     | 向下 / 向上滚动 10 行（`<C-d>` / `<C-u>`）     | n       |
| `s`           | 按行号快速跳转                                | n, v, o |
| `<C-t>`       | 打标记 / 跳回标记                             | n, i    |
| `<C-h/j/k/l>` | 左 / 下 / 上 / 右方向键                        | i, c    |
| `<C-a>`       | 行首（插入模式）                              | i, c    |
| `<C-e>`       | 行尾（插入模式）                              | i, c    |
| `<up/down>`   | 增加 / 减少窗口高度                           | n       |
| `<left/right>`| 减少 / 增加窗口宽度                           | n       |

### 3 窗口与分屏

| 快捷键        | 功能                                                     | 模式 |
|---------------|----------------------------------------------------------|------|
| `<leader>sh`  | 在左侧新建垂直分屏                                       | n    |
| `<leader>sj`  | 在下方新建分屏                                           | n    |
| `<leader>sk`  | 在上方新建分屏                                           | n    |
| `<leader>sl`  | 在右侧新建垂直分屏                                       | n    |
| `<leader>smv` | 旋转分屏并改为垂直排列                                   | n    |
| `<leader>smh` | 旋转分屏并改为水平排列                                   | n    |
| `<leader>W`   | 切换到下一个窗口                                         | n    |
| `<C-h/j/k/l>` | 光标移到左 / 下 / 上 / 右窗口                             | n    |

### 4 编辑

| 快捷键        | 功能                                            | 模式 |
|---------------|-------------------------------------------------|------|
| `S`           | 添加环绕字符                                    | v    |
| `cs`          | 修改环绕字符                                    | n    |
| `rs`          | 删除环绕字符                                    | n    |
| `<leader>cc`  | 切换注释                                        | n, v |
| `<leader>P`   | 把剪贴板图片粘贴为 markdown 链接                 | n    |

> `S` / `cs` / `rs` 支持 `( [ { <`（带空格版本）、引号和反引号。

### 5 编程

#### 5.1 编辑 / 补全

| 快捷键       | 功能                                         | 模式 |
|--------------|----------------------------------------------|------|
| `;f`         | 格式化当前 buffer（`:Guard fmt`）             | n, v |
| `<Tab>`      | 选择下一个补全项 / 跳到下一个 snippet 占位符   | i    |
| `<S-Tab>`    | 选择上一个补全项 / 回到上一个 snippet 占位符   | i    |
| `<CR>`       | 接受补全                                     | i    |
| `<C-o>`      | 触发 / 显示补全                              | i    |
| `if` / `af`  | 选择函数内部 / 整个函数                       | v, o |
| `ic` / `ac`  | 选择类内部 / 整个类                           | v, o |
| `as`         | 选择所在作用域                               | v, o |

#### 5.2 LSP

| 快捷键                         | 功能                                          | 模式 |
|--------------------------------|-----------------------------------------------|------|
| `<leader>pd`                   | 预览定义                                      | n    |
| `<leader>pr`                   | 查找引用（lspsaga finder）                    | n    |
| `<leader>K`                    | 查看文档                                      | n    |
| `<leader>rn`                   | 重命名符号                                    | n    |
| `<leader>ca`                   | 代码操作                                      | n    |
| `<leader>dw`                   | 整个工作区的诊断                              | n    |
| `<leader>db`                   | 当前 buffer 的诊断                            | n    |
| `d[` / `d]`                    | 跳到上 / 下一个诊断                            | n    |
| `<C-o>`                        | （finder 中）编辑选中项                        | n    |
| `<C-v>`                        | （finder 中）垂直分屏编辑选中项                | n    |
| `:LspClangdSwitchSourceHeader` | 在源文件 / 头文件之间切换（C/C++，clangd）     | cmd  |
| `:LspClangdShowSymbolInfo`     | 显示 clangd 符号信息                          | cmd  |

#### 5.3 运行代码

| 快捷键        | 功能                                   | 模式 |
|---------------|----------------------------------------|------|
| `<F5>`        | 运行当前文件                           | n    |
| `<F10>`       | 在居中浮窗中运行当前文件               | n    |
| `:Run`        | 运行（按文件类型自动识别）             | cmd  |
| `:Run make`   | 在项目根目录执行 `make test`           | cmd  |
| `:Run center` | 在居中浮窗中运行                       | cmd  |

内置命令（`:Run <name>`）：`c`、`cpp`、`c_lib`、`cpp_lib`、`go`、`python`、
`lua`、`sh`、`html`、`markdown`、`make`，另支持 `center` 修饰符。
可在 `lua/internal/code_running/code_running_commands.lua` 中覆盖默认命令。

### 6 文件浏览与模糊查找

| 快捷键        | 功能                             | 模式 |
|---------------|----------------------------------|------|
| `<leader>ra`  | 用 yazi 打开文件（edit）          | n    |
| `<leader>rh`  | 用 yazi 打开，左侧分屏            | n    |
| `<leader>rj`  | 用 yazi 打开，下方分屏            | n    |
| `<leader>rk`  | 用 yazi 打开，上方分屏            | n    |
| `<leader>rl`  | 用 yazi 打开，右侧分屏            | n    |
| `<leader>ff`  | 按文件名查找文件                  | n    |
| `<leader>fw`  | 全项目内容搜索（live grep）       | n    |
| `<leader>fb`  | 查找已打开的 buffer               | n    |
| `<leader>fo`  | 查找最近文件                      | n    |
| `<leader>fh`  | 查找帮助标签                      | n    |
| `<leader>fk`  | 查找键位                          | n    |

### 7 Git

| 快捷键        | 功能                                  | 模式 |
|---------------|---------------------------------------|------|
| `g[` / `g]`   | 上 / 下一个 hunk                       | n    |
| `<leader>H`   | 行内预览 hunk                         | n    |
| `<leader>gd`  | 与上一个提交对比（`diffthis`）        | n    |
| `<leader>gr`  | 重置 hunk                             | n    |

### 8 笔记（wiki 与 markdown）

| 快捷键        | 功能                                                                  | 模式 |
|---------------|-----------------------------------------------------------------------|------|
| `<leader>ww`  | 打开笔记索引（`~/Documents/study/Note`）                              | n    |
| `<cr>`        | 在 markdown 中：打开光标下的链接，或把选中文本创建为笔记              | n, v |
| `<leader>P`   | 把剪贴板图片粘贴为 `![name](./img/name.png)`                          | n    |
| `\|`          | 在 markdown 中：插入一列并重新格式化表格                              | i    |

Markdown 插入模式快捷输入（`·` 和 `,` 两种前缀均可）：

| 按键              | 功能                  |
|-------------------|-----------------------|
| `·b` / `,b`       | **加粗**              |
| `·i` / `,i`       | *斜体*                |
| `·s` / `,s`       | ~~删除线~~            |
| `·h` / `,h`       | ==高亮==              |
| `·d` / `,d`       | `行内代码`            |
| `·c` / `,c`       | 围栏代码块            |
| `·m` / `,m`       | 任务列表项            |
| `·a` / `,a`       | 链接                  |
| `·p` / `,p`       | 图片                  |
| `·l` / `,l`       | 分隔线                |
| `·t` / `,t`       | `[toc]`               |
| `·1` … `·6`       | 一到六级标题          |
| `《`, `（`, `“`   | 自动成对，光标在中间  |

离开插入模式时会自动重新格式化表格。

### 9 终端

| 快捷键   | 功能                                       | 模式 |
|----------|--------------------------------------------|------|
| `<C-f>`  | 开关浮动终端（首次使用时自动创建）          | n, t |
| `<C-r>`  | 切换浮动终端位置（居中 / 右侧）             | t    |

### 10 命令

| 命令                     | 功能                                     |
|--------------------------|------------------------------------------|
| `:Chdir`                 | 切换到当前 buffer 所在目录并提示         |
| `:Chdir silent`          | 同上，但不提示                           |
| `:Run`                   | 运行当前文件（见 5.3）                   |
| `:Guard fmt`             | 用 guard.nvim 格式化当前 buffer          |
| `:FzfLua …`              | fzf-lua 选择器                           |
| `:lua vim.pack.update()` | 更新插件并在分屏中查看改动               |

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
vscode-css-languageserver
vscode-html-languageserver
vscode-json-languageserver

# 格式化（`;f`）
clang-format
black
stylua
shfmt

# treesitter 解析器（也可由 `tree-sitter-cli` 安装）
tree-sitter-cli

# `:Run`
gcc
g++
make
python3
luajit
go
node + live-server   # 可选，`:Run html`
typora               # 可选，`:Run markdown`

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

## 致谢

- [glepnir](https://github.com/glepnir/nvim)
- [theniceboy](https://github.com/theniceboy/nvim/tree/lua-migration)

## 许可证

MIT
