---
phase: migrate-completion
plan: "3.1"
wave: 1
dependencies: []
must_haves:
  - Create blink-cmp.lua with LSP, buffer, path, snippet sources
  - LuaSnip integration via snippets preset
  - lazydev source integration for Neovim Lua development
  - Keybindings C-k/C-j navigate, C-Space trigger, CR confirm, C-l/C-h snippet jump
  - Replace cmp_nvim_lsp capabilities with blink.cmp capabilities in init.lua
files_touched:
  - lua/custom/plugins/blink-cmp.lua
  - init.lua
tdd: false
---

# Plan 3.1 -- Install blink.cmp and update LSP capabilities

This plan establishes the new completion engine. After this plan executes,
blink.cmp will be the active completion provider and LSP servers will receive
the correct capabilities. The old nvim-cmp plugin file still exists but will
effectively be superseded once blink.cmp loads.

## Tasks

<task id="1" files="lua/custom/plugins/blink-cmp.lua" tdd="false">
  <action>
    Create `lua/custom/plugins/blink-cmp.lua` with the full blink.cmp configuration:

    ```lua
    return {
      {
        'saghen/blink.cmp',
        version = '1.*',
        dependencies = {
          'L3MON4D3/LuaSnip',
          'rafamadriz/friendly-snippets',
        },
        opts = {
          keymap = {
            preset = 'none',
            ['<C-k>'] = { 'select_prev', 'fallback' },
            ['<C-j>'] = { 'select_next', 'fallback' },
            ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
            ['<CR>'] = { 'accept', 'fallback' },
            ['<C-e>'] = { 'cancel', 'fallback' },
            ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
            ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
            ['<C-l>'] = { 'snippet_forward', 'fallback' },
            ['<C-h>'] = { 'snippet_backward', 'fallback' },
          },
          snippets = { preset = 'luasnip' },
          sources = {
            default = { 'lsp', 'snippets', 'buffer', 'path' },
            per_filetype = {
              lua = { inherit_defaults = true, 'lazydev' },
            },
            providers = {
              lazydev = {
                name = 'LazyDev',
                module = 'lazydev.integrations.blink',
                score_offset = 100,
              },
            },
          },
          completion = {
            accept = { auto_brackets = { enabled = true } },
            documentation = { auto_show = true, auto_show_delay_ms = 200 },
            menu = { border = 'rounded' },
          },
          appearance = {
            nerd_font_variant = 'mono',
          },
        },
      },
    }
    ```

    Key design decisions:
    - `preset = 'none'` avoids the default blink keymap which would conflict with `<C-k>` (used for select_prev).
    - `snippets = { preset = 'luasnip' }` integrates LuaSnip without any bridge plugin.
    - `auto_brackets = { enabled = true }` replaces the nvim-cmp + autopairs `on_confirm_done` hook for function completions.
    - `score_offset = 100` for lazydev ensures Neovim API completions rank above buffer matches in Lua files.
    - `version = '1.*'` pins to stable releases.
  </action>
  <verify>nvim --headless -c "lua local ok, _ = pcall(require, 'lazy'); if ok then vim.cmd('Lazy load blink.cmp'); print('blink.cmp loaded') else print('lazy not available, skipping runtime check') end" -c "qa!" 2>&1 | head -5</verify>
  <done>File `lua/custom/plugins/blink-cmp.lua` exists with the exact configuration above. Neovim parses it without Lua syntax errors.</done>
</task>

<task id="2" files="init.lua" tdd="false">
  <action>
    In `init.lua` around line 468-472, replace the nvim-cmp capability provider with blink.cmp.

    Replace the comment block and capabilities line:
    ```
      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP specification.
      --  When you add nvim-cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with nvim-cmp, and then broadcast that to the servers.
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
    ```

    With:
    ```
      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP specification.
      --  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.
      local capabilities = require('blink.cmp').get_lsp_capabilities()
    ```

    This is a single-line code change plus updating comments to reflect the new plugin name.
  </action>
  <verify>grep -n "blink.cmp" /Users/lgbarn/.config/nvim/init.lua</verify>
  <done>Line ~472 of init.lua calls `require('blink.cmp').get_lsp_capabilities()` instead of `require('cmp_nvim_lsp').default_capabilities()`. No references to `cmp_nvim_lsp` remain in init.lua.</done>
</task>
