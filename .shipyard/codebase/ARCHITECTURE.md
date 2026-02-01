# Architecture

## Overview

This Neovim configuration is built on **Kickstart.nvim** as a foundation, extended with custom plugins and configurations. The architecture follows a modular plugin-based design using the **lazy.nvim** plugin manager for declarative lazy-loading and dependency management.

**Core Philosophy**: Readable, maintainable, and understandable configuration where every line can be traced and modified.

---

## Entry Point and Initialization Flow

### 1. Entry Point: `/Users/lgbarn/.config/nvim/init.lua`

The initialization follows this sequence:

```
init.lua
  ├─> Set leader keys (space)
  ├─> Configure vim options (line numbers, clipboard, splits, etc.)
  ├─> Define basic keymaps (split navigation, diagnostics, terminal mode)
  ├─> Set up basic autocommands (highlight on yank)
  ├─> Bootstrap lazy.nvim (auto-install if missing)
  └─> Load all plugins via lazy.setup()
       ├─> Inline plugin specs (guess-indent, mini.nvim, LSP config)
       ├─> kickstart.plugins.debug
       └─> custom.plugins (imports all files in lua/custom/plugins/)
```

### 2. Configuration Philosophy

- **Leader key**: Space (`<leader>` = ` `)
- **Options before plugins**: Leader key and essential options set before any plugin loads
- **Self-documenting**: Extensive inline comments explain every configuration decision
- **Progressive enhancement**: Base Neovim → Kickstart base → Custom extensions

---

## Plugin Loading Strategy

### Lazy.nvim Architecture

All plugins are managed by **lazy.nvim**, which provides:
- **Lazy loading**: Plugins load on-demand based on events, commands, filetypes, or keybindings
- **Dependency resolution**: Automatic handling of plugin dependencies
- **Lock file management**: `lazy-lock.json` pins exact plugin versions
- **Performance optimization**: Minimizes startup time

### Plugin Loading Patterns

#### Pattern 1: Event-Based Loading
Plugins load when specific Neovim events occur:

```lua
-- Example: nvim-cmp loads only when entering insert mode
{
  'hrsh7th/nvim-cmp',
  event = 'InsertEnter',
  -- ...
}

-- Example: Treesitter loads before reading files
{
  'nvim-treesitter/nvim-treesitter',
  event = { 'BufReadPre', 'BufNewFile' },
  -- ...
}
```

**Common events used**:
- `VeryLazy`: After UI has loaded (flash.nvim, which-key)
- `BufReadPre`, `BufNewFile`: Before/when opening files (treesitter, gitsigns, linting, formatting)
- `InsertEnter`: When entering insert mode (nvim-cmp)

#### Pattern 2: Command-Based Loading
Plugins load when their commands are first invoked:

```lua
-- Example: LazyGit only loads when :LazyGit is executed
{
  'kdheepak/lazygit.nvim',
  cmd = { 'LazyGit', 'LazyGitConfig', 'LazyGitCurrentFile', ... },
  -- ...
}

-- Example: Trouble loads on :Trouble command
{
  'folke/trouble.nvim',
  cmd = 'Trouble',
  -- ...
}
```

This pattern is ideal for tools used occasionally (git UIs, diagnostics panels, pre-commit).

#### Pattern 3: Keymap-Based Loading
Plugins load when their keybindings are triggered:

```lua
-- Example: ClaudeCode loads on <leader>cc
{
  'coder/claudecode.nvim',
  keys = {
    { '<leader>cc', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude Code' },
    { '<leader>cf', '<cmd>ClaudeCodeFocus<cr>', desc = 'Focus Claude Code' },
    -- ...
  },
  -- ...
}

-- Example: Debug adapters load on F5 or <leader>b
{
  'mfussenegger/nvim-dap',
  keys = {
    { '<F5>', function() require('dap').continue() end, desc = 'Debug: Start/Continue' },
    { '<leader>b', function() require('dap').toggle_breakpoint() end, desc = 'Debug: Toggle Breakpoint' },
    -- ...
  },
  -- ...
}
```

