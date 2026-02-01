---
phase: migrate-completion
plan: "3.2"
wave: 2
dependencies: ["3.1"]
must_haves:
  - Update autopairs.lua to remove nvim-cmp dependency and cmp event hook
  - Keep nvim-autopairs for basic bracket pairing (treesitter-aware)
  - Delete nvim-cmp.lua to remove all cmp-* source plugins
files_touched:
  - lua/custom/plugins/autopairs.lua
  - lua/custom/plugins/nvim-cmp.lua
tdd: false
---

# Plan 3.2 -- Remove nvim-cmp and clean up autopairs integration

This plan removes the old completion engine and updates autopairs to stop
depending on it. Must run after Plan 3.1 so that blink.cmp is already
providing completions and `auto_brackets` handles function-completion
bracket insertion.

## Tasks

<task id="1" files="lua/custom/plugins/autopairs.lua" tdd="false">
  <action>
    Replace the entire contents of `lua/custom/plugins/autopairs.lua` with a
    simplified version that removes all nvim-cmp references.

    The current file has:
    - `dependencies = { 'hrsh7th/nvim-cmp' }` -- remove entirely
    - `require('nvim-autopairs.completion.cmp')` -- remove
    - `require('cmp')` -- remove
    - `cmp.event:on('confirm_done', ...)` -- remove

    Replace with:
    ```lua
    return {
      'windwp/nvim-autopairs',
      event = { 'InsertEnter' },
      config = function()
        require('nvim-autopairs').setup {
          check_ts = true,
          ts_config = {
            lua = { 'string' },
            javascript = { 'template_string' },
            java = false,
          },
        }
      end,
    }
    ```

    Rationale: blink.cmp's `auto_brackets = { enabled = true }` (configured in
    Plan 3.1) handles inserting brackets after function completions. nvim-autopairs
    continues to handle general bracket pairing with treesitter awareness, which
    blink.cmp does not cover.
  </action>
  <verify>nvim --headless -c "lua dofile('lua/custom/plugins/autopairs.lua')" -c "qa!" 2>&1 | head -5</verify>
  <done>autopairs.lua has no references to `nvim-cmp`, `cmp`, or `cmp_autopairs`. The `dependencies` key is removed. Treesitter-aware bracket pairing config is preserved.</done>
</task>

<task id="2" files="lua/custom/plugins/nvim-cmp.lua" tdd="false">
  <action>
    Delete the file `lua/custom/plugins/nvim-cmp.lua`.

    This removes nvim-cmp and all of its cmp-* source plugin dependencies:
    - hrsh7th/nvim-cmp
    - hrsh7th/cmp-buffer
    - hrsh7th/cmp-path
    - hrsh7th/cmp-nvim-lsp
    - saadparwaiz1/cmp_luasnip
    - onsails/lspkind.nvim

    After deletion, run `:Lazy` to clean unused plugins on next Neovim start.
    LuaSnip and friendly-snippets are retained as dependencies of blink-cmp.lua.
  </action>
  <verify>test ! -f /Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua && echo "DELETED" || echo "STILL EXISTS"</verify>
  <done>File `lua/custom/plugins/nvim-cmp.lua` no longer exists. No file in the config references `hrsh7th/nvim-cmp`, `cmp-buffer`, `cmp-path`, `cmp-nvim-lsp`, `cmp_luasnip`, or `lspkind.nvim`.</done>
</task>

<task id="3" files="" tdd="false">
  <action>
    Final verification: confirm no stale references to the old completion engine
    remain anywhere in the config.

    Search the entire `~/.config/nvim/` tree (excluding `.git/` and plugin
    install dirs) for these patterns:
    - `hrsh7th` (nvim-cmp author)
    - `cmp_nvim_lsp`
    - `cmp_luasnip`
    - `lspkind`
    - `require.*cmp` (but not `blink.cmp`)

    Any matches indicate an incomplete migration that must be fixed.
  </action>
  <verify>grep -r --include="*.lua" -E "(hrsh7th|cmp_nvim_lsp|cmp_luasnip|lspkind)" /Users/lgbarn/.config/nvim/lua/ /Users/lgbarn/.config/nvim/init.lua 2>/dev/null; echo "exit: $?"</verify>
  <done>Zero matches from the grep. The only `cmp`-related references in the codebase are `blink.cmp` in `blink-cmp.lua` and `init.lua`. Migration is complete.</done>
</task>
