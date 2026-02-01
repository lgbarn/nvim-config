# Phase 6 Research: Code Cleanup and Optimization

> Comprehensive audit of the Neovim configuration at `/Users/lgbarn/.config/nvim`
> prior to final cleanup. All findings are based on file-by-file analysis.

---

## Table of Contents

1. [Kickstart Header and Template Cruft](#1-kickstart-header-and-template-cruft)
2. [Global Function Definitions](#2-global-function-definitions)
3. [Dead Code, Stale Comments, and Commented-Out Blocks](#3-dead-code-stale-comments-and-commented-out-blocks)
4. [Stale Plugin References](#4-stale-plugin-references)
5. [Oil.nvim OCaml Folder Skip](#5-oilnvim-ocaml-folder-skip)
6. [Linting Triggers](#6-linting-triggers)
7. [Formatting Timeout](#7-formatting-timeout)
8. [Telescope Sensitive File Exclusions](#8-telescope-sensitive-file-exclusions)
9. [VeryLazy Plugin Loading Audit](#9-verylazy-plugin-loading-audit)
10. [SPEC.md Update Requirements](#10-specmd-update-requirements)
11. [Additional Technical Debt](#11-additional-technical-debt)
12. [Recommended Approach](#12-recommended-approach)
13. [Risk Assessment](#13-risk-assessment)

---

## 1. Kickstart Header and Template Cruft

### Header Block (lines 1-85 of init.lua)

The Kickstart ASCII art header and tutorial text spans **lines 1 through 85** of `/Users/lgbarn/.config/nvim/init.lua`. This is a single multi-line comment block (`--[[ ... --]]`) that includes:

- ASCII art of a computer monitor
- "What is Kickstart?" explanation
- "Kickstart Guide" tutorial text
- Links to Lua learning resources
- TJ's farewell message

**Action:** Remove lines 1-85 entirely. Line 86 is blank; line 87 begins the actual configuration (`-- Set <space> as the leader key`).

### Tutorial Comments Throughout init.lua

The following Kickstart tutorial comments remain scattered through init.lua and should be evaluated for cleanup:

| Line(s) | Content | Recommendation |
|----------|---------|----------------|
| 88-89 | `-- See ':help mapleader'` / `NOTE: Must happen before plugins...` | **Keep** - useful operational note |
| 93 | `-- Set to true if you have a Nerd Font...` | **Remove** - Nerd Font is a hard requirement per SPEC |
| 96-99 | `-- [[ Setting options ]]` / `See ':help vim.o'` / `NOTE: You can change...` / `For more options...` | **Remove** tutorial scaffolding |
| 101 | `-- Make line numbers default` | **Keep** - concise |
| 103-104 | `-- You can also add relative line numbers...` / `Experiment for yourself...` | **Remove** - tutorial tone |
| 107 | `-- Enable mouse mode, can be useful for resizing splits for example!` | **Simplify** to `-- Enable mouse mode` |
| 110 | `-- Don't show the mode, since it's already in the status line` | **Keep** - explains rationale |
| 113-116 | Multi-line clipboard comment with `Remove this option if...` / `See ':help clipboard'` | **Simplify** to one line |
| 127 | `-- Case-insensitive searching UNLESS \C or...` | **Keep** - useful |
| 141-148 | Multi-line comment about `listchars` explaining `vim.opt` vs `vim.o` | **Remove** - tutorial explanation |
| 166-167 | `-- [[ Basic Keymaps ]]` / `See ':help vim.keymap.set()'` | **Simplify** - remove help reference |
| 190-194 | Commented-out arrow key disabling block (TIP) | **Remove** entirely |
| 196 | `-- NOTE: Split navigation is handled by tmux.nvim plugin (lua/custom/plugins/tmux.lua)` | **Remove** - tmux.nvim was deleted in a prior phase; this is **stale** |
| 198-202 | Commented-out `C-S-hjkl` window movement keymaps | **Remove** entirely |
| 204-205 | `-- [[ Basic Autocommands ]]` / `See ':help lua-guide-autocommands'` | **Simplify** |
| 208-209 | `-- Try it with 'yap' in normal mode` / `See ':help vim.hl.on_yank()'` | **Remove** tutorial hint |
| 218-219 | `-- [[ Install lazy.nvim ]]` / `See ':help lazy.nvim.txt'...` | **Simplify** |
| 233-243 | Multi-line lazy.nvim tutorial comment block (`:Lazy`, `?`, `:Lazy update`, `NOTE: Here is where you install your plugins`) | **Remove** most of this |
| 245 | `-- NOTE: Plugins can be added with a link...` | **Remove** |
| 248-264 | Large tutorial comment block about plugin tables, `opts = {}`, `config = function()`, gitsigns example | **Remove** entirely |
| 270-282 | Tutorial about lazy loading, events, `VimEnter`, `which-key` example | **Remove** entirely |
| 284-289 | Tutorial about plugin dependencies | **Remove** entirely |
| 319-342 | Large "What is LSP?" tutorial comment block inside lspconfig config | **Remove** entirely |
| 344-347 | Multi-line comment about `LspAttach` behavior | **Simplify** to one line |
| 351-355 | Tutorial about Lua helper functions | **Remove** |
| 559-573 | Kickstart plugin requires block with commented-out plugins | See Section 4 below |
| 575-583 | Tutorial about `{ import = 'custom.plugins' }` | **Remove** tutorial comments, keep the import |

### Augroup Names Still Using "kickstart-" Prefix

Four augroups in init.lua still use the `kickstart-` prefix:

| Line | Augroup Name | Recommendation |
|------|-------------|----------------|
| 212 | `kickstart-highlight-yank` | Rename to `config-highlight-yank` |
| 349 | `kickstart-lsp-attach` | Rename to `config-lsp-attach` |
| 405 | `kickstart-lsp-highlight` | Rename to `config-lsp-highlight` |
| 419 | `kickstart-lsp-detach` | Rename to `config-lsp-detach` |

Note: Line 422 references `'kickstart-lsp-highlight'` as a string in `nvim_clear_autocmds` -- this must also be updated to match.

---

## 2. Global Function Definitions

### Found: `_G.CustomOilBar` in oil.lua

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`, line 6

```lua
_G.CustomOilBar = function()
  local path = vim.fn.expand '%'
  path = path:gsub('oil://', '')
  return '  ' .. vim.fn.fnamemodify(path, ':.')
end
```

This is referenced on line 23 via `winbar = '%{v:lua.CustomOilBar()}'`.

**Fix approach:** Move the function to a module-local scope. The `v:lua` mechanism requires the function to be accessible globally via `v:lua.`, but there are two approaches:

1. **Keep `_G.` but namespace it** -- e.g., `_G._oil_winbar` (still global but less polluting)
2. **Use a proper module pattern** -- create a small module and reference it via `v:lua.require('...').fn()`

The cleanest approach for Neovim winbar integration:

```lua
-- At module level (outside the config function)
local M = {}
M.oil_bar = function()
  local path = vim.fn.expand '%'
  path = path:gsub('oil://', '')
  return '  ' .. vim.fn.fnamemodify(path, ':.')
end
-- Make accessible to v:lua
_G._oil_winbar = M.oil_bar
```

Or simpler, just use a local and assign to `_G` with a namespaced key:

```lua
local function oil_winbar()
  local path = vim.fn.expand '%'
  path = path:gsub('oil://', '')
  return '  ' .. vim.fn.fnamemodify(path, ':.')
end
_G._oil_winbar = oil_winbar
```

Then update the winbar reference: `winbar = '%{v:lua._oil_winbar()}'`

**Note:** `v:lua` only works with global functions or functions returned by `require()`. The `_G.` assignment is technically necessary for winbar. The improvement is about not using the bare name `CustomOilBar` in the global namespace. A prefixed name like `_oil_winbar` signals it is internal.

### No Other `_G.` Definitions Found

The grep for `_G.` across all `.lua` files returned only the one instance in oil.lua.

---

## 3. Dead Code, Stale Comments, and Commented-Out Blocks

### Commented-Out Code Blocks in init.lua

| Lines | Content | Action |
|-------|---------|--------|
| 190-194 | Arrow key disabling (TIP block) | **Remove** - decided not to use |
| 198-202 | `C-S-hjkl` window movement keymaps | **Remove** - not used |
| 553 | `-- require('mini.surround').setup()` | **Remove** - mini.surround not in use |
| 569-573 | Commented-out kickstart plugin requires (`indent_line`, `lint`, `autopairs`, `neo-tree`, `gitsigns`) | **Remove** - all handled by custom plugins or deleted |

### Commented-Out Code in debug.lua

| Lines | Content | Action |
|-------|---------|--------|
| 122-131 | Breakpoint icon customization block | **Remove** - decided not to use |

### Scaffolding Marker Comments in telescope.lua

| Line | Comment | Action |
|------|---------|--------|
| 9 | `-- Add this line` (after frecency dependency) | **Remove** |
| 36 | `-- Add this line` (after frecency extension load) | **Remove** |
| 42 | `-- Modified this line` | **Remove** |
| 43 | `-- Added this for old functionality` | **Remove** |

### Stale Comment in init.lua

| Line | Content | Issue |
|------|---------|-------|
| 196 | `-- NOTE: Split navigation is handled by tmux.nvim plugin (lua/custom/plugins/tmux.lua)` | **tmux.nvim was removed in Phase 2.** This comment is stale and incorrect. Remove it. |

### Stale Comment in precommit.lua

| Line | Content | Issue |
|------|---------|-------|
| 1 | `-- lua/plugins/precommit.lua` | Path in comment is wrong; actual path is `lua/custom/plugins/precommit.lua`. Fix or remove. |

---

## 4. Stale Plugin References

### In init.lua (lines 559-573)

```lua
-- The following comments only work if you have downloaded the kickstart repo...
--
-- NOTE: Next step on your Neovim journey...
--
require 'kickstart.plugins.debug',
-- require 'kickstart.plugins.indent_line',
-- require 'kickstart.plugins.lint',
-- require 'kickstart.plugins.autopairs',
-- require 'kickstart.plugins.neo-tree',
-- require 'kickstart.plugins.gitsigns',
```

**Analysis:**
- `require 'kickstart.plugins.debug'` -- **Active and valid.** The file exists at `lua/kickstart/plugins/debug.lua`.
- All five commented-out requires -- **Stale.** These reference kickstart plugin files that do not exist. `indent_line`, `lint`, `autopairs`, `neo-tree`, and `gitsigns` are all handled by custom plugin files. **Remove all commented-out lines and the surrounding tutorial comments.**

### In SPEC.md

The SPEC.md references several plugins and files that no longer exist:

| Reference | Status |
|-----------|--------|
| `ai.lua` (Avante + Copilot) | **Deleted in Phase 2** |
| `alpha.lua` (Dashboard) | **Deleted -- replaced by snacks.nvim dashboard** |
| `dressing.lua` (UI enhancements) | **Deleted -- replaced by snacks.nvim input** |
| `indent-blankline.lua` | **Deleted -- replaced by snacks.nvim indent** |
| `lazygit.lua` | **Deleted -- replaced by snacks.nvim lazygit** |
| `noice.lua` | **Deleted -- replaced by snacks.nvim notifier** |
| `nvim-cmp.lua` | **Deleted -- replaced by blink-cmp.lua** |
| 29 plugin files listed | **Actually 23 files exist** |
| ~55 plugins claimed | **Needs recount** |
| avante.nvim, copilot.lua listed | **Removed in Phase 2** |
| nvim-cmp ecosystem (6 plugins) | **Replaced by blink.cmp** |

### alpha.lua File

The git status shows `lua/custom/plugins/alpha.lua` as modified, but the file does not exist on disk. This is likely a staged deletion that has not been committed, or it was deleted in a prior phase. The git status `M lua/custom/plugins/alpha.lua` in the working tree confirms it was modified (the snacks.lua dashboard replaced it). **No action needed** -- this was handled in a prior phase.

### kickstart/health.lua

**File:** `/Users/lgbarn/.config/nvim/lua/kickstart/health.lua`

This health check file still references `kickstart.nvim` in its output (line 38). It is functional and useful (checks Neovim version and external tools), but should be:

1. Either renamed/moved out of the `kickstart/` directory
2. Or updated to remove the "kickstart.nvim" branding

---

## 5. Oil.nvim OCaml Folder Skip

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`, lines 27-30

```lua
is_always_hidden = function(name, _)
  local folder_skip = { 'dev-tools.locks', 'dune.lock', '_build' }
  return vim.tbl_contains(folder_skip, name)
end,
```

These three entries are OCaml/Dune-specific:
- `dev-tools.locks` -- OCaml dev tools lock directory
- `dune.lock` -- Dune build system lock directory
- `_build` -- Dune build output directory

**Per the SPEC, there is no OCaml in the workflow.** The user works with Terraform, Python, Bash, Lua, and occasional JS/TS.

**Recommendation:** Replace with entries relevant to the actual workflow, or remove the `is_always_hidden` callback entirely if no hiding is needed. Potentially useful replacements:

| Entry | Purpose |
|-------|---------|
| `.terraform` | Terraform provider cache (large, not useful to browse) |
| `node_modules` | JS/TS dependencies |
| `__pycache__` | Python bytecode cache |
| `.git` | Git internals (already hidden by `show_hidden = true` with common sense) |

Note: `.git` is already hidden by oil.nvim by default. The `show_hidden = true` setting shows dotfiles but `.git` remains hidden unless explicitly shown.

---

## 6. Linting Triggers

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`, line 18

```lua
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
```

**Issue:** `BufEnter` fires every time you switch buffers, including when navigating with Telescope, opening splits, or switching tabs. This causes unnecessary linting runs that can produce brief flickers and consume CPU.

**Recommendation:** Remove `BufEnter`, keeping only `BufWritePost` and `InsertLeave`:

```lua
vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
```

This still provides:
- Lint after saving (the primary trigger)
- Lint after leaving insert mode (catches in-progress edits)
- Manual lint via `<leader>l` keymap (for on-demand use)

The `BufReadPre`/`BufNewFile` event on the plugin spec (line 3) already ensures the plugin loads when a file is opened, so linting will run on the first `InsertLeave` or `BufWritePost` naturally.

---

## 7. Formatting Timeout

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`

Current timeout is `1000` ms (1 second) in two places:

| Line | Context | Current | Target |
|------|---------|---------|--------|
| 29 | `format_on_save.timeout_ms` | 1000 | 2000 |
| 37 | `conform.format { ... timeout_ms }` (manual keymap) | 1000 | 2000 |

**Rationale for increasing to 2000ms:**
- Terraform files in large modules can be slow to format with `terraform_fmt`
- Python formatting with `isort` + `black` (sequential) can exceed 1s on large files
- `prettier` on large YAML/JSON files can be slow
- 2000ms is still a reasonable cap that prevents indefinite hangs

**Both locations must be updated** to stay consistent.

---

## 8. Telescope Sensitive File Exclusions

**Current state:** No `file_ignore_patterns` are configured in telescope.lua.

The `defaults` table in telescope.lua (line 16) currently only has `path_display` and `mappings`. Adding `file_ignore_patterns` would prevent accidentally opening or displaying sensitive files.

**Recommended patterns:**

```lua
file_ignore_patterns = {
  '%.env$',           -- Environment variables / secrets
  '%.env%.',          -- .env.local, .env.production, etc.
  '%.tfstate$',       -- Terraform state (contains secrets)
  '%.tfstate%.',      -- .tfstate.backup, etc.
  '%.pem$',           -- SSL/TLS private keys
  '%.key$',           -- Private keys
  '%.p12$',           -- PKCS12 certificates
  '%.pfx$',           -- PKCS12 certificates
  'credentials%.json', -- Service account credentials
  '%.tfvars$',        -- Terraform variables (may contain secrets)
},
```

**Important notes:**
- These are Lua patterns, not globs. `%.` escapes the dot.
- `$` anchors to end of string.
- This does NOT affect `live_grep` / `grep_string` by default -- those use `rg` which respects `.gitignore`. However, `find_files` will respect these patterns.
- `.tfvars` inclusion is debatable -- some teams version-control non-secret tfvars. Consider omitting if your workflow requires browsing them.
- The frecency extension also respects `file_ignore_patterns` by default.

**Minimal set (high confidence, no false positives):**

```lua
file_ignore_patterns = {
  '%.env$',
  '%.env%.',
  '%.tfstate$',
  '%.tfstate%.',
  '%.pem$',
  '%.key$',
},
```

---

## 9. VeryLazy Plugin Loading Audit

### Current Loading Strategy Overview

| Plugin File | Loading Strategy | Notes |
|-------------|-----------------|-------|
| `init.lua` (plenary) | Immediate | Dependency of many plugins |
| `alpha.lua` | **Deleted** | Replaced by snacks dashboard |
| `auto-session.lua` | `event = 'BufReadPre'` | Good |
| `autopairs.lua` | `event = 'InsertEnter'` | Good -- minimal |
| `blink-cmp.lua` | Implicit (via dependency) | Loaded by lspconfig |
| `bufferline.lua` | Immediate (no event/keys/cmd) | **Could use `event = 'VeryLazy'`** |
| `claudecode.lua` | `cmd` + `keys` | Good -- fully lazy |
| `colorscheme.lua` | `priority = 1000` | Correct -- must load early |
| `comment.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `flash.lua` | `event = 'VeryLazy'` + `keys` | Good |
| `formatting.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `gitsigns.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `grug-far.lua` | `cmd` + `keys` | Good -- fully lazy |
| `linting.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `lualine.lua` | Immediate (no event) | **Could use `event = 'VeryLazy'`** but may cause UI flash |
| `oil.lua` | Immediate (no event) | Acceptable -- file explorer should be ready |
| `precommit.lua` | `cmd` + `keys` | Good -- fully lazy |
| `snacks.lua` | `priority = 1000, lazy = false` | **Concern** -- see below |
| `telescope.lua` | Implicit (loaded by keymaps in other plugins) | Loaded on first use |
| `todo-comments.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `treesitter.lua` | `event = 'BufReadPre', 'BufNewFile'` | Good |
| `trouble.lua` | `cmd` + `keys` | Good -- fully lazy |
| `vim-maximizer.lua` | `keys` | Good -- fully lazy |
| `which-key.lua` | `event = 'VeryLazy'` | Good |

### Plugins Currently Using VeryLazy

Only **2 plugins** use `event = 'VeryLazy'`:
- `which-key.lua`
- `flash.lua`

### Optimization Opportunities

| Plugin | Current | Suggested | Impact |
|--------|---------|-----------|--------|
| `bufferline.lua` | Immediate | `event = 'VeryLazy'` | Low risk; tabs render after startup |
| `lualine.lua` | Immediate | `event = 'VeryLazy'` | Medium risk; brief statusline flash on startup |
| `snacks.lua` | `priority = 1000, lazy = false` | See below | Complex |

### snacks.nvim Loading Analysis

snacks.nvim is currently set to `priority = 1000, lazy = false`. This is because it provides:
1. **Dashboard** -- must render on startup (when no files are opened)
2. **Lazygit** -- lazy-loaded via keys
3. **Terminal** -- lazy-loaded via dependency
4. **Indent guides** -- needed when files open
5. **Input** -- needed for `vim.ui.input`
6. **Notifier** -- needed for notifications

The `lazy = false` is correct because the dashboard must render immediately on startup. The `priority = 1000` ensures it loads before other plugins that might trigger notifications. **No change recommended** for snacks.nvim.

### Staggering Recommendation

Moving `bufferline` to `VeryLazy` is the safest optimization. Moving `lualine` is riskier because users will see a brief period without a statusline on startup. The actual startup time savings would be minimal (likely <5ms per plugin), so the risk/reward ratio is low.

**Verdict:** The current loading strategy is already well-optimized. The only safe change is adding `event = 'VeryLazy'` to `bufferline.lua`.

---

## 10. SPEC.md Update Requirements

The SPEC.md at `/Users/lgbarn/.config/nvim/SPEC.md` is significantly outdated. Here is a comprehensive list of required updates:

### Directory Structure (lines 89-129)

| Issue | Details |
|-------|---------|
| Line 91 | `init.lua` line count says "~627 lines" -- will change after header removal |
| Line 96 | Says "29 individual plugin configs" -- actually **22** (23 files minus init.lua) |
| Line 98 | Lists `ai.lua` -- **deleted in Phase 2** |
| Line 99 | Lists `alpha.lua` -- **deleted, replaced by snacks.nvim dashboard** |
| Line 112 | Lists `indent-blankline.lua` -- **deleted, replaced by snacks.nvim indent** |
| Line 113 | Lists `lazygit.lua` -- **deleted, replaced by snacks.nvim lazygit** |
| Line 115 | Lists `noice.lua` -- **deleted, replaced by snacks.nvim notifier** |
| Line 116 | Lists `nvim-cmp.lua` -- **deleted, replaced by blink-cmp.lua** |
| Missing | `blink-cmp.lua` not listed |
| Line 111 | Lists `dressing.lua` -- **deleted, replaced by snacks.nvim input** |

### Philosophy Section (lines 42-47)

| Issue | Details |
|-------|---------|
| Line 43 | "AI-First Development: Claude Code for architecture; Copilot for inline completions" -- **Copilot removed.** Should say "Claude Code for architecture and complex tasks" only |

### Plugin Ecosystem (lines 162-264)

| Issue | Details |
|-------|---------|
| Line 163 | "~55 plugins" -- needs recount |
| Lines 181-189 | Lists nvim-cmp ecosystem (7 plugins) -- **replaced by blink.cmp** |
| Lines 219-222 | Lists avante.nvim and copilot.lua under AI Assistants -- **both removed** |
| Lines 238-239 | Lists noice.nvim and dressing.nvim under UI Enhancements -- **both removed** |
| Lines 240 | Lists indent-blankline.nvim -- **removed** |
| Lines 261 | Lists persistence.nvim under Utilities -- keep, but rename entry as `auto-session.lua` uses it |
| Missing | blink.cmp not listed anywhere |
| Missing | snacks.nvim dashboard, indent, input, lazygit, notifier capabilities not listed |

### AI Integration Section (lines 267-303)

| Issue | Details |
|-------|---------|
| Lines 271-286 | Entire diagram shows Claude Code + Copilot + Avante -- **Copilot and Avante removed** |
| Update | Should show Claude Code as the only AI integration |

### LSP Section (lines 319-370)

| Issue | Details |
|-------|---------|
| Lines 328-336 | Lists servers as "Available (commented, enable as needed)" including clangd, gopls, etc. -- **All are now enabled** in init.lua |
| Line 348 | "Format on save (sync, 1s timeout)" -- will change to 2s |
| Line 360 | "Triggers: BufEnter, BufWritePost, InsertLeave" -- BufEnter will be removed |
| Lines 364-370 | Treesitter says "10 parsers" -- **actually 20 parsers** now |

### Session Management (lines 744-772)

| Issue | Details |
|-------|---------|
| Line 748 | Says "persistence.nvim" -- correct, but file is named `auto-session.lua` which is confusing. Consider noting this. |

### Known Concerns (lines 776-818)

| Issue | Details |
|-------|---------|
| Lines 780-784 | AI plugin conflict section mentions Copilot and Avante -- **both removed** |

### Cleanup Log (lines 821-836)

| Issue | Details |
|-------|---------|
| Missing | Phase 2 changes (Avante/Copilot removal, snacks.nvim consolidation, nvim-cmp to blink.cmp migration) |
| Missing | Phase 3-5 changes |

---

## 11. Additional Technical Debt

### 11.1 `auto-session.lua` Filename Mismatch

The file is named `auto-session.lua` but contains `persistence.nvim` configuration. This is confusing. Consider renaming to `persistence.lua` for consistency. (Low priority -- cosmetic.)

### 11.2 `guess-indent.nvim` in init.lua Without Lazy Loading

Line 246 of init.lua:
```lua
'NMAC427/guess-indent.nvim',
```

This plugin is loaded immediately with no `opts`, `event`, or `config`. Without `opts = {}`, `setup()` is never called. This means the plugin is loaded but **may not be active**. Should add `opts = {}` to trigger setup, and consider adding `event = 'BufReadPre'` for lazy loading.

### 11.3 `mini.nvim` Has Commented-Out `mini.surround`

Line 553 of init.lua:
```lua
-- require('mini.surround').setup()
```

If mini.surround is not needed, remove the comment. The `mini.nvim` plugin is loaded regardless (for `mini.ai`), so this is just dead comment.

### 11.4 `kickstart/` Directory Still Exists

The `lua/kickstart/` directory contains:
- `health.lua` -- useful health check, but branded as "kickstart.nvim"
- `plugins/debug.lua` -- active debug configuration

**Options:**
1. Move `debug.lua` to `lua/custom/plugins/debug.lua` and update the require in init.lua
2. Move `health.lua` to `lua/custom/health.lua` (Neovim discovers health modules by namespace)
3. Delete the `kickstart/` directory entirely after migration

This would fully decouple from the kickstart template structure.

### 11.5 Treesitter Parser Count Mismatch

SPEC.md says 10 parsers; the actual `ensure_installed` in treesitter.lua lists **20 parsers**:
```
bash, css, dockerfile, go, hcl, html, javascript, json, lua,
markdown, markdown_inline, python, query, rust, terraform, toml,
tsx, typescript, vim, vimdoc, yaml
```

### 11.6 `comment.lua` May Have Redundancy

`comment.lua` loads both `ts-comments.nvim` and `Comment.nvim`. Since Neovim 0.10+, native commenting is built-in via `gcc`/`gc`. Consider whether both plugins are still necessary, or if `ts-comments.nvim` alone (which enhances the native commenting) is sufficient. This is a **low-priority investigation** for a future phase.

### 11.7 `precommit.lua` Uses Emoji in Notification

Line 40 of precommit.lua contains an emoji in the warning message. This is functional but inconsistent with the project's style preference (no emojis). Low priority.

---

## 12. Recommended Approach

### Execution Order

The changes should be applied in this order to minimize risk:

1. **Remove Kickstart header** (init.lua lines 1-85) -- pure deletion, no functional impact
2. **Remove stale comments and commented-out code** (init.lua, telescope.lua, debug.lua) -- pure cleanup
3. **Rename augroups** from `kickstart-*` to `config-*` -- low risk, cosmetic
4. **Fix `_G.CustomOilBar`** -- rename to `_G._oil_winbar` with local function
5. **Remove OCaml folder skip** in oil.lua -- replace with relevant entries or remove
6. **Remove `BufEnter` from linting triggers** -- behavioral change, low risk
7. **Increase formatting timeout** to 2000ms -- behavioral change, low risk
8. **Add Telescope `file_ignore_patterns`** -- additive change, no risk
9. **Optimize bufferline lazy loading** -- add `event = 'VeryLazy'`
10. **Update SPEC.md** -- documentation, do last after all code changes

### What NOT to Change in This Phase

- Do not move `debug.lua` out of `kickstart/plugins/` -- this is a larger structural change
- Do not rename `auto-session.lua` -- cosmetic, save for a future phase
- Do not remove `Comment.nvim` vs native commenting -- needs investigation
- Do not change `snacks.nvim` loading strategy -- already correct

---

## 13. Risk Assessment

| Change | Risk | Mitigation |
|--------|------|------------|
| Remove header (lines 1-85) | None | Pure comment removal |
| Remove stale comments | None | Pure comment removal |
| Rename augroups | Low | Must update ALL references (5 total). Test with `:autocmd` to verify groups exist |
| Fix `_G.CustomOilBar` | Low | Test oil.nvim winbar still displays path after change |
| Remove OCaml folder skip | None | No OCaml files in workflow |
| Remove `BufEnter` from lint | Low | Linting still triggers on save and insert leave. Manual trigger via `<leader>l` available |
| Increase format timeout | None | Only affects maximum wait time, not normal operation |
| Add Telescope ignore patterns | Low | Verify patterns do not accidentally exclude wanted files. `%.key$` could match files like `api-key.txt` -- but the `$` anchor means it only matches files ending in `.key` |
| Bufferline VeryLazy | Low | Brief moment without tab bar on startup. Acceptable tradeoff |
| SPEC.md update | None | Documentation only |

### Testing Checklist

After all changes:

1. `nvim` with no args -- dashboard should render correctly
2. `nvim somefile.lua` -- all plugins should load, no errors
3. Open oil.nvim (`-`) -- winbar should still show current path
4. Save a Python file -- formatting should work within 2s
5. Save a JS file -- linting should trigger
6. `<leader>ff` -- Telescope should work, `.env` files should be excluded
7. `:checkhealth` -- no errors
8. `:Lazy profile` -- verify startup time is acceptable

---

## Relevant Documentation

- [conform.nvim format_on_save options](https://github.com/stevearc/conform.nvim#setup)
- [nvim-lint configuration](https://github.com/mfussenegger/nvim-lint#usage)
- [Telescope file_ignore_patterns](https://github.com/nvim-telescope/telescope.nvim#defaults)
- [oil.nvim configuration](https://github.com/stevearc/oil.nvim#options)
- [lazy.nvim loading strategies](https://lazy.folke.io/spec#spec-loading)
- [v:lua function reference](https://neovim.io/doc/user/eval.html#v:lua)
