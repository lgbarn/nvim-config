# Phase 1: Fix Foundation -- Research Document

**Date:** 2026-02-01
**Neovim Version:** v0.11.5 (LuaJIT 2.1)
**Scope:** Four targeted fixes to broken or incomplete functionality

---

## 1. Fix Alpha Dashboard Buttons

### File: `/Users/lgbarn/.config/nvim/lua/custom/plugins/alpha.lua`

### Current Code (lines 41-48)

```lua
dashboard.section.buttons.val = {
  dashboard.button('e', '  > New File', '<cmd>ene<CR>'),
  dashboard.button('SPC ee', '  > Toggle file explorer', '<cmd>NvimTreeToggle<CR>'),
  dashboard.button('SPC ff', '  > Find File', '<cmd>Telescope find_files<CR>'),
  dashboard.button('SPC fs', '  > Find Word', '<cmd>Telescope live_grep<CR>'),
  dashboard.button('SPC wr', '  > Restore Session For Current Directory', '<cmd>SessionRestore<CR>'),
  dashboard.button('q', '  > Quit NVIM', '<cmd>qa<CR>'),
}
```

### Problems Identified

| Button | Current Command | Problem | Replacement |
|--------|----------------|---------|-------------|
| Toggle file explorer | `<cmd>NvimTreeToggle<CR>` | NvimTree is not installed; Oil is the file explorer | `<cmd>Oil<CR>` |
| Restore Session | `<cmd>SessionRestore<CR>` | `SessionRestore` is not a valid command; the session plugin is `folke/persistence.nvim` | `<cmd>lua require('persistence').load()<CR>` |

### Replacement Code

```lua
dashboard.section.buttons.val = {
  dashboard.button('e', '  > New File', '<cmd>ene<CR>'),
  dashboard.button('SPC ee', '  > Toggle file explorer', '<cmd>Oil<CR>'),
  dashboard.button('SPC ff', '  > Find File', '<cmd>Telescope find_files<CR>'),
  dashboard.button('SPC fs', '  > Find Word', '<cmd>Telescope live_grep<CR>'),
  dashboard.button('SPC wr', '  > Restore Session For Current Directory', '<cmd>lua require("persistence").load()<CR>'),
  dashboard.button('q', '  > Quit NVIM', '<cmd>qa<CR>'),
}
```

### Dependencies and Side Effects

- **Oil plugin** (`/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`): Already installed and configured. The `-` keymap opens Oil in the current window. Using `<cmd>Oil<CR>` from the dashboard will open Oil in the current directory, which is the expected behavior.
- **persistence.nvim** (`/Users/lgbarn/.config/nvim/lua/custom/plugins/auto-session.lua`): Already installed as `folke/persistence.nvim`. It lazy-loads on `BufReadPre` and via `keys`. Calling `require('persistence').load()` from the dashboard will trigger lazy.nvim to load the plugin on demand, so this will work correctly.
- The `SPC ee` keybinding description says "Toggle file explorer" -- Oil does not "toggle" the same way NvimTree does (no toggle command). The `Oil` command opens Oil in the current buffer. This is an acceptable UX change but the description could be updated to "Open file explorer" for accuracy.

---

## 2. Add Missing Formatters/Linters to Mason ensure_installed

### File: `/Users/lgbarn/.config/nvim/init.lua`

### Current Code (lines 539-543)

```lua
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua', -- Used to format Lua code
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }
```

### Tools Referenced in Config But NOT in ensure_installed

**From formatting.lua** (`/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`):

| Tool | Filetypes | In Mason ensure_installed? | Mason Package Name |
|------|-----------|---------------------------|-------------------|
| `prettier` | js, ts, jsx, tsx, svelte, css, html, json, yaml, md, graphql, liquid | NO | `prettier` |
| `stylua` | lua | YES | `stylua` |
| `isort` | python | NO | `isort` |
| `black` | python | NO | `black` |
| `terraform_fmt` | terraform, tf | NO -- see note below | N/A (not a Mason package) |

**From linting.lua** (`/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`):

