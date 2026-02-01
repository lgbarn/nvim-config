# Structure

## Directory Layout

```
/Users/lgbarn/.config/nvim/
├── init.lua                      # Main entry point, plugin bootstrapping, base config
├── lazy-lock.json                # Plugin version lock file (managed by lazy.nvim)
├── .stylua.toml                  # StyLua formatter configuration for Lua files
├── README.md                     # User documentation
├── SPEC.md                       # Configuration specification document
├── LICENSE.md                    # License information
│
├── lua/                          # Lua modules directory
│   ├── kickstart/                # Kickstart.nvim base modules
│   │   ├── health.lua            # Health check utilities
│   │   └── plugins/
│   │       └── debug.lua         # DAP (Debug Adapter Protocol) multi-language setup
│   │
│   └── custom/                   # User customizations
│       └── plugins/              # Custom plugin configurations (auto-imported)
│           ├── init.lua          # Declares plenary.nvim dependency
│           ├── ai.lua            # Avante.nvim AI coding assistant (Copilot backend)
│           ├── alpha.lua         # Alpha.nvim start screen dashboard
│           ├── auto-session.lua  # Persistence.nvim session management
│           ├── autopairs.lua     # nvim-autopairs auto-close brackets/quotes
│           ├── bufferline.lua    # Bufferline.nvim buffer/tab line
│           ├── claudecode.lua    # ClaudeCode.nvim AI integration
│           ├── colorscheme.lua   # Tokyo Night color scheme
│           ├── comment.lua       # Comment.nvim commenting utilities
│           ├── dressing.lua      # Dressing.nvim enhanced UI inputs
│           ├── flash.lua         # Flash.nvim motion navigation (s/S keybindings)
│           ├── formatting.lua    # Conform.nvim format-on-save setup
│           ├── gitsigns.lua      # Gitsigns.nvim git status in sign column
│           ├── grug-far.lua      # Grug-far.nvim search and replace UI
│           ├── indent-blankline.lua  # Indent guides
│           ├── lazygit.lua       # LazyGit.nvim terminal UI integration
│           ├── linting.lua       # nvim-lint async linting
│           ├── lualine.lua       # Lualine.nvim status line with custom theme
│           ├── noice.lua         # Noice.nvim enhanced command-line UI
│           ├── nvim-cmp.lua      # nvim-cmp completion engine
│           ├── oil.lua           # Oil.nvim buffer-based file explorer
│           ├── precommit.lua     # Pre-commit.nvim with protected branch guards
│           ├── snacks.lua        # Snacks.nvim terminal provider (lazy-loaded)
│           ├── telescope.lua     # Telescope.nvim fuzzy finder
│           ├── todo-comments.lua # Todo-comments.nvim highlight TODOs
│           ├── treesitter.lua    # nvim-treesitter syntax highlighting
│           ├── trouble.lua       # Trouble.nvim diagnostics panel
│           ├── vim-maximizer.lua # Vim-maximizer window toggling
│           └── which-key.lua     # Which-key.nvim keybinding hints
│
├── tests/                        # Test infrastructure
│   ├── fixtures/                 # Test fixtures (empty)
│   ├── integration/              # Integration tests (empty)
│   └── unit/                     # Unit tests (empty)
│
├── doc/                          # Generated documentation
│   └── tags                      # Vim help tags (auto-generated)
│
├── .shipyard/                    # Shipyard analysis directory (this document)
│   └── codebase/
│       ├── ARCHITECTURE.md       # Architecture documentation
│       └── STRUCTURE.md          # This file
│
├── .serena/                      # Serena tool artifacts (untracked)
├── .claude/                      # Claude Code settings
│   └── settings.local.json       # Local Claude configuration
├── .github/                      # GitHub repository metadata
├── .jj/                          # Jujutsu version control state
│   └── repo/config.toml          # Jujutsu configuration
└── .git/                         # Git repository metadata
```

---

## File Inventory

### Root Configuration Files

#### `/Users/lgbarn/.config/nvim/init.lua`
**Purpose**: Main Neovim configuration entry point

**Contents**:
- Leader key configuration (`<space>`)
- Core Vim options (line numbers, clipboard, splits, scrolloff, etc.)
- Basic keymaps (split navigation, diagnostics, terminal mode escape)
- Basic autocommands (highlight on yank)
- Lazy.nvim bootstrapping (auto-install if missing)
- Plugin specifications:
  - Inline plugins: `guess-indent.nvim`, `mini.nvim`, `nvim-lspconfig`, `lazydev.nvim`
  - LSP configuration: Mason setup, language servers (lua_ls), diagnostic config
  - LspAttach autocommand: Buffer-local keymaps for LSP features
