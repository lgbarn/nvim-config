# External Integrations

## Language Server Protocol (LSP)

### Configured LSP Servers

#### Lua Language Server
- **Server**: `lua_ls`
- **Configuration**: `/Users/lgbarn/.config/nvim/init.lua` lines 510-523
- **Settings**:
  - Call snippet: "Replace"
  - Diagnostics for Neovim APIs via lazydev.nvim
  - Luvit types for `vim.uv` completions
- **Installation**: Via Mason

### LSP Features Enabled
- Go to definition/declaration/implementation (`grd`, `grD`, `gri`)
- Find references (`grr`)
- Rename (`grn`)
- Code actions (`gra`)
- Type definitions (`grt`)
- Document symbols (`gO`)
- Workspace symbols (`gW`)
- Hover documentation (automatic)
- Signature help (automatic)
- Document highlight on cursor hold
- Inlay hints toggle (`<leader>th`)

### LSP UI Configuration
- **Diagnostics**:
  - Severity sorting enabled
  - Rounded borders on float windows
  - Source shown if multiple sources present
  - Underline only for errors
  - Virtual text for all severities with source info
  - Custom icons (Nerd Font):
    - ERROR: `󰅚 `
    - WARN: `󰀪 `
    - INFO: `󰋽 `
    - HINT: `󰌶 `

### Mason Package Manager
- **Installation Location**: `stdpath('data')/mason/`
- **Managed Tools**:
  - LSP servers
  - DAP adapters
  - Linters
  - Formatters
- **Auto-installation**: Enabled for tools specified in `ensure_installed`

## Formatters (conform.nvim)

### Configuration
- **File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`
- **Event**: Loads on `BufReadPre`, `BufNewFile`
- **Format on Save**: Enabled (1000ms timeout, LSP fallback)
- **Manual Format**: `<leader>mp` (works in normal and visual mode)

### Formatters by File Type

#### JavaScript/TypeScript Ecosystem
- **prettier** - For:
  - JavaScript (`.js`)
  - TypeScript (`.ts`)
  - React (`.jsx`, `.tsx`)
  - Svelte (`.svelte`)
  - CSS (`.css`)
  - HTML (`.html`)
  - JSON (`.json`)
  - YAML (`.yaml`)
  - Markdown (`.md`)
  - GraphQL (`.graphql`)
  - Liquid templates (`.liquid`)

#### Lua
- **stylua** - Configured via `.stylua.toml`
  - Column width: 160
  - Unix line endings
  - 2-space indentation
  - Auto-prefer single quotes

#### Python
- **isort** - Import sorting (runs first)
- **black** - Code formatting (runs second)

#### Terraform/Infrastructure
- **terraform_fmt** - For `.tf` and `.terraform` files

### Installation
All formatters must be installed separately (typically via Mason or system package manager).

## Linters (nvim-lint)

### Configuration
- **File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`
- **Event**: Loads on `BufReadPre`, `BufNewFile`
- **Auto-lint Triggers**: `BufEnter`, `BufWritePost`, `InsertLeave`
- **Manual Lint**: `<leader>l`

### Linters by File Type

#### JavaScript/TypeScript
- **eslint_d** - For:
  - JavaScript (`.js`)
  - TypeScript (`.ts`)
  - React (`.jsx`, `.tsx`)
  - Svelte (`.svelte`)
- **Note**: eslint_d is a faster daemon version of ESLint

#### Python
- **pylint** - Python code analysis

### Installation
All linters must be installed separately (typically via Mason or system package manager).

## Debug Adapters (DAP)

### Configuration
- **File**: `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`
- **Mason Integration**: `mason-nvim-dap.nvim` with auto-installation

### Debug Adapters by Language

#### Go
- **Adapter**: Delve (`delve`)
- **Setup**: `nvim-dap-go` plugin
- **Configuration**:
  - Detached mode on Unix/macOS (attached on Windows to prevent crashes)
- **Installation**: Via Mason (`ensure_installed = { 'delve' }`)

