---
phase: expand-lsp-treesitter
plan: "4.1"
wave: 1
dependencies: []
must_haves:
  - Add 14 LSP servers to init.lua servers table with configs where needed
  - Add servers to Mason ensure_installed
  - Remove commented LSP server block (Concern #14)
  - Add terraform_fmt to Mason ensure_installed
  - yamlls gets schemaStore config
  - No new plugin dependencies (no schemastore.nvim)
files_touched:
  - init.lua
tdd: false
---

# Plan 4.1 -- Add LSP servers and clean up init.lua

Add all 14 target LSP servers to the `servers` table in init.lua, add them to
Mason's ensure_installed list, and clean up the commented server block. After
this plan, Mason will auto-install all LSP servers on first launch and
mason-lspconfig will configure them via the existing handler.

## Tasks

<task id="1" files="init.lua" tdd="false">
  <action>
    In `init.lua`, replace the entire `servers` table and its preceding comment
    block (lines 474-511) with the expanded version. This removes the
    commented-out server block (Concern #14) and adds all 14 target servers.

    Replace:
    ```lua
      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      local servers = {
        -- clangd = {},
        -- gopls = {},
        -- pyright = {},
        -- rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`ts_ls`) will work just fine
        -- ts_ls = {},
        --

        lua_ls = {
          -- cmd = { ... },
          -- filetypes = { ... },
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }
    ```

    With:
    ```lua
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
              schemaStore = { enable = true, url = 'https://www.schemastore.org/api/json/catalog.json' },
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
    ```

    Key design decisions:
    - `lua_ls` preserved from existing config, cleaned up commented lines.
    - `yamlls` gets schemaStore config for YAML schema validation (Kubernetes, GitHub Actions, Docker Compose, etc.). The `url` points to the public schemastore.org catalog which yamlls fetches at runtime.
    - `jsonls = {}` uses defaults (no schemastore.nvim dependency). JSON completion and formatting still work; schema validation can be added later.
    - All other servers use empty config `{}` — mason-lspconfig's default handler applies blink.cmp capabilities and calls `lspconfig[server].setup()`.
    - The 12-line commented server block (clangd, gopls, pyright, etc.) and the 9-line instructional comment are completely removed.
  </action>
  <verify>grep -E "ts_ls|pyright|gopls|terraformls|bashls|yamlls|jsonls|dockerls|rust_analyzer|ansiblels|tailwindcss|eslint|html|cssls" /Users/lgbarn/.config/nvim/init.lua</verify>
  <done>The `servers` table contains 15 entries (lua_ls + 14 new). No commented server lines remain. yamlls has schemaStore config. jsonls uses plain defaults.</done>
</task>

<task id="2" files="init.lua" tdd="false">
  <action>
    In `init.lua`, update the Mason ensure_installed section:

    1. Replace the verbose Kickstart comments above `ensure_installed` with a concise comment.

    Replace:
    ```lua
      -- Ensure the servers and tools above are installed
      --
      -- To check the current status of installed tools and/or manually install
      -- other tools, you can run
      --    :Mason
      --
      -- You can press `g?` for help in this menu.
      --
      -- `mason` had to be setup earlier: to configure its options see the
      -- `dependencies` table for `nvim-lspconfig` above.
      --
      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
    ```

    With:
    ```lua
      -- Ensure all LSP servers and tools are installed via Mason
      local ensure_installed = vim.tbl_keys(servers or {})
    ```

    2. Add `terraform_fmt` to the tools list.

    Replace:
    ```lua
      vim.list_extend(ensure_installed, {
        'stylua', -- Used to format Lua code
        'prettier', -- JS/TS/CSS/HTML/JSON/YAML/MD formatter
        'black', -- Python formatter
        'isort', -- Python import sorter
        'eslint_d', -- JS/TS linter (fast daemon)
        'pylint', -- Python linter
      })
    ```

    With:
    ```lua
      vim.list_extend(ensure_installed, {
        'stylua', -- Lua formatter
        'prettier', -- JS/TS/CSS/HTML/JSON/YAML/MD formatter
        'black', -- Python formatter
        'isort', -- Python import sorter
        'eslint_d', -- JS/TS linter (fast daemon)
        'pylint', -- Python linter
        'terraform_fmt', -- Terraform formatter
      })
    ```
  </action>
  <verify>grep "terraform_fmt" /Users/lgbarn/.config/nvim/init.lua && grep -c "^      --" /Users/lgbarn/.config/nvim/init.lua</verify>
  <done>Mason ensure_installed includes `terraform_fmt`. Verbose Kickstart comments replaced with single-line comment.</done>
</task>
