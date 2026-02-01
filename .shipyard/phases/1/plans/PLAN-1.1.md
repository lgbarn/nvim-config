---
phase: fix-foundation
plan: "1.1"
wave: 1
dependencies: []
must_haves:
  - Alpha dashboard buttons execute correct commands (Oil, persistence)
  - All referenced formatters/linters auto-installed via Mason
  - No Neovim 0.10 compatibility code remains
files_touched:
  - lua/custom/plugins/alpha.lua
  - init.lua
tdd: false
---

# Plan 1.1: Dashboard Fix + Mason Tools + Remove 0.10 Shim

Three independent fixes in `alpha.lua` and `init.lua`. All are low-risk, isolated
changes with no cross-dependencies.

---

<task id="1" files="lua/custom/plugins/alpha.lua" tdd="false">
  <action>
  Fix two broken dashboard buttons in `lua/custom/plugins/alpha.lua`.

  **Line 43** -- Replace NvimTreeToggle with Oil:
  ```
  OLD: dashboard.button('SPC ee', '  > Toggle file explorer', '<cmd>NvimTreeToggle<CR>'),
  NEW: dashboard.button('SPC ee', '  > Open file explorer', '<cmd>Oil<CR>'),
  ```

  **Line 46** -- Replace SessionRestore with persistence.nvim API:
  ```
  OLD: dashboard.button('SPC wr', '󰁯  > Restore Session For Current Directory', '<cmd>SessionRestore<CR>'),
  NEW: dashboard.button('SPC wr', '󰁯  > Restore Session For Current Directory', '<cmd>lua require("persistence").load()<CR>'),
  ```

  Note: The button label on line 43 changes from "Toggle" to "Open" because Oil does
  not have a toggle command like NvimTree did.
  </action>
  <verify>nvim --headless -c "source lua/custom/plugins/alpha.lua" -c "qa" 2>&1 | grep -c "Error" | grep -q "^0$" && echo "PASS" || echo "FAIL"; grep -c "NvimTreeToggle\|SessionRestore" lua/custom/plugins/alpha.lua | grep -q "^0$" && echo "NO_OLD_REFS" || echo "OLD_REFS_REMAIN"</verify>
  <done>Lines 43 and 46 of alpha.lua contain the Oil and persistence.load() commands respectively. No references to NvimTreeToggle or SessionRestore remain in the file.</done>
</task>

<task id="2" files="init.lua" tdd="false">
  <action>
  Add missing formatters and linters to Mason ensure_installed in `init.lua`.

  **Lines 539-543** -- Expand the ensure_installed list:
  ```
  OLD:
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    'stylua', -- Used to format Lua code
  })
  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  NEW:
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    'stylua', -- Used to format Lua code
    'prettier', -- JS/TS/CSS/HTML/JSON/YAML/MD formatter
    'black', -- Python formatter
    'isort', -- Python import sorter
    'eslint_d', -- JS/TS linter (fast daemon)
    'pylint', -- Python linter
  })
  require('mason-tool-installer').setup { ensure_installed = ensure_installed }
  ```

  Note: `terraform_fmt` is NOT added because it is a subcommand of the Terraform CLI,
  not a standalone Mason package.
  </action>
  <verify>grep -c "'prettier'\|'black'\|'isort'\|'eslint_d'\|'pylint'" init.lua | grep -q "^5$" && echo "ALL_TOOLS_PRESENT" || echo "MISSING_TOOLS"</verify>
  <done>The ensure_installed list in init.lua contains stylua, prettier, black, isort, eslint_d, and pylint. All six tools will be auto-installed by mason-tool-installer on next startup.</done>
</task>

<task id="3" files="init.lua" tdd="false">
  <action>
  Remove the Neovim 0.10 compatibility shim and inline the 0.11 API at both call sites
  in `init.lua`.

  **Delete lines 398-409** (the entire `client_supports_method` function):
  ```lua
  -- DELETE THIS BLOCK:
          -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer some lsp support methods only in specific files
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end
  ```

  **Line 417** -- Replace wrapper call with direct 0.11 API:
  ```
  OLD: if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
  NEW: if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
  ```

  **Line 444** -- Same replacement:
  ```
  OLD: if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
  NEW: if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
  ```
  </action>
  <verify>grep -c "client_supports_method" init.lua | grep -q "^0$" && echo "SHIM_REMOVED" || echo "SHIM_REMAINS"; grep -c "client:supports_method" init.lua | grep -q "^2$" && echo "DIRECT_CALLS_OK" || echo "DIRECT_CALLS_WRONG"</verify>
  <done>The `client_supports_method` wrapper function is deleted. Both call sites (document highlight and inlay hints) use `client:supports_method(...)` directly. No references to the old function remain in init.lua.</done>
</task>
