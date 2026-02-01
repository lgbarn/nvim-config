---
phase: fix-foundation
plan: "1.2"
wave: 1
dependencies: []
must_haves:
  - snacks.nvim loads eagerly at startup with priority 1000
  - ClaudeCode terminal opens on first invocation without errors
files_touched:
  - lua/custom/plugins/snacks.lua
tdd: false
---

# Plan 1.2: Fix snacks.nvim Loading for ClaudeCode Terminal

Single fix to snacks.nvim lazy loading configuration. This is in its own plan because
it is a separate concern (plugin loading strategy) from the init.lua/alpha.lua fixes
in Plan 1.1, and can be implemented and verified independently.

---

<task id="1" files="lua/custom/plugins/snacks.lua" tdd="false">
  <action>
  Fix snacks.nvim loading in `lua/custom/plugins/snacks.lua` by changing from lazy
  on-demand loading to eager loading with high priority, matching the official
  snacks.nvim installation instructions.

  **Replace the entire file contents:**
  ```
  OLD (full file):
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

  NEW (full file):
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

  The two changes are:
  1. `lazy = true` becomes `lazy = false` -- snacks.nvim loads at startup
  2. Add `priority = 1000` -- ensures snacks loads before other plugins

  This fixes the lazy-loading deadlock where ClaudeCode could not find
  `Snacks.terminal` because the `Snacks` global was not yet created.
  </action>
  <verify>grep -q "lazy = false" lua/custom/plugins/snacks.lua && echo "LAZY_FALSE_OK" || echo "LAZY_WRONG"; grep -q "priority = 1000" lua/custom/plugins/snacks.lua && echo "PRIORITY_OK" || echo "PRIORITY_MISSING"; grep -c "lazy = true" lua/custom/plugins/snacks.lua | grep -q "^0$" && echo "NO_LAZY_TRUE" || echo "LAZY_TRUE_REMAINS"</verify>
  <done>snacks.lua contains `lazy = false` and `priority = 1000`. No `lazy = true` remains. The `Snacks` global will be available at startup, allowing ClaudeCode to detect and use `Snacks.terminal` on first invocation.</done>
</task>
