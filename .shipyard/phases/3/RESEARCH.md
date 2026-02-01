# Phase 3 Research: Migrate Completion Engine (nvim-cmp → blink.cmp)

**Date**: 2026-02-01
**Status**: Research Complete
**Phase**: 3 - Migrate Completion Engine

---

## Executive Summary

This research document covers the migration from nvim-cmp to blink.cmp, a performant, batteries-included completion plugin. The migration involves removing 6 nvim-cmp dependencies, replacing them with a single blink.cmp plugin while maintaining LuaSnip + friendly-snippets integration, lazydev support, and current keybinding muscle memory.

**Key Findings**:
- blink.cmp provides built-in sources (LSP, buffer, path, snippets) that replace separate cmp-* plugins
- LuaSnip integration is native with `snippets = { preset = 'luasnip' }`
- lazydev provides official blink.cmp integration via `lazydev.integrations.blink` module
- Keybindings are highly customizable with preset system and fallback support
- LSP capabilities use `require('blink.cmp').get_lsp_capabilities()` instead of `cmp_nvim_lsp.default_capabilities()`
- nvim-autopairs doesn't have native blink.cmp support; blink.cmp has built-in auto-brackets functionality
- No migration of lspkind.nvim formatting; blink.cmp has built-in icon/kind display

---

## 1. Current nvim-cmp Configuration Analysis

### 1.1 Current Setup Overview

**Location**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua`

**Dependencies**:
1. `hrsh7th/nvim-cmp` - Core completion engine
2. `hrsh7th/cmp-buffer` - Buffer text source
3. `hrsh7th/cmp-path` - File system path source
4. `hrsh7th/cmp-nvim-lsp` - LSP completion source
5. `L3MON4D3/LuaSnip` (v2.*, with jsregexp build) - Snippet engine
6. `saadparwaiz1/cmp_luasnip` - Bridge between cmp and LuaSnip
7. `rafamadriz/friendly-snippets` - Snippet collection
8. `onsails/lspkind.nvim` - VS Code-like pictograms

**Key Configuration Elements**:

```lua
-- Completion options
completeopt = 'menu,menuone,preview,noselect'

-- Snippet expansion
snippet = {
  expand = function(args)
    luasnip.lsp_expand(args.body)
  end,
}

-- Keybindings
['<C-k>'] = select_prev_item()  -- Navigate up
['<C-j>'] = select_next_item()  -- Navigate down
['<C-b>'] = scroll_docs(-4)     -- Scroll docs up
['<C-f>'] = scroll_docs(4)      -- Scroll docs down
['<C-Space>'] = complete()      -- Trigger completion
['<C-e>'] = abort()             -- Close completion
['<CR>'] = confirm { select = false }  -- Confirm selection

-- Sources (in priority order)
1. lazydev (group_index: 0)  -- Highest priority for Neovim API
2. nvim_lsp
3. luasnip
4. buffer
5. path

-- Formatting
lspkind.cmp_format {
  maxwidth = 50,
  ellipsis_char = '...',
}
```

**Snippet Loading**:
```lua
require('luasnip.loaders.from_vscode').lazy_load()
```

### 1.2 Autopairs Integration

**Location**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`

**Current Integration**:
```lua
local cmp_autopairs = require 'nvim-autopairs.completion.cmp'
local cmp = require 'cmp'
cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
```

This hooks into nvim-cmp's confirm event to insert matching pairs when completing functions.

**Autopairs Settings**:
- Treesitter integration enabled (`check_ts = true`)
- Custom filetype rules:
  - Lua: Don't add pairs in `string` nodes
  - JavaScript: Don't add pairs in `template_string` nodes
  - Java: Treesitter checking disabled

### 1.3 LSP Capabilities Integration

**Location**: `/Users/lgbarn/.config/nvim/init.lua` (line 472)

```lua
local capabilities = require('cmp_nvim_lsp').default_capabilities()
```

This broadcasts nvim-cmp's enhanced capabilities to all LSP servers during setup.

**Usage Context**:
```lua
-- In mason-lspconfig handlers
server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
require('lspconfig')[server_name].setup(server)
```

### 1.4 lazydev Configuration

**Location**: `/Users/lgbarn/.config/nvim/init.lua` (lines 292-303)

```lua
{
  'folke/lazydev.nvim',
  ft = 'lua',
  opts = {
    library = {
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    },
  },
},
```

**nvim-cmp Integration**:
- Source configured in nvim-cmp.lua: `{ name = 'lazydev', group_index = 0 }`
- No separate plugin file for lazydev
- Inline configuration in init.lua
- Provides Neovim API completions for Lua files

---

## 2. blink.cmp Technology Overview

### 2.1 Plugin Description