#### Pattern 4: Filetype-Based Loading
Plugins load for specific file types:

```lua
-- Example: lazydev.nvim only loads for Lua files
{
  'folke/lazydev.nvim',
  ft = 'lua',
  -- ...
}
```

#### Pattern 5: Explicit Lazy Loading
Some plugins are explicitly marked lazy and load when dependencies require them:

```lua
-- Example: snacks.nvim loads when ClaudeCode needs terminal support
{
  'folke/snacks.nvim',
  lazy = true,  -- Only load when another plugin requires it
  opts = {
    terminal = { win = { position = 'right', width = 0.4 } },
  },
}
```

#### Pattern 6: Always-Load (Inline in init.lua)
Critical plugins load immediately:
- `NMAC427/guess-indent.nvim`: Must detect indent early
- `neovim/nvim-lspconfig`: LSP infrastructure needed on startup
- `echasnovski/mini.nvim`: Core text objects/operations

### Plugin Configuration Patterns

#### opts = {}
Shorthand for calling `setup()` with options:
```lua
{ 'mason-org/mason.nvim', opts = {} }
-- Equivalent to: require('mason').setup({})
```

#### config = function() ... end
Full control over setup logic:
```lua
config = function()
  local cmp = require('cmp')
  local luasnip = require('luasnip')
  -- Custom setup logic
  cmp.setup({ ... })
end
```

#### init = function() ... end
Runs before plugin loads (for setting up prerequisites):
```lua
{
  'folke/which-key.nvim',
  init = function()
    vim.o.timeout = true
    vim.o.timeoutlen = 500
  end,
  -- ...
}
```

---

## Module Organization

### Kickstart Base Modules
Located in `/Users/lgbarn/.config/nvim/lua/kickstart/`:

- **`plugins/debug.lua`**: DAP (Debug Adapter Protocol) configuration
  - Multi-language support: Go, Python, Lua, Bash
  - Uses Mason for automatic adapter installation
  - F-key bindings for debugging workflow
  - DAP UI integration with automatic open/close on debug events

- **`health.lua`**: Health check utilities (standard Kickstart health checks)

### Custom Plugin Modules
Located in `/Users/lgbarn/.config/nvim/lua/custom/plugins/`:

Each file exports a plugin specification table consumed by lazy.nvim:

```lua
-- Pattern: return { 'plugin/repo', config = ..., keys = ... }
return {
  'plugin/name',
  dependencies = { ... },
  event = 'Event',
  config = function() ... end,
}
```

**Plugin Categories**:

1. **Core Infrastructure**
   - `init.lua`: Declares plenary.nvim (Lua utilities used by many plugins)

2. **LSP & Completion**
   - `nvim-cmp.lua`: Autocompletion engine with LSP, snippet, buffer, path sources
   - LSP config in `init.lua` (inline): Mason, lspconfig, language servers

3. **Code Quality**
   - `formatting.lua`: conform.nvim - format-on-save with language-specific formatters
   - `linting.lua`: nvim-lint - async linting with autocommands on save/insert-leave
   - `precommit.lua`: pre-commit hooks with protected branch guards

4. **Editor Enhancement**
   - `treesitter.lua`: Syntax highlighting, incremental selection
   - `autopairs.lua`: Auto-close brackets/quotes
   - `comment.lua`: Comment toggling
   - `flash.nvim`: Enhanced motion with EasyMotion-style jumps (s/S keys)
   - `indent-blankline.lua`: Visual indent guides

5. **UI & Appearance**
   - `colorscheme.lua`: Tokyo Night theme
   - `lualine.lua`: Status line with custom theme and lazy.nvim update indicator
   - `bufferline.lua`: Buffer/tab line
   - `alpha.lua`: Start screen dashboard
   - `dressing.nvim`: Better vim.ui.select/input interfaces
   - `noice.nvim`: Enhanced command-line and notification UI
   - `which-key.lua`: Keybinding hints (with Claude Code group definitions)

