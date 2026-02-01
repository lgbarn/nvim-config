# Phase 5 Research: Snacks.nvim Partial Migration

**Date**: 2026-02-01
**Phase**: 5 of 6
**Estimated Complexity**: Medium-High
**Dependencies**: Phase 2 complete (AI plugins removed; nui.nvim only used by noice.nvim)

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Module-by-Module Migration Analysis](#2-module-by-module-migration-analysis)
3. [Recommended Approach](#3-recommended-approach)
4. [Potential Risks and Mitigations](#4-potential-risks-and-mitigations)
5. [Dependency Cleanup](#5-dependency-cleanup)
6. [Loading Strategy](#6-loading-strategy)
7. [ClaudeCode Terminal Compatibility](#7-claudecode-terminal-compatibility)
8. [Implementation Considerations](#8-implementation-considerations)
9. [Relevant Documentation Links](#9-relevant-documentation-links)

---

## 1. Executive Summary

This phase replaces 5 standalone plugins (alpha-nvim, lazygit.nvim, indent-blankline.nvim,
noice.nvim, dressing.nvim) and 2 transitive dependencies (nui.nvim, nvim-notify) with
modules already bundled in snacks.nvim. The net result is **-7 plugins, +0 plugins**, with
all UI consolidated under a single maintained package by folke (the same author as noice.nvim,
lazy.nvim, and persistence.nvim).

snacks.nvim is already in the config at `lazy = false, priority = 1000` and provides
terminal support for claudecode.nvim. The expansion adds 5 new module configurations to the
existing `opts` table.

**Key finding**: Removing noice.nvim means losing its cmdline UI replacement and message
routing features. snacks.notifier only replaces the `vim.notify` portion. This is an
acceptable tradeoff because the current noice.nvim config uses default `opts = {}` with no
custom cmdline or message routing -- the user is not relying on these features. Neovim's
native cmdline will be used instead, and fidget.nvim (already installed) handles LSP progress.

---

## 2. Module-by-Module Migration Analysis

### 2.1 Dashboard: alpha-nvim -> snacks.dashboard

| Aspect | alpha-nvim (current) | snacks.dashboard |
|--------|---------------------|------------------|
| Config style | Imperative (Lua function calls) | Declarative (opts table) |
| Header | `dashboard.section.header.val = {...}` | `preset.header = [[...]]` (multiline string) |
| Buttons/Keys | `dashboard.button(key, label, action)` | `preset.keys` table or `sections` with items |
| Session restore | Direct persistence.nvim call | Built-in `session` section (auto-detects persistence.nvim) |
| Custom logic | Full Lua in `config = function()` | `enabled` functions, custom sections |
| Startup info | Not shown | Built-in `startup` section shows load time |

**Migration path for the header**:

The current alpha.lua dynamically generates a greeting using `dscl` (macOS-specific) to get
the user's first name. snacks.dashboard `preset.header` accepts a string, not a function.
Two options:

- **Option A**: Use a static header string (drop the dynamic greeting). Simplest approach.
- **Option B**: Use a custom `sections` entry with a function that generates the header
  dynamically. snacks.dashboard sections accept `text` as a function.

Recommendation: **Option B** -- preserve the personalized greeting. The `get_first_name()`
function can be called at config time (it runs once at startup, same as alpha-nvim does).
The header can be built as a string and passed to `preset.header`.

**Migration path for buttons**:

Current alpha buttons and their snacks equivalents:

| alpha-nvim button | key | snacks.dashboard equivalent |
|-------------------|-----|-----------------------------|
| New File | `e` | `{ icon = " ", key = "e", desc = "New File", action = ":ene" }` |
| Open file explorer | `SPC ee` | Not a single-key shortcut; remap to single key like `o` or use action `":Oil"` |
| Find File | `SPC ff` | `{ icon = "󰱼 ", key = "f", desc = "Find File", action = ":Telescope find_files" }` |
| Find Word | `SPC fs` | `{ icon = " ", key = "g", desc = "Find Word", action = ":Telescope live_grep" }` |
| Restore Session | `SPC wr` | `{ icon = "󰁯 ", key = "s", desc = "Restore Session", action = ':lua require("persistence").load()' }` |
| Quit | `q` | `{ icon = " ", key = "q", desc = "Quit", action = ":qa" }` |

**Important**: snacks.dashboard `preset.keys` expects single-character keys for autokeys.
Multi-key sequences like `SPC ee` are not supported as dashboard shortcut keys. The buttons
need remapping to single characters that only apply within the dashboard context. This is
standard practice -- dashboard keys are not global keymaps.

**snacks.dashboard config structure**:

```lua
dashboard = {
  preset = {
    header = [[... ASCII art ...]],
    keys = {
      { icon = " ", key = "e", desc = "New File", action = ":ene" },
      { icon = " ", key = "o", desc = "File Explorer", action = ":Oil" },
      { icon = "󰱼 ", key = "f", desc = "Find File", action = ":Telescope find_files" },
      { icon = " ", key = "g", desc = "Find Word", action = ":Telescope live_grep" },
      { icon = "󰁯 ", key = "s", desc = "Restore Session", action = ':lua require("persistence").load()' },
      { icon = " ", key = "q", desc = "Quit", action = ":qa" },
    },
  },
  sections = {
    { section = "header" },
    { section = "keys", gap = 1, padding = 1 },
    { section = "startup" },
  },
}
```

---

### 2.2 Lazygit: lazygit.nvim -> snacks.lazygit

| Aspect | lazygit.nvim (current) | snacks.lazygit |
|--------|----------------------|----------------|
| Binary requirement | Yes (`lazygit` must be installed) | Yes (same requirement) |
| Theme integration | Manual | Auto-generates theme from Neovim colorscheme |
| Neovim integration | Basic (plenary.nvim dependency) | nvim-remote editor preset (edit files in current nvim) |
| Commands | `:LazyGit`, `:LazyGitCurrentFile`, etc. | `Snacks.lazygit()`, `Snacks.lazygit.log()`, `Snacks.lazygit.log_file()` |
| Dependencies | plenary.nvim | None (snacks.nvim internal) |

**Migration path**:

```lua
lazygit = {
  configure = true, -- auto-apply colorscheme theme
},
```

Keybinding migration (defined in snacks.nvim plugin spec `keys`):

```lua
keys = {
  { "<leader>lg", function() Snacks.lazygit() end, desc = "Open Lazygit" },
  { "<leader>lf", function() Snacks.lazygit.log_file() end, desc = "Lazygit file history" },
  { "<leader>ll", function() Snacks.lazygit.log() end, desc = "Lazygit log" },
},
```

**Advantage**: snacks.lazygit auto-generates a lazygit theme YAML file matching the current
Neovim colorscheme. It also sets up `nvim-remote` as the editor, so pressing `e` on a file
in lazygit opens it in the current Neovim instance rather than a nested one.

**Note**: plenary.nvim remains needed by telescope.nvim and todo-comments.nvim, so it is
NOT orphaned by this removal.

---

### 2.3 Indent Guides: indent-blankline.nvim -> snacks.indent

| Aspect | indent-blankline.nvim (current) | snacks.indent |
|--------|---------------------------------|---------------|
| Indent character | `char = '┊'` (configured) | `char = '│'` (default, configurable) |
| Scope highlighting | Supported via separate config | Built-in `scope` sub-config |
| Animation | Not available | Built-in animation (Neovim 0.10+) |
| Chunk display | Not available | Built-in `chunk` sub-config (box-style blocks) |
| Performance | Separate plugin | Integrated, single render pipeline |

**Migration path**:

```lua
indent = {
  char = '┊', -- preserve current character
  scope = {
    enabled = true,
  },
  animate = {
    enabled = true,
    style = 'out',
  },
},
```

The `┊` character is directly configurable via `indent.char`. This is a straightforward
1:1 replacement.

**Optional enhancement**: Enable `chunk` mode for block-level visualization (currently not
available with indent-blankline). This can be deferred to Phase 6 or done here as a minor
improvement.

---

### 2.4 Notifications: noice.nvim + nui.nvim + nvim-notify -> snacks.notifier

| Aspect | noice.nvim (current) | snacks.notifier |
|--------|---------------------|-----------------|
| `vim.notify` replacement | Yes (routes to nvim-notify) | Yes (direct replacement) |
| Cmdline UI replacement | Yes (fancy cmdline popup) | **No** |
| Message area replacement | Yes (routes `:messages` to views) | **No** |
| LSP progress | Yes (built-in) | **No** (use fidget.nvim) |
| History | Via `:Noice` | Via `Snacks.notifier.show_history()` |
| Dependencies | nui.nvim, nvim-notify | None |
| Notification styles | Via nvim-notify | compact, minimal, fancy |

**What is lost**:

1. **Cmdline UI**: noice.nvim replaces the bottom cmdline with a centered popup. After
   removal, Neovim reverts to the standard bottom cmdline. This is the default Neovim
   experience and is perfectly functional.

2. **Message routing**: noice.nvim can route `:messages` output to splits/popups. The
   current config uses `opts = {}` (all defaults), so no custom routing is configured.
   Loss is minimal.

3. **LSP progress in notifications**: noice.nvim shows LSP progress as notifications.
   However, `fidget.nvim` is already installed (`init.lua` line 316) and provides LSP
   progress display independently. There is **no gap** here.

**What is gained**:

1. **-3 plugins** (noice.nvim, nui.nvim, nvim-notify)
2. **Simpler notification stack** with snacks.notifier
3. **Consistent UI** -- all UI modules from the same package

**Migration path**:

```lua
notifier = {
  enabled = true,
  timeout = 3000, -- default
},
```

**Important consideration**: The `precommit.lua` plugin calls `vim.notify()` directly
(line 39). This will automatically route through snacks.notifier once configured, since
snacks.notifier overrides `vim.notify`. No changes needed in precommit.lua.

---

### 2.5 Input: dressing.nvim -> snacks.input

| Aspect | dressing.nvim (current) | snacks.input |
|--------|------------------------|--------------|
| `vim.ui.input` | Yes | Yes |
| `vim.ui.select` | Yes | **Partial** (snacks.input handles input; select may need snacks.picker or telescope) |
| Config | `event = 'VeryLazy'`, no opts | opts table |
| Dependencies | None | None |

**Important finding**: dressing.nvim provides both `vim.ui.input` AND `vim.ui.select`
overrides. snacks.input only overrides `vim.ui.input`. For `vim.ui.select`, there are
two options:

- **Telescope**: Already installed and provides `vim.ui.select` via `telescope-ui-select`
  (check if this extension is loaded).
- **snacks.picker**: Could handle `vim.ui.select` but would be a larger addition.
- **Do nothing**: Without an override, Neovim's built-in `vim.ui.select` is a basic
  numbered list in the cmdline. Functional but less polished.

Let me verify telescope-ui-select status:

The current `telescope.lua` file needs to be checked for `ui-select` extension. If it is
not loaded, the `vim.ui.select` override from dressing.nvim will be lost. This is used
by LSP code actions (`vim.lsp.buf.code_action()`) and other plugins.

**Migration path**:

```lua
input = {
  enabled = true,
},
```

**Action item**: Check `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua` for
`ui-select` extension. If not present, either add it or accept the native select behavior.

---

### 2.6 Terminal: snacks.terminal (already configured)

The terminal module is already configured for ClaudeCode:

```lua
terminal = {
  win = {
    position = 'right',
    width = 0.4,
  },
},
```

No changes needed. The existing config will remain in the expanded `opts` table. Adding
other snacks modules does not affect terminal behavior -- each module is independent.

---

## 3. Recommended Approach

### Strategy: Incremental Sub-Migrations with Individual Verification

Rather than replacing all 5 plugins at once, migrate one module at a time. After each
sub-migration, verify the replacement works before proceeding. This limits blast radius.

**Recommended order**:

| Step | Migration | Risk | Rationale |
|------|-----------|------|-----------|
| 1 | indent-blankline -> snacks.indent | Low | Simplest 1:1 replacement, visual-only |
| 2 | lazygit.nvim -> snacks.lazygit | Low | Simple replacement, gains theme integration |
| 3 | dressing.nvim -> snacks.input | Low | Minimal config, check vim.ui.select coverage |
| 4 | alpha-nvim -> snacks.dashboard | Medium | Requires porting custom header logic and buttons |
| 5 | noice.nvim -> snacks.notifier | Medium | Removes cmdline UI (acceptable), most visible change |
| 6 | Delete orphaned plugin files | Low | Final cleanup after all modules verified |

**Why this order**: Start with low-risk visual changes (indent, lazygit) that are easy to
verify. Dashboard is medium risk due to custom logic. Notifications last because removing
noice.nvim is the most visible UI change and benefits from having all other modules stable.

### Target snacks.lua Configuration

```lua
return {
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      dashboard = {
        preset = {
          header = -- dynamic header string built at config time
          keys = {
            { icon = ' ', key = 'e', desc = 'New File', action = ':ene' },
            { icon = ' ', key = 'o', desc = 'File Explorer', action = ':Oil' },
            { icon = '󰱼 ', key = 'f', desc = 'Find File', action = ':Telescope find_files' },
            { icon = ' ', key = 'g', desc = 'Find Word', action = ':Telescope live_grep' },
            { icon = '󰁯 ', key = 's', desc = 'Restore Session', action = ':lua require("persistence").load()' },
            { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
          },
        },
        sections = {
          { section = 'header' },
          { section = 'keys', gap = 1, padding = 1 },
          { section = 'startup' },
        },
      },
      indent = {
        char = '┊',
        scope = { enabled = true },
      },
      input = { enabled = true },
      lazygit = { configure = true },
      notifier = { enabled = true },
      terminal = {
        win = {
          position = 'right',
          width = 0.4,
        },
      },
    },
    keys = {
      { '<leader>lg', function() Snacks.lazygit() end, desc = 'Open Lazygit' },
      { '<leader>lf', function() Snacks.lazygit.log_file() end, desc = 'Lazygit file history' },
      { '<leader>ll', function() Snacks.lazygit.log() end, desc = 'Lazygit log' },
    },
  },
}
```

**Note**: The `keys` table here will NOT cause lazy loading because `lazy = false` is set.
The keys are registered immediately. This is intentional -- snacks.nvim is a core UI plugin
that must be available at startup.

---

## 4. Potential Risks and Mitigations

### Risk 1: Dashboard Dynamic Header

**Risk**: The `get_first_name()` function uses `io.popen` with `dscl` (macOS-specific).
Moving this into the snacks opts table requires careful placement.

**Mitigation**: Define the function at the top of snacks.lua (outside the return table) and
call it to build the header string. This runs at Lua module load time, which is equivalent
to the current alpha.lua behavior.

```lua
local function get_first_name()
  local handle = io.popen(...)
  ...
end
local header = 'Hi ' .. get_first_name() .. '!!!\n...'
```

### Risk 2: Cmdline UI Regression

**Risk**: Users accustomed to noice.nvim's popup cmdline will see the standard bottom
cmdline after migration.

**Mitigation**: The current noice.nvim config is `opts = {}` (pure defaults). This
suggests the user has not invested in customizing the cmdline experience. The standard
Neovim cmdline is functional and well-understood. If the popup cmdline is desired later,
noice.nvim can be re-added independently of snacks.notifier.

### Risk 3: vim.ui.select Coverage Gap

**Risk**: dressing.nvim provides `vim.ui.select` (used by LSP code actions). snacks.input
does NOT provide `vim.ui.select`.

**Mitigation**: Check if telescope has `ui-select` extension loaded. If not, there are
three options:
1. Add `telescope-ui-select.nvim` extension (recommended -- telescope is already installed).
2. Leave it to native Neovim `vim.ui.select` (functional but basic).
3. Use `snacks.picker` as a select provider (heavier change, not recommended for this phase).

**Confirmed**: telescope.lua does NOT have `telescope-ui-select` loaded. The telescope
config (`/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua`) only loads `fzf`
and `frecency` extensions. Adding `telescope-ui-select.nvim` is required to fill this gap.

### Risk 4: ClaudeCode Terminal Disruption

**Risk**: Expanding snacks.nvim opts might change terminal behavior or introduce conflicts.

**Mitigation**: snacks.nvim modules are independent. Adding `dashboard`, `indent`, etc.
does not modify `terminal` behavior. The `terminal` key in opts is preserved exactly as-is.
claudecode.nvim depends on `folke/snacks.nvim` (confirmed in claudecode.lua line 5) and
uses `terminal_provider = 'auto'`. The snacks terminal API (`Snacks.terminal`) is unaffected
by adding other modules.

### Risk 5: Notification Compatibility

**Risk**: Plugins that explicitly require `nvim-notify` (not just `vim.notify`) will break.

**Mitigation**: Grep confirms no plugin in the config imports or requires nvim-notify
directly. Only noice.nvim lists it as a dependency. The `vim.notify` API is the standard
interface, and snacks.notifier provides it.

### Risk 6: Lazy Loading Conflicts

**Risk**: Removing `event = 'VeryLazy'` plugins (noice, dressing) and consolidating into
`lazy = false` snacks.nvim changes the load order.

**Mitigation**: snacks.nvim is already `lazy = false` with `priority = 1000`, meaning it
loads before most other plugins. This is correct for a plugin providing core UI overrides
(`vim.notify`, `vim.ui.input`). The dashboard module needs to load at startup to display
on `VimEnter`. The current setup already satisfies all timing requirements.

---

## 5. Dependency Cleanup

### Plugins to Delete (files)

| File | Plugin | Safe to remove? | Reason |
|------|--------|-----------------|--------|
| `lua/custom/plugins/alpha.lua` | alpha-nvim | Yes | Replaced by snacks.dashboard |
| `lua/custom/plugins/lazygit.lua` | lazygit.nvim | Yes | Replaced by snacks.lazygit |
| `lua/custom/plugins/indent-blankline.lua` | indent-blankline.nvim | Yes | Replaced by snacks.indent |
| `lua/custom/plugins/noice.lua` | noice.nvim | Yes | Replaced by snacks.notifier |
| `lua/custom/plugins/dressing.lua` | dressing.nvim | Yes | Replaced by snacks.input |

### Transitive Dependencies Orphaned

| Dependency | Used by (before) | Used by (after removal) | Action |
|------------|-----------------|------------------------|--------|
| `nui.nvim` | noice.nvim | Nothing | Removed automatically by `:Lazy clean` |
| `nvim-notify` | noice.nvim | Nothing | Removed automatically by `:Lazy clean` |
| `plenary.nvim` | lazygit.nvim, telescope.nvim, todo-comments.nvim | telescope.nvim, todo-comments.nvim | **Keep** -- still has dependents |

### Post-Migration Plugin Count Change

- **Removed**: alpha-nvim, lazygit.nvim, indent-blankline.nvim, noice.nvim, dressing.nvim,
  nui.nvim, nvim-notify = **7 plugins**
- **Added**: 0 (snacks.nvim already installed)
- **Net change**: **-7 plugins**

---

## 6. Loading Strategy

snacks.nvim is already configured with the correct loading strategy:

```lua
lazy = false,
priority = 1000,
```

This means:
- **Not lazy-loaded**: Available immediately at startup.
- **High priority**: Loads before most other plugins (only lazy.nvim itself loads earlier).

This is correct and necessary because snacks.nvim now provides:
- **Dashboard**: Must render before any other VimEnter handlers.
- **vim.notify override**: Must be active before any plugin calls `vim.notify`.
- **vim.ui.input override**: Must be active before any plugin calls `vim.ui.input`.
- **Terminal**: Must be available when claudecode.nvim initializes.

No changes to the loading strategy are needed.

**Interaction with persistence.nvim auto-restore**: The current `auto-session.lua` has a
`VimEnter` autocmd that auto-restores sessions when `argc() == 0`. This may conflict with
snacks.dashboard, which also activates on `VimEnter` when no files are open. Two possible
outcomes:
1. persistence.nvim restores a session, which opens buffers, preventing the dashboard from
   showing. This is likely the current behavior with alpha-nvim too.
2. The dashboard shows briefly before persistence.nvim restores.

This needs testing during implementation. If it conflicts, the persistence.nvim VimEnter
autocmd in `auto-session.lua` may need adjustment (e.g., add a small defer, or rely on
the dashboard's session restore button instead of auto-restore).

---

## 7. ClaudeCode Terminal Compatibility

**Confirmed safe**. Analysis:

1. `claudecode.lua` declares `dependencies = { 'folke/snacks.nvim' }` (line 5).
2. It uses `terminal_provider = 'auto'` (line 28), which auto-detects snacks.terminal.
3. The snacks.nvim terminal config (`win.position = 'right', win.width = 0.4`) is preserved
   unchanged in the expanded opts table.
4. snacks.nvim modules are independent -- adding `dashboard`, `indent`, `notifier`, etc.
   does not modify the terminal module's behavior or API.
5. The `Snacks.terminal` global API used by claudecode.nvim remains available and unchanged.

**No action needed** for terminal compatibility.

---

## 8. Implementation Considerations

### 8.1 vim.ui.select Gap

The telescope.lua file must be checked for `telescope-ui-select` extension. If not present:

**Recommended**: Add telescope-ui-select as a telescope extension. This is a minimal change:

```lua
-- In telescope.lua extensions section:
require('telescope').load_extension('ui-select')
```

With dependency:
```lua
{ 'nvim-telescope/telescope-ui-select.nvim' }
```

This fills the `vim.ui.select` gap left by removing dressing.nvim and keeps the UI
consistent with telescope's styling.

### 8.2 Keybinding Audit

| Current Keybinding | Plugin | Replacement | Notes |
|-------------------|--------|-------------|-------|
| `<leader>lg` | lazygit.nvim | `Snacks.lazygit()` | Same key, different function |
| Dashboard `e` | alpha-nvim | snacks.dashboard key | Same behavior |
| Dashboard `SPC ee` | alpha-nvim | Remap to `o` in dashboard | Dashboard uses single keys |
| Dashboard `SPC ff` | alpha-nvim | Remap to `f` in dashboard | Dashboard uses single keys |
| Dashboard `SPC fs` | alpha-nvim | Remap to `g` in dashboard | Dashboard uses single keys |
| Dashboard `SPC wr` | alpha-nvim | Remap to `s` in dashboard | Dashboard uses single keys |
| Dashboard `q` | alpha-nvim | snacks.dashboard key | Same behavior |

**Note**: The dashboard single-key shortcuts (`e`, `o`, `f`, `g`, `s`, `q`) only apply
within the dashboard buffer. They do not conflict with normal-mode keybindings. The global
keybindings (`<leader>ee`, `<leader>ff`, `<leader>fs`, `<leader>wr`) remain unchanged and
continue to work everywhere.

### 8.3 Testing Strategy

Each sub-migration should be verified independently:

| Step | Test | Expected Result |
|------|------|-----------------|
| snacks.indent | Open any indented file (e.g., `init.lua`) | `┊` indent guides visible |
| snacks.lazygit | Press `<leader>lg` | Lazygit opens with Neovim colorscheme theme |
| snacks.input | `:lua vim.ui.input({prompt="Test:"}, function(v) print(v) end)` | Floating input box appears |
| snacks.dashboard | `nvim` with no arguments | Dashboard with ASCII art and working buttons |
| snacks.notifier | `:lua vim.notify("test", vim.log.levels.INFO)` | Snacks notification popup (not default) |
| ClaudeCode | `<leader>cc` | ClaudeCode terminal opens on right side, width 40% |
| vim.ui.select | Trigger code action on a diagnostic | Selection UI appears (telescope or native) |
| Orphan cleanup | `:Lazy` | No alpha, lazygit.nvim, ibl, noice, dressing, nui, nvim-notify listed |

### 8.4 Rollback Plan

If any sub-migration fails, the corresponding old plugin file can be restored from git
since it has not been deleted yet. The recommended approach:

1. Add the snacks module config first.
2. Verify it works.
3. Only then delete the old plugin file.
4. Run `:Lazy clean` to remove the old plugin's cached files.

This means both old and new plugins may coexist briefly during migration. For most modules
this is harmless (two indent guides would look odd but not crash). For notifications, having
both noice.nvim and snacks.notifier active could cause duplicate notifications -- so the
noice.nvim deletion should happen in the same step as enabling snacks.notifier.

### 8.5 persistence.nvim Interaction

The current `auto-session.lua` auto-restores sessions on VimEnter when no files are passed.
snacks.dashboard also activates when no files are passed. These may conflict.

**Resolution options**:
1. **Disable auto-restore in auto-session.lua**: Remove the VimEnter autocmd and rely on
   the dashboard's session restore button (`s` key). This gives the user control.
2. **Keep auto-restore**: The session restore loads buffers, which should prevent the
   dashboard from showing (same as current alpha-nvim behavior).
3. **Test first**: The interaction depends on load order. Since snacks.nvim loads at
   priority 1000 and persistence.nvim loads on BufReadPre, the dashboard may show first,
   then get replaced when the session restores. Test to determine actual behavior.

**Recommendation**: Test option 2 first. If the dashboard flickers, switch to option 1.

---

## 9. Relevant Documentation Links

### Primary Sources

- [snacks.nvim README](https://github.com/folke/snacks.nvim) -- Main repository with module list
- [snacks.dashboard docs](https://github.com/folke/snacks.nvim/blob/main/docs/dashboard.md) -- Dashboard configuration reference
- [snacks.lazygit docs](https://github.com/folke/snacks.nvim/blob/main/docs/lazygit.md) -- Lazygit integration
- [snacks.indent docs](https://github.com/folke/snacks.nvim/blob/main/docs/indent.md) -- Indent guides configuration
- [snacks.notifier docs](https://github.com/folke/snacks.nvim/blob/main/docs/notifier.md) -- Notification system
- [snacks.input docs](https://github.com/folke/snacks.nvim/blob/main/docs/input.md) -- Input override
- [snacks.terminal docs](https://github.com/folke/snacks.nvim/blob/main/docs/terminal.md) -- Terminal management

### Migration References

- [alpha-nvim](https://github.com/goolord/alpha-nvim) -- Current dashboard (being replaced)
- [lazygit.nvim](https://github.com/kdheepak/lazygit.nvim) -- Current lazygit wrapper (being replaced)
- [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) -- Current indent guides (being replaced)
- [noice.nvim](https://github.com/folke/noice.nvim) -- Current notification/cmdline (being replaced)
- [dressing.nvim](https://github.com/stevearc/dressing.nvim) -- Current input/select UI (being replaced)
- [telescope-ui-select.nvim](https://github.com/nvim-telescope/telescope-ui-select.nvim) -- Potential vim.ui.select provider

### Existing Config Context

- [claudecode.nvim](https://github.com/coder/claudecode.nvim) -- Depends on snacks.terminal
- [persistence.nvim](https://github.com/folke/persistence.nvim) -- Session management (dashboard interaction)
- [fidget.nvim](https://github.com/j-hui/fidget.nvim) -- LSP progress (covers gap left by noice.nvim removal)

---

## Appendix: Files Modified in This Phase

| File | Action | Purpose |
|------|--------|---------|
| `lua/custom/plugins/snacks.lua` | **Major edit** | Add dashboard, indent, input, lazygit, notifier configs + keybindings |
| `lua/custom/plugins/alpha.lua` | **Delete** | Replaced by snacks.dashboard |
| `lua/custom/plugins/lazygit.lua` | **Delete** | Replaced by snacks.lazygit |
| `lua/custom/plugins/indent-blankline.lua` | **Delete** | Replaced by snacks.indent |
| `lua/custom/plugins/noice.lua` | **Delete** | Replaced by snacks.notifier |
| `lua/custom/plugins/dressing.lua` | **Delete** | Replaced by snacks.input |
| `lua/custom/plugins/telescope.lua` | **Minor edit** (if needed) | Add ui-select extension for vim.ui.select |
