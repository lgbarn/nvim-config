---
phase: 6-cleanup
plan: "6.1"
wave: 1
dependencies: []
must_haves:
  - Remove Kickstart header block (lines 1-85) from init.lua
  - Remove all tutorial/scaffolding comments throughout init.lua
  - Remove commented-out code blocks (arrow keys, window moves, mini.surround, kickstart requires)
  - Remove stale tmux.nvim comment
  - Rename kickstart-* augroups to config-*
  - Fix guess-indent.nvim to add opts = {}
files_touched:
  - init.lua
tdd: false
---

# PLAN 6.1 -- init.lua Cleanup

## Context

init.lua contains the original Kickstart.nvim header (85 lines of ASCII art and tutorial),
scattered tutorial comments, commented-out code blocks, stale references to deleted plugins,
and augroups still named `kickstart-*`. This plan removes all template cruft and renames
augroups to reflect this is now an independent configuration.

---

## Task 1: Remove Kickstart header, tutorial comments, commented-out code, and stale references

<task id="1" files="init.lua" tdd="false">
  <action>
  Replace the entire contents of init.lua with the cleaned version below. This removes:
  - Lines 1-85: Kickstart ASCII header and tutorial
  - Lines 93, 96-99, 103-104, 107 (partial), 113-116 (simplified), 141-148, 166-167 (simplified),
    190-196, 198-202, 204-205 (simplified), 208-209, 218-219 (simplified), 233-243, 245, 248-289,
    319-342, 344-347 (simplified), 351-355, 537-557 (simplified mini.nvim section),
    559-573 (cleaned kickstart requires), 575-583 (simplified import comment)
  - All commented-out code blocks
  - Stale tmux.nvim reference on line 196

  The cleaned init.lua content (write this exact file):

  ```lua
  -- Set <space> as the leader key (must happen before plugins are loaded)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Nerd Font is a hard requirement for this configuration
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.mouse = 'a'
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  vim.schedule(function()
    vim.o.clipboard = 'unnamedplus'
  end)

  vim.o.breakindent = true
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  vim.o.signcolumn = 'yes'
  vim.o.updatetime = 250

  vim.o.splitright = true
  vim.o.splitbelow = true

  vim.o.list = true
  vim.opt.listchars = { tab = '>> ', trail = '·', nbsp = '?' }

  vim.o.inccommand = 'split'
  vim.o.cursorline = true
  vim.o.scrolloff = 10
  vim.o.confirm = true

  -- [[ Keymaps ]]

  -- Clear highlights on search when pressing <Esc> in normal mode
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode with <Esc><Esc>
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- Split navigation with Ctrl+hjkl
  vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Move to left split' })
  vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Move to lower split' })
  vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Move to upper split' })
  vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Move to right split' })

  -- [[ Autocommands ]]

  -- Highlight when yanking (copying) text
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('config-highlight-yank', { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  -- [[ Install lazy.nvim plugin manager ]]
  local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
  if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
    local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then
      error('Error cloning lazy.nvim:\n' .. out)
    end
  end

  ---@type vim.Option
  local rtp = vim.opt.rtp
  rtp:prepend(lazypath)

  -- [[ Configure and install plugins ]]
  require('lazy').setup({
    { 'NMAC427/guess-indent.nvim', opts = {} },

    -- LSP Plugins
    {
      'folke/lazydev.nvim',
      ft = 'lua',
      opts = {
        library = {
          { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        },
      },
    },
    {
      -- Main LSP Configuration
      'neovim/nvim-lspconfig',
      dependencies = {
        { 'mason-org/mason.nvim', opts = {} },
        'mason-org/mason-lspconfig.nvim',
        'WhoIsSethDaniel/mason-tool-installer.nvim',
        { 'j-hui/fidget.nvim', opts = {} },
      },
      config = function()
        vim.api.nvim_create_autocmd('LspAttach', {
          group = vim.api.nvim_create_augroup('config-lsp-attach', { clear = true }),
          callback = function(event)
            local map = function(keys, func, desc, mode)
              mode = mode or 'n'
              vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
            end

            map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
            map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
            map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
            map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
            map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
            map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
            map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')
            map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')
            map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

            local client = vim.lsp.get_client_by_id(event.data.client_id)
            if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
              local highlight_augroup = vim.api.nvim_create_augroup('config-lsp-highlight', { clear = false })
              vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.document_highlight,
              })

              vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.clear_references,
              })

              vim.api.nvim_create_autocmd('LspDetach', {
                group = vim.api.nvim_create_augroup('config-lsp-detach', { clear = true }),
                callback = function(event2)
                  vim.lsp.buf.clear_references()
                  vim.api.nvim_clear_autocmds { group = 'config-lsp-highlight', buffer = event2.buf }
                end,
              })
            end

            if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
              map('<leader>th', function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
              end, '[T]oggle Inlay [H]ints')
            end
          end,
        })

        -- Diagnostic Config
        vim.diagnostic.config {
          severity_sort = true,
          float = { border = 'rounded', source = 'if_many' },
          underline = { severity = vim.diagnostic.severity.ERROR },
          signs = vim.g.have_nerd_font and {
            text = {
              [vim.diagnostic.severity.ERROR] = '? ',
              [vim.diagnostic.severity.WARN] = '? ',
              [vim.diagnostic.severity.INFO] = '? ',
              [vim.diagnostic.severity.HINT] = '? ',
            },
          } or {},
          virtual_text = {
            source = 'if_many',
            spacing = 2,
            format = function(diagnostic)
              local diagnostic_message = {
                [vim.diagnostic.severity.ERROR] = diagnostic.message,
                [vim.diagnostic.severity.WARN] = diagnostic.message,
                [vim.diagnostic.severity.INFO] = diagnostic.message,
                [vim.diagnostic.severity.HINT] = diagnostic.message,
              }
              return diagnostic_message[diagnostic.severity]
            end,
          },
        }

        local capabilities = require('blink.cmp').get_lsp_capabilities()

        local servers = {
          lua_ls = {
            settings = {
              Lua = {
                completion = {
                  callSnippet = 'Replace',
                },
              },
            },
          },
          ts_ls = {},
          pyright = {},
          gopls = {},
          terraformls = {},
          bashls = {},
          yamlls = {
            settings = {
              yaml = {
                schemaStore = { enable = true },
                validate = true,
                format = { enable = true },
              },
            },
          },
          jsonls = {},
          dockerls = {},
          rust_analyzer = {},
          ansiblels = {},
          tailwindcss = {},
          eslint = {},
          html = {},
          cssls = {},
        }

        local ensure_installed = vim.tbl_keys(servers or {})
        vim.list_extend(ensure_installed, {
          'stylua',
          'prettier',
          'black',
          'isort',
          'eslint_d',
          'pylint',
        })
        require('mason-tool-installer').setup { ensure_installed = ensure_installed }

        require('mason-lspconfig').setup {
          ensure_installed = {},
          automatic_installation = false,
          handlers = {
            function(server_name)
              local server = servers[server_name] or {}
              server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
              require('lspconfig')[server_name].setup(server)
            end,
          },
        }
      end,
    },

    { -- mini.nvim: better around/inside textobjects
      'echasnovski/mini.nvim',
      config = function()
        require('mini.ai').setup { n_lines = 500 }
      end,
    },

    require 'kickstart.plugins.debug',

    { import = 'custom.plugins' },
  }, {
    ui = {
      icons = vim.g.have_nerd_font and {} or {
        cmd = '?',
        config = '??',
        event = '??',
        ft = '??',
        init = '?',
        keys = '??',
        plugin = '??',
        runtime = '??',
        require = '??',
        source = '??',
        start = '??',
        task = '??',
        lazy = '?? ',
      },
    },
  })

  -- vim: ts=2 sts=2 sw=2 et
  ```

  IMPORTANT: The listchars line must use the actual unicode characters from the original file.
  The diagnostic signs must use the actual Nerd Font icons from the original file.
  The lazy.nvim fallback icons must use the actual emoji/unicode from the original file.
  Copy those characters directly from the original init.lua -- they are:
  - listchars: tab = '>> ', trail = '·', nbsp = '?'  (use originals from line 150)
  - diagnostic signs: lines 447-450 (use originals)
  - lazy icons: lines 590-603 (use originals)
  </action>
  <verify>nvim --headless -c "luafile /Users/lgbarn/.config/nvim/init.lua" -c "qa!" 2>&1 | head -20</verify>
  <done>init.lua contains zero lines starting with Kickstart header, zero tutorial comment blocks, zero commented-out code blocks, zero references to tmux.nvim, and the guess-indent line reads `{ 'NMAC427/guess-indent.nvim', opts = {} }`</done>