| Tool | Filetypes | In Mason ensure_installed? | Mason Package Name |
|------|-----------|---------------------------|-------------------|
| `eslint_d` | js, ts, jsx, tsx, svelte | NO | `eslint_d` |
| `pylint` | python | NO | `pylint` |

### Important Note: `terraform_fmt`

`terraform_fmt` is NOT a standalone tool installable via Mason. It is the `terraform fmt` subcommand bundled with the Terraform CLI itself. Conform.nvim's `terraform_fmt` formatter simply invokes `terraform fmt`. Users must install Terraform via their system package manager (e.g., `brew install terraform` on macOS). This should NOT be added to Mason's ensure_installed list.

### Replacement Code

```lua
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua', -- Used to format Lua code
  'prettier', -- JS/TS/CSS/HTML/JSON/YAML/MD formatter
  'black', -- Python formatter
  'isort', -- Python import sorter
  'eslint_d', -- JS/TS linter (fast daemon)
  'pylint', -- Python linter
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }
```

### Dependencies and Side Effects

- **mason-tool-installer** will auto-install these tools on next Neovim startup (or when `:MasonToolsInstall` is run).
- `eslint_d` requires Node.js to be available on PATH.
- `black`, `isort`, and `pylint` require Python 3 to be available on PATH.
- Adding these to ensure_installed does not change runtime behavior -- it only ensures the binaries are present. Conform and nvim-lint already reference these tools and will use them once installed.

---

## 3. Remove Neovim 0.10 Compatibility Shim

### File: `/Users/lgbarn/.config/nvim/init.lua`

### Current Neovim Version: v0.11.5

The shim is no longer necessary since the system runs Neovim 0.11.

### Current Code (lines 398-409)

```lua
          -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer some lsp support methods only in specific files
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end
```

### Usage Sites in init.lua

The function is called exactly twice, both within the same `LspAttach` callback:

1. **Line 417:** `if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then`
2. **Line 444:** `if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then`

### Replacement

Delete the entire `client_supports_method` function (lines 398-409) and replace both call sites with the direct 0.11+ API:

**Line 417 becomes:**
```lua
if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
```

**Line 444 becomes:**
```lua
if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
```

### Dependencies and Side Effects

- **Breaking change risk:** None. We are running Neovim 0.11.5. The `client:supports_method(method, bufnr)` colon-call syntax is the canonical 0.11 API.
- **No other files use this function.** It is a local function defined inside the `LspAttach` callback.
- The 0.10 code path (`client.supports_method(method, { bufnr = bufnr })`) uses dot-call syntax which is deprecated in 0.11 and may emit warnings in future versions.

---

## 4. Fix snacks.nvim Lazy Loading for ClaudeCode Terminal

### File: `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`

### Current Code

```lua
return {
  {
    'folke/snacks.nvim',
    lazy = true, -- Load on-demand when Claude Code needs terminal
    opts = {
      terminal = {
        win = {
          position = 'right',
          width = 0.4,
        },
      },
    },
  },
}
```

### File: `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`

```lua
return {
  {
    'coder/claudecode.nvim',
    dependencies = {
      'folke/snacks.nvim',
    },
    cmd = {
      'ClaudeCode',
      -- ... other commands
    },
    -- ...
    opts = {
      terminal_provider = 'auto',
      -- ...
    },
  },
}
```

### Problem Analysis

The issue is a **lazy-loading deadlock**:

1. `claudecode.nvim` loads lazily via `cmd = { 'ClaudeCode', ... }`.
2. When `ClaudeCode` is invoked, lazy.nvim loads `claudecode.nvim` and its dependency `snacks.nvim`.
3. `snacks.nvim` is configured with `lazy = true` and `opts = { ... }`.
4. When lazy.nvim loads snacks via the dependency chain, it calls `require('snacks').setup(opts)`.
5. **However**, `snacks.nvim` uses a module-level approach: individual features (like `terminal`) are submodules loaded on demand. With `lazy = true`, the `Snacks` global may not be available at the time claudecode tries to use `Snacks.terminal`.

The core issue: `lazy = true` with no explicit `cmd`, `event`, or `keys` trigger means snacks.nvim will ONLY load when something explicitly requires it or when it is pulled in as a dependency. When loaded this way, the `Snacks` global and the terminal submodule should actually be available -- but the `opts` table is processed by lazy.nvim's `setup()` mechanism which may not properly initialize all snacks submodules.

