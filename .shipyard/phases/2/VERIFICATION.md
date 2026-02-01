# Verification Report: Phase 2 Plans

**Phase:** Remove AI Plugins (Phase 2)
**Date:** 2026-02-01
**Type:** plan-review (Pre-Execution)

## Executive Summary

PLAN-2.1 is the sole plan for Phase 2. It fully addresses all phase requirements with a single, focused task: delete `lua/custom/plugins/ai.lua`. The plan is well-structured, testable, and presents no unaddressed risks.

**VERDICT: PASS**

---

## Detailed Verification

### 1. Requirements Coverage

| # | Requirement | Plan Coverage | Evidence |
|---|------------|----------------|----------|
| 1 | Delete `lua/custom/plugins/ai.lua` entirely | ✓ COVERED | PLAN-2.1 Task 1: "Delete the file `lua/custom/plugins/ai.lua`" |
| 2 | Confirm removal of transitive dependencies | ✓ COVERED | Task action notes all ai.lua deps; Task verification checks absence of avante/copilot; Lazy will auto-cleanup via `:Lazy clean` |
| 3 | Update which-key groups if Avante groups exist | ✓ COVERED | Research finding: No Avante keybinding groups exist; no plan task needed |
| 4 | Run `:Lazy clean` to remove orphaned dirs | ✓ COVERED | Task action explicitly states: "After deletion, open Neovim and run `:Lazy clean`" |
| 5 | nui.nvim must NOT be removed | ✓ COVERED | Plan context: "nui.nvim...is also declared as a dependency of noice.nvim elsewhere...Lazy will retain it automatically"; Task verification checks `grep -r 'nui.nvim'` passes |
| 6 | Verify Claude Code still works | ✓ COVERED | Task verification: `grep -r 'claudecode'` checks presence; Task done() notes "claudecode.nvim remain" |

### 2. Plan Structure Quality

#### Task Count
- **Declared:** 1 task
- **Limit:** ≤3 tasks per plan
- **Status:** ✓ PASS

#### Must-Haves Coverage
Plan declares these must_haves:
```yaml
must_haves:
  - ai.lua is deleted
  - No references to avante or copilot remain in any Lua file
  - Claude Code (claudecode.nvim) still works
  - nui.nvim is NOT removed (needed by noice.nvim until Phase 5)
```

All four are directly addressed:
1. ✓ Task action: delete ai.lua
2. ✓ Task verification: `grep -ri 'avante'` and `grep -ri 'copilot'`
3. ✓ Task verification: `grep -r 'claudecode'`
4. ✓ Task verification: `grep -r 'nui.nvim'`

### 3. Acceptance Criteria Quality

Task defines 6 verification checks (all testable, measurable, deterministic):

| Check | Command | Testable? | Measurable? |
|-------|---------|-----------|-------------|
| File deletion | `test ! -f lua/custom/plugins/ai.lua` | ✓ Yes | ✓ Pass/Fail |
| No avante refs | `grep -ri 'avante' lua/` | ✓ Yes | ✓ Pass/Fail |
| No copilot refs | `grep -ri 'copilot' lua/` | ✓ Yes | ✓ Pass/Fail |
| nui.nvim retained | `grep -r 'nui.nvim' lua/` | ✓ Yes | ✓ Pass/Fail |
| claudecode intact | `grep -r 'claudecode' lua/` | ✓ Yes | ✓ Pass/Fail |
| Clean startup | `nvim --headless -c 'qall'` | ✓ Yes | ✓ Pass/Fail |

**No vague or subjective criteria.** ✓ PASS

### 4. Risk Assessment

#### ROADMAP Risk Level: Low
Quote: "Avante is self-contained in a single file with explicit dependencies."

#### Plan Risk Mitigation
| Risk | Mitigation | Evidence |
|------|-----------|----------|
| Incomplete deletion | Research confirmed no other Lua files reference avante/copilot | Plan context: "Research confirmed no other Lua file references avante or copilot" |
| Shared dependencies deleted accidentally | Plan explicitly lists shared deps; notes Lazy will retain them | Task action: "Shared dependencies (nui.nvim, treesitter, plenary, dressing, telescope, nvim-cmp, nvim-web-devicons) are declared by other plugin specs and will be retained by Lazy automatically" |
| nui.nvim accidentally removed | Task verification includes `grep -r 'nui.nvim'` check | Task verify section line 59 |
| Claude Code broken | Task verification includes `grep -r 'claudecode'` and startup check | Task verify section lines 62, 65 |
| Orphaned files left behind | Plan instructs `:Lazy clean` | Task action line 48 |

**All identified risks are mitigated.** ✓ PASS

### 5. File Conflicts Check

Phase 2 has **only 1 plan**, so no inter-plan file conflicts possible.

Files touched:
- `lua/custom/plugins/ai.lua` (deleted by task 1)

No other plans in Phase 2 touch this file. ✓ PASS

### 6. Dependency Ordering

Plan declares:
```yaml
dependencies: []
```

This is correct:
- Phase 2 depends on Phase 1 (phase-level dependency, not plan-level)
- Within Phase 2, there is exactly one plan (no ordering needed)

✓ PASS

### 7. Completeness Check

**Does PLAN-2.1 fully address Phase 2 scope without requiring additional plans?**

Phase 2 scope from ROADMAP:
1. Delete ai.lua ✓
2. Confirm transitive deps removed ✓
3. Update which-key (research finding, no task needed) ✓
4. Run `:Lazy clean` ✓
5. Verification checks ✓

**All scope items are covered.** ✓ PASS

---

## Gaps and Issues

**None identified.**

All phase requirements are addressed. All must_haves are covered. All acceptance criteria are testable. No file conflicts. No unaddressed risks.

---

## Recommendations

No changes recommended. PLAN-2.1 is ready for execution.

---

## Verdict

**PASS** — PLAN-2.1 fully and correctly addresses all Phase 2 requirements with a single, well-structured, testable task. Risk is appropriately assessed and mitigated. No gaps or conflicts identified. Plan is ready for execution.
