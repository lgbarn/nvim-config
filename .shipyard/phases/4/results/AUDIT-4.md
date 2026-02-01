# Security Audit Report
**Phase:** 4 -- LSP Expansion & Treesitter Parsers
**Date:** 2026-02-01
**Scope:** 2 files changed (committed), 2 files changed (uncommitted); 76 lines changed across init.lua and treesitter.lua

## Summary
**Verdict:** PASS
**Critical findings:** 0
**Important findings:** 0
**Advisory findings:** 3

## Critical Findings

None.

## Important Findings

None.

## Advisory Findings

### 1. yamlls schemaStore enables automatic network fetches
- **Location:** `/Users/lgbarn/.config/nvim/init.lua:491`
- **Category:** Configuration Security
- **Description:** The `schemaStore = { enable = true }` setting for yamlls causes the language server to fetch the JSON Schema Store catalog from `https://www.schemastore.org/api/json/catalog.json` at startup and when editing YAML files. This is a well-known, reputable public service maintained by the SchemaStore project (GitHub: SchemaStore/schemastore), and this is the standard recommended configuration for yamlls. However, it does introduce an implicit network dependency: the LSP server will make outbound HTTPS requests each time it initializes.
- **Risk:** Minimal. The SchemaStore API is read-only, public, and widely trusted. The only concern is that in air-gapped or restricted network environments, the server may emit warnings or degrade gracefully. No credentials or sensitive data are transmitted.
- **Suggestion:** If operating in a restricted network environment, set `schemaStore = { enable = false }` and provide schemas manually. For normal development use, the current configuration is fine.
- **Reference:** CWE-441 (Unintended Proxy or Intermediary) -- very tangential; included for completeness.

### 2. snacks.nvim changed to eager loading (uncommitted)
- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua:4-5`
- **Category:** Configuration Security
- **Description:** The uncommitted change sets `lazy = false` and `priority = 1000` for snacks.nvim, making it load eagerly at startup with highest priority. While this is not a security vulnerability, eager loading of a plugin with terminal integration means the terminal module is available earlier in the startup lifecycle. This is standard practice for snacks.nvim when used as a core utility plugin.
- **Risk:** Negligible. No security surface change; just a loading strategy change.
- **Suggestion:** No action required. This is consistent with folke/snacks.nvim recommended configuration.

### 3. alpha.lua dashboard executes Lua via command string (uncommitted)
- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/alpha.lua:44`
- **Category:** Code Security
- **Description:** The session restore button uses `<cmd>lua require("persistence").load()<CR>` which executes Lua code from a command string. This is a standard Neovim pattern and the string is a static literal -- there is no injection vector here. The command simply loads the persistence module and calls its `load()` function.
- **Risk:** None. The string is hardcoded and not derived from user input or external data.
- **Suggestion:** No action required. This is idiomatic Neovim configuration.

## Secrets Scanning

All changed files were scanned for API keys, tokens, passwords, connection strings, private keys, base64-encoded credentials, and secrets in comments or test fixtures.

**Result:** No secrets found. The changes consist entirely of LSP server name declarations (string literals), Treesitter parser name declarations (string literals), and YAML/LSP configuration options (boolean and string values). No credentials, tokens, or sensitive data are present.

## Dependency Status

All LSP servers below are installed via Mason (mason-org/mason.nvim) from official upstream sources. Mason downloads pre-built binaries or uses npm/pip/cargo to install official packages. All servers listed are well-maintained, widely-used projects.

| Package | Source | Known CVEs | Status |
|---------|--------|-----------|--------|
| lua_ls | LuaLS/lua-language-server (GitHub) | None known | OK |
| ts_ls | typescript-language-server (npm) | None known | OK |
| pyright | microsoft/pyright (npm) | None known | OK |
| gopls | golang/tools (Go module) | None known | OK |
| terraformls | hashicorp/terraform-ls (GitHub) | None known | OK |
| bashls | bash-lsp/bash-language-server (npm) | None known | OK |
| yamlls | redhat-developer/yaml-language-server (npm) | None known | OK |
| jsonls | vscode-langservers/vscode-json-languageserver (npm) | None known | OK |
| dockerls | rcjsuen/dockerfile-language-server (npm) | None known | OK |
| rust_analyzer | rust-lang/rust-analyzer (GitHub) | None known | OK |
| ansiblels | ansible/ansible-language-server (npm) | None known | OK |
| tailwindcss | tailwindlabs/tailwindcss-intellisense (npm) | None known | OK |
| eslint | microsoft/vscode-eslint (npm) | None known | OK |
| html | vscode-langservers/vscode-html-languageserver (npm) | None known | OK |
| cssls | vscode-langservers/vscode-css-languageserver (npm) | None known | OK |
| stylua | JohnnyMorganz/StyLua (GitHub) | None known | OK |
| prettier | prettier/prettier (npm) | None known | OK |
| black | psf/black (pip) | None known | OK |
| isort | PyCQA/isort (pip) | None known | OK |
| eslint_d | mantoni/eslint_d.js (npm) | None known | OK |
| pylint | pylint-dev/pylint (pip) | None known | OK |

