# Review: Plan 6.3 -- SPEC.md Update and Final Verification

**Reviewer:** claude-opus-4-5
**Date:** 2026-02-01
**Commit:** 19ef763

---

## Stage 1: Spec Compliance

**Verdict:** PASS

### Task 1: Rewrite SPEC.md

- **Status:** PASS
- **Notes:**
  - SPEC.md was fully rewritten (572 lines) and matches the plan's template closely.
  - **blink.cmp**: Correctly referenced as the completion engine (line 157). No active references to nvim-cmp. The only mentions of nvim-cmp and Copilot/Avante are in the historical Cleanup Log (line 532) and the narrative removal note (line 230), which are appropriate.
  - **claudecode.nvim**: Correctly listed as the sole AI integration (lines 192, 232).
  - **snacks.nvim**: Correctly documented with all consolidated features -- dashboard, indent guides, input UI, lazygit, notifications, terminal (line 209).
  - **Treesitter parser count**: The plan specified "20 parsers" but the builder correctly counted 21 parsers in `treesitter.lua` (bash, css, dockerfile, go, hcl, html, javascript, json, lua, markdown, markdown_inline, python, query, rust, terraform, toml, tsx, typescript, vim, vimdoc, yaml). SPEC.md says "21" on lines 167 and 296. This deviation from the plan text is correct -- the builder followed the plan's instruction to verify against the actual file.
  - **2000ms format timeout**: Confirmed in SPEC.md (line 281: "2s timeout") and verified against `formatting.lua` line 29 (`timeout_ms = 2000`).
  - **BufWritePost/InsertLeave lint triggers**: Confirmed in SPEC.md (line 292) and verified against `linting.lua` line 18 (`{ 'BufWritePost', 'InsertLeave' }`). No BufEnter present.
  - **file_ignore_patterns**: Confirmed in SPEC.md (line 374) and verified against `telescope.lua` lines 18-25 (`.env`, `.tfstate`, `.pem`, `.key` patterns).
  - **config-* augroup naming**: Confirmed in SPEC.md cleanup log (line 536) and verified against `init.lua` which uses `config-highlight-yank`, `config-lsp-attach`, `config-lsp-highlight`, `config-lsp-detach`.
  - **15 LSP servers**: All 15 listed in SPEC.md lines 253-267.
  - **23 plugin files**: Confirmed by file count and directory listing in SPEC.md lines 93-119.
  - **Directory structure**: Accurately lists all 23 files including `blink-cmp.lua`, `claudecode.lua`, `snacks.lua`. No deleted files (alpha.lua, dressing.lua, etc.) appear.

### Task 2: Final Comprehensive Verification

- **Status:** PASS
- **Notes:**
  - Headless startup passed (131ms reported).
  - No stale references to kickstart (outside the legitimate `kickstart/plugins/debug.lua` path).
  - No stale CustomOilBar, tmux.nvim, BufEnter-in-linting references.
  - Plugin file count confirmed at 23.
  - All checks documented in SUMMARY-6.3.md.

---

## Stage 2: Code Quality

### Critical

None.

### Important

- **SPEC.md line 167 vs line 296 -- Treesitter parser count inconsistency with listed parsers.** The Syntax & Parsing table says "21 parsers" (line 167) and the Treesitter section header says "Installed Parsers (21):" (line 296), but the listed parsers on lines 298-301 only show 21 items. While the count is consistent, the Cleanup Log on line 533 says "Expanded treesitter to 21 parsers" while the Phase 3 plan originally expanded to 20. The builder correctly reconciled this against the actual file, so the SPEC.md is accurate. No action needed -- noting for completeness.

- **SPEC.md references to Copilot/Avante/nvim-cmp in historical context (lines 230, 532).** The plan's verification command (`! grep -q 'nvim-cmp' SPEC.md`) would technically fail because `nvim-cmp` appears in the cleanup log. The SUMMARY-6.3.md correctly flags this as a plan verification command inconsistency. The SPEC.md content itself is correct -- these are historical references describing what was removed, not active plugin listings.
  - **Remediation:** No code change needed. The plan's verification command was slightly too broad, but the implementation is correct.

### Suggestions

- **SPEC.md line 16 -- linting augroup uses `lint` not `config-lint`.** The `config-*` naming convention was applied only to init.lua augroups (which were originally `kickstart-*`). Plugin-local augroups like `lint` and `restore_session` retain their original names. This is not a bug, but the SPEC.md does not explicitly document the augroup naming convention scope. A future maintenance note could clarify that `config-*` applies only to init.lua augroups.
  - **Remediation:** Optional. Could add a one-line note in Known Concerns or Architecture clarifying augroup naming scope.

- **SPEC.md Cleanup Log Phase 3 (line 533).** Says "Expanded treesitter to 21 parsers" -- the original Phase 3 plan targeted 20. The builder corrected the count everywhere based on the actual file (which has 21). This is accurate but creates a small historical inaccuracy in the log. Arguably the log should say "Expanded treesitter to 20 parsers" since that is what Phase 3 planned, with Phase 6 discovering the actual count was 21.
  - **Remediation:** Optional. Could split the note: Phase 3 says "~20 parsers" and Phase 6 says "Corrected treesitter count to 21."

---

## Summary

**Recommendation: APPROVE**

Both tasks were completed correctly. SPEC.md has been thoroughly rewritten to reflect the post-Phase-6 state of the Neovim configuration. All key requirements are met:

- blink.cmp replaces nvim-cmp
- claudecode.nvim is the sole AI integration (Copilot/Avante removed)
- snacks.nvim consolidation is documented
- 21 treesitter parsers (corrected from plan's "20" based on actual file)
- 2000ms format timeout
- BufWritePost/InsertLeave lint triggers (BufEnter removed)
- file_ignore_patterns for sensitive files in Telescope
- config-* augroup naming convention
- 15 LSP servers listed
- 23 plugin config files confirmed

The document is well-structured, accurate, and serves its purpose as a maintenance reference. The builder's deviation on the treesitter count (21 vs planned 20) was the correct decision -- the spec should reflect reality, not a planning estimate. The only non-blocking observations are minor documentation refinements that do not affect correctness.
