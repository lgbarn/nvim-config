---
phase: snacks-partial-migration
plan: "5.1"
wave: 1
dependencies: []
must_haves:
  - Expand snacks.lua with dashboard, indent, input, lazygit, notifier modules
  - Dashboard reproduces alpha-nvim greeting, ASCII art, and button equivalents
  - Lazygit keybinding <leader>lg preserved
  - Indent guide uses char '|' (snacks default) as replacement for ibl '┊'
  - snacks.input replaces dressing.nvim for vim.ui.input
  - snacks.notifier replaces noice/nvim-notify for vim.notify
  - Add telescope-ui-select.nvim to telescope.lua to cover vim.ui.select gap
files_touched:
  - lua/custom/plugins/snacks.lua
  - lua/custom/plugins/telescope.lua
tdd: false
---

# Plan 5.1 -- Expand snacks.nvim modules and add telescope-ui-select

This plan adds all five replacement snacks.nvim modules to the existing
snacks.lua configuration file, and fills the vim.ui.select gap left by
dressing.nvim removal by adding telescope-ui-select.nvim. After this plan,
both old and new plugins coexist -- the old ones are removed in Plan 5.2.

Key design decisions:
- **Dashboard**: Uses `get_first_name()` at module load time (top of file) to
  reproduce the dynamic greeting. Buttons use single-key shortcuts as required
  by snacks.dashboard (not multi-key leader sequences). The `action` field
  invokes the same commands as the alpha-nvim buttons.
- **Lazygit**: snacks.lazygit is enabled with `keys` binding for `<leader>lg`
  matching the current lazygit.nvim setup.
- **Indent**: snacks.indent replaces indent-blankline.nvim. The default char
  is visually similar.
- **Input**: snacks.input replaces dressing.nvim's `vim.ui.input` override.
- **Notifier**: snacks.notifier replaces noice.nvim's notification routing
  and nvim-notify. Note: noice.nvim's cmdline UI is intentionally NOT
  replaced -- the current noice config uses only defaults, and fidget.nvim
  already handles LSP progress.
- **telescope-ui-select**: Fills the `vim.ui.select` gap since snacks.input
  only covers `vim.ui.input`.

## Tasks

<task id="1" files="lua/custom/plugins/snacks.lua" tdd="false">
  <action>
    Replace the entire contents of `lua/custom/plugins/snacks.lua` with:

    ```lua
    -- Resolve the user's first name at load time for the dashboard greeting.
    local function get_first_name()
      local handle = io.popen [[dscl . -read /Users/$(whoami) RealName 2>/dev/null | tail -1 | awk '{print $1}']]
      if not handle then
        return os.getenv 'USER' or 'there'
      end
      local result = handle:read '*a'
      handle:close()
      if result == nil or result == '' then
        return os.getenv 'USER' or 'there'
      end
      return result:gsub('\n', '')
    end

    local first_name = get_first_name()

    return {
      {
        'folke/snacks.nvim',
        priority = 1000,
        lazy = false,
        keys = {
          { '<leader>lg', function() Snacks.lazygit() end, desc = 'Open lazy git' },
        },
        opts = {
          -- ── Terminal (existing) ──────────────────────────────
          terminal = {
            win = {
              position = 'right',
              width = 0.4,
            },
          },

          -- ── Dashboard (replaces alpha-nvim) ─────────────────
          dashboard = {
            preset = {
              header = ' Hi '
                .. first_name
                .. '!!!\n'
                .. '                                                     \n'
                .. '                       Welcome to                    \n'
                .. '                                                     \n'
                .. '  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ \n'
                .. '  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ \n'
                .. '  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ \n'
                .. '  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ \n'
                .. '  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ \n'
                .. '  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ \n'
                .. '                                                     ',
              keys = {
                { icon = ' ', key = 'e', desc = 'New File', action = ':ene' },
                { icon = ' ', key = 'o', desc = 'Open File Explorer', action = ':Oil' },
                { icon = '󰱼 ', key = 'f', desc = 'Find File', action = ':Telescope find_files' },
                { icon = ' ', key = 's', desc = 'Find Word', action = ':Telescope live_grep' },
                { icon = '󰁯 ', key = 'r', desc = 'Restore Session', action = function() require('persistence').load() end },
                { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
              },
            },
          },

          -- ── Indent guides (replaces indent-blankline.nvim) ──
          indent = {
            enabled = true,
          },

          -- ── Input (replaces dressing.nvim vim.ui.input) ─────
          input = {
            enabled = true,
          },

          -- ── Lazygit (replaces kdheepak/lazygit.nvim) ────────
          lazygit = {
            enabled = true,
          },

          -- ── Notifier (replaces noice.nvim + nvim-notify) ────
          notifier = {
            enabled = true,
          },
        },
      },
    }
    ```

    Design notes:
    - `get_first_name()` is defined at the top of the file and runs once at
      module load time. This is identical to the current alpha.lua approach.
    - Dashboard buttons use single-key shortcuts (`e`, `o`, `f`, `s`, `r`, `q`)
      because snacks.dashboard binds them as single keystrokes on the dashboard
      buffer. The `action` strings invoke the same underlying commands as the
      alpha-nvim buttons.
    - The `<leader>lg` keybinding for lazygit is set via the lazy.nvim `keys`
      field, matching the current lazygit.lua behavior.
    - `indent`, `input`, `lazygit`, and `notifier` use defaults with
      `enabled = true` which is sufficient for the current use case.
  </action>
  <verify>luac -p /Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua && echo "SYNTAX OK" || echo "SYNTAX ERROR"</verify>
  <done>File `lua/custom/plugins/snacks.lua` contains all six snacks modules (terminal, dashboard, indent, input, lazygit, notifier) with the dynamic greeting header, single-key dashboard buttons, and `<leader>lg` keybinding. File parses without Lua syntax errors.</done>
</task>

<task id="2" files="lua/custom/plugins/telescope.lua" tdd="false">
  <action>
    Add `telescope-ui-select.nvim` as a dependency and load the extension in
    `lua/custom/plugins/telescope.lua`.

    1. In the `dependencies` table, add after the `telescope-frecency.nvim` line:

       ```lua
       'nvim-telescope/telescope-ui-select.nvim',
       ```

    2. After the line `telescope.load_extension 'frecency'`, add:

       ```lua
       telescope.load_extension 'ui-select'
       ```

    This ensures `vim.ui.select` is handled by telescope after dressing.nvim
    is removed in Plan 5.2. Code actions, LSP references, and other select
    prompts will render inside a telescope picker.
  </action>
  <verify>luac -p /Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua && echo "SYNTAX OK" || echo "SYNTAX ERROR"</verify>
  <done>telescope.lua lists `nvim-telescope/telescope-ui-select.nvim` in dependencies and calls `telescope.load_extension 'ui-select'` in the config function. File parses without Lua syntax errors.</done>
</task>

<task id="3" files="" tdd="false">
  <action>
    Verify the full configuration loads without errors by running Neovim in
    headless mode. This catches any issues with module names, option keys,
    or lazy.nvim spec conflicts between the old plugins (still present) and
    the new snacks modules.

    Run:
    ```
    nvim --headless -c "lua print('config loaded')" -c "qa!" 2>&1
    ```

    Expected: output contains "config loaded" with no error traces.
  </action>
  <verify>nvim --headless -c "lua print('config loaded')" -c "qa!" 2>&1 | head -10</verify>
  <done>Neovim starts and exits cleanly with "config loaded" printed. No error messages in output. Both old plugins and new snacks modules coexist without conflict.</done>
</task>
