# Phase 2 Research: Remove AI Plugins

**Research Date:** 2026-02-01
**Phase:** 2 - Remove AI Plugins (Avante + Copilot + all deps)
**Status:** Research Complete

---

## Executive Summary

Phase 2 focuses on the complete removal of the Avante.nvim AI assistant and its dependency chain. The primary file to delete is `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`. Most dependencies can be safely removed, but **nui.nvim must be retained** as it is a critical dependency for noice.nvim (scheduled for removal in Phase 5).

**Key Findings:**
- ✅ No Avante/Copilot keybinding groups exist in which-key.lua
- ✅ No references to Avante/Copilot outside of ai.lua
- ✅ Claude Code plugin is completely independent
- ⚠️ nui.nvim is shared by noice.nvim — MUST NOT be removed until Phase 5
- ✅ nvim-cmp, dressing.nvim, plenary.nvim, and nvim-web-devicons are used by other plugins
- ✅ fzf-lua, mini.pick, img-clip.nvim, and copilot.lua can be safely removed

---

## 1. Technology Options

### Option A: Delete ai.lua entirely (RECOMMENDED)
**Approach:** Remove `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua` and let lazy.nvim clean up orphaned plugins.

**Pros:**
- Clean, simple, atomic operation
- Lazy.nvim will automatically handle plugin cleanup on next start
- No risk of leaving orphaned code

**Cons:**
- None identified

**Maturity:** Established lazy.nvim workflow
**Community Support:** Official lazy.nvim cleanup process

### Option B: Manual plugin removal
**Approach:** Delete ai.lua, manually edit lazy-lock.json, manually delete plugin directories.

**Pros:**
- More explicit control

**Cons:**
- Error-prone
- lazy-lock.json will be regenerated anyway
- Risk of inconsistent state
- Unnecessary manual work

**Maturity:** N/A (anti-pattern)
**Community Support:** Not recommended by lazy.nvim maintainers

---

## 2. Recommended Approach

**Delete ai.lua and run `:Lazy clean`**

This is the standard lazy.nvim workflow for plugin removal:

1. Delete `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`
2. Restart Neovim
3. Run `:Lazy clean` to remove orphaned plugin directories
4. Verify removal with `:Lazy`

### Why this is the best choice:
- Aligns with lazy.nvim's design philosophy
- Minimal manual intervention
- Self-documenting (ai.lua is gone = AI plugins are gone)
- lazy.nvim handles lockfile updates automatically
- No risk of partial state

### Why alternatives were rejected:
- Option B (manual removal) is unnecessary, error-prone, and fights against lazy.nvim's automation

---

## 3. Plugin Inventory and Dependency Analysis

