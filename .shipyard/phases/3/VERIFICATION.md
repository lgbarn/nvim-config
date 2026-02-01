# Verification Report: Phase 3 Plans
**Phase:** Migrate Completion Engine (nvim-cmp → blink.cmp)
**Type:** Plan Review (Pre-Execution)
**Date:** 2026-02-01

---

## Executive Summary

**VERDICT: PASS**

All Phase 3 plans are well-formed, comprehensive, and ready for execution. They collectively address all 7 phase requirements from the ROADMAP with no gaps. Plans follow correct wave ordering, maintain task count limits, avoid file conflicts, and include concrete, testable acceptance criteria.

---

## Verification Results

### 1. Requirement Coverage

| # | Requirement (ROADMAP.md lines 97-106) | Plan | Task(s) | Status | Evidence |
|---|----------------------------------------|------|---------|--------|----------|
| 1 | Remove nvim-cmp and all cmp-* source plugins (6 total) | 3.2 | 2, 3 | ✓ PASS | Task 2 deletes nvim-cmp.lua; Task 3 greps for hrsh7th/cmp-* references. All 6 plugins documented. |
| 2 | Create blink-cmp.lua with LSP, buffer, path, snippet sources | 3.1 | 1 | ✓ PASS | Config snippet lines 54-66: default sources are `{ 'lsp', 'snippets', 'buffer', 'path' }` |
| 3 | LuaSnip integration (keep LuaSnip + friendly-snippets) | 3.1 | 1 | ✓ PASS | Line 37-38: dependencies explicitly list both plugins; line 53: `snippets = { preset = 'luasnip' }` |
| 4 | lazydev source integration for Neovim Lua development | 3.1 | 1 | ✓ PASS | Lines 56-65: per_filetype.lua includes 'lazydev' provider with score_offset 100 |
| 5 | Keybindings: `<C-k>`/`<C-j>` navigate, `<C-Space>` trigger, `<CR>` confirm | 3.1 | 1 | ✓ PASS | Lines 43-51: All keybindings defined. Plus `<C-l>`/`<C-h>` for snippet jump (must_have line 10) |
| 6 | Update autopairs integration to work with blink.cmp instead of nvim-cmp | 3.2 | 1 | ✓ PASS | Lines 26-60: Complete rewrite removes all nvim-cmp refs; preserves treesitter config; rationale provided |
| 7 | Update init.lua: replace cmp_nvim_lsp.default_capabilities() with blink.cmp's capability provider | 3.1 | 2 | ✓ PASS | Lines 92-113: Before/after diff shows replacement with `require('blink.cmp').get_lsp_capabilities()` |

**Conclusion:** All 7 requirements fully covered. No gaps.

---

### 2. Plan Structure

| Criterion | PLAN-3.1 | PLAN-3.2 | Status |
|-----------|----------|----------|--------|
| Wave number | Wave 1 | Wave 2 | ✓ PASS (sequential, no overlap) |
| Dependencies declared | [] (empty) | ["3.1"] | ✓ PASS (correct DAG, 3.2 depends on 3.1) |
| Task count | 2 | 3 | ✓ PASS (both ≤ 3 task limit) |
| Files touched (PLAN-3.1) | lua/custom/plugins/blink-cmp.lua, init.lua | — | ✓ PASS (new + modify) |
| Files touched (PLAN-3.2) | — | lua/custom/plugins/autopairs.lua, lua/custom/plugins/nvim-cmp.lua | ✓ PASS (modify + delete) |

**Conclusion:** Structure is correct. Wave ordering enforces correct execution order.

---

### 3. File Conflict Analysis

| File | PLAN-3.1 | PLAN-3.2 | Conflict? |
|------|----------|----------|-----------|
| lua/custom/plugins/blink-cmp.lua | Create (Task 1) | — | ✗ NONE |
| init.lua | Modify (Task 2) | — | ✗ NONE |
| lua/custom/plugins/autopairs.lua | — | Modify (Task 1) | ✗ NONE |
| lua/custom/plugins/nvim-cmp.lua | — | Delete (Task 2) | ✗ NONE |

**Conclusion:** No overlapping file operations. Plans can execute sequentially without race conditions.

---

### 4. Task-Level Verification

#### PLAN-3.1, Task 1: Create blink-cmp.lua

