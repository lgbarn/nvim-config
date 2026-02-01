# Summary: Plan 1.1 - Dashboard Fix + Mason Tools + Remove 0.10 Shim

**Phase:** 1 (Fix Foundation)
**Plan:** 1.1
**Status:** COMPLETE
**Date:** 2026-02-01

---

## Tasks Completed

### Task 1: Fix Alpha Dashboard Buttons
**File:** `lua/custom/plugins/alpha.lua`

- **Line 43:** Changed `NvimTreeToggle` to `Oil` and label from "Toggle" to "Open"
- **Line 46:** Changed `SessionRestore` to `lua require("persistence").load()`
- **Verification:** Zero references to `NvimTreeToggle` or `SessionRestore` remain. Both new commands confirmed present.

### Task 2: Add Missing Tools to Mason ensure_installed
**File:** `init.lua` (lines 542-546)

Added five tools to the `ensure_installed` list:
- `prettier` -- JS/TS/CSS/HTML/JSON/YAML/MD formatter
- `black` -- Python formatter
- `isort` -- Python import sorter
- `eslint_d` -- JS/TS linter (fast daemon)
- `pylint` -- Python linter

- **Verification:** All 5 tools confirmed present in the ensure_installed list alongside the existing `stylua`.

### Task 3: Remove Neovim 0.10 Compatibility Shim
**File:** `init.lua`

- Deleted the `client_supports_method` wrapper function (formerly lines 398-409)
- Replaced both call sites with direct `client:supports_method()` colon-call syntax:
  - Line 404: `textDocument_documentHighlight` check
  - Line 431: `textDocument_inlayHint` check
- **Verification:** Zero references to `client_supports_method` remain. Exactly 2 direct `client:supports_method(` calls confirmed.

---

## Deviations

None. All tasks executed exactly as specified in the plan.

## Files Modified

| File | Changes |
|------|---------|
| `lua/custom/plugins/alpha.lua` | Lines 43, 46: Updated dashboard button commands |
| `init.lua` | Lines 540-547: Added 5 tools to Mason ensure_installed |
| `init.lua` | Lines 398-409: Deleted compatibility shim; lines 404, 431: Direct API calls |

## Git Status

No commits created (manual git strategy). Changes are staged for the user to commit.