6. **File Navigation**
   - `telescope.lua`: Fuzzy finder with fzf integration, frecency support
     - Keymaps: `<leader>ff` (files), `<leader>fr` (frecency), `<leader>fs` (live grep)
   - `oil.nvim`: File explorer with buffer-like editing
     - Keymap: `-` (open parent dir)

7. **Git Integration**
   - `gitsigns.lua`: Git status in sign column, hunk operations
     - Keymaps: `]h`/`[h` (navigate hunks), `<leader>h*` (git operations)
   - `lazygit.nvim`: LazyGit TUI integration
     - Keymap: `<leader>lg`

8. **Advanced Tools**
   - `trouble.lua`: Diagnostics/quickfix panel
     - Keymaps: `<leader>xw` (workspace), `<leader>xd` (document), `<leader>xq` (quickfix)
   - `grug-far.nvim`: Search and replace UI
   - `todo-comments.nvim`: Highlight and search TODO/FIXME comments
   - `vim-maximizer.lua`: Window maximizer toggle

9. **AI & Assistance**
   - `ai.lua`: Avante.nvim (AI-powered coding assistant with Copilot backend)
   - `claudecode.nvim`: Claude Code integration with selection tracking, diff management
     - Keymaps: `<leader>cc` (toggle), `<leader>cf` (focus), `<leader>cs` (send selection)
     - Depends on `snacks.nvim` for terminal provider

10. **Session Management**
    - `auto-session.lua`: Persistence.nvim - auto-save/restore sessions per directory
      - Keymaps: `<leader>wr` (restore), `<leader>ws` (save), `<leader>wl` (last session)
      - Auto-restores on `VimEnter` if no args

---

## Keybinding Organization

### Keybinding Architecture

Keybindings are distributed across multiple layers:

1. **init.lua Base Keymaps** (Global, always active)
   - `<Esc>`: Clear search highlights
   - `<C-h/j/k/l>`: Navigate splits
   - `<leader>q`: Open diagnostics quickfix
   - `<Esc><Esc>`: Exit terminal mode

2. **LSP Keymaps** (Buffer-local, set on LspAttach)
   - `grn`: Rename
   - `gra`: Code action
   - `grr`: References
   - `gri`: Implementation
   - `grd`: Definition
   - `grD`: Declaration
   - `gO`: Document symbols
   - `gW`: Workspace symbols
   - `grt`: Type definition
   - `<leader>th`: Toggle inlay hints

3. **Plugin-Specific Keymaps** (Defined in plugin config)
   - Telescope: `<leader>f*` (find files, grep, etc.)
   - Git: `<leader>h*` (hunk operations), `<leader>lg` (LazyGit)
   - Diagnostics: `<leader>x*` (Trouble panels)
   - Debug: `<F1-F7>` (step in/over/out, breakpoint, DAP UI)
   - AI: `<leader>c*` (Claude Code operations)
   - Session: `<leader>w*` (workspace session management)
   - Format: `<leader>mp` (manual format)
   - Lint: `<leader>l` (trigger linting)

### Keybinding Discovery

**Which-key integration**: Pressing `<leader>` triggers a popup showing all leader-based keybindings with descriptions. Groups are pre-defined in `/Users/lgbarn/.config/nvim/lua/custom/plugins/which-key.lua`:

```lua
spec = {
  { '<leader>c', group = 'Claude Code' },
  { '<leader>cc', desc = 'Toggle Claude' },
  { '<leader>cf', desc = 'Focus Claude' },
  -- ...
}
```

All `desc` fields in keymap definitions feed into which-key's documentation.

---

## Autocommand Patterns

### Base Autocommands (init.lua)

```lua
-- Highlight text on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})
```

### LSP Autocommands (init.lua)

- **LspAttach**: Set buffer-local keymaps when LSP attaches
- **CursorHold/CursorHoldI**: Highlight references under cursor
- **CursorMoved/CursorMovedI**: Clear reference highlights on move
- **LspDetach**: Clean up autocommands when LSP detaches

### Plugin Autocommands

#### Linting (lua/custom/plugins/linting.lua)
```lua
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('lint', { clear = true }),
  callback = function() lint.try_lint() end,
})
```