**Acceptance Criteria:**
- ✓ Full blink-cmp configuration provided in valid Lua (lines 32-77)
- ✓ Plugin spec: `'saghen/blink.cmp'` with `version = '1.*'` (line 35)
- ✓ Dependencies: LuaSnip and friendly-snippets (lines 37-38)
- ✓ Keymap: `preset = 'none'` + all 5 required bindings (lines 42-51)
  - `<C-k>` → select_prev
  - `<C-j>` → select_next
  - `<C-Space>` → show/show_documentation/hide_documentation
  - `<CR>` → accept
  - `<C-l>` → snippet_forward
  - `<C-h>` → snippet_backward
- ✓ Snippets: `{ preset = 'luasnip' }` (line 53)
- ✓ Sources: default includes LSP, snippets, buffer, path (line 55)
- ✓ Per-filetype: lua files inherit defaults + lazydev (lines 56-58)
- ✓ lazydev provider: module = 'lazydev.integrations.blink', score_offset = 100 (lines 60-64)
- ✓ Completion: auto_brackets enabled (line 68)
- ✓ Nerd font variant: 'mono' (line 73)

**Verification Command Quality:**
```bash
nvim --headless -c "lua ... Lazy load blink.cmp ... " -c "qa!"
```
- Concrete and runnable ✓
- Objective (checks for successful load) ✓
- No setup.lua required for verification ✓

**Done Criteria Quality:**
- "File exists with exact configuration" ✓
- "No Lua syntax errors" ✓
- Both observable and measurable ✓

**Rationale Provided (lines 80-85):**
- `preset = 'none'`: Avoids default conflicts with `<C-k>`
- `auto_brackets`: Replaces nvim-cmp on_confirm_done hook
- `score_offset = 100` for lazydev: Ensures precedence
- `version = '1.*'`: Pins to stable releases

**Status:** ✓ PASS

---

#### PLAN-3.1, Task 2: Update init.lua capabilities

**Acceptance Criteria:**
- ✓ Location specified: lines 468-472 (line 93)
- ✓ Before state: `require('cmp_nvim_lsp').default_capabilities()` (line 101)
- ✓ After state: `require('blink.cmp').get_lsp_capabilities()` (line 110)
- ✓ Comments updated: "nvim-cmp" → "blink.cmp" (lines 108-109 vs 97-98)
- ✓ Single-line code change (scope clearly bounded)

**Verification Command Quality:**
```bash
grep -n "blink.cmp" /Users/lgbarn/.config/nvim/init.lua
```
- Concrete (specific file path) ✓
- Objective (pattern match) ✓
- Repeatable ✓

**Done Criteria Quality:**
- "Line ~472 calls blink.cmp's get_lsp_capabilities" ✓
- "No cmp_nvim_lsp references remain in init.lua" ✓
- Both measurable ✓

**Status:** ✓ PASS

---

#### PLAN-3.2, Task 1: Update autopairs.lua

**Acceptance Criteria:**
- ✓ Removes nvim-cmp dependency (line 39: no dependencies key)
- ✓ Removes: `require('nvim-autopairs.completion.cmp')` (lines 32-35 listed; not in new config)
- ✓ Removes: `require('cmp')` (not in new config)
- ✓ Removes: `cmp.event:on('confirm_done', ...)` (not in new config)
- ✓ Preserves: `check_ts = true` (line 43)
- ✓ Preserves: `ts_config` with js/lua/java exceptions (lines 44-48)
- ✓ Event trigger: `{ 'InsertEnter' }` (line 40)

**Verification Command Quality:**
```bash
nvim --headless -c "lua dofile('lua/custom/plugins/autopairs.lua')" -c "qa!"
```
- Concrete (direct file path) ✓
- Objective (checks Lua syntax) ✓
- Catches errors during parsing ✓

**Done Criteria Quality:**
- "No references to nvim-cmp, cmp, or cmp_autopairs" ✓
- "Treesitter-aware bracket pairing config preserved" ✓
- Both measurable ✓

**Rationale (lines 54-57):**
- blink.cmp's `auto_brackets` (configured in Task 3.1.1) replaces the on_confirm_done hook
- nvim-autopairs continues to handle general bracket pairing
- This design separates concerns: completion-adjacent brackets vs. general pair matching

**Status:** ✓ PASS

---

#### PLAN-3.2, Task 2: Delete nvim-cmp.lua

**Acceptance Criteria:**
- ✓ Action: Delete `lua/custom/plugins/nvim-cmp.lua` (line 65)
- ✓ Documents 6 removed plugins (lines 68-73):
  - hrsh7th/nvim-cmp
  - hrsh7th/cmp-buffer
  - hrsh7th/cmp-path
  - hrsh7th/cmp-nvim-lsp
  - saadparwaiz1/cmp_luasnip
  - onsails/lspkind.nvim
