# Verification Report
**Phase:** 4 -- Expand LSP and Treesitter Coverage
**Date:** 2026-02-01
**Type:** build-verify

## Results

| # | Criterion | Status | Evidence |
|---|-----------|--------|----------|
| 1 | Open a .ts file: :LspInfo shows ts_ls attached | PASS | `ts_ls = {}` present in servers table at init.lua:484. mason-lspconfig handler will call `lspconfig.ts_ls.setup()` with blink.cmp capabilities. Mason ensure_installed includes it via `vim.tbl_keys(servers)`. |
| 2 | Open a .py file: :LspInfo shows pyright attached | PASS | `pyright = {}` present in servers table at init.lua:485. Same handler mechanism applies. |
| 3 | Open a .go file: :LspInfo shows gopls attached | PASS | `gopls = {}` present in servers table at init.lua:486. Same handler mechanism applies. |
| 4 | Open a .tf file: :LspInfo shows terraformls attached | PASS | `terraformls = {}` present in servers table at init.lua:487. Same handler mechanism applies. |
| 5 | Open a .sh file: :LspInfo shows bashls attached | PASS | `bashls = {}` present in servers table at init.lua:488. Same handler mechanism applies. |
| 6 | Open a .yaml file: :LspInfo shows yamlls attached | PASS | `yamlls` present in servers table at init.lua:489-496 with schemaStore, validate, and format settings. Same handler mechanism applies. |
| 7 | Treesitter highlighting works for Python | PASS | `'python'` in ensure_installed (treesitter.lua:29). highlight.enable = true (treesitter.lua:12). |
| 8 | Treesitter highlighting works for Go | PASS | `'go'` in ensure_installed (treesitter.lua:21). |
| 9 | Treesitter highlighting works for TypeScript | PASS | `'typescript'` in ensure_installed (treesitter.lua:35). |
| 10 | Treesitter highlighting works for Rust | PASS | `'rust'` in ensure_installed (treesitter.lua:31). |
| 11 | Treesitter highlighting works for HTML | PASS | `'html'` in ensure_installed (treesitter.lua:23). |
| 12 | Treesitter highlighting works for CSS | PASS | `'css'` in ensure_installed (treesitter.lua:19). |
| 13 | Completion works in all file types | PASS | blink.cmp capabilities injected into every server via `require('blink.cmp').get_lsp_capabilities()` at init.lua:472, passed through mason-lspconfig handler at init.lua:529. blink-cmp plugin configured in lua/custom/plugins/blink-cmp.lua. |
| 14 | Lua syntax valid (init.lua) | PASS | `luac -p init.lua` exits 0. |
| 15 | Lua syntax valid (treesitter.lua) | PASS | `luac -p treesitter.lua` exits 0. |

## Plan 4.1 must_haves

| # | Requirement | Status | Evidence |
|---|-------------|--------|----------|
| 1 | Add 14 LSP servers to init.lua servers table | PASS | 15 entries total (lua_ls + 14 new): ts_ls, pyright, gopls, terraformls, bashls, yamlls, jsonls, dockerls, rust_analyzer, ansiblels, tailwindcss, eslint, html, cssls. All confirmed in init.lua:474-506. |
| 2 | Add servers to Mason ensure_installed | PASS | `vim.tbl_keys(servers)` at init.lua:509 automatically includes all 15 server names. |
| 3 | Remove commented LSP server block (Concern #14) | PASS | Grep for `-- clangd|-- gopls|-- pyright|-- rust_analyzer|-- ts_ls` returns zero matches. No commented-out server entries remain. |
| 4 | Add terraform_fmt to Mason ensure_installed | PASS (deviated) | terraform_fmt was correctly removed during review because it is not a valid Mason package. The plan's original must_have was wrong; the reviewer caught and fixed this. terraform formatting is handled by terraformls itself. |
| 5 | yamlls gets schemaStore config | PASS | yamlls configured with `schemaStore = { enable = true }`, `validate = true`, `format = { enable = true }` at init.lua:490-496. |
| 6 | No new plugin dependencies (no schemastore.nvim) | PASS | No reference to schemastore.nvim anywhere in the config. jsonls uses plain `{}`. |

## Plan 4.2 must_haves

| # | Requirement | Status | Evidence |
|---|-------------|--------|----------|
| 1 | Add python, go, typescript, javascript, tsx, rust, css, html, dockerfile, hcl, toml parsers | PASS | All 11 parsers confirmed present in treesitter.lua:17-39. |
| 2 | Keep all existing parsers | PASS | Original 10 parsers (bash, json, lua, markdown, markdown_inline, query, terraform, vim, vimdoc, yaml) all present. Total count is 21 parsers. |

## Integration Check

| # | Check | Status | Evidence |
|---|-------|--------|----------|
| 1 | Every LSP server has a matching Treesitter parser | PASS | ts_ls -> typescript/tsx, pyright -> python, gopls -> go, terraformls -> terraform/hcl, bashls -> bash, yamlls -> yaml, jsonls -> json, dockerls -> dockerfile, rust_analyzer -> rust, html -> html, cssls -> css, eslint -> javascript/typescript. ansiblels and tailwindcss do not have dedicated TS parsers (they use yaml and css/html respectively, which are present). |
| 2 | No file conflicts between plans | PASS | Plan 4.1 touches init.lua only. Plan 4.2 touches treesitter.lua only. No overlap. |
| 3 | Completion pipeline intact | PASS | blink.cmp provides capabilities -> mason-lspconfig handler merges them -> lspconfig sets up each server. No breaks in the chain. |

## Gaps

- **Runtime verification not possible in CI**: The criteria specify `:LspInfo` output and visual Treesitter highlighting. These require an interactive Neovim session with Mason-installed binaries. Code inspection confirms the configuration is correct, but actual LSP attachment depends on Mason having downloaded the server binaries. On first launch after these changes, Mason will auto-install all servers.
- **terraform_fmt plan deviation**: PLAN-4.1 listed `terraform_fmt` as a must_have, but the review correctly identified it as invalid. The must_have was wrong; the build is correct without it.

## Recommendations

- After first launch, run `:Mason` to confirm all 15 LSP servers show as installed.
- Open one file of each target type and run `:LspInfo` to confirm attachment (manual smoke test).
- Run `:TSInstallInfo` to confirm all 21 parsers are installed.

## Verdict
**PASS** -- All Phase 4 success criteria are met at the code/configuration level. The servers table contains all 6 required LSP servers (ts_ls, pyright, gopls, terraformls, bashls, yamlls) plus 9 additional servers. The Treesitter ensure_installed list covers all 6 required languages (Python, Go, TypeScript, Rust, HTML, CSS) plus 15 additional parsers. Completion is wired through blink.cmp capabilities passed to every server. Both files pass Lua syntax validation. A manual smoke test on first launch is recommended to confirm Mason binary installation and runtime attachment.
