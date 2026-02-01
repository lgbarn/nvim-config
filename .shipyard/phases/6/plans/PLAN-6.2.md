---
phase: 6-cleanup
plan: "6.2"
wave: 1
dependencies: []
must_haves:
  - Fix _G.CustomOilBar to local function + _G._oil_winbar
  - Remove OCaml folder skip from oil.lua
  - Remove BufEnter from linting triggers
  - Increase formatting timeout from 1000ms to 2000ms in both locations
  - Add file_ignore_patterns to Telescope defaults
  - Remove 4 scaffolding comments from telescope.lua
  - Add event = 'VeryLazy' to bufferline.lua
files_touched:
  - lua/custom/plugins/oil.lua
  - lua/custom/plugins/linting.lua
  - lua/custom/plugins/formatting.lua
  - lua/custom/plugins/telescope.lua
  - lua/custom/plugins/bufferline.lua
tdd: false
---

# PLAN 6.2 -- Plugin File Cleanup

## Context

Several plugin files contain technical debt from the original setup: a polluting global
function in oil.lua, OCaml-specific folder skips irrelevant to the workflow, an overly
aggressive linting trigger, a format timeout that is too short for large Terraform/Python
files, missing security exclusions in Telescope, scaffolding comments, and a plugin that
loads eagerly when it does not need to.

---

## Task 1: Fix oil.lua -- local function, winbar rename, remove OCaml folder skip

<task id="1" files="lua/custom/plugins/oil.lua" tdd="false">
  <action>
  Replace the entire contents of `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua` with:

  ```lua
  local function oil_winbar()
    local path = vim.fn.expand '%'
    path = path:gsub('oil://', '')
    return '  ' .. vim.fn.fnamemodify(path, ':.')
  end
  _G._oil_winbar = oil_winbar

  return {
    {
      'stevearc/oil.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' },
      config = function()
        require('oil').setup {
          columns = { 'icon' },
          keymaps = {
            ['<C-h>'] = false,
            ['<C-l>'] = false,
            ['<C-k>'] = false,
            ['<C-j>'] = false,
            ['<M-h>'] = 'actions.select_split',
          },
          win_options = {
            winbar = '%{v:lua._oil_winbar()}',
          },
          view_options = {
            show_hidden = true,
          },
        }

        -- Open parent directory in current window
        vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })

        -- Open parent directory in floating window
        vim.keymap.set('n', '<space>-', require('oil').toggle_float)
      end,
    },
  }
  ```

  Changes from original:
  1. `_G.CustomOilBar` replaced with local `oil_winbar` function + `_G._oil_winbar`
  2. Winbar reference updated to `%{v:lua._oil_winbar()}`
  3. `is_always_hidden` callback with OCaml entries (`dev-tools.locks`, `dune.lock`, `_build`) removed entirely
  4. Function and `_G._oil_winbar` assignment moved outside the return table (at module level)
  </action>
  <verify>grep -q '_G._oil_winbar' /Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua && grep -q 'v:lua._oil_winbar' /Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua && ! grep -q 'CustomOilBar' /Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua && ! grep -q 'dune.lock' /Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua && echo "PASS" || echo "FAIL"</verify>
  <done>oil.lua uses `_G._oil_winbar` (not `_G.CustomOilBar`), winbar references `v:lua._oil_winbar()`, and no OCaml folder skip entries remain.</done>
</task>

## Task 2: Fix linting, formatting, telescope, and bufferline

