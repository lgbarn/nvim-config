---
phase: snacks-partial-migration
plan: "5.2"
wave: 2
dependencies: ["5.1"]
must_haves:
  - Delete alpha.lua, lazygit.lua, indent-blankline.lua, noice.lua, dressing.lua
  - Net removal of 7 plugins (alpha-nvim, lazygit.nvim + plenary dep, indent-blankline.nvim, noice.nvim, nui.nvim, nvim-notify, dressing.nvim)
  - plenary.nvim is NOT removed (still used by telescope and todo-comments)
  - No orphan references to deleted plugins remain in lua/ or init.lua
files_touched:
  - lua/custom/plugins/alpha.lua
  - lua/custom/plugins/lazygit.lua
  - lua/custom/plugins/indent-blankline.lua
  - lua/custom/plugins/noice.lua
  - lua/custom/plugins/dressing.lua
tdd: false
---

# Plan 5.2 -- Delete replaced plugin files

This plan removes the five plugin files that are now superseded by snacks.nvim
modules (configured in Plan 5.1) and telescope-ui-select.nvim. This is
strictly destructive work and depends on Plan 5.1 being verified first.

Plugins removed (net -7 from plugin count):
1. `alpha.lua` -- goolord/alpha-nvim (replaced by snacks.dashboard)
2. `lazygit.lua` -- kdheepak/lazygit.nvim (replaced by snacks.lazygit)
   - Note: plenary.nvim was a dependency here but stays because telescope
     and todo-comments still use it.
3. `indent-blankline.lua` -- lukas-reineke/indent-blankline.nvim (replaced by snacks.indent)
4. `noice.lua` -- folke/noice.nvim + MunifTanjim/nui.nvim + rcarriga/nvim-notify
   (notifications replaced by snacks.notifier; cmdline UI intentionally dropped)
5. `dressing.lua` -- stevearc/dressing.nvim (vim.ui.input replaced by snacks.input;
   vim.ui.select replaced by telescope-ui-select.nvim)

## Tasks

<task id="1" files="lua/custom/plugins/alpha.lua,lua/custom/plugins/lazygit.lua,lua/custom/plugins/indent-blankline.lua,lua/custom/plugins/noice.lua,lua/custom/plugins/dressing.lua" tdd="false">
  <action>
    Delete the following five files:

    ```
    rm lua/custom/plugins/alpha.lua
    rm lua/custom/plugins/lazygit.lua
    rm lua/custom/plugins/indent-blankline.lua
    rm lua/custom/plugins/noice.lua
    rm lua/custom/plugins/dressing.lua
    ```

    Each of these plugins is now fully replaced:
    - alpha.lua -> snacks.dashboard (in snacks.lua)
    - lazygit.lua -> snacks.lazygit (in snacks.lua)
    - indent-blankline.lua -> snacks.indent (in snacks.lua)
    - noice.lua -> snacks.notifier (in snacks.lua)
    - dressing.lua -> snacks.input (in snacks.lua) + telescope-ui-select (in telescope.lua)
  </action>
  <verify>for f in alpha.lua lazygit.lua indent-blankline.lua noice.lua dressing.lua; do test ! -f /Users/lgbarn/.config/nvim/lua/custom/plugins/$f && echo "DELETED: $f" || echo "STILL EXISTS: $f"; done</verify>
  <done>All five files are deleted. `ls lua/custom/plugins/` no longer shows any of the five filenames.</done>
</task>

<task id="2" files="" tdd="false">
  <action>
    Verify no orphan references to deleted plugins remain in the configuration.

    Search the entire config tree (excluding `.git/`, `.shipyard/`, and plugin
    install directories) for these patterns:
    - `alpha-nvim` or `alpha.themes` or `goolord`
    - `kdheepak` or `lazygit.nvim` (the plugin, not the snacks module)
    - `indent-blankline` or `lukas-reineke`
    - `noice.nvim` or `MunifTanjim` or `nui.nvim` or `nvim-notify` or `rcarriga`
    - `dressing.nvim` or `stevearc/dressing`

    Any matches indicate an incomplete cleanup that must be addressed.
  </action>
  <verify>grep -r --include="*.lua" -E "(alpha-nvim|alpha\.themes|goolord|kdheepak|indent-blankline|lukas-reineke|noice\.nvim|MunifTanjim|nui\.nvim|nvim-notify|rcarriga|stevearc/dressing|dressing\.nvim)" /Users/lgbarn/.config/nvim/lua/ /Users/lgbarn/.config/nvim/init.lua 2>/dev/null; echo "exit: $?"</verify>
  <done>Zero matches from the grep (exit code line shows "exit: 1" meaning no matches). No orphan references to any of the five removed plugins or their dependencies exist in the configuration.</done>
</task>

<task id="3" files="" tdd="false">
  <action>
    Final integration verification: start Neovim headless and confirm the
    configuration loads cleanly after the deletions, and that snacks modules
    are active.

    Run:
    ```
    nvim --headless -c "lua print('notifier: ' .. tostring(Snacks.notifier ~= nil))" -c "lua print('config OK')" -c "qa!" 2>&1
    ```

    Expected: output contains "notifier: true" and "config OK" with no error
    traces. This confirms snacks.nvim modules are providing the functionality
    that the deleted plugins used to supply.
  </action>
  <verify>nvim --headless -c "lua print('notifier: ' .. tostring(Snacks.notifier ~= nil))" -c "lua print('config OK')" -c "qa!" 2>&1 | head -10</verify>
  <done>Neovim starts cleanly, reports "notifier: true" and "config OK". No errors. The migration is complete -- five plugin files removed, seven plugins eliminated from the dependency tree, all functionality preserved via snacks.nvim modules and telescope-ui-select.</done>
</task>
