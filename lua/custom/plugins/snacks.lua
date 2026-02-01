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
