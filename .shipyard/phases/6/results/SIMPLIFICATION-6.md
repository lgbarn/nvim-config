# Simplification Report
**Phase:** 6-cleanup
**Date:** 2026-02-01
**Files analyzed:** 7
**Findings:** 3 (1 medium, 2 low)

---

## Medium Priority

### Redundant diagnostic.message mapping in virtual_text formatter

- **Type:** Refactor
- **Locations:** `/Users/lgbarn/.config/nvim/init.lua:190-196`
- **Description:** The `format` function in the diagnostic `virtual_text` configuration creates a lookup table that maps all four severity levels to the same value (`diagnostic.message`). This is redundant complexity — the function always returns `diagnostic.message` regardless of severity level, making the table lookup unnecessary.
- **Suggestion:** Simplify the format function to directly return `diagnostic.message`:
  ```lua
  format = function(diagnostic)
    return diagnostic.message
  end,
  ```
  Or remove the `format` key entirely if returning the raw message is the default behavior.
- **Impact:** 7 lines reduced to 1 line (or removed entirely). Eliminates unnecessary table creation and lookup on every diagnostic message render.

---

## Low Priority

### Duplicate format options in formatting.lua

- **Type:** Consolidate
- **Locations:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:26-30,34-38`
- **Description:** The `conform.format` options object appears twice with identical values (`lsp_fallback = true`, `async = false`, `timeout_ms = 2000`) — once in `format_on_save` and once in the manual format keymap. While this duplication is acceptable for clarity (one is a static config, one is a runtime call), it could be extracted to a shared constant if consistency is a concern.
- **Suggestion:** Extract shared options to a local variable:
  ```lua
  local format_opts = {
    lsp_fallback = true,
    async = false,
    timeout_ms = 2000,
  }

  conform.setup {
    formatters_by_ft = { ... },
    format_on_save = format_opts,
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>mp', function()
    conform.format(format_opts)
  end, { desc = 'Format file or range (in visual mode)' })
  ```
- **Impact:** Minor. Reduces chance of the two configs drifting out of sync. 6 lines of duplication eliminated. This is a style preference, not a functional issue.

### Shared event pattern across 6 plugin files

- **Type:** Note (acceptable duplication)
- **Locations:**
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/comment.lua:3`
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:3`
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/gitsigns.lua:3`
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua:3`
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/todo-comments.lua:3`
  - `/Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua:3`
- **Description:** Six plugin files use the identical lazy-loading event pattern: `event = { 'BufReadPre', 'BufNewFile' }`. This is a case of acceptable, idiomatic duplication in a plugin-per-file architecture.
- **Suggestion:** No action needed. Each plugin file is intentionally self-contained for modularity. Extracting this to a shared constant would couple the files unnecessarily and make individual plugins harder to understand in isolation.
- **Impact:** N/A. This is a note for awareness, not a recommendation for change.

---

## Summary

- **Duplication found:** 2 instances across 2 files (1 true redundancy in init.lua, 1 acceptable duplication in formatting.lua)
- **Dead code found:** 0 (all previously identified dead code removed in Phase 6)
- **Complexity hotspots:** 0 (largest function is LspAttach callback at 52 lines, well within acceptable limits)
- **AI bloat patterns:** 0 (tutorial comments, over-explanation, and scaffolding successfully removed)
- **Estimated cleanup impact:** 7-13 lines removable if medium and low priority findings are addressed

---

## Positive Findings

Phase 6 cleanup was **thorough and effective**:

1. **init.lua reduction**: 608 → 295 lines (51% reduction, -313 lines)
2. **Zero commented-out code blocks**: All `-- vim.keymap.set(...)` blocks removed
3. **Zero stale references**: No mentions of deleted plugins (tmux.nvim, Copilot, Avante, etc.)
4. **Zero tutorial cruft**: 85-line Kickstart header removed, all scaffolding comments eliminated
5. **Consistent naming**: All augroups renamed from `kickstart-*` to `config-*`
6. **Clean plugin files**: No inline scaffolding comments remain in oil.lua, telescope.lua, linting.lua, formatting.lua, bufferline.lua
7. **No half-measures**: Global function pollution fixed (`_G.CustomOilBar` → `_G._oil_winbar`), OCaml-specific filters removed, unnecessary triggers eliminated

---

## Recommendation

**Simplification is optional but recommended for the medium-priority finding.**

The diagnostic message formatter in init.lua is genuinely redundant and can be simplified with zero risk. The low-priority findings are acceptable as-is — the formatting.lua duplication is minor, and the shared event pattern across plugin files is idiomatic.

Overall, Phase 6 delivered a **substantial quality improvement**. The codebase is now lean, well-organized, and free of template artifacts. The configuration is production-ready.

---

*Report generated by Code Simplification Analyst*
*Skill: shipyard:code-simplification*