### Recommended Fix

Change snacks.nvim from `lazy = true` to `lazy = false` (or remove the `lazy` key entirely so it uses lazy.nvim's default behavior). Since snacks.nvim is designed to be a lightweight runtime that lazy-loads its own submodules internally, eagerly loading the core plugin is the intended usage pattern:

```lua
return {
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      terminal = {
        win = {
          position = 'right',
          width = 0.4,
        },
      },
    },
  },
}
```

### Why `lazy = false` with `priority = 1000`

- **`snacks.nvim` is designed to load eagerly.** Per the official README: snacks.nvim should be loaded with `priority = 1000` and `lazy = false`. It handles its own internal lazy loading of submodules.
- **The `Snacks` global** is created at plugin load time. If snacks is `lazy = true`, this global does not exist until something triggers loading. ClaudeCode's terminal provider detection (`terminal_provider = 'auto'`) checks for `Snacks.terminal` availability.
- With `lazy = false`, snacks.nvim loads during startup (it is fast -- submodules are still internally lazy), the `Snacks` global is immediately available, and `ClaudeCode` can find the terminal provider on first invocation.

### Dependencies and Side Effects

- **Startup time impact:** Minimal. snacks.nvim core is lightweight (~1ms). Individual features like `terminal` are loaded on first use internally by snacks.
- **ClaudeCode dependency declaration** in claudecode.lua (`dependencies = { 'folke/snacks.nvim' }`) remains valid and ensures load ordering, but with `lazy = false` snacks will already be loaded before ClaudeCode is triggered.
- **No breaking changes** to other functionality. No other plugins currently depend on snacks.nvim in this config.

---

## Summary of All Changes

| # | File | Lines | Change | Risk |
|---|------|-------|--------|------|
| 1a | `alpha.lua` | 43 | `NvimTreeToggle` -> `Oil` | Low -- Oil is installed |
| 1b | `alpha.lua` | 46 | `SessionRestore` -> `lua require("persistence").load()` | Low -- persistence.nvim is installed |
| 2 | `init.lua` | 540-542 | Add `prettier`, `black`, `isort`, `eslint_d`, `pylint` to ensure_installed | Low -- additive only |
| 3a | `init.lua` | 398-409 | Delete `client_supports_method` function | Low -- running nvim 0.11.5 |
| 3b | `init.lua` | 417 | Replace `client_supports_method(client, ...)` with `client:supports_method(...)` | Low |
| 3c | `init.lua` | 444 | Same replacement as 3b | Low |
| 4 | `snacks.lua` | 3-4 | `lazy = true` -> `lazy = false, priority = 1000` | Low -- official usage pattern |

### Tools NOT Added to Mason (Intentionally)

- **`terraform_fmt`**: Not a Mason package. It is a subcommand of the `terraform` CLI. Must be installed via system package manager.

### Validation Steps After Implementation

1. **Alpha dashboard:** Open Neovim with no arguments, press `SPC ee` -- should open Oil. Press `SPC wr` -- should attempt session restore.
2. **Mason tools:** Run `:MasonToolsInstall` -- should install prettier, black, isort, eslint_d, pylint.
3. **0.10 shim removal:** Open any file with an LSP attached -- cursor highlight and inlay hints toggle should work without errors.
4. **Snacks/ClaudeCode:** Run `:ClaudeCode` immediately after Neovim startup -- terminal should open on the right side without errors.

### Relevant Documentation

- [snacks.nvim README - Installation](https://github.com/folke/snacks.nvim#-installation) -- shows `lazy = false, priority = 1000`
- [conform.nvim formatters](https://github.com/stevearc/conform.nvim#formatters) -- terraform_fmt documentation
- [mason-tool-installer](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) -- ensure_installed behavior
- [persistence.nvim API](https://github.com/folke/persistence.nvim) -- `require('persistence').load()` is the correct API
- [Neovim 0.11 release notes](https://neovim.io/doc/user/news-0.11.html) -- `client:supports_method()` colon syntax