### Primary Plugin to Remove

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`

```lua
return {
  {
    'yetone/avante.nvim',
    event = 'VeryLazy',
    version = '*',
    opts = {
      provider = 'copilot',
      auto_suggestions_provider = 'copilot',
      behaviour = {
        auto_suggestions = true,
      },
    },
    build = 'make',
    dependencies = { ... }
  }
}
```

### Avante.nvim Dependencies (14 total)

| Plugin | Required By | Can Remove? | Notes |
|--------|-------------|-------------|-------|
| `nvim-treesitter/nvim-treesitter` | Many plugins | ❌ NO | Core dependency for syntax highlighting |
| `stevearc/dressing.nvim` | Standalone in custom/plugins/dressing.lua | ❌ NO | Independent plugin, NOT a transitive dep |
| `nvim-lua/plenary.nvim` | Telescope, many others | ❌ NO | Core utility library |
| `MunifTanjim/nui.nvim` | **noice.nvim** (Phase 5) | ❌ NO | **CRITICAL: Must keep until Phase 5** |
| `echasnovski/mini.pick` | Avante only | ✅ YES | Optional file selector, not used elsewhere |
| `nvim-telescope/telescope.nvim` | Standalone in custom/plugins/telescope.lua | ❌ NO | Independent plugin |
| `hrsh7th/nvim-cmp` | Standalone in custom/plugins/nvim-cmp.lua | ❌ NO | Independent plugin, core completion engine |
| `ibhagwan/fzf-lua` | Avante only | ✅ YES | Optional file selector, not used elsewhere |
| `nvim-tree/nvim-web-devicons` | Many plugins | ❌ NO | Icon provider for multiple plugins |
| `zbirenbaum/copilot.lua` | Avante only | ✅ YES | Copilot provider for Avante |
| `HakonHarnes/img-clip.nvim` | Avante only | ✅ YES | Image pasting support for Avante |
| `MeanderingProgrammer/render-markdown.nvim` | N/A | N/A | Commented out in ai.lua, never active |

### Plugins Confirmed Safe to Remove

1. **zbirenbaum/copilot.lua**
   - Purpose: GitHub Copilot integration for Avante
   - Used by: Avante only
   - Search results: Only referenced in ai.lua

2. **ibhagwan/fzf-lua**
   - Purpose: Optional file selector provider for Avante
   - Used by: Avante only
   - Note: Telescope uses `telescope-fzf-native.nvim` (different plugin)
   - Search results: Only referenced in ai.lua

3. **echasnovski/mini.pick**
   - Purpose: Optional file selector provider for Avante
   - Used by: Avante only
   - Note: mini.ai and mini.nvim are separate plugins, unaffected
   - Search results: Only referenced in ai.lua

4. **HakonHarnes/img-clip.nvim**
   - Purpose: Image pasting support for Avante
   - Used by: Avante only (nested dependency in ai.lua)
   - Search results: Only referenced in ai.lua

### Shared Dependencies (MUST KEEP)

1. **MunifTanjim/nui.nvim**
   - Used by:
     - `lua/custom/plugins/ai.lua` (line 18)
     - `lua/custom/plugins/noice.nvim` (line 9) **← Phase 5 removal target**
   - **ACTION:** Keep until Phase 5
   - Removal will be handled when noice.nvim is removed

2. **nvim-treesitter/nvim-treesitter**
   - Core dependency for syntax highlighting
   - Used by: Nearly every modern Neovim plugin
   - Standalone config in `lua/custom/plugins/treesitter.lua`

3. **stevearc/dressing.nvim**
   - Improves vim.ui.select and vim.ui.input
   - Standalone config in `lua/custom/plugins/dressing.lua`
   - Listed as Avante dependency, but actually independent

4. **nvim-lua/plenary.nvim**
   - Core utility library
   - Used by: Telescope, many plugins
   - Critical infrastructure dependency

5. **nvim-telescope/telescope.nvim**
   - Fuzzy finder
   - Standalone config in `lua/custom/plugins/telescope.lua`

6. **hrsh7th/nvim-cmp**
   - Autocompletion engine
   - Standalone config in `lua/custom/plugins/nvim-cmp.lua`
   - Scheduled for replacement in Phase 3 (blink.cmp migration)

7. **nvim-tree/nvim-web-devicons**
   - Icon provider
   - Used by: bufferline, lualine, telescope, oil.nvim, many others

---

## 4. Keybinding Analysis

### which-key.lua inspection

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/which-key.lua`

**Findings:**
- ✅ No Avante keybinding groups
- ✅ No Copilot keybinding groups
- Only contains Claude Code keybindings (`<leader>c` group)

**Current which-key spec:**
```lua
spec = {
  { '<leader>c', group = 'Claude Code' },
  { '<leader>cc', desc = 'Toggle Claude' },
  { '<leader>cf', desc = 'Focus Claude' },
  { '<leader>cm', desc = 'Select Model' },
  { '<leader>cs', desc = 'Send Selection', mode = 'v' },
  { '<leader>ca', desc = 'Accept Changes' },
  { '<leader>cd', desc = 'Reject Changes' },
}
```

**Conclusion:** No which-key updates required for Phase 2.

---

## 5. Code Reference Search Results

### Search Pattern: `avante|copilot|Avante|Copilot` (case-insensitive)

**Files with matches:**
- `lua/custom/plugins/ai.lua` ← **Only file with references**

**Specific matches:**
```
Line 3:  'yetone/avante.nvim',
Line 7:  provider = 'copilot',
Line 8:  auto_suggestions_provider = 'copilot',
Line 22: 'hrsh7th/nvim-cmp', -- autocompletion for avante commands and mentions
Line 25: 'zbirenbaum/copilot.lua', -- for providers='copilot'
Line 47: --     file_types = { 'markdown', 'Avante' },
Line 49: --   ft = { 'markdown', 'Avante' },
```