- Import directives:
  - `require 'kickstart.plugins.debug'`
  - `{ import = 'custom.plugins' }` (auto-loads all custom plugins)

**Lines**: 634 lines
**Key Sections**:
- Lines 87-94: Leader key and Nerd Font setting
- Lines 96-164: Vim options configuration
- Lines 166-202: Basic keymaps
- Lines 204-216: Autocommands
- Lines 218-231: Lazy.nvim bootstrap
- Lines 244-630: Lazy.nvim plugin setup

---

#### `/Users/lgbarn/.config/nvim/lazy-lock.json`
**Purpose**: Lock file for plugin versions (managed by lazy.nvim)

**Contents**: JSON mapping of 64 plugins to their exact commit hashes

**Notable Plugins**:
- `lazy.nvim`: Plugin manager
- `nvim-lspconfig`, `mason.nvim`, `mason-lspconfig.nvim`: LSP infrastructure
- `nvim-treesitter`: Syntax highlighting
- `telescope.nvim`: Fuzzy finder
- `nvim-cmp`: Completion engine
- `gitsigns.nvim`: Git integration
- `avante.nvim`, `claudecode.nvim`: AI assistants
- `conform.nvim`, `nvim-lint`: Formatting and linting
- `nvim-dap`: Debug adapter protocol

**Format**:
```json
{
  "plugin-name": { "branch": "main", "commit": "<sha>" },
  ...
}
```

---

#### `/Users/lgbarn/.config/nvim/.stylua.toml`
**Purpose**: Configuration for StyLua Lua formatter

**Contents**:
```toml
column_width = 160
line_endings = "Unix"
indent_type = "Spaces"
indent_width = 2
quote_style = "AutoPreferSingle"
call_parentheses = "None"
```

**Usage**: Invoked by `conform.nvim` when formatting Lua files

---

#### `/Users/lgbarn/.config/nvim/README.md`
**Purpose**: User documentation for the Neovim configuration

**Size**: 11,351 bytes
**Content**: Installation instructions, usage guide, customization tips

---

#### `/Users/lgbarn/.config/nvim/SPEC.md`
**Purpose**: Configuration specification document

**Size**: 27,251 bytes
**Content**: Technical specification of configuration structure and behavior

---

### Lua Modules

#### Kickstart Base Modules

##### `/Users/lgbarn/.config/nvim/lua/kickstart/health.lua`
**Purpose**: Health check utilities for `:checkhealth` diagnostics

**Usage**: Provides Kickstart-specific health checks

---

##### `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`
**Purpose**: Debug Adapter Protocol (DAP) configuration

**Contents**:
- Multi-language debugging support: Go, Python, Lua, Bash
- Plugin: `nvim-dap` with dependencies:
  - `nvim-dap-ui`: Debug UI
  - `nvim-nio`: Async I/O for DAP UI
  - `mason-nvim-dap`: Auto-install debug adapters
  - `nvim-dap-go`, `nvim-dap-python`, `one-small-step-for-vimkind`: Language-specific adapters
- Keybindings:
  - `<F5>`: Start/Continue
  - `<F1>`: Step into
  - `<F2>`: Step over
  - `<F3>`: Step out
  - `<leader>b`: Toggle breakpoint
  - `<F7>`: Toggle DAP UI
- Auto-open DAP UI on debug start, auto-close on exit
- Mason ensures adapters installed: `delve`, `debugpy`, `bash-debug-adapter`

**Lines**: 189 lines

---

#### Custom Plugin Modules

All files in `/Users/lgbarn/.config/nvim/lua/custom/plugins/` export plugin specifications for lazy.nvim.

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/init.lua`
**Purpose**: Declare shared dependency

**Contents**:
```lua
return {
  'nvim-lua/plenary.nvim',  -- Lua utility functions
}
```

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`
**Purpose**: Avante.nvim AI coding assistant

**Plugin**: `yetone/avante.nvim`
**Loading**: `event = 'VeryLazy'`
**Backend**: Copilot
**Dependencies**: treesitter, dressing, plenary, nui, mini.pick, telescope, nvim-cmp, fzf-lua, devicons, copilot.lua, img-clip.nvim
**Features**: Auto-suggestions, image pasting support
**Lines**: 54 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/alpha.lua`
**Purpose**: Start screen dashboard

**Plugin**: `goolord/alpha-nvim`
**Content**: Custom ASCII art, quick actions (find files, recent files, quit)
**Lines**: 2,564 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/auto-session.lua`
**Purpose**: Automatic session management per directory

