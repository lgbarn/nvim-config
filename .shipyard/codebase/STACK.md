# Technology Stack

## Languages

### Primary Language: Lua
- **Version**: Lua 5.1+ (Neovim's embedded LuaJIT)
- **Usage**: 100% of configuration is written in Lua
- **Location**: `/Users/lgbarn/.config/nvim/init.lua` (main entry point), `/Users/lgbarn/.config/nvim/lua/` (modular config)
- **Style Guide**: Configured via `.stylua.toml`
  - Column width: 160
  - Indent: 2 spaces
  - Quote style: Auto-prefer single quotes
  - Call parentheses: None (Lua-style function calls)

### Legacy Support
- **Vimscript**: None detected (fully Lua-based configuration)

## Plugin Manager

### lazy.nvim
- **Version**: Latest from main branch (commit: `306a052`)
- **Repository**: `folke/lazy.nvim`
- **Installation**: Auto-bootstrapped in `init.lua` lines 220-231
- **Lock File**: `/Users/lgbarn/.config/nvim/lazy-lock.json` (64 plugins tracked)
- **Configuration**:
  - Custom UI icons for non-Nerd Font terminals
  - Plugin imports from `lua/custom/plugins/*.lua`
  - Kickstart plugins from `lua/kickstart/plugins/*.lua`

## Core Frameworks & Libraries

### LSP (Language Server Protocol)
- **nvim-lspconfig** (commit: `ac04ec3`)
  - Core LSP client configuration
  - Location: `init.lua` lines 304-560
- **mason.nvim** (commit: `57e5a8a`)
  - Portable package manager for LSP servers, DAP servers, linters, formatters
  - Auto-installation enabled
- **mason-lspconfig.nvim** (commit: `4cfe411`)
  - Bridge between Mason and nvim-lspconfig
- **mason-tool-installer.nvim** (commit: `517ef59`)
  - Ensures required tools are installed
  - Configured tools: `stylua`
- **lazydev.nvim** (commit: `5231c62`)
  - Lua LSP for Neovim config development
  - Includes luvit types for `vim.uv`

### Tree-sitter (Syntax Highlighting & Parsing)
- **nvim-treesitter** (commit: `42fc28b`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua`
- **Installed Parsers**:
  - bash
  - json
  - lua
  - markdown, markdown_inline
  - query
  - terraform
  - vim, vimdoc
  - yaml
- **Features**:
  - Syntax highlighting (enabled)
  - Smart indentation (enabled)
  - Incremental selection (`<C-space>`)

### Completion Engine
- **nvim-cmp** (commit: `85bbfad`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua`
- **Completion Sources**:
  - `cmp-nvim-lsp` (commit: `cbc7b02`) - LSP completions
  - `cmp-buffer` (commit: `b74fab3`) - Buffer text
  - `cmp-path` (commit: `c642487`) - File system paths
  - `cmp_luasnip` (commit: `98d9cb5`) - Snippet completions
  - `lazydev` - Neovim API completions (group_index: 0, highest priority)
- **Snippet Engine**: LuaSnip (v2.*, commit: `5a1e392`)
  - Snippet library: `friendly-snippets` (commit: `572f566`)
- **UI**: lspkind.nvim (commit: `3ddd1b4`) - VS Code-like pictograms

### Debugging (DAP)
- **nvim-dap** (commit: `7bb46cc`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`
- **UI**: nvim-dap-ui (commit: `cf91d5e`)
- **Async I/O**: nvim-nio (commit: `21f5324`)
- **Language Adapters**:
  - `nvim-dap-go` (commit: `b442115`) - Go debugging via Delve
  - `nvim-dap-python` (commit: `1808458`) - Python debugging via debugpy
  - `one-small-step-for-vimkind` (commit: `87eeca2`) - Lua/Neovim debugging
- **Mason Integration**: mason-nvim-dap.nvim (commit: `9a10e09`)
  - Auto-installation enabled

## UI & Navigation

### Fuzzy Finder
- **telescope.nvim** (commit: `a0bbec2`, branch: 0.1.x)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua`
- **Extensions**:
  - `telescope-fzf-native.nvim` (commit: `6fea601`) - Native FZF sorter (requires `make`)
  - `telescope-frecency.nvim` (commit: `fc6418b`) - Frecency-based file picker
- **Dependencies**: plenary.nvim (commit: `b9fd522`)

### Alternative Pickers
- **fzf-lua** (commit: `a80e78f`) - Used by Avante.nvim for file selection
- **mini.pick** (commit: `8cb40ee`) - Minimal picker from mini.nvim suite

### File Browser
- **oil.nvim** (commit: `81b8a91`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.nvim`
- **Features**: Directory editing as a buffer, hidden files visible

### Status Line
- **lualine.nvim** (commit: `47f91c4`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/lualine.lua`
- **Theme**: Custom Tokyonight-inspired theme
- **Features**: Lazy.nvim update status integration

### Tab Line
- **bufferline.nvim** (commit: `655133c`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/bufferline.lua`

### Notifications & UI Enhancements
- **noice.nvim** (commit: `7bfd942`)
  - Modern UI for messages, cmdline, popupmenu
  - Dependencies: nui.nvim (commit: `de74099`), nvim-notify (commit: `8701bec`)
- **dressing.nvim** (commit: `2d7c2db`) - Improved vim.ui interfaces
- **which-key.nvim** (commit: `3aab214`) - Keybinding hints
- **alpha-nvim** (commit: `3979b01`) - Greeter/dashboard

### Color Scheme
- **tokyonight.nvim** (commit: `5da1b76`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/colorscheme.lua`
- **Style**: Night variant with custom color overrides

## Editing Enhancements

### Text Manipulation
- **mini.nvim** (commit: `2809a06`)
  - `mini.ai` - Enhanced text objects (configured)
  - `mini.surround` - Add/delete/replace surroundings (commented out)
- **nvim-autopairs** (commit: `c2a0dd0`) - Auto-close brackets/quotes
- **Comment.nvim** (commit: `e30b7f2`) - Smart commenting
- **ts-comments.nvim** (commit: `123a9fb`) - Tree-sitter-aware commenting
- **indent-blankline.nvim** (commit: `005b560`) - Indentation guides
- **vim-maximizer** (commit: `2e54952`) - Toggle window maximize

### Navigation
- **flash.nvim** (commit: `fcea7ff`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/flash.lua`
- **Keymaps**: `s`/`S` for search-based jumping

### Search & Replace
- **grug-far.nvim** (commit: `794f03c`) - Visual search and replace
- **todo-comments.nvim** (commit: `31e3c38`) - Highlight and search TODO comments

### Diagnostics
- **trouble.nvim** (commit: `bd67efe`) - Pretty diagnostics list

## Git Integration

### Primary Git UI
- **gitsigns.nvim** (commit: `6bd2949`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/gitsigns.lua`
- **Features**: Inline git blame, hunk staging/reset, diff viewing

### Git Client
- **lazygit.nvim** (commit: `a04ad0d`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/lazygit.lua`
- **Command**: `<leader>lg` to open LazyGit terminal UI

## AI Integration

### Claude Code
- **claudecode.nvim** (commit: `6091df0`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`
- **Provider**: Anthropic Claude
- **Dependencies**: snacks.nvim (terminal provider)
- **Features**: Selection tracking, diff management, model selection

### GitHub Copilot
- **copilot.lua** (commit: `e78d1ff`)
- **avante.nvim** (commit: `7e50de8`)
  - AI pair programming interface
  - Provider: Copilot
  - Auto-suggestions enabled
  - Dependencies: img-clip.nvim (commit: `b6ddfb9`) for image pasting
  - Build: Requires `make`

## Utilities

### Session Management
- **persistence.nvim** (commit: `b20b2a7`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/auto-session.lua`
- **Features**: Auto-restore sessions on startup

### Terminal
- **snacks.nvim** (commit: `fe7cfe9`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`
- **Lazy-loaded**: Only when terminal is needed
- **Position**: Right side, 40% width

### Pre-commit Hooks
- **pre-commit.nvim** (commit: `5e60fc6`)
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`
- **Features**: Branch protection (disabled on main/master/prod)

### Miscellaneous
- **guess-indent.nvim** (commit: `84a4987`) - Auto-detect tabstop/shiftwidth
- **fidget.nvim** (commit: `64463022`) - LSP progress notifications
- **nvim-web-devicons** (commit: `6788013`) - File icons

## Build Tools

### Make
- Used for compiling native extensions:
  - `telescope-fzf-native.nvim`
  - `avante.nvim`

### Stylua (Lua Formatter)
- **Configuration**: `/Users/lgbarn/.config/nvim/.stylua.toml`
- **Managed by**: Mason (via mason-tool-installer)
- **Auto-format**: Configured in conform.nvim

## Version Control

### Git
- Repository initialized
- Current branch: `main`
- Recent commits focus on debugging, keybindings, and performance optimization

### Jujutsu (Experimental)
- Directory present: `/Users/lgbarn/.config/nvim/.jj/`
- Appears to be an alternative VCS experiment

## Base Configuration

### Kickstart.nvim
- This configuration is based on Kickstart.nvim (TJ DeVries' starter config)
- Heavily customized with additional plugins
- Core philosophy maintained: readable, top-to-bottom configuration
