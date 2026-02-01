---
phase: remove-ai-plugins
plan: "2.1"
wave: 1
dependencies: []
must_haves:
  - ai.lua is deleted
  - No references to avante or copilot remain in any Lua file
  - Claude Code (claudecode.nvim) still works
  - nui.nvim is NOT removed (needed by noice.nvim until Phase 5)
files_touched:
  - lua/custom/plugins/ai.lua
tdd: false
---

# Plan 2.1 -- Delete AI Plugin File

## Context

`lua/custom/plugins/ai.lua` is the sole file defining the Avante, Copilot, and
all associated dependency specs (fzf-lua, mini.pick, img-clip.nvim). Research
confirmed no other Lua file references "avante" or "copilot", so deleting this
single file is the complete operation. After deletion, running `:Lazy clean`
inside Neovim will garbage-collect the orphaned plugin directories from disk.

nui.nvim is listed as an Avante dependency in this file, but it is also declared
as a dependency of noice.nvim elsewhere in the config, so Lazy will retain it
automatically. No manual intervention is needed to keep nui.nvim.

## Tasks

<task id="1" files="lua/custom/plugins/ai.lua" tdd="false">
  <action>
    Delete the file `lua/custom/plugins/ai.lua`.

    This removes the plugin specs for:
    - yetone/avante.nvim (and its build step)
    - zbirenbaum/copilot.lua
    - HakonHarnes/img-clip.nvim
    - echasnovski/mini.pick (Avante-only dep)
    - ibhagwan/fzf-lua (Avante-only dep)

    Shared dependencies (nui.nvim, treesitter, plenary, dressing, telescope,
    nvim-cmp, nvim-web-devicons) are declared by other plugin specs and will
    be retained by Lazy automatically.

    After deletion, open Neovim and run `:Lazy clean` to remove orphaned
    plugin directories from `~/.local/share/nvim/lazy/`.
  </action>
  <verify>
    # File is gone
    test ! -f lua/custom/plugins/ai.lua && echo "PASS: ai.lua deleted" || echo "FAIL: ai.lua still exists"

    # No stale references anywhere in the Lua tree
    ! grep -ri 'avante' lua/ && echo "PASS: no avante refs" || echo "FAIL: avante refs found"
    ! grep -ri 'copilot' lua/ && echo "PASS: no copilot refs" || echo "FAIL: copilot refs found"

    # nui.nvim is still referenced (by noice.nvim)
    grep -r 'nui.nvim' lua/ && echo "PASS: nui.nvim retained" || echo "FAIL: nui.nvim missing"

    # claudecode.nvim is still present
    grep -r 'claudecode' lua/ && echo "PASS: claudecode intact" || echo "FAIL: claudecode missing"

    # Config loads without errors
    nvim --headless -c 'qall' 2>&1 | grep -i error && echo "FAIL: startup errors" || echo "PASS: clean startup"
  </verify>
  <done>
    ai.lua no longer exists. grep confirms zero references to avante/copilot
    across the Lua tree. nui.nvim and claudecode.nvim remain. Neovim starts
    without errors.
  </done>
</task>