**Plugin**: `folke/persistence.nvim`
**Loading**: `event = 'BufReadPre'`
**Features**:
- Auto-restore session on `VimEnter` if no arguments
- Keymaps:
  - `<leader>wr`: Restore session for cwd
  - `<leader>ws`: Save session
  - `<leader>wl`: Restore last session
**Storage**: `~/.local/state/nvim/sessions/`
**Lines**: 45 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`
**Purpose**: Auto-close brackets, quotes, parentheses

**Plugin**: `windwp/nvim-autopairs`
**Integration**: nvim-cmp integration for completion
**Lines**: 913 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/bufferline.lua`
**Purpose**: Buffer/tab line at top of editor

**Plugin**: `akinsho/bufferline.nvim`
**Dependencies**: nvim-web-devicons
**Lines**: 202 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`
**Purpose**: Claude Code AI integration

**Plugin**: `coder/claudecode.nvim`
**Loading**: `cmd` and `keys` based
**Dependencies**: snacks.nvim (terminal provider)
**Commands**: ClaudeCode, ClaudeCodeFocus, ClaudeCodeSelectModel, ClaudeCodeSend, ClaudeCodeAdd, ClaudeCodeDiffAccept, ClaudeCodeDiffDeny
**Keymaps**:
- `<leader>cc`: Toggle Claude Code
- `<leader>cf`: Focus Claude Code
- `<leader>cm`: Select model
- `<leader>cs`: Send selection (visual mode)
- `<leader>ca`: Accept changes
- `<leader>cd`: Reject changes
**Features**: Git repo detection, selection tracking, auto-show diffs
**Lines**: 37 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/colorscheme.lua`
**Purpose**: Tokyo Night color scheme

**Plugin**: `folke/tokyonight.nvim`
**Variant**: `tokyonight-night`
**Lines**: 1,009 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/comment.lua`
**Purpose**: Comment toggling with treesitter context awareness

**Plugin**: `numToStr/Comment.nvim`
**Lines**: 306 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/dressing.lua`
**Purpose**: Enhanced vim.ui.select and vim.ui.input interfaces

**Plugin**: `stevearc/dressing.nvim`
**Lines**: 61 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/flash.lua`
**Purpose**: Enhanced motion navigation (EasyMotion-style)

**Plugin**: `folke/flash.nvim`
**Loading**: `event = 'VeryLazy'`
**Keymaps**:
- `s`: Flash jump (normal, visual, operator-pending)
- `S`: Flash treesitter (treesitter-aware navigation)
**Configuration**: Disables `f/F/t/T` override (char mode disabled)
**Lines**: 30 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`
**Purpose**: Format-on-save with language-specific formatters