#### Python
- **Adapter**: debugpy (`python`)
- **Setup**: `nvim-dap-python` plugin
- **Installation**: Via Mason (`ensure_installed = { 'python' }`)

#### Bash/Shell
- **Adapter**: bash-debug-adapter (`bashdb`)
- **Configuration**: Lines 160-186 in debug.lua
- **Paths**:
  - Adapter: `stdpath('data')/mason/packages/bash-debug-adapter/bash-debug-adapter`
  - bashdb: `stdpath('data')/mason/packages/bash-debug-adapter/extension/bashdb_dir/bashdb`
- **Shell**: `/bin/bash`
- **Installation**: Via Mason (`ensure_installed = { 'bash' }`)

#### Lua/Neovim
- **Adapter**: nlua (custom)
- **Setup**: `one-small-step-for-vimkind` plugin
- **Configuration**: Attach to running Neovim instance on `127.0.0.1:8086`

### DAP Keybindings
- `<F5>` - Start/Continue debugging
- `<F1>` - Step into
- `<F2>` - Step over
- `<F3>` - Step out
- `<F7>` - Toggle DAP UI
- `<leader>b` - Toggle breakpoint
- `<leader>B` - Set conditional breakpoint

### DAP UI
- **Plugin**: nvim-dap-ui
- **Auto-open**: On debug session start
- **Auto-close**: On session terminate/exit
- **Icons**: Custom icons for expanded/collapsed/current frame

## Git Integration