Treesitter parsers are all from the nvim-treesitter maintained parser list (tree-sitter grammars compiled via nvim-treesitter). All 18 parsers in the ensure_installed list are standard, well-maintained grammars.

| Parser | Maintained By | Status |
|--------|--------------|--------|
| bash | tree-sitter | OK |
| css | tree-sitter | OK |
| dockerfile | camdencheek | OK |
| go | tree-sitter | OK |
| hcl | MichaHoffmann | OK |
| html | tree-sitter | OK |
| javascript | tree-sitter | OK |
| json | tree-sitter | OK |
| lua | tree-sitter-grammars | OK |
| markdown | tree-sitter-grammars | OK |
| markdown_inline | tree-sitter-grammars | OK |
| python | tree-sitter | OK |
| query | nvim-treesitter | OK |
| rust | tree-sitter | OK |
| terraform | MichaHoffmann | OK |
| toml | tree-sitter | OK |
| tsx | tree-sitter | OK |
| typescript | tree-sitter | OK |
| vim | tree-sitter-grammars | OK |
| vimdoc | neovim | OK |
| yaml | tree-sitter-grammars | OK |

## IaC Status

Not applicable. No Terraform, Ansible, Docker, or other IaC files were changed in this phase.

## Docker Security

Not applicable. No Dockerfiles or container configurations were changed in this phase.

## Configuration Security

| Check | Status | Notes |
|-------|--------|-------|
| No debug mode in production paths | PASS | No debug flags set |
| No verbose error exposure | PASS | Diagnostic config uses standard severity display |
| No hardcoded credentials | PASS | No secrets in any changed file |
| No unsafe eval/exec patterns | PASS | All command strings are static literals |
| Network fetch from trusted source | PASS | yamlls schemaStore uses well-known public API |

## Cross-Task Observations

### Authentication + Authorization Coherence
Not applicable for a Neovim configuration. There are no auth systems or protected resources.

### Data Flow Security
The LSP servers receive file contents from open buffers and communicate over stdio. No sensitive data is transmitted to external services, with the exception of yamlls fetching public schema definitions (no file content is sent to SchemaStore). All LSP communication is local (Mason-installed binaries running as child processes).

### Error Handling Consistency
The Mason handler at `/Users/lgbarn/.config/nvim/init.lua:524` gracefully handles servers not in the `servers` table by falling back to an empty config (`servers[server_name] or {}`). This is a safe pattern that prevents errors if Mason installs a server not explicitly configured.

### Trust Boundaries
- **Mason downloads:** Mason downloads binaries/packages from official package registries (npm, pip, GitHub releases, Go modules). This is the standard trust model for Neovim LSP tooling. The `mason-org/mason.nvim` plugin verifies package sources through its registry.
- **Treesitter parsers:** Compiled from source by nvim-treesitter using tree-sitter CLI. Parsers are C code compiled locally. The grammar sources are curated by the nvim-treesitter project.
- **Plugin manager (lazy.nvim):** All plugins are fetched from GitHub via HTTPS. The `lazy-lock.json` pins exact commits for reproducibility.

### Phase 4 Coherence with Prior Phases
Phase 4 adds LSP server declarations and Treesitter parsers that align with the project goals defined in PROJECT.md. The servers table matches the planned list exactly (lua_ls, ts_ls, pyright, gopls, terraformls, bashls, yamlls, jsonls, dockerls, rust_analyzer, ansiblels, tailwindcss, eslint, html, cssls). The Treesitter parsers cover all languages that have corresponding LSP servers, plus supporting grammars (markdown, query, vim, vimdoc, toml, hcl). This is a coherent expansion -- every language with an LSP server also has syntax highlighting via Treesitter.

### Comment Cleanup Assessment
The Phase 4 diff removes approximately 40 lines of Kickstart template comments from the LSP section of init.lua. These were instructional comments (e.g., "Feel free to add/remove any LSPs", "You can press `g?` for help in this menu"). The removal is clean -- no functional code was accidentally deleted, and the remaining comments are concise and relevant.