**Plugin**: `stevearc/conform.nvim`
**Loading**: `event = { 'BufReadPre', 'BufNewFile' }`
**Formatters by Language**:
- JavaScript/TypeScript/React: `prettier`
- CSS/HTML/JSON/YAML/Markdown/GraphQL: `prettier`
- Lua: `stylua`
- Python: `isort`, `black`
- Terraform: `terraform_fmt`
**Features**:
- Format on save (1000ms timeout)
- Fallback to LSP formatting if no formatter available
- Manual format: `<leader>mp` (works in visual mode for range)
**Lines**: 42 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/gitsigns.lua`
**Purpose**: Git status in sign column, hunk operations

**Plugin**: `lewis6991/gitsigns.nvim`
**Loading**: `event = { 'BufReadPre', 'BufNewFile' }`
**Keymaps**:
- `]h`, `[h`: Navigate hunks
- `<leader>hs`: Stage hunk (normal/visual)
- `<leader>hr`: Reset hunk (normal/visual)
- `<leader>hS`: Stage buffer
- `<leader>hR`: Reset buffer
- `<leader>hu`: Undo stage hunk
- `<leader>hp`: Preview hunk
- `<leader>hb`: Blame line (full)
- `<leader>hB`: Toggle line blame
- `<leader>hd`: Diff this
- `<leader>hD`: Diff this ~
- `ih`: Hunk text object (operator/visual)
**Lines**: 48 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/grug-far.lua`
**Purpose**: Search and replace UI

**Plugin**: `MagicDuck/grug-far.nvim`
**Lines**: 537 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/indent-blankline.lua`
**Purpose**: Visual indent guides

**Plugin**: `lukas-reineke/indent-blankline.nvim`
**Lines**: 157 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/lazygit.lua`
**Purpose**: LazyGit terminal UI integration

**Plugin**: `kdheepak/lazygit.nvim`
**Loading**: `cmd = { 'LazyGit', 'LazyGitConfig', 'LazyGitCurrentFile', 'LazyGitFilter', 'LazyGitFilterCurrentFile' }`
**Keymap**: `<leader>lg` → Open LazyGit
**Dependencies**: plenary.nvim
**Lines**: 20 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`
**Purpose**: Async linting on save/insert-leave

**Plugin**: `mfussenegger/nvim-lint`
**Loading**: `event = { 'BufReadPre', 'BufNewFile' }`
**Linters by Language**:
- JavaScript/TypeScript/React: `eslint_d`
- Python: `pylint`
**Trigger Events**: `BufEnter`, `BufWritePost`, `InsertLeave`
**Manual Trigger**: `<leader>l`
**Lines**: 30 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/lualine.lua`
**Purpose**: Status line with custom theme

**Plugin**: `nvim-lualine/lualine.nvim`
**Dependencies**: nvim-web-devicons
**Features**:
- Custom color scheme (blue/green/violet/yellow/red modes)
- Lazy.nvim update indicator in `lualine_x`
- Mode-specific colors (normal=blue, insert=green, visual=violet, command=yellow, replace=red)
**Lines**: 73 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/noice.lua`
**Purpose**: Enhanced command-line, notification, and message UI

**Plugin**: `folke/noice.nvim`
**Lines**: 423 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua`
**Purpose**: Autocompletion engine

**Plugin**: `hrsh7th/nvim-cmp`
**Loading**: `event = 'InsertEnter'`
**Dependencies**:
- `cmp-buffer`: Buffer text source
- `cmp-path`: Filesystem path source
- `cmp-nvim-lsp`: LSP completion source
- `LuaSnip`: Snippet engine
- `cmp_luasnip`: Snippet source integration
- `friendly-snippets`: Pre-made snippets
- `lspkind.nvim`: VSCode-like pictograms
**Sources**:
1. `lazydev` (Neovim API for Lua files)
2. `nvim_lsp` (LSP completions)
3. `luasnip` (Snippets)
4. `buffer` (Current buffer text)
5. `path` (Filesystem paths)
**Keymaps**:
- `<C-k>`, `<C-j>`: Navigate suggestions
- `<C-b>`, `<C-f>`: Scroll docs
- `<C-Space>`: Trigger completion
- `<C-e>`: Abort
- `<CR>`: Confirm
**Lines**: 66 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`
**Purpose**: Buffer-based file explorer

**Plugin**: `stevearc/oil.nvim`
**Dependencies**: nvim-web-devicons
**Features**:
- Edit filesystem like a buffer
- Custom winbar showing current path
- Show hidden files
- Filter out: `dev-tools.locks`, `dune.lock`, `_build`
- Disabled default keymaps: `<C-h/l/k/j>` (conflicts with split navigation)
- Split action: `<M-h>`
**Keymaps**:
- `-`: Open parent directory in current window
- `<space>-`: Open parent directory in floating window
**Lines**: 42 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`
**Purpose**: Pre-commit hook integration with protected branch guards

**Plugin**: `ttibsi/pre-commit.nvim`
**Loading**: `cmd = 'Precommit'`, `keys = { '<leader>pc' }`
**Custom Logic**:
- Overrides `:Precommit` command
- Blocks pre-commit on protected branches (main, master, prod)
- Shows warning notification if on protected branch
**Lines**: 50 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`
**Purpose**: Terminal provider for Claude Code

**Plugin**: `folke/snacks.nvim`
**Loading**: `lazy = true` (loaded on-demand by claudecode.nvim)
**Configuration**: Terminal on right side, 40% width
**Lines**: 15 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua`
**Purpose**: Fuzzy finder for files, text, and more

**Plugin**: `nvim-telescope/telescope.nvim`
**Branch**: `0.1.x`
**Dependencies**:
- `plenary.nvim`: Lua utilities
- `telescope-fzf-native.nvim`: FZF algorithm integration (native build)
- `nvim-web-devicons`: File icons
- `todo-comments.nvim`: TODO search integration
- `telescope-frecency.nvim`: Frecency (frequency + recency) sorting
**Extensions**:
- `fzf`: Fuzzy matching algorithm
- `frecency`: Smart file history
**Keymaps**:
- `<leader>ff`: Find files in cwd
- `<leader>fr`: Find frequent files (frecency)
- `<leader>fo`: Find recent files (oldfiles)
- `<leader>fs`: Live grep (search string)
- `<leader>fc`: Grep string under cursor
- `<leader>ft`: Find TODOs
**Custom Mappings** (insert mode):
- `<C-k>`, `<C-j>`: Navigate results
- `<C-q>`: Send to quickfix list
**Lines**: 47 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/todo-comments.lua`
**Purpose**: Highlight and search TODO/FIXME comments

**Plugin**: `folke/todo-comments.nvim`
**Lines**: 530 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua`
**Purpose**: Syntax highlighting and code understanding

**Plugin**: `nvim-treesitter/nvim-treesitter`
**Loading**: `event = { 'BufReadPre', 'BufNewFile' }`
**Build**: `:TSUpdate`
**Features**:
- Syntax highlighting
- Smart indentation
- Incremental selection:
  - `<C-space>`: Init/expand selection
  - `<bs>`: Shrink selection
**Parsers**: bash, json, lua, markdown, markdown_inline, query, terraform, vim, vimdoc, yaml
**Lines**: 41 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/trouble.lua`
**Purpose**: Diagnostics and quickfix panel

**Plugin**: `folke/trouble.nvim`
**Loading**: `cmd = 'Trouble'`
**Dependencies**: nvim-web-devicons, todo-comments.nvim
**Keymaps**:
- `<leader>xw`: Workspace diagnostics
- `<leader>xd`: Document diagnostics
- `<leader>xq`: Quickfix list
- `<leader>xl`: Location list
**Configuration**: Auto-focus on open
**Lines**: 15 lines

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/vim-maximizer.lua`
**Purpose**: Toggle window maximization

**Plugin**: `szw/vim-maximizer`
**Lines**: 136 bytes

---

##### `/Users/lgbarn/.config/nvim/lua/custom/plugins/which-key.lua`
**Purpose**: Keybinding hints and documentation

**Plugin**: `folke/which-key.nvim`
**Loading**: `event = 'VeryLazy'`
**Configuration**:
- Timeout: 500ms
- Spec defines Claude Code group (`<leader>c`)
  - `<leader>cc`: Toggle Claude
  - `<leader>cf`: Focus Claude
  - `<leader>cm`: Select Model
  - `<leader>cs`: Send Selection (visual mode)
  - `<leader>ca`: Accept Changes
  - `<leader>cd`: Reject Changes
**Lines**: 20 lines

---

### Tests Directory

```
/Users/lgbarn/.config/nvim/tests/
├── fixtures/      # Test fixtures (currently empty)
├── integration/   # Integration tests (currently empty)
└── unit/          # Unit tests (currently empty)
```

**Status**: Test infrastructure exists but no test files present

---

### Documentation Directory

```
/Users/lgbarn/.config/nvim/doc/
└── tags           # Vim help tags (auto-generated)
```

**Purpose**: Stores generated help tags for `:help` integration

---

### Metadata Directories

#### `.shipyard/`
**Purpose**: Shipyard analysis artifacts (this documentation)

**Contents**:
- `codebase/ARCHITECTURE.md`: Architecture documentation
- `codebase/STRUCTURE.md`: This file

---

#### `.serena/`
**Purpose**: Serena AI tool artifacts

**Status**: Untracked by git

---

#### `.claude/`
**Purpose**: Claude Code settings

**Contents**:
- `settings.local.json`: Local Claude configuration
- `lua/custom/plugins/.claude/settings.local.json`: Plugin-specific settings

---

#### `.github/`
**Purpose**: GitHub repository metadata

**Contents**: Issue templates, workflows, etc. (standard GitHub files)

---

#### `.jj/`
**Purpose**: Jujutsu version control state

**Contents**:
- `repo/config.toml`: Jujutsu configuration

**Note**: Jujutsu is a Git-compatible VCS used alongside Git

---

#### `.git/`
**Purpose**: Git repository metadata

**Current Branch**: `main`
**Recent Commits**:
- `78db78f`: Fix documentation inconsistencies in SPEC.md
- `1e4d115`: Enable nvim-dap debugging with multi-language support
- `f88179e`: Remap Flash keybindings to s/S to fix Telescope collision
- `7a502eb`: Optimize snacks.nvim with lazy loading
- `a625c06`: Streamline config for Infrastructure/DevOps workflow

---

## Module Import Pattern

### Lazy.nvim Auto-Import

The configuration uses lazy.nvim's `import` feature to automatically load all plugin specs from `lua/custom/plugins/`:

```lua
-- In init.lua
require('lazy').setup({
  -- ... inline plugins ...
  require 'kickstart.plugins.debug',
  { import = 'custom.plugins' },  -- Auto-imports all lua/custom/plugins/*.lua
}, { ... })
```

**Behavior**:
- Lazy.nvim scans `lua/custom/plugins/` directory
- Each `.lua` file is `require()`d
- Files must return a table (plugin spec or list of plugin specs)
- No need to manually list each plugin in init.lua

**Example Plugin File Structure**:
```lua
-- lua/custom/plugins/example.lua
return {
  'author/plugin-name',
  event = 'BufReadPre',
  config = function()
    require('plugin-name').setup({ ... })
  end,
}
```

---

## Configuration Layers

The configuration is organized in three layers:

### Layer 1: Base Neovim (init.lua)
- Vim options (line numbers, clipboard, etc.)
- Basic keymaps (split navigation, diagnostics)
- Basic autocommands (highlight on yank)
- Lazy.nvim bootstrap

### Layer 2: Kickstart Base (lua/kickstart/)
- `health.lua`: Health checks
- `plugins/debug.lua`: DAP configuration

### Layer 3: Custom Extensions (lua/custom/plugins/)
- 29 custom plugin configurations
- Each plugin isolated in its own file
- Automatically imported by lazy.nvim

---

## File Naming Conventions

### Plugin Configuration Files
- **Pattern**: `<plugin-name>.lua` or `<feature-name>.lua`
- **Location**: `lua/custom/plugins/`
- **Examples**:
  - `telescope.lua`: Telescope fuzzy finder
  - `nvim-cmp.lua`: Completion engine
  - `formatting.lua`: Format-on-save setup
  - `linting.lua`: Async linting

### Special Files
- `init.lua`: Module entry point (in `lua/custom/plugins/` declares plenary dependency)
- `lazy-lock.json`: Plugin version lock (JSON format)
- `.stylua.toml`: Formatter config (TOML format)

---

## Size Overview

### Total File Count
- **Lua files**: 31 (1 init.lua + 1 kickstart health + 1 debug plugin + 29 custom plugins)
- **Config files**: 4 (init.lua, lazy-lock.json, .stylua.toml, SPEC.md)
- **Documentation**: 3 (README.md, LICENSE.md, ARCHITECTURE.md, STRUCTURE.md)
- **Total tracked files**: ~40+ files

### Lines of Code (Approximate)
- `init.lua`: 634 lines
- `lua/kickstart/plugins/debug.lua`: 189 lines
- `lua/custom/plugins/*.lua`: ~1500 lines total (50 lines average per plugin)
- **Total Lua code**: ~2300 lines

---

## Key Files for Common Tasks

### Adding a New Plugin
1. Create `/Users/lgbarn/.config/nvim/lua/custom/plugins/my-plugin.lua`
2. Return plugin spec table
3. Lazy.nvim auto-imports on next restart

### Modifying LSP Servers
- Edit `/Users/lgbarn/.config/nvim/init.lua` (around line 496)
- Modify `servers` table
- Mason auto-installs on next LSP attach

### Changing Formatters
- Edit `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`
- Modify `formatters_by_ft` table

### Changing Linters
- Edit `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`
- Modify `linters_by_ft` table

### Updating Plugins
- Run `:Lazy update`
- Commits updated `lazy-lock.json`

### Debugging LSP Issues
- Run `:LspInfo` to see attached servers
- Run `:Mason` to manage installed tools
- Run `:checkhealth` for diagnostic info

---

## Summary

This Neovim configuration is structured as:

1. **Single entry point** (`init.lua`) with minimal inline configuration
2. **Modular plugin architecture** (29 files in `lua/custom/plugins/`)
3. **Kickstart base** providing DAP and health utilities
4. **Lazy.nvim auto-import** eliminates manual plugin registration
5. **Clear separation**: Base config → Kickstart → Custom extensions
6. **Version control**: `lazy-lock.json` pins all plugin versions
7. **Self-documenting**: Extensive comments in every file

The structure prioritizes **discoverability** (one file per plugin), **maintainability** (clear boundaries), and **extensibility** (drop new files in `custom/plugins/`).