- ✓ Note: LuaSnip retained as blink-cmp dependency (line 76)

**Verification Command Quality:**
```bash
test ! -f /Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua && echo "DELETED"
```
- Concrete (exact file path) ✓
- Objective (file existence check) ✓
- Repeatable ✓

**Done Criteria Quality:**
- "File no longer exists" ✓
- "No file references removed plugins" ✓
- Both objectively measurable ✓

**Status:** ✓ PASS

---

#### PLAN-3.2, Task 3: Grep sweep for stale references

**Acceptance Criteria:**
- ✓ Defines comprehensive search patterns (lines 89-93):
  - `hrsh7th`: nvim-cmp author namespace
  - `cmp_nvim_lsp`: old capability provider
  - `cmp_luasnip`: old snippet bridge
  - `lspkind`: old completion UI
  - `require.*cmp` with exclusion for blink.cmp
- ✓ Search scope: `~/.config/nvim/` (lua/ + init.lua)
- ✓ Excludes: .git/, plugin install dirs

**Verification Command Quality:**
```bash
grep -r --include="*.lua" -E "(hrsh7th|cmp_nvim_lsp|cmp_luasnip|lspkind)" \
  /Users/lgbarn/.config/nvim/lua/ /Users/lgbarn/.config/nvim/init.lua
```
- Concrete (specific patterns and paths) ✓
- Objective (pattern matching) ✓
- Comprehensive (covers all removed plugin namespaces) ✓

**Done Criteria Quality:**
- "Zero matches from grep" ✓
- "Only blink.cmp references remain" ✓
- Measurable (regex exit code, output line count) ✓

**Status:** ✓ PASS

---

### 5. Must-Haves Compliance

#### PLAN-3.1 must_haves (lines 6-11):
| Must-Have | Task | Status |
|-----------|------|--------|
| Create blink-cmp.lua with LSP, buffer, path, snippet sources | Task 1 | ✓ PASS (line 55) |
| LuaSnip integration via snippets preset | Task 1 | ✓ PASS (line 53) |
| lazydev source integration for Neovim Lua development | Task 1 | ✓ PASS (lines 60-64) |
| Keybindings C-k/C-j navigate, C-Space trigger, CR confirm, C-l/C-h snippet jump | Task 1 | ✓ PASS (lines 43-51) |
| Replace cmp_nvim_lsp capabilities with blink.cmp capabilities in init.lua | Task 2 | ✓ PASS (line 110) |

#### PLAN-3.2 must_haves (lines 6-8):
| Must-Have | Task | Status |
|-----------|------|--------|
| Update autopairs.lua to remove nvim-cmp dependency and cmp event hook | Task 1 | ✓ PASS (lines 26-60) |
| Keep nvim-autopairs for basic bracket pairing (treesitter-aware) | Task 1 | ✓ PASS (line 43) |
| Delete nvim-cmp.lua to remove all cmp-* source plugins | Task 2 | ✓ PASS (line 65) |

**Conclusion:** All must-haves are addressed. No shortcuts or deferred requirements.

---

### 6. Dependency Justification

**Why does PLAN-3.2 depend on PLAN-3.1?**

1. **Autopairs transition:** PLAN-3.1 configures blink.cmp's `auto_brackets = { enabled = true }` (line 68 of blink-cmp.lua). This replaces the on_confirm_done hook that autopairs used in the old config. PLAN-3.2 Task 1 removes that hook. The old hook must be "replaced" before it's deleted to avoid completion-triggered bracket insertion breaking.

2. **Safe deletion:** PLAN-3.1 creates blink-cmp.lua and updates init.lua capabilities. When PLAN-3.2 deletes nvim-cmp.lua (Task 2), it's safe only after blink-cmp is installed and init.lua is updated. Otherwise, Neovim would load with no completion engine.

3. **Verification sweep:** PLAN-3.2 Task 3 does a final grep sweep. This should run after all deletion is complete (Task 2), which is after blink-cmp is active (PLAN-3.1).

**Dependency is correct and justified.**

---

### 7. Verification Command Quality Assessment

All 5 verification commands across both plans are:

| Quality Dimension | Assessment | Evidence |
|-------------------|------------|----------|
| **Concrete** | ✓ All specify exact files, patterns, or actions | `nvim --headless`, `grep -r --include`, `test !`, `dofile` |
| **Runnable** | ✓ No interactive input required | All use `-c` or shell redirects |
| **Objective** | ✓ No subjective criteria like "looks good" | Exit codes, file existence, pattern matches |
| **Repeatable** | ✓ Same command, same result | No randomness or state dependencies |
| **Measurable** | ✓ Output is quantifiable | Lines matched, files found, syntax errors |