</task>

## Task 2: Verify augroup renames and guess-indent fix

<task id="2" files="init.lua" tdd="false">
  <action>
  After Task 1 completes, verify that:
  1. All 4 augroups are renamed from `kickstart-*` to `config-*`:
     - `config-highlight-yank` (was `kickstart-highlight-yank`)
     - `config-lsp-attach` (was `kickstart-lsp-attach`)
     - `config-lsp-highlight` (was `kickstart-lsp-highlight`)
     - `config-lsp-detach` (was `kickstart-lsp-detach`)
  2. The string reference `'config-lsp-highlight'` in `nvim_clear_autocmds` matches the augroup name
  3. `guess-indent.nvim` has `opts = {}`

  If Task 1 was applied correctly, these are already done. Run grep to confirm:
  ```bash
  grep -n 'kickstart' /Users/lgbarn/.config/nvim/init.lua
  grep -n 'config-' /Users/lgbarn/.config/nvim/init.lua
  grep -n 'guess-indent' /Users/lgbarn/.config/nvim/init.lua
  ```
  </action>
  <verify>grep -c 'kickstart' /Users/lgbarn/.config/nvim/init.lua | grep -q '^0$' && echo "PASS: no kickstart references" || echo "FAIL: kickstart references remain"; grep -c 'config-lsp-highlight' /Users/lgbarn/.config/nvim/init.lua | grep -q '^[2-9]' && echo "PASS: config-lsp-highlight found" || echo "FAIL: augroup rename incomplete"</verify>
  <done>Zero occurrences of the string "kickstart" in init.lua. Four `config-*` augroups present with matching string references.</done>
</task>

## Task 3: Headless Neovim verification

<task id="3" files="init.lua" tdd="false">
  <action>
  Run headless Neovim to confirm the cleaned init.lua loads without errors:
  ```bash
  nvim --headless -c "lua print('init OK')" -c "qa!" 2>&1
  ```

  Then verify specific items:
  ```bash
  # Confirm augroups exist
  nvim --headless -c "lua vim.print(vim.api.nvim_get_autocmds({group='config-highlight-yank'}))" -c "qa!" 2>&1

  # Confirm no kickstart augroups
  nvim --headless -c "lua local ok, _ = pcall(vim.api.nvim_get_autocmds, {group='kickstart-highlight-yank'}); print(ok and 'FAIL' or 'PASS')" -c "qa!" 2>&1
  ```
  </action>
  <verify>nvim --headless -c "lua print('init OK')" -c "qa!" 2>&1 | grep -q "init OK" && echo "PASS" || echo "FAIL"</verify>
  <done>Neovim starts headlessly without errors. The `config-highlight-yank` augroup exists. No `kickstart-*` augroups exist.</done>
</task>