#### Session Restore (lua/custom/plugins/auto-session.lua)
```lua
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('restore_session', { clear = true }),
  callback = function()
    if vim.fn.argc() == 0 then
      require('persistence').load()
    end
  end,
  nested = true,
})
```

#### DAP UI (lua/kickstart/plugins/debug.lua)
```lua
dap.listeners.after.event_initialized['dapui_config'] = dapui.open
dap.listeners.before.event_terminated['dapui_config'] = dapui.close
dap.listeners.before.event_exited['dapui_config'] = dapui.close
```

Autocommand groups use `{ clear = true }` to prevent duplicate registrations on config reload.

---

## Data Flow Patterns

### LSP Workflow

```
File Open (BufReadPre)
  └─> Treesitter loads → Syntax highlighting
  └─> LSP client detects filetype
       └─> Mason ensures server installed
       └─> lspconfig starts language server
            └─> LspAttach event fires
                 └─> Buffer keymaps registered
                 └─> Autocommands for highlight/diagnostics
                 └─> Capabilities extended by nvim-cmp
```

### Completion Workflow

```
InsertEnter
  └─> nvim-cmp loads
       └─> Sources initialize:
            ├─> nvim_lsp (from attached LSP)
            ├─> luasnip (snippet engine)
            ├─> buffer (current buffer text)
            ├─> path (filesystem paths)
            └─> lazydev (Neovim API for Lua files)
       └─> <C-Space> triggers completion
       └─> <CR> confirms selection
```

### Formatting Workflow

```
BufWritePre (or manual <leader>mp)
  └─> conform.nvim checks formatters_by_ft
       └─> Runs formatter (prettier, stylua, black, etc.)
            └─> Falls back to LSP formatting if no formatter
```

### Linting Workflow

```
BufEnter / BufWritePost / InsertLeave
  └─> nvim-lint checks linters_by_ft
       └─> Runs linter (eslint_d, pylint)
            └─> Displays diagnostics in sign column
```

### Debug Workflow

```
<F5> (Debug: Start/Continue)
  └─> nvim-dap loads if not already loaded
       └─> Mason installs adapter (delve, debugpy, bashdb)
       └─> Adapter starts debug session
            └─> event_initialized fires
                 └─> DAP UI opens automatically
            └─> <F1/F2/F3> step through code
            └─> event_terminated fires
                 └─> DAP UI closes
```

### Git Integration Workflow