<task id="2" files="lua/custom/plugins/linting.lua,lua/custom/plugins/formatting.lua,lua/custom/plugins/telescope.lua,lua/custom/plugins/bufferline.lua" tdd="false">
  <action>
  Make the following four file changes:

  **A) linting.lua** -- Remove `BufEnter` from autocmd triggers.

  In `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`, change line 18 from:
  ```lua
    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  ```
  to:
  ```lua
    vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
  ```

  **B) formatting.lua** -- Increase timeout from 1000 to 2000 in both locations.

  In `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua`:

  Change line 29 from:
  ```lua
        timeout_ms = 1000,
  ```
  to:
  ```lua
        timeout_ms = 2000,
  ```

  Change line 37 from:
  ```lua
        timeout_ms = 1000,
  ```
  to:
  ```lua
        timeout_ms = 2000,
  ```

  **C) telescope.lua** -- Add `file_ignore_patterns` and remove scaffolding comments.

  Replace the entire contents of `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua` with:

  ```lua
  return {
    'nvim-telescope/telescope.nvim',
    branch = '0.1.x',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      'nvim-tree/nvim-web-devicons',
      'folke/todo-comments.nvim',
      'nvim-telescope/telescope-frecency.nvim',
      'nvim-telescope/telescope-ui-select.nvim',
    },
    config = function()
      local telescope = require 'telescope'
      local actions = require 'telescope.actions'
      telescope.setup {
        defaults = {
          path_display = { 'smart' },
          file_ignore_patterns = {
            '%.env$',
            '%.env%.',
            '%.tfstate$',
            '%.tfstate%.',
            '%.pem$',
            '%.key$',
          },
          mappings = {
            i = {
              ['<C-k>'] = actions.move_selection_previous,
              ['<C-j>'] = actions.move_selection_next,
              ['<C-q>'] = actions.send_selected_to_qflist + actions.open_qflist,
            },
          },
        },
        extensions = {
          frecency = {
            show_scores = true,
            show_unindexed = true,
            ignore_patterns = { '*.git/*', '*/tmp/*' },
            disable_devicons = false,
          },
        },
      }
      telescope.load_extension 'fzf'
      telescope.load_extension 'frecency'
      telescope.load_extension 'ui-select'

      local keymap = vim.keymap
      keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { desc = 'Fuzzy find files in cwd' })
      keymap.set('n', '<leader>fr', '<cmd>Telescope frecency<cr>', { desc = 'Fuzzy find frequent files' })
      keymap.set('n', '<leader>fo', '<cmd>Telescope oldfiles<cr>', { desc = 'Fuzzy find recent files' })
      keymap.set('n', '<leader>fs', '<cmd>Telescope live_grep<cr>', { desc = 'Find string in cwd' })
      keymap.set('n', '<leader>fc', '<cmd>Telescope grep_string<cr>', { desc = 'Find string under cursor in cwd' })
      keymap.set('n', '<leader>ft', '<cmd>TodoTelescope<cr>', { desc = 'Find todos' })
    end,
  }
  ```

  Changes from original:
  1. Added `file_ignore_patterns` block with 6 security-sensitive patterns
  2. Removed `-- Add this line` comment on line 9 (after frecency dep)
  3. Removed `-- Add this line` comment on line 36 (after frecency extension load)
  4. Removed `-- Modified this line` comment on line 42
  5. Removed `-- Added this for old functionality` comment on line 43
  6. Removed inline comments on action mappings (lines 20-22): `-- move to prev result`, etc.

  **D) bufferline.lua** -- Add `event = 'VeryLazy'` for deferred loading.

  Replace the entire contents of `/Users/lgbarn/.config/nvim/lua/custom/plugins/bufferline.lua` with:

  ```lua
  return {
    'akinsho/bufferline.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    version = '*',
    event = 'VeryLazy',
    opts = {
      options = {
        mode = 'tabs',
        separator_style = 'slant',
      },
    },
  }
  ```

  Only change: added `event = 'VeryLazy',` line.
  </action>
  <verify>grep -q 'BufEnter' /Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua && echo "FAIL: BufEnter still present" || echo "PASS: BufEnter removed"; grep -c 'timeout_ms = 2000' /Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua | grep -q '^2$' && echo "PASS: timeout updated" || echo "FAIL: timeout not updated"; grep -q 'file_ignore_patterns' /Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua && echo "PASS: ignore patterns added" || echo "FAIL: no ignore patterns"; grep -q "Add this line" /Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua && echo "FAIL: scaffolding comments remain" || echo "PASS: scaffolding removed"; grep -q "VeryLazy" /Users/lgbarn/.config/nvim/lua/custom/plugins/bufferline.lua && echo "PASS: VeryLazy added" || echo "FAIL: no VeryLazy"</verify>
  <done>linting.lua triggers are `BufWritePost, InsertLeave` only. formatting.lua has `timeout_ms = 2000` in both locations. telescope.lua has `file_ignore_patterns` with 6 entries and zero scaffolding comments. bufferline.lua has `event = 'VeryLazy'`.</done>
</task>

## Task 3: Headless Neovim verification of all plugin changes

<task id="3" files="lua/custom/plugins/oil.lua,lua/custom/plugins/linting.lua,lua/custom/plugins/formatting.lua,lua/custom/plugins/telescope.lua,lua/custom/plugins/bufferline.lua" tdd="false">
  <action>
  Run headless Neovim to confirm all plugin files load without errors:
  ```bash
  nvim --headless -c "lua print('plugins OK')" -c "qa!" 2>&1
  ```

  Then verify oil.nvim winbar function is accessible:
  ```bash
  nvim --headless -c "lua vim.cmd('Oil'); vim.defer_fn(function() print(_G._oil_winbar and 'PASS: _oil_winbar exists' or 'FAIL'); vim.cmd('qa!') end, 1000)" 2>&1
  ```

  Verify no global CustomOilBar:
  ```bash
  nvim --headless -c "lua print(_G.CustomOilBar and 'FAIL: CustomOilBar exists' or 'PASS: CustomOilBar gone')" -c "qa!" 2>&1
  ```
  </action>
  <verify>nvim --headless -c "lua print('plugins OK')" -c "qa!" 2>&1 | grep -q "plugins OK" && echo "PASS" || echo "FAIL"</verify>
  <done>Neovim starts headlessly without errors. `_G._oil_winbar` is defined. `_G.CustomOilBar` is nil. All 5 changed plugin files load correctly.</done>
</task>