**Lines 47-49:** Commented out, no impact.

### Search Pattern: `fzf-lua|img-clip|mini\.pick`

**Files with matches:**
- `lua/custom/plugins/ai.lua` ← **Only file with references**

**Specific matches:**
```
Line 20: 'echasnovski/mini.pick', -- for file_selector provider mini.pick
Line 23: 'ibhagwan/fzf-lua', -- for file_selector provider fzf
Line 28: 'HakonHarnes/img-clip.nvim',
```

### Search Pattern: `nui\.nvim`

**Files with matches:**
- `lua/custom/plugins/ai.lua` (line 18)
- `lua/custom/plugins/noice.lua` (line 9) **← Phase 5 target**

**Conclusion:** nui.nvim MUST be retained until Phase 5.

### init.lua inspection

**File:** `/Users/lgbarn/.config/nvim/init.lua`

**Findings:**
- ✅ No direct references to Avante or Copilot
- Uses `{ import = 'custom.plugins' }` on line 596 to load all custom plugins
- Removing ai.lua will automatically exclude it from the import

---

## 6. Claude Code Independence Verification

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`

**Dependencies:**
```lua
dependencies = {
  'folke/snacks.nvim',
}
```

**Findings:**
- ✅ Claude Code has no dependency on Avante
- ✅ Claude Code has no dependency on Copilot
- ✅ Only depends on snacks.nvim (independent plugin)
- ✅ No shared keybindings with Avante (uses `<leader>c` group)

**Conclusion:** Claude Code is completely independent and unaffected by Phase 2.

---

## 7. Potential Risks and Mitigations

### Risk 1: nui.nvim removed prematurely
**Likelihood:** Medium (if not careful)
**Impact:** High - noice.nvim will break
**Mitigation:**
- Document clearly in PLAN.md that nui.nvim must NOT be removed
- Add comment to noice.nvim config noting the dependency
- Verify nui.nvim presence after `:Lazy clean`

### Risk 2: Lazy.nvim doesn't clean up orphaned plugins
**Likelihood:** Low
**Impact:** Low (cosmetic, wasted disk space)
**Mitigation:**
- Run `:Lazy clean` manually if automatic cleanup doesn't occur
- Verify cleanup with `:Lazy` UI
- Manually check `~/.local/share/nvim/lazy/` if needed

### Risk 3: User has unsaved Avante chats or config
**Likelihood:** Unknown (user-specific)
**Impact:** Low (data loss if applicable)
**Mitigation:**
- Check if Avante stores persistent data in `~/.local/share/nvim/` or `~/.cache/nvim/`
- Warn user to backup any important Avante data before deletion

### Risk 4: Accidentally removing wrong dependencies
**Likelihood:** Low (with proper verification)
**Impact:** High - could break nvim-cmp, Telescope, etc.
**Mitigation:**
- Let lazy.nvim handle dependency resolution automatically
- Only delete ai.lua, don't manually remove other plugins
- Test config immediately after cleanup

### Risk 5: Breaking changes during Neovim restart
**Likelihood:** Very Low
**Impact:** Medium (requires manual recovery)
**Mitigation:**
- Commit changes before restart (git safety net)
- Have backup of ai.lua if rollback needed
- Test in a clean Neovim instance first

---

## 8. Relevant Documentation Links

### Official Documentation

1. **lazy.nvim - Removing Plugins**
   - URL: https://github.com/folke/lazy.nvim#-plugin-spec
   - Description: Official guide on plugin management and cleanup
   - Key section: Deleting plugin files and running `:Lazy clean`

2. **Avante.nvim Repository**
   - URL: https://github.com/yetone/avante.nvim
   - Description: Original plugin documentation (for reference)
   - Relevant for: Understanding data storage locations

3. **nui.nvim - Shared Dependency**
   - URL: https://github.com/MunifTanjim/nui.nvim
   - Description: UI component library
   - Relevant for: Understanding why it's a noice.nvim dependency

### Related Discussions

4. **lazy.nvim Issue #123 - Dependency Resolution**
   - URL: https://github.com/folke/lazy.nvim/discussions/123
   - Description: How lazy.nvim handles shared dependencies
   - Key point: Shared deps are kept if ANY plugin needs them

5. **Neovim v0.10 Breaking Changes**
   - URL: https://neovim.io/doc/user/news-0.10.html
   - Description: Compatibility notes for Phase 1 fixes
   - Relevant for: Understanding why ai.lua might have compatibility issues

---

## 9. Implementation Considerations

### 9.1 Integration Points

**Avante.nvim integration points:**
- None identified outside of ai.lua
- No global variables set
- No autocmds outside plugin scope
- No shared state with other plugins

**Cleanup verification:**
After removal, verify:
```vim
:lua print(vim.inspect(package.loaded['avante']))  " Should be nil
:lua print(vim.inspect(package.loaded['copilot']))  " Should be nil
```

### 9.2 Migration Concerns

**No migration needed** - this is a pure removal, not a replacement.

If user wants AI assistance in the future:
- Claude Code plugin already provides AI integration
- Alternative: copilot.vim (official GitHub plugin)
- Alternative: codeium.nvim (free Copilot alternative)

### 9.3 Performance Implications

**Positive impacts:**
- Reduced startup time (one less VeryLazy plugin)
- Reduced memory usage (Avante loaded on VeryLazy event)
- Fewer plugin update checks
- Cleaner `:Lazy` UI

**Negative impacts:**
- None identified (this is a removal, not a replacement)

**Expected improvements:**
- Startup time: ~10-50ms faster (estimated, depends on system)
- Memory: ~5-20MB freed (estimated, depends on usage)

### 9.4 Testing Strategy

**Pre-removal checklist:**
1. ✅ Backup current config (git commit)
2. ✅ Document current plugin count (`:Lazy`)
3. ✅ Note current startup time (`:Lazy profile`)

**Post-removal verification:**
1. Neovim starts without errors
2. `:checkhealth` shows no Avante-related warnings
3. `:Lazy` shows ai.lua plugins removed
4. nui.nvim still present (for noice.nvim)
5. nvim-cmp still works
6. Telescope still works
7. Claude Code still works

**Rollback plan:**
```bash
# If issues arise
git restore lua/custom/plugins/ai.lua
# Restart Neovim
# Run :Lazy sync
```

### 9.5 File System Impact

**Directories to be cleaned:**
- `~/.local/share/nvim/lazy/avante.nvim/`
- `~/.local/share/nvim/lazy/copilot.lua/`
- `~/.local/share/nvim/lazy/fzf-lua/` (if not used elsewhere)
- `~/.local/share/nvim/lazy/mini.pick/`
- `~/.local/share/nvim/lazy/img-clip.nvim/`

**Potential data locations:**
- `~/.cache/nvim/avante/` (check for cached data)
- `~/.local/state/nvim/avante/` (check for state files)

**Recommended pre-deletion check:**
```bash
find ~/.local/share/nvim/lazy -name "*avante*" -o -name "*copilot*"
find ~/.cache/nvim -name "*avante*" -o -name "*copilot*"
find ~/.local/state/nvim -name "*avante*" -o -name "*copilot*"
```

---

## 10. Known Limitations and Edge Cases

### 10.1 Lazy.nvim Lockfile

**Behavior:** lazy-lock.json will be automatically updated on next Neovim start.

**Edge case:** If user has manually pinned Avante version in lockfile:
- Solution: Delete lockfile entry manually, or let lazy.nvim regenerate it

### 10.2 Build Artifacts

**Avante.nvim has `build = 'make'`** - this creates compiled artifacts.

**Potential issue:** Build artifacts may persist after plugin removal.

**Mitigation:** `:Lazy clean` should handle this, but verify:
```bash
ls ~/.local/share/nvim/lazy/avante.nvim/  # Should not exist after cleanup
```

### 10.3 Shared Dependency Version Conflicts

**Current situation:** nui.nvim is required by both Avante and noice.nvim.

**Potential issue:** If Avante pinned a specific nui.nvim version, removing it might cause version drift.

**Mitigation:** Let lazy.nvim manage versions automatically. If issues arise, check `:Lazy log nui.nvim`.

### 10.4 User Data Preservation

**Unknown:** Whether user has Avante chat history or custom templates.

**Recommendation:** Before deletion, ask user:
```
Do you have any Avante chat history or custom configurations you want to preserve?
If so, backup these directories:
- ~/.local/share/nvim/avante/
- ~/.cache/nvim/avante/
- ~/.config/nvim/avante/ (if exists)
```

---

## 11. Cross-Reference with Other Phases

### Phase 1 (Completed)
- ✅ Fixed foundation (Dashboard, Mason, 0.10 shim)
- ✅ Fixed snacks.nvim loading
- No conflicts with Phase 2

### Phase 3 (Pending)
- Migrate from nvim-cmp to blink.cmp
- **Important:** nvim-cmp is currently used by Avante, but will be retained as a shared dependency until Phase 3
- Phase 2 removal does NOT impact Phase 3 timeline

### Phase 4 (Pending)
- Expand LSP and Treesitter coverage
- No conflicts with Phase 2

### Phase 5 (Pending)
- Partial snacks.nvim migration (remove noice.nvim)
- **Critical dependency:** Phase 5 will remove nui.nvim
- nui.nvim must be retained in Phase 2

### Phase 6 (Pending)
- Code cleanup and optimization
- Phase 2 cleanup will simplify Phase 6 work

---

## 12. Research Completeness Assessment

### Areas Fully Researched
- ✅ Plugin dependency tree
- ✅ Shared dependency analysis
- ✅ Keybinding conflicts
- ✅ Code reference search
- ✅ Claude Code independence
- ✅ which-key.lua updates (none needed)
- ✅ init.lua references (none found)

### Areas Requiring User Input
- ⚠️ Avante user data preservation (unknown if user has important data)
- ⚠️ User's desire to keep any Avante configuration for future reference

### Areas Not Researched (Out of Scope)
- Alternative AI plugin recommendations (user already has Claude Code)
- Performance benchmarks (estimations provided instead)
- Avante plugin internals (not needed for removal)

---

## 13. Recommended Next Steps

1. **Create PLAN.md** based on this research
2. **Ask user** about Avante data preservation (if applicable)
3. **Create git commit** before starting Phase 2
4. **Delete ai.lua**
5. **Restart Neovim**
6. **Run `:Lazy clean`**
7. **Verify** all tests in section 9.4
8. **Document results** in RESULTS.md

---

## Appendix A: Complete File Listing

### Files Analyzed
1. `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua` ← **Deletion target**
2. `/Users/lgbarn/.config/nvim/lua/custom/plugins/which-key.lua` ✅ No updates needed
3. `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua` ✅ Independent
4. `/Users/lgbarn/.config/nvim/lua/custom/plugins/noice.lua` ⚠️ Shares nui.nvim
5. `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua` ✅ Shared dep, keep
6. `/Users/lgbarn/.config/nvim/lua/custom/plugins/dressing.lua` ✅ Shared dep, keep
7. `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua` ✅ Shared dep, keep
8. `/Users/lgbarn/.config/nvim/init.lua` ✅ No references

### Search Patterns Used
1. `avante|copilot|Avante|Copilot` (case-insensitive) → Only ai.lua
2. `fzf-lua|img-clip|mini\.pick` → Only ai.lua
3. `nui\.nvim` → ai.lua + noice.lua

---

## Appendix B: Dependency Removal Matrix

| Plugin | Remove? | Reason | Phase |
|--------|---------|--------|-------|
| avante.nvim | ✅ YES | Primary deletion target | 2 |
| copilot.lua | ✅ YES | Avante-only dependency | 2 |
| fzf-lua | ✅ YES | Avante-only dependency | 2 |
| mini.pick | ✅ YES | Avante-only dependency | 2 |
| img-clip.nvim | ✅ YES | Avante-only dependency | 2 |
| nui.nvim | ❌ NO | Shared with noice.nvim | 5 |
| nvim-cmp | ❌ NO | Independent plugin | 3 |
| dressing.nvim | ❌ NO | Independent plugin | - |
| plenary.nvim | ❌ NO | Core dependency | - |
| telescope.nvim | ❌ NO | Independent plugin | - |
| nvim-treesitter | ❌ NO | Core dependency | - |
| nvim-web-devicons | ❌ NO | Core dependency | - |
| render-markdown.nvim | N/A | Already commented out | - |

---

**Research completed by:** Claude (Domain Researcher)
**Confidence Level:** High
**Ready for PLAN.md creation:** Yes