```
BufReadPre
  └─> gitsigns.nvim loads
       └─> Checks git status
            └─> Adds signs to gutter for changes
            └─> `]h`/`[h` navigate hunks
            └─> `<leader>hs` stages hunk
            └─> `<leader>hp` previews hunk diff

<leader>lg
  └─> lazygit.nvim loads (if not loaded)
       └─> Opens LazyGit TUI in floating window
```

---

## Performance Optimizations

### Lazy Loading Strategy

- **60+ plugins** but only ~10-15 load on startup
- Event-based loading delays non-critical plugins until needed
- Command/keymap-based loading defers UI tools until invoked

### Startup Optimizations

1. **Clipboard sync delayed**: `vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)`
2. **Lazy.nvim auto-compilation**: Compiles plugin specs to Lua cache
3. **Treesitter selective parsers**: Only installs parsers for used languages
4. **Mason auto-install**: Defers tool installation to background

### Minimal Base Configuration

The init.lua keeps inline configuration minimal:
- Only essential Neovim options
- Core LSP setup (unavoidable startup cost)
- Basic keymaps and one autocommand
- Everything else modularized in `lua/custom/plugins/`

---

## Configuration Flow Diagram

```
Neovim Startup
    │
    ├─> init.lua
    │    ├─> Set leader keys
    │    ├─> Configure vim options
    │    ├─> Basic keymaps/autocommands
    │    └─> Bootstrap lazy.nvim
    │
    └─> lazy.nvim.setup({...})
         │
         ├─> Load inline plugins (guess-indent, mini.nvim, lspconfig, lazydev)
         │    └─> LSP: Mason → mason-lspconfig → lspconfig → LspAttach autocommands
         │
         ├─> require('kickstart.plugins.debug')
         │    └─> DAP configuration (lazy-loaded on F5/<leader>b)
         │
         └─> { import = 'custom.plugins' }
              └─> Loads all lua/custom/plugins/*.lua
                   ├─> event-based: treesitter, cmp, gitsigns, linting, formatting
                   ├─> cmd-based: lazygit, trouble, precommit
                   ├─> keys-based: flash, claudecode, dap
                   ├─> VeryLazy: which-key, alpha, ai (avante)
                   └─> lazy: snacks (dependency of claudecode)
```

---

## Extension Points

### Adding New Plugins

1. Create `/Users/lgbarn/.config/nvim/lua/custom/plugins/my-plugin.lua`
2. Return a plugin spec table:
   ```lua
   return {
     'author/plugin-name',
     event = 'BufReadPre',  -- or cmd, keys, ft, etc.
     dependencies = { 'other/plugin' },
     config = function()
       require('plugin').setup({ ... })
     end,
   }
   ```
3. Lazy.nvim auto-imports all files in `custom/plugins/`

### Modifying LSP Configuration

Edit the `servers` table in `/Users/lgbarn/.config/nvim/init.lua` (around line 496):
```lua
local servers = {
  lua_ls = { settings = { Lua = { ... } } },
  -- Add new servers here
  gopls = {},
  pyright = {},
}
```

Mason ensures servers are installed automatically via `mason-tool-installer`.

### Adding Keymaps

- **Global keymaps**: Add to init.lua after line 166
- **LSP keymaps**: Add to LspAttach callback (around line 356)
- **Plugin keymaps**: Add to plugin's `keys` table or `config` function
- **Which-key groups**: Add to `lua/custom/plugins/which-key.lua` spec

### Adding Formatters/Linters

- **Formatters**: Edit `lua/custom/plugins/formatting.lua` → `formatters_by_ft`
- **Linters**: Edit `lua/custom/plugins/linting.lua` → `linters_by_ft`

---

## Dependency Graph (Key Relationships)

```
lazy.nvim (plugin manager)
  │
  ├─> plenary.nvim (Lua utilities)
  │    └─> Used by: telescope, gitsigns, auto-session, lazygit, avante
  │
  ├─> nvim-web-devicons (file icons)
  │    └─> Used by: telescope, lualine, bufferline, oil, trouble
  │
  ├─> nvim-treesitter (syntax trees)
  │    └─> Used by: flash, avante
  │
  ├─> mason.nvim (LSP/tool installer)
  │    └─> mason-lspconfig → nvim-lspconfig (LSP management)
  │    └─> mason-nvim-dap → nvim-dap (Debug adapters)
  │    └─> mason-tool-installer (formatters, linters)
  │
  ├─> nvim-cmp (completion engine)
  │    ├─> cmp-nvim-lsp (LSP source)
  │    ├─> cmp_luasnip (snippet source)
  │    ├─> cmp-buffer (buffer source)
  │    └─> cmp-path (path source)
  │
  ├─> snacks.nvim (terminal provider)
  │    └─> Used by: claudecode.nvim
  │
  └─> which-key.nvim (keymap hints)
       └─> Documents all leader-based keymaps
```

---

## Version Management

- **Plugin versions**: Locked in `/Users/lgbarn/.config/nvim/lazy-lock.json`
- **Update workflow**: `:Lazy update` updates plugins, regenerates lock file
- **Rollback support**: Git history of lazy-lock.json allows version pinning
- **Stability**: Lock file ensures reproducible builds across machines

---

## Summary

This Neovim configuration achieves:

1. **Performance**: Lazy loading reduces startup time to minimal plugins
2. **Modularity**: Each plugin isolated in its own file under `custom/plugins/`
3. **Discoverability**: Extensive comments, which-key integration, consistent patterns
4. **Maintainability**: Clear data flow, predictable loading order, grouped autocommands
5. **Extensibility**: Simple pattern for adding plugins (drop file in `custom/plugins/`)

The architecture balances **immediate usability** (sane defaults, works out of the box) with **long-term customization** (every component can be modified or replaced independently).
