# Simplification Report
**Phase:** 4 (LSP Expansion + Treesitter Parsers)
**Date:** 2026-02-01
**Files analyzed:** 2 changed (init.lua, lua/custom/plugins/treesitter.lua), 4 related (formatting.lua, linting.lua, blink-cmp.lua, autopairs.lua)
**Findings:** 1 high, 2 medium, 2 low

## High Priority

### Redundant diagnostic virtual_text format function
- **Type:** Remove
- **Locations:** `/Users/lgbarn/.config/nvim/init.lua:456-464`
- **Description:** The `format` function inside `virtual_text` builds a table mapping every severity level to `diagnostic.message`, then returns the value for the current severity. Every branch returns the identical value (`diagnostic.message`), making the entire function a no-op. This was not introduced in Phase 4 but sits directly adjacent to the Phase 4 changes and is worth flagging.
- **Suggestion:** Remove the `format` key entirely from the `virtual_text` table. The default behavior already displays `diagnostic.message`.
- **Impact:** 8 lines removed, eliminates a function that does nothing.

## Medium Priority

### eslint LSP server overlaps with eslint_d linter
- **Type:** Consolidate
- **Locations:** `/Users/lgbarn/.config/nvim/init.lua:503` (`eslint = {}`), `/Users/lgbarn/.config/nvim/init.lua:515` (`'eslint_d'`), `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua:8-12` (eslint_d per-filetype)
- **Description:** Phase 4 added the `eslint` LSP server to the servers table. The existing `linting.lua` already runs `eslint_d` on the same filetypes (javascript, typescript, javascriptreact, typescriptreact, svelte). The `eslint` LSP server provides diagnostics and code actions natively, which overlaps with `eslint_d` run through `nvim-lint`. Users will see duplicate diagnostics for the same issues.
- **Suggestion:** Choose one approach. If keeping the `eslint` LSP server (recommended -- it provides code actions and is more integrated), remove the eslint_d entries from `linting.lua` and remove `'eslint_d'` from `ensure_installed` in `init.lua`. If keeping `eslint_d`, remove `eslint = {}` from the servers table.

### Svelte formatters/linters configured but no Svelte LSP or Treesitter parser
- **Type:** Remove
- **Locations:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:13` (svelte prettier), `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua:12` (svelte eslint_d)
- **Description:** Both `formatting.lua` and `linting.lua` include Svelte-specific entries, but there is no Svelte LSP server in the servers table and no `svelte` Treesitter parser in `ensure_installed`. Per PROJECT.md, Svelte is not among the target languages (JavaScript/TypeScript, Python, Go, Terraform, Ansible, Docker, Bash, YAML). These entries are dead configuration -- they only activate if a `.svelte` file is opened, but without an LSP server they provide incomplete support.
- **Suggestion:** Remove the `svelte` entries from both `formatting.lua` and `linting.lua` unless Svelte support is intentionally planned.

## Low Priority

- **BufEnter still in linting triggers:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua:18` includes `'BufEnter'` in the autocmd events. PROJECT.md explicitly calls for removing `BufEnter` from linting triggers (keep only `BufWritePost`, `InsertLeave`). This was not in Phase 4's scope but is tracked here as a reminder.
- **Formatting timeout still at 1000ms:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:29` and `:37` both use `timeout_ms = 1000`. PROJECT.md calls for increasing to 2000ms. Again, not Phase 4 scope but noted for completeness.

## Summary

- **Duplication found:** 1 instance across 3 files (eslint LSP + eslint_d linter overlap)
- **Dead code found:** 1 no-op function (diagnostic format), 2 orphaned Svelte config entries
- **Complexity hotspots:** 0 functions exceeding thresholds
- **AI bloat patterns:** 1 instance (the diagnostic format function that maps every severity to the same value is a classic AI-generated pattern)
- **Estimated cleanup impact:** ~12 lines removable, 1 duplicate diagnostic source eliminable

## Recommendation

The Phase 4 changes themselves (LSP server additions and Treesitter parser expansion) are clean and straightforward. The server list is well-organized and the parser list is alphabetically sorted. No duplication was introduced between the two tasks.

The high-priority finding (no-op diagnostic format function) is a mechanical 8-line removal that improves clarity. The medium-priority eslint overlap will cause duplicate diagnostics at runtime and should be resolved before shipping. The Svelte and low-priority items can be deferred to a cleanup phase.

**Recommendation: resolve the eslint overlap (medium) and remove the no-op format function (high) before shipping. Defer the rest.**