**Repository**: [saghen/blink.cmp](https://github.com/saghen/blink.cmp)
**Latest Version**: v1.8.0 (November 2025)
**License**: MIT
**Documentation**: [cmp.saghen.dev](https://cmp.saghen.dev/)

blink.cmp is a "Performant, batteries-included completion plugin for Neovim" that provides LSP support, command-line completion, signature help, and snippet integration without requiring extensive configuration.

### 2.2 Key Features

| Feature | Description |
|---------|-------------|
| **Performance** | 0.5-4ms async updates on keystroke (single core) |
| **Fuzzy Matching** | Typo-resistant with frecency and proximity bonuses |
| **Built-in Sources** | LSP, buffer, path, snippets, luasnip, omni (no external plugins needed) |
| **Snippet Engines** | Native `vim.snippet`, `LuaSnip`, `mini.snippets`, `vim-vsnip` |
| **Auto-brackets** | Semantic token-based automatic bracket insertion |
| **Command-line** | Completion in command and terminal modes (Neovim 0.11+) |
| **Extensibility** | Pluggable source system + nvim-cmp compatibility layer |

### 2.3 Build Requirements

**Prebuilt Binaries** (Default):
- Neovim 0.10+
- curl (for downloading)
- git

**Build from Source** (Optional):
- Rust nightly toolchain
- OR Nix for Nix users

**Lua Fuzzy Matcher Fallback**:
- No additional dependencies
- Automatic fallback if Rust binary unavailable

---

## 3. Technology Options Analysis

### 3.1 Completion Plugins Comparison

| Plugin | Maturity | Performance | Built-in Sources | Snippet Support | LSP Integration | Maintenance |
|--------|----------|-------------|------------------|-----------------|-----------------|-------------|
| **nvim-cmp** | Mature (2021+) | Good | Requires plugins | Via bridges | Excellent | Active |
| **blink.cmp** | New (2024+) | Excellent | Built-in | Native support | Excellent | Very Active |
| **coq_nvim** | Mature (2020+) | Fast | Built-in | Limited | Good | Active |
| **nvim-compe** | Deprecated | N/A | N/A | N/A | N/A | Unmaintained |

### 3.2 Snippet Engine Options

| Engine | blink.cmp Support | Current Usage | Migration Path |
|--------|-------------------|---------------|----------------|
| **LuaSnip** | Native preset | ✓ Current | `snippets = { preset = 'luasnip' }` |
| **vim.snippet** | Default | ✗ | Would require snippet migration |
| **mini.snippets** | Native preset | ✗ | Requires ecosystem change |
| **vim-vsnip** | Native preset | ✗ | Requires ecosystem change |

### 3.3 Auto-pairing Solutions

| Solution | nvim-cmp Support | blink.cmp Support | Current Usage | Notes |
|----------|------------------|-------------------|---------------|-------|
| **nvim-autopairs** | Native | No ([Issue #477](https://github.com/windwp/nvim-autopairs/issues/477)) | ✓ Current | Feature request open since Oct 2024 (31 reactions) |
| **blink.cmp auto_brackets** | N/A | Built-in | ✗ | Semantic token-based, function-focused |
| **blink.pairs** | N/A | Companion plugin | ✗ | Same author, rainbow + intelligent pairs |
| **ultimate-autopair.nvim** | Yes | Unknown | ✗ | Alternative plugin |

---

## 4. Recommended Approach

### 4.1 Overall Strategy

**Replace nvim-cmp ecosystem with blink.cmp while maintaining:**
1. LuaSnip + friendly-snippets (keep existing snippet library)
2. Current keybindings for muscle memory
3. lazydev for Neovim Lua development
4. Auto-bracket functionality (using blink.cmp's built-in feature)

### 4.2 Plugin Changes

**Remove**:
- `hrsh7th/nvim-cmp`
- `hrsh7th/cmp-buffer`
- `hrsh7th/cmp-path`
- `hrsh7th/cmp-nvim-lsp`
- `saadparwaiz1/cmp_luasnip`
- `onsails/lspkind.nvim`

**Keep**:
- `L3MON4D3/LuaSnip` (v2.*)
- `rafamadriz/friendly-snippets`
- `folke/lazydev.nvim`

**Add**:
- `saghen/blink.cmp` (v1.*)

**Modify**:
- `windwp/nvim-autopairs` - Remove nvim-cmp integration, or replace with blink.pairs

### 4.3 Why This Approach?

**Pros**:
1. **Performance**: blink.cmp is significantly faster (0.5-4ms vs nvim-cmp's 10-20ms)
2. **Simplicity**: 6 plugins → 1 plugin (LSP, buffer, path sources built-in)
3. **Maintenance**: Active development, adopted by LazyVim and AstroNvim
4. **Features**: Built-in auto-brackets, better fuzzy matching, command-line completion
5. **Compatibility**: LuaSnip works natively without bridge plugins
6. **Official Support**: lazydev provides first-party blink.cmp integration

**Cons**:
1. **Newer Plugin**: Less battle-tested than nvim-cmp (2024 vs 2021)
2. **Autopairs**: nvim-autopairs doesn't support blink.cmp yet
3. **Ecosystem Change**: Different configuration patterns to learn

**Why Not Alternatives?**:
- **Keep nvim-cmp**: No compelling reason to migrate if stable, but blink.cmp offers significant performance gains
- **Use coq_nvim**: Smaller ecosystem, less flexible, doesn't integrate with LuaSnip as cleanly
- **Wait for nvim-autopairs support**: Could wait months; built-in auto-brackets is sufficient for most use cases

### 4.4 Autopairs Decision

**Recommendation**: Use blink.cmp's built-in `auto_brackets` feature instead of nvim-autopairs.

**Rationale**:
1. nvim-autopairs has no blink.cmp support (open issue since Oct 2024)
2. blink.cmp's auto-brackets handles function completions intelligently
3. For general bracket pairing (typing `(` inserts `)`), consider:
   - **Option A**: Keep nvim-autopairs without completion integration (basic pairing still works)
   - **Option B**: Switch to `saghen/blink.pairs` (same author, designed for blink ecosystem)
   - **Option C**: Use Neovim's native `vim.keymap.set` for simple bracket pairs

**Selected**: Option A (keep nvim-autopairs without cmp integration)
- Preserves existing muscle memory for bracket pairing
- nvim-autopairs' treesitter integration is valuable (context-aware pairing)
- Only remove the completion integration hooks
- Future-proof: If nvim-autopairs adds blink.cmp support, easy to re-enable

---

## 5. blink.cmp Configuration Guide

### 5.1 Lazy.nvim Plugin Spec

```lua
{
  'saghen/blink.cmp',
  version = '1.*',
  event = 'InsertEnter',
  dependencies = {
    'rafamadriz/friendly-snippets',
    {
      'L3MON4D3/LuaSnip',
      version = 'v2.*',
      build = 'make install_jsregexp',
    },
  },
  opts = {
    -- Configuration goes here
  },
  opts_extend = { "sources.default" },
}
```

**Key Points**:
- `version = '1.*'`: Use stable v1.x releases (currently v1.8.0)
- `event = 'InsertEnter'`: Lazy-load on insert mode (matches current nvim-cmp)
- `opts_extend`: Allows extending default sources in LazyVim-style configs
- Prebuilt binaries downloaded automatically on install

### 5.2 Keybindings Configuration

**Objective**: Match current nvim-cmp muscle memory:
- `<C-k>` / `<C-j>`: Navigate up/down
- `<C-Space>`: Trigger completion
- `<CR>`: Confirm selection
- `<C-e>`: Close/abort
- `<C-b>` / `<C-f>`: Scroll documentation

**Configuration**:

```lua
keymap = {
  preset = 'none',  -- Disable defaults to avoid conflicts

  -- Navigation
  ['<C-k>'] = { 'select_prev', 'fallback' },
  ['<C-j>'] = { 'select_next', 'fallback' },

  -- Documentation scrolling
  ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
  ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },

  -- Trigger and control
  ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
  ['<C-e>'] = { 'hide', 'fallback' },

  -- Accept
  ['<CR>'] = { 'accept', 'fallback' },

  -- Snippet navigation
  ['<Tab>'] = { 'snippet_forward', 'fallback' },
  ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
},
```

**Important Notes**:
- `preset = 'none'`: Disables all default bindings to avoid `<C-k>` conflict ([Discussion #1246](https://github.com/Saghen/blink.cmp/discussions/1246))
- `fallback`: Runs next non-blink keymap if completion not active
- **Alternative**: Use `preset = 'default'` and override only conflicting keys

**Default Preset Bindings** (for reference):
- `<C-space>`: Show completion
- `<C-e>`: Hide
- `<C-y>`: Accept
- Arrow keys: Navigate
- `<C-p>` / `<C-n>`: Navigate prev/next
- `<Tab>` / `<S-Tab>`: Select and insert
- `<C-k>`: Documentation toggle (conflicts with window navigation)

### 5.3 Sources Configuration

```lua
sources = {
  default = { 'lsp', 'path', 'snippets', 'buffer' },

  -- Lua-specific sources
  per_filetype = {
    lua = { inherit_defaults = true, 'lazydev' },
  },

  providers = {
    lazydev = {
      name = "LazyDev",
      module = "lazydev.integrations.blink",
      score_offset = 100,  -- Higher priority than LSP
    },
  },
},
```

**Source Priority** (order in `default` array):
1. `lsp` - LSP completions (highest visual priority)
2. `path` - File system paths
3. `snippets` - Snippet completions (uses LuaSnip via preset)
4. `buffer` - Text from current buffer

**lazydev Integration**:
- `per_filetype.lua`: Only loads for Lua files
- `inherit_defaults = true`: Keeps LSP, path, snippets, buffer
- `module = "lazydev.integrations.blink"`: Official lazydev blink.cmp source
- `score_offset = 100`: Prioritizes Neovim API completions over generic LSP

### 5.4 Snippets Configuration

```lua
snippets = {
  preset = 'luasnip',
},
```

**What This Does**:
- Configures blink.cmp to use LuaSnip as the snippet engine
- Replaces nvim-cmp's `snippet.expand` function + `cmp_luasnip` bridge
- Automatically integrates with LuaSnip's expand and navigation

**Snippet Loading** (keep in LuaSnip config):
```lua
-- In LuaSnip dependency or separate config
require('luasnip.loaders.from_vscode').lazy_load()
```

**Alternative Presets**:
- `'default'`: Uses `vim.snippet` API (requires snippet migration)
- `'mini_snippets'`: Uses mini.snippets engine
- `'vsnip'`: Uses vim-vsnip engine

### 5.5 Completion Behavior

```lua
completion = {
  accept = {
    auto_brackets = {
      enabled = true,
    },
  },
  menu = {
    border = 'rounded',
    draw = {
      columns = { { "kind_icon" }, { "label", "label_description", gap = 1 } },
    },
  },
  documentation = {
    auto_show = true,
    auto_show_delay_ms = 500,
    window = {
      border = 'rounded',
    },
  },
},
```

**Key Settings**:
- `auto_brackets.enabled = true`: Automatically inserts `()` for functions/methods
- `menu.border = 'rounded'`: Matches common Neovim UI style
- `documentation.auto_show = true`: Shows docs automatically (can set to `false` for manual only)
- `columns`: Defines completion menu layout (icon + label)

**Auto-Brackets Details**:
- Semantic token-based detection
- Works for function/method completions
- Default brackets: `{ '(', ')' }`
- Can configure per-filetype overrides
- Blocked filetypes (default): `typescriptreact`, `javascriptreact`, `vue`

### 5.6 Appearance Configuration

```lua
appearance = {
  nerd_font_variant = 'mono',
  kind_icons = {
    Text = '󰉿',
    Method = '󰊕',
    Function = '󰊕',
    Constructor = '󰒓',
    -- ... (uses sensible defaults if not specified)
  },
},
```

**Notes**:
- `nerd_font_variant = 'mono'`: Uses monospace Nerd Font icons
- Replaces lspkind.nvim functionality
- Built-in kind icons (no external plugin needed)
- Can customize per-kind if desired

### 5.7 Fuzzy Matching

```lua
fuzzy = {
  implementation = "prefer_rust_with_warning",
},
```

**Options**:
- `"prefer_rust_with_warning"`: Rust if available, fallback to Lua (default)
- `"rust"`: Requires Rust binary (errors if unavailable)
- `"lua"`: Pure Lua implementation (always works, slightly slower)

---

## 6. LSP Capabilities Migration

### 6.1 Current Implementation

**Location**: `/Users/lgbarn/.config/nvim/init.lua` (line 472)

```lua
local capabilities = require('cmp_nvim_lsp').default_capabilities()
```

### 6.2 New Implementation

**Replace with**:

```lua
local capabilities = require('blink.cmp').get_lsp_capabilities()
```

**Context** (no changes to surrounding code):

```lua
-- In nvim-lspconfig config function
local capabilities = require('blink.cmp').get_lsp_capabilities()

-- ... servers definition ...

require('mason-lspconfig').setup {
  handlers = {
    function(server_name)
      local server = servers[server_name] or {}
      server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
      require('lspconfig')[server_name].setup(server)
    end,
  },
}
```

### 6.3 How It Works

**blink.cmp's `get_lsp_capabilities()`**:
- Returns LSP capabilities with blink.cmp's enhancements
- Merges with default `vim.lsp.protocol.make_client_capabilities()` internally
- Accepts optional override table as first argument

**Example with overrides**:
```lua
local capabilities = require('blink.cmp').get_lsp_capabilities({
  textDocument = {
    completion = {
      completionItem = {
        snippetSupport = false,  -- Disable snippet support
      },
    },
  },
})
```

### 6.4 Migration Checklist

- [ ] Find `require('cmp_nvim_lsp').default_capabilities()` in init.lua
- [ ] Replace with `require('blink.cmp').get_lsp_capabilities()`
- [ ] Verify no other references to `cmp_nvim_lsp` exist
- [ ] Test LSP completions after migration

---

## 7. Autopairs Integration Update

### 7.1 Current Implementation

**Location**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`

```lua
return {
  'windwp/nvim-autopairs',
  event = { 'InsertEnter' },
  dependencies = {
    'hrsh7th/nvim-cmp',  -- ← Remove this dependency
  },
  config = function()
    local autopairs = require 'nvim-autopairs'
    autopairs.setup {
      check_ts = true,
      ts_config = {
        lua = { 'string' },
        javascript = { 'template_string' },
        java = false,
      },
    }

    -- ← Remove nvim-cmp integration below
    local cmp_autopairs = require 'nvim-autopairs.completion.cmp'
    local cmp = require 'cmp'
    cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
  end,
}
```

### 7.2 Updated Implementation (Option A: Keep nvim-autopairs)

```lua
return {
  'windwp/nvim-autopairs',
  event = { 'InsertEnter' },
  -- Remove dependencies table (no longer depends on nvim-cmp)
  config = function()
    local autopairs = require 'nvim-autopairs'
    autopairs.setup {
      check_ts = true,
      ts_config = {
        lua = { 'string' },
        javascript = { 'template_string' },
        java = false,
      },
    }
    -- Remove nvim-cmp integration (lines 21-28)
    -- blink.cmp has built-in auto-brackets for function completions
  end,
}
```

**What This Provides**:
- Basic bracket pairing when typing `(`, `{`, `[`, `"`, `'`
- Treesitter context awareness (don't pair in strings/comments)
- Existing muscle memory preserved

**What's Lost**:
- Auto-parentheses insertion after selecting functions from completion menu
- This is replaced by blink.cmp's `auto_brackets` feature

### 7.3 Alternative Option B: Switch to blink.pairs

```lua
return {
  'saghen/blink.pairs',
  event = { 'InsertEnter' },
  opts = {
    -- Configuration (refer to blink.pairs docs)
  },
}
```

**Considerations**:
- Same author as blink.cmp (better integration)
- Rainbow highlighting + intelligent pairing
- New plugin (less mature than nvim-autopairs)
- Ecosystem consistency (all blink.* plugins)

### 7.4 Alternative Option C: Remove autopairs entirely

**Rely on**:
1. blink.cmp's `auto_brackets` for function completions
2. Manual bracket pairing OR simple keymaps:

```lua
-- In init.lua or separate keymap file
local pairs = { ['('] = ')', ['{'] = '}', ['['] = ']', ['"'] = '"', ["'"] = "'" }
for open, close in pairs(pairs) do
  vim.keymap.set('i', open, open .. close .. '<Left>', { desc = 'Auto-pair ' .. open })
end
```

**Considerations**:
- Minimal approach
- No treesitter context awareness
- Lost delete-pair-on-backspace functionality

### 7.5 Recommendation

**Use Option A**: Keep nvim-autopairs, remove nvim-cmp integration.

**Rationale**:
- Preserves valuable treesitter-based context awareness
- Maintains existing muscle memory
- nvim-autopairs is stable and battle-tested
- Function completion auto-brackets handled by blink.cmp
- Easy to switch to blink.pairs later if nvim-autopairs causes issues

---

## 8. Complete Migration Configuration

### 8.1 New blink-cmp.lua File

**Location**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/blink-cmp.lua`

```lua
return {
  'saghen/blink.cmp',
  version = '1.*',
  event = 'InsertEnter',
  dependencies = {
    'rafamadriz/friendly-snippets',
    {
      'L3MON4D3/LuaSnip',
      version = 'v2.*',
      build = 'make install_jsregexp',
    },
  },

  opts = {
    -- Keymap: Match nvim-cmp muscle memory
    keymap = {
      preset = 'none',
      ['<C-k>'] = { 'select_prev', 'fallback' },
      ['<C-j>'] = { 'select_next', 'fallback' },
      ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
      ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
      ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
      ['<C-e>'] = { 'hide', 'fallback' },
      ['<CR>'] = { 'accept', 'fallback' },
      ['<Tab>'] = { 'snippet_forward', 'fallback' },
      ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
    },

    -- Appearance
    appearance = {
      nerd_font_variant = 'mono',
    },

    -- Sources
    sources = {
      default = { 'lsp', 'path', 'snippets', 'buffer' },
      per_filetype = {
        lua = { inherit_defaults = true, 'lazydev' },
      },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
      },
    },

    -- Snippets: Use LuaSnip
    snippets = {
      preset = 'luasnip',
    },

    -- Completion
    completion = {
      accept = {
        auto_brackets = {
          enabled = true,
        },
      },
      menu = {
        border = 'rounded',
        draw = {
          columns = { { "kind_icon" }, { "label", "label_description", gap = 1 } },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 500,
        window = {
          border = 'rounded',
        },
      },
    },

    -- Fuzzy matching
    fuzzy = {
      implementation = "prefer_rust_with_warning",
    },
  },

  opts_extend = { "sources.default" },

  config = function(_, opts)
    -- Load LuaSnip VSCode snippets
    require('luasnip.loaders.from_vscode').lazy_load()

    -- Setup blink.cmp
    require('blink.cmp').setup(opts)
  end,
}
```

### 8.2 Updated autopairs.lua

**Location**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`

```lua
return {
  'windwp/nvim-autopairs',
  event = { 'InsertEnter' },
  config = function()
    local autopairs = require 'nvim-autopairs'
    autopairs.setup {
      check_ts = true,
      ts_config = {
        lua = { 'string' },
        javascript = { 'template_string' },
        java = false,
      },
    }
  end,
}
```

### 8.3 Updated init.lua LSP Capabilities

**Location**: `/Users/lgbarn/.config/nvim/init.lua` (line 472)

**Before**:
```lua
local capabilities = require('cmp_nvim_lsp').default_capabilities()
```

**After**:
```lua
local capabilities = require('blink.cmp').get_lsp_capabilities()
```

### 8.4 Files to Delete

1. `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua` - Entire file removed

---

## 9. Potential Risks and Mitigations

### 9.1 Plugin Stability Risk

**Risk**: blink.cmp is newer (2024) than nvim-cmp (2021); potential bugs or breaking changes.

**Severity**: Medium
**Likelihood**: Low-Medium

**Mitigations**:
1. **Use Version Pinning**: `version = '1.*'` locks to stable v1.x branch
2. **Test Thoroughly**: Test completions across multiple file types (Lua, JavaScript, Python, etc.)
3. **Monitor Changelog**: Watch for breaking changes in minor version updates
4. **Rollback Plan**: Keep nvim-cmp.lua in git history for easy revert
5. **Community Validation**: LazyVim and AstroNvim have adopted blink.cmp (Feb 2025)

**Current Status**: v1.8.0 released Nov 2025; active development; >4000 GitHub stars.

### 9.2 Muscle Memory / Keybinding Conflicts

**Risk**: `<C-k>` conflicts with window navigation or other plugins.

**Severity**: Low
**Likelihood**: Medium

**Mitigations**:
1. **Use `preset = 'none'`**: Disables all default bindings
2. **Add Fallback**: `{ 'select_prev', 'fallback' }` preserves non-completion behavior
3. **Test Conflicts**: Verify `<C-k>` works for window navigation when completion inactive
4. **Document Changes**: Note any muscle memory adjustments needed

**Known Issue**: [Discussion #1246](https://github.com/Saghen/blink.cmp/discussions/1246) - Ctrl+K conflict documented and solvable.

### 9.3 lazydev Integration

**Risk**: lazydev's blink.cmp source might not work as expected.

**Severity**: Low
**Likelihood**: Low

**Mitigations**:
1. **Official Support**: lazydev provides `lazydev.integrations.blink` module (first-party)
2. **Test in Lua Files**: Open init.lua and test `vim.` completions
3. **Fallback**: If broken, can remove lazydev source (LSP still provides basic completions)
4. **Version Compatibility**: Ensure lazydev is up-to-date

**Evidence**: Multiple LazyVim configs use lazydev + blink.cmp successfully.

### 9.4 LuaSnip Integration

**Risk**: LuaSnip might not expand or navigate correctly with blink.cmp.

**Severity**: Medium
**Likelihood**: Low

**Mitigations**:
1. **Native Support**: `preset = 'luasnip'` is officially documented
2. **Test Snippets**: Verify snippet expansion (`<Tab>` to trigger, `<Tab>`/`<S-Tab>` to navigate)
3. **Check Loading**: Ensure `require('luasnip.loaders.from_vscode').lazy_load()` still runs
4. **Alternative**: Community plugin `blink_luasnip` available if preset fails

**Documentation**: [Snippets Configuration](https://cmp.saghen.dev/configuration/snippets)

### 9.5 Autopairs Functionality Loss

**Risk**: Removing nvim-cmp integration loses auto-parentheses on function completion.

**Severity**: Low
**Likelihood**: High (intentional change)

**Mitigations**:
1. **blink.cmp auto_brackets**: Replaces this functionality with semantic token detection
2. **Test Coverage**: Verify function completions insert `()` automatically
3. **Adjustment Period**: Users may need brief adaptation to new behavior
4. **Alternative**: Switch to blink.pairs if nvim-autopairs insufficient

**Tradeoff**: blink.cmp's auto-brackets is more intelligent (semantic token-based) but different from nvim-autopairs' approach.

### 9.6 Performance Regression

**Risk**: blink.cmp might perform worse than nvim-cmp in edge cases.

**Severity**: Low
**Likelihood**: Very Low

**Mitigations**:
1. **Benchmarks**: blink.cmp is faster (0.5-4ms vs 10-20ms)
2. **Rust Implementation**: Fuzzy matcher written in Rust for speed
3. **Async Design**: Non-blocking completion updates
4. **Fallback**: Can switch to Lua fuzzy matcher if Rust binary issues

**Evidence**: Performance is a primary design goal; multiple users report faster completions.

### 9.7 Missing LSP Capabilities

**Risk**: `blink.cmp.get_lsp_capabilities()` might not advertise all capabilities that `cmp_nvim_lsp` did.

**Severity**: Low
**Likelihood**: Very Low

**Mitigations**:
1. **Standard Protocol**: Both use LSP specification capabilities
2. **Test LSP Features**: Verify signature help, snippet support, completion items work
3. **Documentation**: blink.cmp explicitly designed as nvim-cmp replacement
4. **Override Support**: Can manually override capabilities if needed

**Known Issues**: None reported in issue tracker related to capabilities.

### 9.8 Documentation Availability

**Risk**: Less documentation/community resources compared to mature nvim-cmp.

**Severity**: Low
**Likelihood**: Medium

**Mitigations**:
1. **Official Docs**: [cmp.saghen.dev](https://cmp.saghen.dev/) is comprehensive
2. **Built-in Help**: `:help blink.cmp` available
3. **Issue Tracker**: Active maintainer responds to questions
4. **LazyVim/AstroNvim Configs**: Real-world examples available

**Current State**: Documentation is good and improving; maintainer is responsive.

---

## 10. Implementation Considerations

### 10.1 Integration Points with Existing Codebase

**File Changes Required**:

| File | Change Type | Details |
|------|-------------|---------|
| `lua/custom/plugins/nvim-cmp.lua` | Delete | Remove entire file |
| `lua/custom/plugins/blink-cmp.lua` | Create | New configuration file |
| `lua/custom/plugins/autopairs.lua` | Modify | Remove nvim-cmp integration (lines 4, 21-28) |
| `init.lua` | Modify | Line 472: Change capabilities function call |

**No Changes Required**:
- `init.lua` lazydev configuration (lines 292-303) - Works as-is
- LuaSnip VSCode snippet loading - Moved to blink-cmp.lua config
- LSP server setup loop - Only capabilities line changes

### 10.2 Migration Steps

**Order of Operations**:

1. **Create** `lua/custom/plugins/blink-cmp.lua` with full configuration
2. **Modify** `lua/custom/plugins/autopairs.lua` - remove nvim-cmp hooks
3. **Modify** `init.lua` - change LSP capabilities line
4. **Delete** `lua/custom/plugins/nvim-cmp.lua`
5. **Restart** Neovim
6. **Run** `:Lazy sync` to install blink.cmp and remove nvim-cmp plugins
7. **Test** completions in multiple file types

**Testing Checklist**:
- [ ] LSP completions work (test in .lua, .js, .py files)
- [ ] Path completions work (type `/` or `./`)
- [ ] Buffer completions work (type words from current file)
- [ ] Snippet completions work (test common snippets like `for`, `if`)
- [ ] Snippet expansion works (`<Tab>` after selecting snippet)
- [ ] Snippet navigation works (`<Tab>` to next placeholder, `<S-Tab>` to previous)
- [ ] lazydev completions work (type `vim.` in Lua file)
- [ ] Keybindings work (`<C-k>`, `<C-j>`, `<C-Space>`, `<CR>`, `<C-e>`)
- [ ] Documentation popup shows and scrolls (`<C-b>`, `<C-f>`)
- [ ] Auto-brackets work (select function from LSP, verify `()` inserted)
- [ ] Autopairs work (type `(` and verify `)` inserted)
- [ ] No errors in `:checkhealth blink.cmp`

### 10.3 Performance Implications

**Expected Improvements**:
- Faster completion updates (0.5-4ms vs 10-20ms)
- Reduced plugin count (6 fewer plugins loaded)
- Slightly larger binary size (Rust fuzzy matcher ~500KB)

**Memory Usage**:
- Similar to nvim-cmp
- Rust fuzzy matcher runs in separate process (minimal overhead)

**Startup Time**:
- Negligible difference (both lazy-load on `InsertEnter`)
- Slightly faster due to fewer plugins

### 10.4 Testing Strategies

**Unit Testing** (Manual):
1. Open files of different types: `.lua`, `.js`, `.ts`, `.py`, `.sh`, `.md`
2. For each file type:
   - Trigger completion with `<C-Space>`
   - Navigate with `<C-k>` / `<C-j>`
   - Accept with `<CR>`
   - Test snippet expansion
3. Verify lazydev in `.lua` files: Type `vim.` and check API completions

**Integration Testing**:
1. Test LSP features (go-to-definition, rename, code actions)
2. Verify completions still work after these operations
3. Test in nested scopes (functions, classes, modules)

**Edge Cases**:
1. Large files (>1000 lines) - verify performance
2. Files with many imports/requires - check completion speed
3. Rapid typing - ensure completions keep up
4. Complex LSP scenarios (monorepos, multi-root workspaces)

**Regression Testing**:
1. After migration, verify existing workflows still work
2. Check that previous snippets still expand correctly
3. Ensure lazydev provides same Neovim API completions as before

### 10.5 Rollback Plan

**If Migration Fails**:

1. **Restore nvim-cmp.lua**:
   ```bash
   git checkout HEAD -- lua/custom/plugins/nvim-cmp.lua
   ```

2. **Revert init.lua**:
   ```lua
   -- Change line 472 back to:
   local capabilities = require('cmp_nvim_lsp').default_capabilities()
   ```

3. **Revert autopairs.lua**:
   ```bash
   git checkout HEAD -- lua/custom/plugins/autopairs.lua
   ```

4. **Delete blink-cmp.lua**:
   ```bash
   rm lua/custom/plugins/blink-cmp.lua
   ```

5. **Run**:
   ```vim
   :Lazy sync
   ```

**Time to Rollback**: ~2 minutes

---

## 11. Relevant Documentation Links

### 11.1 Official Documentation

| Resource | URL | Description |
|----------|-----|-------------|
| **blink.cmp Docs** | [cmp.saghen.dev](https://cmp.saghen.dev/) | Official documentation site |
| **Installation** | [cmp.saghen.dev/installation](https://cmp.saghen.dev/installation) | Setup guide for lazy.nvim |
| **Keymap Config** | [cmp.saghen.dev/configuration/keymap](https://cmp.saghen.dev/configuration/keymap) | Keybinding configuration |
| **Sources Config** | [cmp.saghen.dev/configuration/sources](https://cmp.saghen.dev/configuration/sources) | Source providers and priority |
| **Snippets Config** | [cmp.saghen.dev/configuration/snippets](https://cmp.saghen.dev/configuration/snippets) | LuaSnip and other engines |
| **Reference** | [cmp.saghen.dev/configuration/reference](https://cmp.saghen.dev/configuration/reference) | Full configuration reference |

### 11.2 GitHub Resources

| Resource | URL | Description |
|----------|-----|-------------|
| **Main Repository** | [github.com/saghen/blink.cmp](https://github.com/saghen/blink.cmp) | Source code and issues |
| **README** | [github.com/Saghen/blink.cmp/blob/main/README.md](https://github.com/Saghen/blink.cmp/blob/main/README.md) | Quick start guide |
| **Help Docs** | [github.com/Saghen/blink.cmp/blob/main/doc/blink-cmp.txt](https://github.com/Saghen/blink.cmp/blob/main/doc/blink-cmp.txt) | Vim help file |
| **lazydev Repo** | [github.com/folke/lazydev.nvim](https://github.com/folke/lazydev.nvim) | lazydev source code |

### 11.3 Community Resources

| Resource | URL | Description |
|----------|-----|-------------|
| **LazyVim Blink Extra** | [lazyvim.org/extras/coding/blink](http://www.lazyvim.org/extras/coding/blink) | LazyVim's blink.cmp config |
| **AstroNvim Recipe** | [docs.astronvim.com/recipes/cmp/](https://docs.astronvim.com/recipes/cmp/) | AstroNvim completion guide |
| **Linkarzu's Config** | [linkarzu.com/posts/neovim/blink-cmp-updates/](https://linkarzu.com/posts/neovim/blink-cmp-updates/) | Real-world configuration |
| **Duy NG's Guide** | [tduyng.com/blog/neovim-auto-completions/](https://tduyng.com/blog/neovim-auto-completions/) | Migration walkthrough |

### 11.4 Key GitHub Discussions/Issues

| Topic | URL | Relevance |
|-------|-----|-----------|
| **LuaSnip Integration** | [github.com/Saghen/blink.cmp/discussions/1391](https://github.com/Saghen/blink.cmp/discussions/1391) | How to use LuaSnip with blink.cmp |
| **Ctrl-K Conflict** | [github.com/Saghen/blink.cmp/discussions/1246](https://github.com/Saghen/blink.cmp/discussions/1246) | Keybinding conflict resolution |
| **LSP Capabilities** | [github.com/Saghen/blink.cmp/discussions/227](https://github.com/Saghen/blink.cmp/discussions/227) | Migrating from cmp_nvim_lsp |
| **Kickstart Migration** | [github.com/nvim-lua/kickstart.nvim/issues/1331](https://github.com/nvim-lua/kickstart.nvim/issues/1331) | Community discussion on switching |
| **nvim-autopairs Support** | [github.com/windwp/nvim-autopairs/issues/477](https://github.com/windwp/nvim-autopairs/issues/477) | Feature request (open) |
| **Auto-Brackets Issue** | [github.com/Saghen/blink.cmp/discussions/1389](https://github.com/Saghen/blink.cmp/discussions/1389) | Troubleshooting auto-brackets |

### 11.5 Related Plugin Documentation

| Plugin | URL | Relevance |
|--------|-----|-----------|
| **LuaSnip** | [github.com/L3MON4D3/LuaSnip](https://github.com/L3MON4D3/LuaSnip) | Snippet engine (keeping) |
| **friendly-snippets** | [github.com/rafamadriz/friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | Snippet collection (keeping) |
| **nvim-autopairs** | [github.com/windwp/nvim-autopairs](https://github.com/windwp/nvim-autopairs) | Auto-pairing (keeping) |
| **blink.pairs** | [github.com/saghen/blink.pairs](https://github.com/saghen/blink.pairs) | Alternative auto-pairing |

---

## 12. Open Questions and Further Investigation

### 12.1 Questions Requiring Testing

1. **Does `<C-k>` fallback work correctly?**
   - Test: Open file, ensure completion inactive, press `<C-k>`, verify window navigation works
   - Mitigation: If fails, use different keys for completion navigation

2. **Does snippet forward/backward conflict with other plugins?**
   - Test: Expand snippet, press `<Tab>`, verify jumps to next placeholder (not indenting)
   - Mitigation: May need to adjust snippet navigation keys

3. **Does auto_brackets work for all languages?**
   - Test: Python, JavaScript, Lua, Go function completions
   - Mitigation: Configure `override_brackets_for_filetypes` if issues

4. **Does lazydev priority (`score_offset = 100`) work as expected?**
   - Test: Type `vim.fn.` and verify lazydev completions appear first
   - Mitigation: Adjust score_offset value if needed

### 12.2 Potential Future Enhancements

1. **Command-line Completion**: blink.cmp supports `:` command completion (Neovim 0.11+)
   - Consider enabling when upgrading to Neovim 0.11
   - Configuration: `cmdline = { enabled = true }`

2. **Terminal Completion**: blink.cmp supports terminal mode completion (Neovim 0.11+)
   - Useful for shell command completion in `:terminal`
   - Configuration: `term = { enabled = true }`

3. **Custom Sources**: Add project-specific completion sources
   - Example: Database table/column completion for SQL files
   - Example: Environment variable completion for shell scripts

4. **Advanced Fuzzy Matching**: Tune frecency and proximity bonuses
   - Configuration: `fuzzy.frecency = { ... }`, `fuzzy.proximity = { ... }`

5. **Signature Help Customization**: Configure signature help window appearance
   - Configuration: `signature.window = { border = 'rounded' }`

### 12.3 Known Limitations

1. **nvim-autopairs Integration**: No official support (open issue #477)
   - Workaround: Use blink.cmp's auto_brackets + nvim-autopairs for basic pairing
   - Alternative: Switch to blink.pairs

2. **Neovim Version**: Requires Neovim 0.10+
   - Current config already assumes 0.10+ (see init.lua shim)

3. **Prebuilt Binaries**: Requires `curl` and `git`
   - Fallback: Build from source with Rust or use Lua fuzzy matcher

4. **VSCode Snippets Only**: Built-in snippet engine only supports VSCode-style JSON
   - Using LuaSnip bypasses this limitation

---

## 13. Summary and Next Steps

### 13.1 Migration Summary

**What's Changing**:
- Completion engine: nvim-cmp → blink.cmp
- Plugin count: 8 → 3 (blink.cmp, LuaSnip, friendly-snippets)
- LSP capabilities: `cmp_nvim_lsp.default_capabilities()` → `blink.cmp.get_lsp_capabilities()`
- Autopairs integration: nvim-cmp hooks removed, built-in auto_brackets used

**What's Staying**:
- LuaSnip + friendly-snippets (no snippet migration needed)
- lazydev for Neovim Lua completions
- nvim-autopairs (basic pairing, no completion integration)
- All keybindings (`<C-k>`, `<C-j>`, `<C-Space>`, `<CR>`)

**Expected Outcomes**:
- Faster completions (0.5-4ms updates)
- Simpler configuration (built-in sources)
- Better fuzzy matching (typo resistance)
- Maintained functionality (all current features preserved)

### 13.2 Pre-Implementation Checklist

- [ ] Review complete migration configuration (Section 8)
- [ ] Understand keybinding fallback mechanism (Section 5.2)
- [ ] Confirm lazydev integration approach (Section 5.3)
- [ ] Choose autopairs strategy (Section 7.5 - recommend Option A)
- [ ] Read potential risks and mitigations (Section 9)
- [ ] Bookmark relevant documentation links (Section 11)

### 13.3 Post-Implementation Validation

- [ ] Complete testing checklist (Section 10.2)
- [ ] Run `:checkhealth blink.cmp`
- [ ] Test in multiple file types (Lua, JavaScript, Python, Markdown)
- [ ] Verify lazydev completions in Lua files
- [ ] Confirm LuaSnip snippets work
- [ ] Check auto-brackets for function completions
- [ ] Test keybinding fallbacks
- [ ] Monitor for errors in `:messages`

### 13.4 Success Criteria

**Migration is successful when**:
1. All LSP completions work across file types
2. Snippets expand and navigate correctly
3. lazydev provides Neovim API completions in Lua files
4. Keybindings match muscle memory
5. No errors in `:checkhealth`
6. Completion speed is noticeably faster or same as before
7. Documentation popup displays correctly
8. Auto-brackets work for function/method completions

### 13.5 Next Actions

1. **Create** `/Users/lgbarn/.config/nvim/lua/custom/plugins/blink-cmp.lua`
2. **Modify** `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`
3. **Modify** `/Users/lgbarn/.config/nvim/init.lua` (line 472)
4. **Delete** `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua`
5. **Test** thoroughly before committing
6. **Document** any unexpected issues or adjustments needed

---

## Sources

- [GitHub - saghen/blink.cmp: Performant, batteries-included completion plugin for Neovim](https://github.com/saghen/blink.cmp)
- [Blink Completion (blink.cmp) Official Documentation](https://cmp.saghen.dev/)
- [Installation | Blink Completion (blink.cmp)](https://cmp.saghen.dev/installation)
- [Keymap | Blink Completion (blink.cmp)](https://cmp.saghen.dev/configuration/keymap)
- [Sources | Blink Completion (blink.cmp)](https://cmp.saghen.dev/configuration/sources)
- [Snippets | Blink Completion (blink.cmp)](https://cmp.saghen.dev/configuration/snippets)
- [Reference | Blink Completion (blink.cmp)](https://cmp.saghen.dev/configuration/reference)
- [Blink | LazyVim](http://www.lazyvim.org/extras/coding/blink)
- [Customize cmp Completion | AstroNvim Documentation](https://docs.astronvim.com/recipes/cmp/)
- [Neovim auto-completion with blink.cmp | Duy NG](https://tduyng.com/blog/neovim-auto-completions/)
- [blink.cmp updates | linkarzu](https://linkarzu.com/posts/neovim/blink-cmp-updates/)
- [Blink.cmp - Miblog](https://vyskocil.me/blog/blink.cmp/)
- [How to use LuaSnip together with blink.cmp? · Discussion #1391](https://github.com/Saghen/blink.cmp/discussions/1391)
- [Extending LSP capabilities - migrating kickstart.nvim · Discussion #227](https://github.com/Saghen/blink.cmp/discussions/227)
- [Ctrl + k for insert mode character navigation broken · Discussion #1246](https://github.com/Saghen/blink.cmp/discussions/1246)
- [add support for blink.cmp · Issue #477](https://github.com/windwp/nvim-autopairs/issues/477)
- [GitHub - folke/lazydev.nvim: Faster LuaLS setup for Neovim](https://github.com/folke/lazydev.nvim)
- [dotfiles-latest/neovim/neobean/lua/plugins/blink-cmp.lua](https://github.com/linkarzu/dotfiles-latest/blob/main/neovim/neobean/lua/plugins/blink-cmp.lua)
- [Use blink.cmp over nvim-cmp? · Issue #1331](https://github.com/nvim-lua/kickstart.nvim/issues/1331)
- [GitHub - saghen/blink.pairs: Rainbow highlighting and intelligent auto-pairs for Neovim](https://github.com/saghen/blink.pairs)

---

**End of Research Document**