### Gitsigns
- **Repository**: `lewis6991/gitsigns.nvim`
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/gitsigns.lua`
- **Features**:
  - Inline blame (`<leader>hb`, `<leader>hB` for toggle)
  - Hunk navigation (`]h`, `[h`)
  - Stage/reset hunks (`<leader>hs`, `<leader>hr`)
  - Stage/reset buffer (`<leader>hS`, `<leader>hR`)
  - Undo stage (`<leader>hu`)
  - Preview hunk (`<leader>hp`)
  - Diff this (`<leader>hd`, `<leader>hD`)
  - Text object: `ih` (select hunk)

### LazyGit
- **External Tool**: LazyGit terminal UI
- **Integration**: `lazygit.nvim`
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/lazygit.lua`
- **Keybinding**: `<leader>lg`
- **Commands**:
  - `:LazyGit`
  - `:LazyGitConfig`
  - `:LazyGitCurrentFile`
  - `:LazyGitFilter`
  - `:LazyGitFilterCurrentFile`
- **Requirement**: LazyGit must be installed separately on the system

## AI Services

### Claude Code (Anthropic)
- **Plugin**: `coder/claudecode.nvim`
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`
- **Features**:
  - AI-powered code assistance
  - Selection tracking (100ms debounce)
  - Diff management (auto-show enabled)
  - Git repo awareness (cwd-based)
  - Terminal provider: Auto-detect (uses snacks.nvim)
- **Keybindings**:
  - `<leader>cc` - Toggle Claude Code
  - `<leader>cf` - Focus Claude Code
  - `<leader>cm` - Select Claude Model
  - `<leader>cs` - Send selection to Claude (visual mode)
  - `<leader>ca` - Accept Claude changes
  - `<leader>cd` - Reject Claude changes
- **Commands**:
  - `:ClaudeCode`, `:ClaudeCodeFocus`
  - `:ClaudeCodeSelectModel`
  - `:ClaudeCodeSend`
  - `:ClaudeCodeAdd`
  - `:ClaudeCodeDiffAccept`, `:ClaudeCodeDiffDeny`
- **Authentication**: Requires Claude API credentials (configured externally)

### GitHub Copilot
- **Plugin**: `zbirenbaum/copilot.lua`
- **Version**: Latest (commit: `e78d1ff`)
- **Integration Points**:
  - Used by `avante.nvim` as AI provider
  - Auto-suggestions enabled in Avante
- **Authentication**: Requires GitHub Copilot subscription

### Avante (AI Pair Programming)
- **Plugin**: `yetone/avante.nvim`
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`
- **Version**: Latest release (`version = '*'`)
- **Provider**: GitHub Copilot
- **Auto-suggestions**: Enabled
- **Build**: Requires `make` to compile native components
- **Features**:
  - Image pasting support (`img-clip.nvim`)
  - File selection via Telescope/FZF/mini.pick
  - Autocompletion for commands and mentions
- **Event**: VeryLazy (deferred loading)

## Terminal Integration

### Built-in Terminal
- **Provider**: snacks.nvim
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`
- **Position**: Right side
- **Width**: 40% of screen
- **Loading**: Lazy (on-demand)
- **Escape**: `<Esc><Esc>` to exit terminal mode

## Pre-commit Hooks

### Pre-commit Framework
- **Plugin**: `ttibsi/pre-commit.nvim`
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`
- **Command**: `:Precommit`
- **Keybinding**: `<leader>pc`
- **Features**:
  - Runs pre-commit hooks on current file
  - Branch protection: Disabled on `main`, `master`, `prod` branches
  - Notification on protected branch attempts
- **Requirement**: Pre-commit framework must be installed separately

## Clipboard Integration

### System Clipboard
- **Mode**: `unnamedplus`
- **Configuration**: `init.lua` lines 117-119
- **Behavior**: Scheduled after `UiEnter` to avoid startup delay
- **Platform Support**: macOS, Linux, Windows

## File Type Detection

### Tree-sitter Parsers
Installed parsers provide advanced syntax understanding for:
- **Shell**: bash
- **Data**: json, yaml
- **Documentation**: markdown, markdown_inline, vimdoc
- **Configuration**: vim, query
- **Infrastructure**: terraform
- **Programming**: lua (primary)

### Parser Installation
- **Auto-install**: Enabled for configured languages
- **Update**: `:TSUpdate` command

## Search Tools

### Telescope Integration
- **Live Grep**: Requires `ripgrep` (rg) installed on system
- **File Finding**: Uses native file system traversal
- **FZF Sorting**: Requires compiled `telescope-fzf-native.nvim` (make)
- **Frecency**: Database-backed frequent file tracking

### Grug-far (Search & Replace)
- **Tool**: Visual search and replace interface
- **Configuration**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/grug-far.lua`
- **Dependencies**: Requires `ripgrep` for fast searching

## Session Storage

### Persistence
- **Storage**: `stdpath('state')/sessions/`
- **Auto-restore**: On startup if no files specified
- **Saved State**:
  - Buffers
  - Current directory
  - Tab pages
  - Window sizes

## External Tools Required

### Must Have
1. **git** - Version control (LSP setup, gitsigns, lazygit)
2. **make** - Build native extensions (telescope-fzf, avante)
3. **curl** - Plugin updates and installations

### Recommended
1. **ripgrep** (rg) - Fast searching for Telescope and grug-far
2. **fd** - Fast file finding (alternative to find)
3. **lazygit** - Git TUI for lazygit.nvim
4. **Node.js** - Required for some LSP servers and prettier
5. **Python 3** - Required for Python debugging and linters
6. **Go** - Required for Go debugging (Delve)

### Language-Specific Tools
- **JavaScript/TypeScript**: node, npm/yarn/pnpm, prettier, eslint_d
- **Python**: python3, pip, black, isort, pylint, debugpy
- **Lua**: stylua (installed via Mason)
- **Go**: go, delve (installed via Mason)
- **Terraform**: terraform (for terraform_fmt)

## Operating System Integration

### macOS-Specific
- Clipboard integration via `pbcopy`/`pbpaste`
- Native window management support
- Nerd Font support (enabled: `vim.g.have_nerd_font = true`)

### File System
- **Oil.nvim**: Direct directory editing
- **Hidden files**: Shown by default
- **Always hidden**: `dev-tools.locks`, `dune.lock`, `_build`

## Database Integration

### Telescope Frecency
- **Database**: SQLite-based frecency scoring
- **Location**: Managed by telescope-frecency plugin
- **Purpose**: Track file access patterns for smart file suggestions
