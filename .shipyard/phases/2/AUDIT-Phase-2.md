# Security Audit Report: Phase 2

**Phase:** Phase 2 - AI Integration Cleanup (Remove Avante + Copilot)
**Date:** 2026-02-01
**Scope:** 1 file deleted (53 lines removed) | Net change: -53 LOC

## Summary

**Verdict:** PASS
**Critical findings:** 0
**Important findings:** 2
**Advisory findings:** 1

Phase 2 is a **removal-only change** that deletes the entire `lua/custom/plugins/ai.lua` file, cleanly removing Avante and Copilot plugin specifications. The deletion is secure with no credentials or secrets present in the deleted code. However, documentation and lock files have **not been updated** to reflect this removal.

## Detailed Findings

### Critical Findings

None identified.

### Important Findings

#### 1. Stale Plugin References in lazy-lock.json

- **Location:** `/Users/lgbarn/.config/nvim/lazy-lock.json` (lines 5, 13, 18, 22, 34)
- **Category:** Configuration Hygiene / Dependency Management
- **Description:** The lazy-lock.json file still contains lock entries for five deleted plugins that were removed in the ai.lua deletion:
  - `avante.nvim` (line 5)
  - `copilot.lua` (line 13)
  - `fzf-lua` (line 18)
  - `img-clip.nvim` (line 22)
  - `mini.pick` (line 34)

  These entries are orphaned and will not be loaded since the ai.lua plugin spec no longer declares them as dependencies. When Neovim starts with lazy.nvim, these entries should be cleaned up.

- **Risk:** While not a direct security vulnerability, stale lock entries create confusion, increase lock file size, and may cause unexpected behavior if accidentally referenced elsewhere in the future. Additionally, these entries may trigger unnecessary git diffs or cause lint warnings in dependency auditing tools.

- **Remediation:** Run Neovim with lazy.nvim and execute `:Lazy clean` to remove orphaned plugin entries from the lock file. Alternatively, manually remove the five entries listed above from lazy-lock.json and commit the cleaned file.

- **Reference:** Dependency hygiene best practice; CWE-1104 (Use of Unmaintained Third Party Components)

#### 2. Stale Plugin References in Documentation

- **Location:**
  - `/Users/lgbarn/.config/nvim/README.md` (lines 141-142)
  - `/Users/lgbarn/.config/nvim/SPEC.md` (lines 221-222)

- **Category:** Documentation Accuracy / Information Disclosure

- **Description:** Two documentation files still reference the deleted plugins:

  **README.md (lines 141-142):**
  ```
  | [copilot.lua](https://github.com/zbirenbaum/copilot.lua) | GitHub Copilot |
  | [avante.nvim](https://github.com/yetone/avante.nvim) | AI coding assistant |
  ```

  **SPEC.md (lines 221-222):**
  ```
  | avante.nvim | AI assistant | Copilot-backed AI |
  | copilot.lua | GitHub Copilot | Inline completions |
  ```

  Additionally, README.md line 281 mentions `├── avante.lua` in the directory tree, which is now incorrect.

- **Risk:** Documentation-code divergence creates confusion for users and maintainers. Someone reading the documentation will believe these plugins are active when they are not. This could lead to attempting to use features that no longer exist, frustrated troubleshooting, or accidental re-introduction of these plugins.

- **Remediation:**
  1. Update README.md: Remove lines 141-142 (copilot and avante table entries)
  2. Update README.md: Change line 281 from `├── avante.lua` to reflect the current plugin structure (28 files now, not 32)
  3. Update SPEC.md: Remove lines 221-222 from the AI Assistants table
  4. Add a note in the "AI Assistants" section in SPEC.md indicating that only claudecode.nvim is now active

- **Reference:** Best practice for configuration management; SEC-DOC-001 (Documentation Accuracy)

### Advisory Findings

#### 1. No API Key Exposure in Deleted File

- **Location:** `lua/custom/plugins/ai.lua` (deleted)
- **Category:** Secrets Management
- **Status:** CLEAN

- **Observation:** The deleted ai.lua file contained configuration for two API-based plugins (Avante + Copilot) but **no embedded API keys, tokens, or secrets** in the file itself. Both plugins rely on external authentication (GitHub auth for Copilot, API provider keys in environment) and do not store credentials in the configuration file.

- **Verification:**
  - Git history of ai.lua scanned: No `api_key`, `token`, `secret`, or `password` patterns found
  - No base64-encoded strings detected in the file
  - No environment variable interpolation or dynamic secret loading in the plugin spec

- **Positive:** The deletion cleanly removes all traces of these plugins with no residual security concerns. No secrets were ever committed to version control.

## Cross-Task Analysis

This phase performs a **clean removal** with no new code introduced. The security posture is:

1. **Secrets Management:** PASS - No credentials were present in the deleted code or configuration
2. **Dependency Hygiene:** PARTIAL - Lock file has stale entries (not a security issue per se, but should be cleaned)
3. **Documentation Coherence:** NEEDS UPDATE - Documentation still references deleted plugins
4. **API Surface:** REDUCED - Two API-dependent plugins removed, reducing attack surface

## Dependency Status

| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| avante.nvim | [deleted] | ORPHANED | Lock file entry remains; should be cleaned |
| copilot.lua | [deleted] | ORPHANED | Lock file entry remains; should be cleaned |
| fzf-lua | [deleted] | ORPHANED | Lock file entry remains; should be cleaned |
| img-clip.nvim | [deleted] | ORPHANED | Lock file entry remains; should be cleaned |
| mini.pick | [deleted] | ORPHANED | Lock file entry remains; should be cleaned |

All remaining shared dependencies (nui.nvim, treesitter, plenary, dressing, telescope, nvim-cmp, nvim-web-devicons) are retained by other active plugin specifications and continue to be valid.

## Verification Checklist

- [x] Deleted file contains no API keys, tokens, or passwords
- [x] No orphaned credential references in remaining lua/ directory
- [x] No environment variable pollution in remaining config
- [x] No .env files inadvertently committed
- [x] Plugin deletion is complete (ai.lua not present)
- [x] No other plugin files reference deleted plugins
- [ ] lazy-lock.json cleaned (requires `:Lazy clean` command)
- [ ] Documentation updated to reflect removal

## Recommendations

1. **Before Shipping Phase 2:**
   - [ ] Run Neovim and execute `:Lazy clean` to remove orphaned lock file entries
   - [ ] Update README.md and SPEC.md per remediation steps above
   - [ ] Verify `:checkhealth` passes with no Copilot/Avante warnings

2. **Long-term:**
   - Consider adding a pre-commit hook to validate lock file consistency with active plugin specs
   - Consider a documentation-to-config linter to catch future divergence

## Conclusion

Phase 2 is **approved for shipping** with the caveat that two Important findings must be addressed:

1. Clean up the lazy-lock.json file (run `:Lazy clean` in Neovim)
2. Update README.md and SPEC.md to remove references to deleted plugins

The deletion itself is secure with no credential exposure. Once documentation and lock file hygiene are addressed, the phase will be fully compliant.
