# Coding Conventions

> Code style, formatting patterns, naming conventions, and configuration patterns for this Neovim configuration.

---

## Table of Contents

1. [Lua Formatting Standards](#lua-formatting-standards)
2. [File Organization](#file-organization)
3. [Plugin Configuration Patterns](#plugin-configuration-patterns)
4. [Naming Conventions](#naming-conventions)
5. [Comment Style](#comment-style)
6. [Keymap Conventions](#keymap-conventions)
7. [LSP & Tooling Configuration](#lsp--tooling-configuration)

---

## Lua Formatting Standards

### StyLua Configuration

The project uses **StyLua** for automated Lua formatting with strict rules defined in `.stylua.toml`:

```toml
column_width = 160
line_endings = "Unix"
indent_type = "Spaces"
indent_width = 2
quote_style = "AutoPreferSingle"
call_parentheses = "None"
```

**Key Rules:**
- **2-space indentation** (hard requirement)
- **Single quotes preferred** unless string contains single quotes
- **No parentheses for function calls** with single string/table arguments
  - `require 'module'` not `require('module')`
  - `setup {}` not `setup({})`
- **160 character line width** (very generous)
- **Unix line endings** (LF)

### Code Format Examples

**Good:**
```lua
return {
  'author/plugin',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    require('plugin').setup {
      option = 'value',
    }
  end,
}
```

**Bad (violates conventions):**
```lua
return {
    "author/plugin",    -- wrong indent, double quotes
    event = {"BufReadPre", "BufNewFile"},  -- spacing
    config = function()
        require("plugin").setup({  -- parens, quotes
            option = "value"  -- trailing comma missing
        })
    end
}
```

### Enforcement

- **Pre-commit hooks**: `.github/workflows/stylua.yml` runs StyLua checks on PRs
- **Format on save**: Configured via `conform.nvim` (`/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`)
  - StyLua auto-installed by Mason
  - Format triggered: `<leader>mp` or on save (1s timeout)

---

## File Organization

### Directory Structure Pattern

```
~/.config/nvim/
├── init.lua                          # Main entry point (~627 lines)
├── lazy-lock.json                    # Plugin version lock (managed by lazy.nvim)
├── .stylua.toml                      # Formatting rules
├── SPEC.md                           # Comprehensive specification
├── README.md                         # User-facing documentation
└── lua/
    ├── custom/
    │   └── plugins/                  # One file per plugin (29 files)
    │       ├── init.lua              # Minimal: just plenary.nvim
    │       ├── <plugin-name>.lua     # Self-contained configs
    └── kickstart/
        ├── health.lua                # Health check module
        └── plugins/
            └── debug.lua             # DAP configuration
```

### File Naming Conventions

**Plugin Configuration Files:**
- Named after the **primary plugin** they configure
- Use **kebab-case** matching plugin repository names
  - `nvim-cmp.lua` for hrsh7th/nvim-cmp
  - `todo-comments.lua` for folke/todo-comments.nvim
  - `gitsigns.lua` for lewis6991/gitsigns.nvim
- Semantic grouping when configuring multiple related plugins:
  - `ai.lua` - Copilot + Avante
  - `formatting.lua` - conform.nvim + formatters
  - `linting.lua` - nvim-lint + linters

**Core Configuration:**
- `init.lua` - Always the main entry point
- `health.lua` - Neovim health check integration

---

## Plugin Configuration Patterns

### Standard Plugin File Structure

Every plugin config file follows this pattern:

```lua
return {
  'author/plugin-name',           -- 1. Plugin spec (string or table)
  event = 'EventName',            -- 2. Lazy-loading trigger (optional)
  dependencies = { ... },         -- 3. Dependencies (optional)
  keys = { ... },                 -- 4. Keymaps (lazy-loads on key press)
  opts = { ... },                 -- 5. Options (auto-calls setup())
  config = function()             -- 6. Manual setup (full control)
    require('plugin').setup { ... }
  end,
}
```

### Lazy Loading Strategies

**Event-based loading** (most common):
```lua
event = { 'BufReadPre', 'BufNewFile' }  -- On file open
event = 'InsertEnter'                   -- On entering insert mode
event = 'VeryLazy'                      -- After UI loads
```

**Key-based loading**:
```lua
keys = {
  { '<leader>cc', '<cmd>ToggleThing<cr>', desc = 'Toggle Thing' },
}
```

**Filetype-based loading**:
```lua
ft = 'lua'  -- Only load for Lua files
```

**Command-based loading**:
```lua
cmd = 'CommandName'
```

### Setup Patterns

**1. Simple Options (preferred when possible):**
```lua
opts = {
  option = 'value',
}
```

**2. Config Function (for complex setup):**
```lua
config = function()
  local plugin = require 'plugin'
  plugin.setup {
    option = 'value',
  }
end
```

**3. Multi-step Configuration:**
```lua
config = function()
  -- Setup dependencies first
  require('ts-comments').setup()

  -- Then main plugin
  require('Comment').setup()
end
```

Example: `/Users/lgbarn/.config/nvim/lua/custom/plugins/comment.lua`

**4. Custom Variables/Functions:**
```lua
config = function()
  -- Define custom function in global namespace
  _G.CustomOilBar = function()
    local path = vim.fn.expand '%'
    return '  ' .. vim.fn.fnamemodify(path, ':.')
  end

  require('oil').setup {
    win_options = {
      winbar = '%{v:lua.CustomOilBar()}',
    },
  }
end
```

Example: `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`

---

## Naming Conventions

### Variables

**Plugin instances:**
```lua
local telescope = require 'telescope'
local actions = require 'telescope.actions'
```
- Use **full descriptive names** matching the module
- Avoid abbreviations unless very common (`cmp` for nvim-cmp is acceptable)

**Local functions:**
```lua
local function map(mode, l, r, desc)
  vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
end
```
- Use **snake_case**
- Descriptive but concise names

**Keymaps in init.lua:**
```lua
local map = function(keys, func, desc, mode)
  mode = mode or 'n'
  vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
end
```
- `map` is the conventional name for keymap helper functions

### Global Variables

**Neovim options:**
```lua
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true
```
- Prefix with `vim.g.` for global variables
- Use **snake_case**

**Custom global functions:**
```lua
_G.CustomOilBar = function() ... end
```
- Prefix with `_G.`
- Use **PascalCase**

### Colors and Theme Variables

```lua
local colors = {
  blue = '#65D1FF',
  green = '#3EFFDC',
  violet = '#FF61EF',
  yellow = '#FFDA7B',
  red = '#FF4A4A',
  fg = '#c3ccdc',
  bg = '#112638',
  inactive_bg = '#2c3043',
  semilightgray = '#9399b2',
}
```
- Use **snake_case** for color names
- Semantic names where possible (`bg`, `fg`, `inactive_bg`)

Example: `/Users/lgbarn/.config/nvim/lua/custom/plugins/lualine.lua`

---

## Comment Style

### File-Level Comments

**Plugin files** - No header comments (return statement is self-documenting)

**Special files** - ASCII art or explanatory headers:
```lua
--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
...

Kickstart Guide:
  ...
--]]
```

Example: `/Users/lgbarn/.config/nvim/init.lua` (lines 1-85)

### Section Comments

**Major sections:**
```lua
-- [[ Setting options ]]
-- [[ Basic Keymaps ]]
-- [[ Basic Autocommands ]]
-- [[ Install `lazy.nvim` plugin manager ]]
-- [[ Configure and install plugins ]]
```
- Wrapped in `[[ ]]` brackets
- Title case

**Subsections:**
```lua
-- LSP Plugins
-- Syntax & Treesitter
-- File Navigation
```
- No brackets
- Title case

### Inline Comments

**Explanatory comments:**
```lua
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
```

**Configuration notes:**
```lua
-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
```

**Warnings:**
```lua
-- WARN: This is not Goto Definition, this is Goto Declaration.
```

**Comment prefixes used:**
- `NOTE:` - Important information
- `TIP:` - Helpful suggestion
- `WARN:` - Warning about gotchas
- `TODO:` - Future work (highlighted by todo-comments.nvim)
- `FIXME:` - Known issues

### Configuration Comments

**Option descriptions (inline):**
```lua
vim.o.number = true           -- Make line numbers default
vim.o.relativenumber = true   -- Relative line numbers
vim.o.mouse = 'a'             -- Enable mouse mode
```

**Function documentation:**
```lua
---@param client vim.lsp.Client
---@param method vim.lsp.protocol.Method
---@param bufnr? integer some lsp support methods only in specific files
---@return boolean
local function client_supports_method(client, method, bufnr)
  ...
end
```
- Use **LuaLS annotations** for type information

---

## Keymap Conventions

### Keymap Definition Style

**Preferred pattern:**
```lua
vim.keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { desc = 'Fuzzy find files in cwd' })
```

**With local shorthand:**
```lua
local keymap = vim.keymap
keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { desc = 'Fuzzy find files in cwd' })
```

**Helper function pattern (in LSP configs):**
```lua
local map = function(keys, func, desc, mode)
  mode = mode or 'n'
  vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
end

map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
```

### Description Conventions

**Format:**
- Start with verb (imperative)
- Clear and concise
- Use `[]` to highlight mnemonic letters

**Examples:**
```lua
{ desc = 'Fuzzy find files in cwd' }
{ desc = 'Find string in cwd' }
{ desc = 'Open parent directory' }
{ desc = 'Toggle Claude Code' }
{ desc = '[G]oto [R]eferences' }
{ desc = '[S]earch [H]elp' }
```

### Leader Key Grouping

Leader key is `<space>` (spacebar):

```lua
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
```

**Which-key groups** define semantic namespaces:
```lua
opts = {
  spec = {
    { '<leader>c', group = 'Claude Code' },
    { '<leader>cc', desc = 'Toggle Claude' },
    { '<leader>cf', desc = 'Focus Claude' },
  },
}
```

**Common prefixes:**
- `<leader>f` - Find/File operations (Telescope)
- `<leader>h` - Git hunks (Gitsigns)
- `<leader>x` - Diagnostics/Trouble
- `<leader>w` - Workspace/Sessions
- `<leader>c` - Claude Code
- `<leader>m` - Misc (formatting, maximizing)
- `gr*` - LSP goto operations (grn, gra, grr, grd, etc.)

### Keymap Placement

**Global keymaps** - Defined in `init.lua` (lines 169-202)

**Plugin-specific keymaps** - Defined in plugin config files:
1. **Using `keys` table** (lazy-loads on keypress):
```lua
keys = {
  { '<leader>pc', '<cmd>Precommit<CR>', desc = 'pre-commit (current file)' },
}
```

2. **In `config` function** (loaded when plugin loads):
```lua
config = function()
  vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })
end
```

3. **In plugin callbacks** (buffer-local, LSP attach):
```lua
on_attach = function(bufnr)
  local function map(mode, l, r, desc)
    vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
  end
  map('n', ']h', gs.next_hunk, 'Next Hunk')
end
```

---

## LSP & Tooling Configuration

### LSP Server Configuration

**Pattern in init.lua:**
```lua
local servers = {
  lua_ls = {
    settings = {
      Lua = {
        completion = {
          callSnippet = 'Replace',
        },
      },
    },
  },
}
```

**Auto-installation:**
```lua
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua',  -- Add formatters/linters here
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }
```

### Formatter Configuration

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`

**Pattern:**
```lua
conform.setup {
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'isort', 'black' },
    javascript = { 'prettier' },
    -- Multiple formatters run sequentially
  },
  format_on_save = {
    lsp_fallback = true,
    async = false,
    timeout_ms = 1000,
  },
}
```

**Naming:**
- Use **official formatter names** from conform.nvim docs
- Array order matters (runs left to right)

### Linter Configuration

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`

**Pattern:**
```lua
lint.linters_by_ft = {
  javascript = { 'eslint_d' },
  typescript = { 'eslint_d' },
  python = { 'pylint' },
}

-- Auto-lint events
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    lint.try_lint()
  end,
})
```

### Diagnostic Configuration

**Visual customization:**
```lua
vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
  virtual_text = {
    source = 'if_many',
    spacing = 2,
  },
}
```

**Conventions:**
- Check `vim.g.have_nerd_font` before using icons
- Provide fallbacks for non-nerd-font environments
- Use Nerd Font icons for visual appeal

---

## Additional Conventions

### Autocommand Patterns

**Standard pattern:**
```lua
vim.api.nvim_create_autocmd('EventName', {
  desc = 'Description of what this does',
  group = vim.api.nvim_create_augroup('unique-group-name', { clear = true }),
  callback = function()
    -- Action
  end,
})
```

**Example from init.lua:**
```lua
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
```

**Naming autogroups:**
- Use **kebab-case**
- Prefix with feature name (`kickstart-`, `lint`, etc.)
- Be specific (`kickstart-lsp-attach`, `kickstart-lsp-highlight`)

### Plugin Priority

**For colorscheme plugins:**
```lua
priority = 1000  -- Load before everything else
```

**For dependencies:**
```lua
dependencies = {
  { 'mason-org/mason.nvim', opts = {} },  -- Load before dependents
}
```

### Version Pinning

**Lock file:**
- `lazy-lock.json` manages all plugin versions
- Committed to git for reproducibility

**Explicit version constraints** (when needed):
```lua
{
  'L3MON4D3/LuaSnip',
  version = 'v2.*',  -- Follow major version 2
}
```

### Return Table Structure

**Every plugin file returns a table:**
```lua
return {
  'plugin/name',
  -- config here
}
```

**Or array of tables for multiple plugins:**
```lua
return {
  {
    'plugin/one',
    -- config
  },
  {
    'plugin/two',
    -- config
  },
}
```

Example: `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`

---

## Summary

This configuration emphasizes:

1. **Consistency** - StyLua enforces formatting automatically
2. **Modularity** - One file per plugin for easy maintenance
3. **Documentation** - Inline comments explain "why" not "what"
4. **Lazy Loading** - Performance through event/key-based loading
5. **Descriptive Naming** - Clear variable/function names
6. **Type Safety** - LuaLS annotations where helpful
7. **Convention over Configuration** - Follow established Neovim patterns

The codebase follows modern Neovim plugin development best practices and maintains a clean, professional style throughout.
