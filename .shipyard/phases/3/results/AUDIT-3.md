# Security Audit Report

**Phase:** 3 - Migrate Completion Engine (nvim-cmp to blink.cmp)
**Date:** 2026-02-01
**Scope:** 4 files changed, 61 insertions, 104 deletions
**Auditor:** Security & Compliance Auditor (automated)

## Summary

**Verdict:** PASS
**Critical findings:** 0
**High findings:** 0
**Medium findings:** 0
**Low findings:** 1
**Info findings:** 3

This phase has a narrow risk surface. It replaces one Neovim completion engine plugin (nvim-cmp) with another (blink.cmp), updates the LSP capabilities provider in `init.lua`, simplifies the autopairs integration, and removes the old completion engine file. No secrets, no network-facing code, no IaC, and no Docker changes are involved.

---

## Critical Findings

None.

## High Findings

None.

## Medium Findings

None.

## Low Findings

### L1: LuaSnip version constraint relaxed

- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/blink-cmp.lua:6`
- **Category:** Dependency Management
- **Description:** The old `nvim-cmp.lua` pinned LuaSnip to `version = 'v2.*'` and included a build step (`build = 'make install_jsregexp'`). The new `blink-cmp.lua` lists `'L3MON4D3/LuaSnip'` as a dependency without a version constraint and without the jsregexp build step. Since LuaSnip is declared elsewhere (or inherited via lazy.nvim deduplication), this may not cause issues in practice, but the explicit version pin has been lost from this declaration.
- **Risk:** A future major version bump of LuaSnip could introduce breaking changes. The jsregexp build step is optional but its removal may reduce regex performance in snippets.
- **Remediation:** Consider adding `version = 'v2.*'` to the LuaSnip dependency declaration in `blink-cmp.lua` if no other plugin spec pins it. Alternatively, verify that lazy.nvim merges the version constraint from another spec file.
- **Reference:** CWE-1104 (Use of Unmaintained Third Party Components - tangential)

## Info Findings

### I1: blink.cmp is a well-established, reputable plugin

- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/blink-cmp.lua:3`
- **Description:** `saghen/blink.cmp` has approximately 5,800 GitHub stars, 323 forks, active maintenance (latest release v1.7.0), and is widely adopted in the Neovim community. The version is pinned to `'1.*'` which constrains to the current major version. This is a safe and well-regarded dependency.
- **Status:** No concern.

### I2: Removal of nvim-cmp integration from autopairs is intentional and clean

- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/autopairs.lua`
- **Description:** The old autopairs config imported `nvim-autopairs.completion.cmp` and hooked into `cmp.event:on('confirm_done', ...)`. This has been removed because blink.cmp provides its own `auto_brackets` feature (`completion.accept.auto_brackets.enabled = true` in blink-cmp.lua line 37). The replacement is functionally equivalent.
- **Status:** No concern.

### I3: Neovim 0.10 compatibility shim correctly removed

- **Location:** `/Users/lgbarn/.config/nvim/init.lua` (removed `client_supports_method` function)
- **Description:** The `client_supports_method` helper that branched between Neovim 0.10 and 0.11 API styles has been removed. The code now calls `client:supports_method()` directly, which is the 0.11+ API. This aligns with the project's stated constraint of Neovim 0.11+ only. No security implication.
- **Status:** No concern.

---

## Secrets Scan

All 4 changed files were scanned for API keys, tokens, passwords, connection strings, private keys, base64-encoded credentials, and secrets in comments or test fixtures.

**Result:** No secrets found. No `.env` files or credential-bearing files are present in the changeset.

---

## Dependency Status

| Package | Version | Known CVEs | Stars | Status |
|---------|---------|-----------|-------|--------|
| saghen/blink.cmp | 1.* (pinned to major) | None known | ~5,800 | OK |
| L3MON4D3/LuaSnip | unpinned (in this spec) | None known | ~3,600 | OK (see L1) |
| rafamadriz/friendly-snippets | latest | None known | ~2,000 | OK |
| windwp/nvim-autopairs | latest | None known | ~2,300 | OK (unchanged) |

**Removed dependencies (net positive for security surface reduction):**
- hrsh7th/nvim-cmp
- hrsh7th/cmp-buffer
- hrsh7th/cmp-path
- hrsh7th/cmp-nvim-lsp
- saadparwaiz1/cmp_luasnip
- onsails/lspkind.nvim

Removing 6 dependencies and replacing with 1 reduces the overall attack surface.

---

## IaC Status

Not applicable. No infrastructure-as-code files were changed in this phase.

## Docker Status

Not applicable. No Dockerfiles or container configurations were changed in this phase.

## Configuration Security

| Check | Status | Notes |
|-------|--------|-------|
| No debug/development flags exposed | PASS | No debug settings in blink-cmp config |
| No verbose error messages to end users | PASS | N/A for editor config |
| No sensitive data in logging | PASS | No custom logging configured |
| Plugin sources from GitHub only | PASS | All plugins reference GitHub repos |
| No arbitrary code execution patterns | PASS | Config uses standard lazy.nvim opts/config patterns |
| No shell command execution | PASS | No `vim.fn.system`, `os.execute`, or `io.popen` in changed files |
| No remote code fetching | PASS | No URLs fetched at runtime in changed code |

---

## Cross-Task Observations

### LSP Capabilities Provider Coherence

The capabilities provider was changed from `require('cmp_nvim_lsp').default_capabilities()` to `require('blink.cmp').get_lsp_capabilities()` in `init.lua` line 472. This is the single point where LSP capabilities are defined, and it correctly feeds into the `mason-lspconfig` handler that configures all LSP servers. The integration is coherent -- blink.cmp provides capabilities, LSP servers consume them, and completion sources in blink-cmp.lua include `'lsp'` as the first source.

### Autopairs and Completion Integration

The old autopairs-to-nvim-cmp bridge code has been removed. blink.cmp handles auto-bracket insertion natively via `completion.accept.auto_brackets.enabled = true`. This means autopairs and blink.cmp now operate independently -- autopairs handles general pair matching on `InsertEnter`, while blink.cmp handles bracket insertion on completion acceptance. There is no conflict.

### Net Dependency Reduction

This phase removes 6 plugins and adds 1, resulting in a net reduction of 5 dependencies. This is a positive security outcome -- fewer third-party dependencies means a smaller attack surface and fewer supply chain risks.

### No Residual References to Removed Plugins

The changeset cleanly removes all references to `nvim-cmp`, `cmp-buffer`, `cmp-path`, `cmp-nvim-lsp`, `cmp_luasnip`, and `lspkind.nvim`. No orphaned `require()` calls or configuration references remain in the changed files.

---

## Conclusion

Phase 3 passes the security audit with no blocking findings. The single Low finding (L1: relaxed LuaSnip version pin) is advisory and does not represent an exploitable vulnerability. The migration is clean, reduces the dependency count, and uses a well-established, actively maintained plugin.