**Status:** ✓ PASS

---

### 8. Code Quality in Provided Snippets

- **blink-cmp.lua config (PLAN-3.1 Task 1):**
  - ✓ Valid Lua syntax (parseable, no typos)
  - ✓ Proper table structure with opts nesting
  - ✓ Comments explain non-obvious choices (lines 80-85)
  - ✓ Uses version pinning (`version = '1.*'`) for stability
  - ✓ Dependencies correctly declared (LuaSnip + friendly-snippets)

- **autopairs.lua replacement (PLAN-3.2 Task 1):**
  - ✓ Valid Lua syntax
  - ✓ Minimal, focused scope (only autopairs config)
  - ✓ Preserves treesitter awareness
  - ✓ `event = { 'InsertEnter' }` lazy loads appropriately

- **init.lua change (PLAN-3.1 Task 2):**
  - ✓ Exact line numbers provided (468-472)
  - ✓ Before/after clearly shown
  - ✓ Single semantic change (no unrelated edits)

**Status:** ✓ PASS

---

### 9. Potential Risks (Pre-Execution)

| Risk | Likelihood | Mitigation |
|------|-----------|-----------|
| blink.cmp API differs from nvim-cmp | Low | Plans provide complete working config; no custom integration needed. Test command validates syntax. |
| Snippet expansion not working | Low | Plans preserve LuaSnip + friendly-snippets; blink integrates via `preset = 'luasnip'`. Plans 3.1 Task 1 verifies load. |
| Autopairs breaks after blink.cmp | Low | Plans document auto_brackets replacement (line 83). Rationale provided (lines 54-57). Task 3.2.1 syntax-checks new config. |
| Init.lua capabilities mismatch | Low | Plans provide exact function name (`get_lsp_capabilities()`). Task 3.1.2 verifies via grep. |
| Stale references cause conflicts | Low | Plans include final grep sweep (Task 3.2.3) with comprehensive patterns. |

**Overall Risk Assessment:** Low. Plans are thorough and defensive.

---

### 10. Coverage Summary

| Aspect | Status | Notes |
|--------|--------|-------|
| **Requirements** | ✓ PASS | All 7 ROADMAP requirements covered |
| **Plan Structure** | ✓ PASS | Wave ordering correct, task counts OK, dependencies justified |
| **File Conflicts** | ✓ PASS | No overlapping file operations |
| **Task Scope** | ✓ PASS | All tasks are bounded and focused |
| **Acceptance Criteria** | ✓ PASS | All concrete, objective, measurable, repeatable |
| **Must-Haves** | ✓ PASS | All plan must-haves addressed |
| **Verification Commands** | ✓ PASS | All commands are runnable and meaningful |
| **Code Snippets** | ✓ PASS | Valid Lua, well-commented, properly structured |

---

## Gaps Identified

**None.** All phase requirements are covered. All acceptance criteria are testable. No must-haves are deferred. Dependencies are correctly ordered.

---

## Recommendations

1. **Execute PLAN-3.1 first:** Wave 1 establishes the new completion engine. Verify blink-cmp loads and init.lua capabilities are updated before proceeding.

2. **Execute PLAN-3.2 after PLAN-3.1 is complete:** Wave 2 removes the old engine. This order ensures LSP capabilities are never undefined and autopairs is never in a broken state.

3. **Run verification commands verbatim:** Each task includes a verify command. Use these exactly as written to confirm success.

4. **Post-execution testing:** After both plans complete, manually verify:
   - Open a .lua file; type a Neovim API call (e.g., `vim.`) and press `<C-Space>`. Should see LSP completions.
   - Type `./` in insert mode. Should see path completions.
   - Type a LuaSnip trigger. Should expand. Press `<C-l>` to jump between stops.
   - Verify no errors in `:messages` or `:checkhealth`.

5. **Dependency on Phase 2:** Verify Phase 2 (Remove AI Plugins) completed successfully before starting Phase 3, as documented in ROADMAP.md.

---

## Conclusion

**VERDICT: PASS**

Both PLAN-3.1 and PLAN-3.2 are well-designed, comprehensive, and ready for execution. They satisfy all 7 Phase 3 requirements with no gaps or conflicts. Acceptance criteria are concrete and testable. Dependencies are correctly ordered to ensure safe, sequential execution.

**Recommendation:** Proceed to execution.

