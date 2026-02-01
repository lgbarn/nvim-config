# Technical Concerns

## Priority Legend
- **P0**: Critical - Breaks functionality or causes data loss
- **P1**: High - Significant impact on usability or performance
- **P2**: Medium - Quality of life or maintainability issues
- **P3**: Low - Minor cleanup or future-proofing

---

## P0 - Critical Issues

### 1. Broken Dashboard Commands (Alpha Dashboard)
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/alpha.lua`
**Lines**: 43, 46
**Impact**: Dashboard buttons reference non-existent commands

**Evidence**:
```lua
dashboard.button('SPC ee', '  > Toggle file explorer', '<cmd>NvimTreeToggle<CR>'),
dashboard.button('SPC wr', '󰁯  > Restore Session For Current Directory', '<cmd>SessionRestore<CR>'),
```

**Issue**:
- Line 43: `NvimTreeToggle` command doesn't exist (nvim-tree was removed, replaced with oil.nvim)
- Line 46: `SessionRestore` command doesn't exist (using persistence.nvim, not auto-session)

**Fix Required**:
- Replace `<cmd>NvimTreeToggle<CR>` with `<cmd>Oil<CR>` or `-`
- Replace `<cmd>SessionRestore<CR>` with `<cmd>lua require('persistence').load()<CR>`

---

## P1 - High Priority Issues

### 2. AI Plugin Overlap and Competition
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/claudecode.lua`

**Impact**: Three AI assistants (Avante, Copilot, Claude Code) may cause conflicts

**Evidence**:
- Avante configured with `provider = 'copilot'` and `auto_suggestions_provider = 'copilot'`
- Copilot.lua is a dependency of Avante
- Claude Code is separately configured for terminal and code assistance
- All three load on different events (VeryLazy, cmd/keys)

**Concerns**:
- Completion interference: Copilot inline completions may conflict with nvim-cmp
- Resource usage: Multiple AI backends running simultaneously
- Unclear division of responsibility despite SPEC.md's stated strategy
- No explicit configuration to prevent suggestion conflicts

**Risk**: Medium-High. While documented as "managed by using each for different purposes," no technical guardrails prevent overlap.

---

### 3. Copilot Missing from Plugin List
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua`
**Line**: 25

**Evidence**:
```lua
'zbirenbaum/copilot.lua', -- for providers='copilot'
```

**Issue**: Copilot is listed as a *dependency* of Avante but has no standalone configuration file. If Avante is disabled/removed, Copilot configuration would be lost.

**Risk**: Fragile dependency chain. The SPEC.md claims "Copilot for inline completions" but the primary use is buried as an Avante dependency.

---

### 4. Noice Plugin with Empty Configuration
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/noice.lua`
**Lines**: 4-6

**Evidence**:
```lua
opts = {
  -- add any options here
},
```

**Issue**: Plugin is loaded but completely unconfigured. This can cause:
- Default behavior that may not align with user expectations
- Performance overhead from UI replacements without customization
- Potential conflicts with cmdline/messages if not properly tuned

**Risk**: Noice replaces core Neovim UI components. Running it with zero configuration is risky.

---

### 5. Auto-install Versions Set to Wildcard
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/bufferline.lua:4`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua:5`

**Evidence**:
```lua
version = '*', -- Set this to "*" to always pull the latest release version
```

**Issue**: While `lazy-lock.json` exists, the wildcard `version = '*'` means:
- `lazy.nvim` will always fetch the latest release on `:Lazy update`
- Breaking changes can be introduced unexpectedly
- Less reproducible builds across machines before lock file sync

**Risk**: Medium. Lock file mitigates this, but explicit version pinning is safer for production configs.

---

### 6. Build Commands Without Error Handling
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua:13` - `build = 'make'`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua:13` - `build = 'make install_jsregexp'`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua:6` - `build = 'make'`

**Issue**: No checks for:
- Presence of `make` command
- Build toolchain (gcc, clang, etc.)
- Build failure handling

**Risk**: Silent failures on systems without build tools. Plugins may not work correctly, leading to confusing errors.

---

## P2 - Medium Priority Issues

### 7. Treesitter Parser Mismatch
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua`
**Lines**: 17-28
**SPEC.md**: Line 367

**Evidence**:
- Treesitter config has 9 parsers: `bash, json, lua, markdown, markdown_inline, query, terraform, vim, vimdoc, yaml`
- SPEC.md claims 10 parsers and lists `python` as included
- Python debugging is configured (debug.lua) but Python parser not in ensure_installed

**Issue**: Missing Python parser may affect:
- Python syntax highlighting
- Python debugging experience
- Python file navigation with Treesitter

**Fix**: Add `'python'` to `ensure_installed` table

---

### 8. Session Auto-Restore Without Safeguards
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/auto-session.lua`
**Lines**: 34-42

**Evidence**:
```lua
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    if vim.fn.argc() == 0 then
      require('persistence').load()
    end
  end,
})
```

**Concerns**:
- Auto-restores session on every `nvim` invocation without arguments
- No check for corrupted session files
- No escape hatch if session causes startup failures
- Nested autocmd may cause issues (though `nested = true` is set)

**Risk**: If a session becomes corrupted or contains problematic state, user may be locked into a broken config requiring manual intervention.

---

### 9. Linting Triggers on Every Edit (Performance)
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`
**Lines**: 18-23

**Evidence**:
```lua
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    lint.try_lint()
  end,
})
```

**Issue**: Linting runs on:
- `BufEnter`: Every buffer switch
- `BufWritePost`: After save (reasonable)
- `InsertLeave`: After every edit session

**Concern**: For large files or slow linters (pylint can be slow), this may cause:
- Editor lag when switching buffers
- Repeated linting on quick buffer switches
- Battery drain on laptops

**Recommendation**: Consider debouncing or removing `BufEnter` trigger.

---

### 10. Formatting Timeout Too Aggressive
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:29`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/formatting.lua:37`

**Evidence**:
```lua
timeout_ms = 1000,
```

**Issue**: 1-second timeout for formatters may be too short for:
- Large Terraform files (terraform_fmt can be slow on complex modules)
- Large Python files with many imports (isort + black chain)
- Network-based formatters

**Risk**: Format-on-save may silently fail for large files, leaving code unformatted without clear feedback.

---

### 11. Pre-commit Command Wrapper Fragility
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`
**Lines**: 30-47

**Evidence**:
```lua
local original = require('precommit').execute
pcall(vim.api.nvim_del_user_command, 'Precommit')
vim.api.nvim_create_user_command('Precommit', function()
  -- custom logic
  original()
end, {})
```

**Issue**: This pattern is fragile because:
- Relies on internal plugin implementation (`require('precommit').execute`)
- Deletes and re-creates the user command (race condition risk)
- If plugin changes its API, this silently breaks
- `pcall` hides deletion errors

**Risk**: Plugin updates may break this custom wrapper without warning.

---

### 12. Mason Auto-installation May Fail Silently
**File**: `/Users/lgbarn/.config/nvim/init.lua`
**Lines**: 539-543

**Evidence**:
```lua
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua', -- Used to format Lua code
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }
```

**Issue**:
- Only `lua_ls` and `stylua` are auto-installed
- Formatters/linters referenced in configs (prettier, black, isort, eslint_d, pylint, terraform_fmt) are NOT in `ensure_installed`
- No validation that required tools are available

**Risk**: Formatting and linting will fail on fresh installs until tools are manually installed via `:Mason`.

---

### 13. Debugger Hardcoded Paths (Bash Debug Adapter)
**File**: `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`
**Lines**: 163, 172-173

**Evidence**:
```lua
command = vim.fn.stdpath 'data' .. '/mason/packages/bash-debug-adapter/bash-debug-adapter',
pathBashdb = vim.fn.stdpath 'data' .. '/mason/packages/bash-debug-adapter/extension/bashdb_dir/bashdb',
pathBashdbLib = vim.fn.stdpath 'data' .. '/mason/packages/bash-debug-adapter/extension/bashdb_dir',
```

**Issue**: Paths assume specific Mason package structure that may change. No validation that files exist.

**Risk**: Bash debugging silently fails if Mason installs to different location or package structure changes.

---

## P3 - Low Priority Issues

### 14. Commented Code in LSP Config
**File**: `/Users/lgbarn/.config/nvim/init.lua`
**Lines**: 497-508

**Evidence**:
```lua
local servers = {
  -- clangd = {},
  -- gopls = {},
  -- pyright = {},
  -- rust_analyzer = {},
  -- ts_ls = {},
```

**Issue**: Large block of commented LSP servers clutters the config. Given the modular plugin structure, these could be in separate files or removed entirely.

---

### 15. Oil.nvim Custom Folder Skip List
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`
**Lines**: 28-29

**Evidence**:
```lua
local folder_skip = { 'dev-tools.locks', 'dune.lock', '_build' }
```

**Issue**: These appear to be OCaml/Dune-specific folders, but SPEC.md doesn't mention OCaml as a language in scope. This suggests config drift from another project or past use case.

---

### 16. Kickstart Template Comments Retained
**File**: `/Users/lgbarn/.config/nvim/init.lua`
**Lines**: 1-85

**Evidence**: Large Kickstart.nvim template header still present

**Issue**: SPEC.md explicitly states: "Fully independent from kickstart.nvim (no upstream tracking)". The retained template header contradicts this and adds 84 lines of unused documentation.

---

### 17. Global Function Definition
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/oil.lua`
**Line**: 6

**Evidence**:
```lua
_G.CustomOilBar = function()
```

**Issue**: Defining functions in global namespace (`_G`) is generally discouraged in Lua. While it works for winbar, it pollutes the global scope.

**Better Practice**: Use module-local functions or vim.api namespaces.

---

### 18. Missing Nerd Font Validation
**File**: `/Users/lgbarn/.config/nvim/init.lua`
**Line**: 94

**Evidence**:
```lua
vim.g.have_nerd_font = true
```

**Issue**: Hardcoded to `true`, but SPEC.md states "Nerd Font: **Yes** - Hard requirement". No runtime validation that a Nerd Font is actually installed. If it's not, icons will render as broken glyphs.

**Recommendation**: Add validation or at minimum a health check.

---

### 19. Incomplete Error Handling in Alpha Name Lookup
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/alpha.lua`
**Lines**: 9-23

**Evidence**:
```lua
local handle = io.popen([[dscl . -read /Users/$(whoami) RealName 2>/dev/null | tail -1 | awk '{print $1}']])
if not handle then
  return os.getenv 'USER' or 'there'
end
```

**Issue**: While there's a fallback for `handle == nil`, the `dscl` command:
- Is macOS-specific (no cross-platform consideration, though SPEC.md says macOS-only)
- Executes shell command on every Neovim start
- Could fail or return unexpected data if user account has no RealName set

**Note**: This is low priority since SPEC.md explicitly states "Platform: macOS only."

---

### 20. Lazy Loading of Snacks May Break ClaudeCode
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua`
**Lines**: 1-14

**Evidence**:
```lua
{
  'folke/snacks.nvim',
  lazy = true, -- Load on-demand when Claude Code needs terminal
```

**Issue**: ClaudeCode depends on snacks.nvim for terminal. With `lazy = true` and no explicit loading trigger:
- Snacks won't load until explicitly required
- ClaudeCode may call terminal functions before snacks is loaded
- Comment suggests it loads "when Claude Code needs terminal" but there's no `lazy.nvim` mechanism to ensure this

**Risk**: Terminal features in ClaudeCode may fail on first invocation.

---

### 21. No Git Availability Check
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/lazygit.lua`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/gitsigns.lua`
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`

**Issue**: Multiple plugins depend on Git being installed, but no validation. If Git is missing:
- Gitsigns will silently fail to show hunks
- LazyGit keybinding will error
- Pre-commit branch detection will fail

**Note**: SPEC.md lists Git as required, but no health check enforces this.

---

### 22. Telescope Frecency Database Location Unspecified
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua`
**Lines**: 26-32

**Evidence**:
```lua
extensions = {
  frecency = {
    show_scores = true,
    show_unindexed = true,
    ignore_patterns = { '*.git/*', '*/tmp/*' },
    disable_devicons = false,
  },
},
```

**Issue**: Telescope-frecency creates a database to track file access patterns. Default location is `~/.local/share/nvim/telescope-frecency.sqlite3`, which is not in `.gitignore`.

**Risk**: Database could be accidentally committed if someone adds files from that directory.

---

### 23. Python Debugging Setup Missing Virtual Environment Detection
**File**: `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`
**Line**: 146

**Evidence**:
```lua
require('dap-python').setup()
```

**Issue**: `dap-python.setup()` with no arguments uses system Python. For Infrastructure/DevOps work with virtual environments, this may use the wrong interpreter.

**Best Practice**: Should be `require('dap-python').setup('~/.virtualenvs/debugpy/bin/python')` or auto-detect from project.

---

## Security Concerns

### 24. No Sensitive Path Exclusions in Telescope
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua`

**Issue**: No file search exclusions for:
- `.env` files (may contain secrets)
- `credentials.json`, `*.pem`, `*.key` files
- Terraform state files (may contain sensitive outputs)
- `~/.aws/`, `~/.ssh/` directories

**Risk**: Accidental viewing or selecting of sensitive files via Telescope search.

**Recommendation**: Add exclusions to `defaults.file_ignore_patterns`:
```lua
file_ignore_patterns = { '%.env$', 'credentials%.json', '%.tfstate', '%.pem$', '%.key$' },
```

---

### 25. Lazy-lock.json Not Excluded from Git
**File**: `/Users/lgbarn/.config/nvim/.gitignore`
**Line**: 7

**Evidence**:
```
lazy-lock.json
```

**Issue**: Lock file IS in gitignore. This means plugin versions are not tracked in version control.

**Concern**: While this prevents lock file churn in commits, it also means:
- Can't reproduce exact plugin versions on another machine
- Can't easily roll back to known-good plugin versions
- Different machines may have different versions

**Best Practice**: Most projects check in lock files for reproducibility. This is a design choice to document.

---

## Performance Concerns

### 26. Many Plugins Loaded on VeryLazy
**Files**:
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/ai.lua:4` - Avante
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/flash.lua:3` - Flash
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/noice.lua:3` - Noice
- `/Users/lgbarn/.config/nvim/lua/custom/plugins/which-key.lua` (implied)

**Issue**: `VeryLazy` means "after UI loads," but multiple heavy plugins loading simultaneously can cause:
- Noticeable lag after startup
- Competing resource usage

**Recommendation**: Consider staggering or using more specific events for some plugins.

---

### 27. No Lazy Loading for Completion Sources
**File**: `/Users/lgbarn/.config/nvim/lua/custom/plugins/nvim-cmp.lua`
**Line**: 3

**Evidence**:
```lua
event = 'InsertEnter',
```

**Issue**: All completion sources load on first `InsertEnter`. For Infrastructure/DevOps work, not all sources are needed in all filetypes:
- LSP: needed everywhere
- LuaSnip: only useful in languages with configured snippets
- Buffer: useful everywhere
- Path: useful in shell/config files

**Optimization Opportunity**: Filetype-specific completion source loading.

---

## Deprecation Risk

### 28. Potential Neovim 0.11 API Changes
**File**: `/Users/lgbarn/.config/nvim/init.lua`
**Lines**: 403-409

**Evidence**:
```lua
local function client_supports_method(client, method, bufnr)
  if vim.fn.has 'nvim-0.11' == 1 then
    return client:supports_method(method, bufnr)
  else
    return client.supports_method(method, { bufnr = bufnr })
  end
end
```

**Status**: System is running Neovim v0.11.5, so the new API path is active. However, this shim code can be removed now that 0.10 support isn't needed.

---

## Tech Debt Summary

| Category | Count | Severity |
|----------|-------|----------|
| Broken functionality | 1 | P0 |
| Plugin conflicts/overlap | 7 | P1 |
| Configuration gaps | 6 | P2 |
| Code quality issues | 8 | P3 |
| Security concerns | 2 | P2 |
| Performance concerns | 2 | P2 |

**Total Issues**: 28

---

## Recommended Action Plan

### Immediate (P0)
1. Fix broken dashboard commands in `alpha.lua`

### Short-term (P1)
1. Resolve or document AI plugin strategy (consider removing Avante if unused)
2. Add configuration to Noice or remove it
3. Add Mason ensure_installed for all used formatters/linters
4. Consider pinning plugin versions or documenting wildcard version strategy

### Medium-term (P2)
1. Add Python to Treesitter ensure_installed
2. Add safeguards to session auto-restore
3. Optimize linting triggers (remove BufEnter)
4. Increase formatting timeout or make it configurable
5. Add sensitive file exclusions to Telescope
6. Consider checking in lazy-lock.json for reproducibility

### Low-priority (P3)
1. Remove Kickstart header if truly independent
2. Clean up commented LSP servers
3. Review and remove unused folder skip patterns in Oil
4. Add Nerd Font validation health check
5. Improve snacks.nvim lazy loading for ClaudeCode

---

## Notes

This configuration is generally well-structured with good modular organization. The main concerns are:
1. **Broken references** from past plugin removals (nvim-tree, auto-session)
2. **AI plugin strategy** needs technical implementation to match documented intent
3. **Missing dependency validation** for external tools
4. **Performance optimization** opportunities in lazy loading and event triggers

The codebase shows signs of evolution (comments about tmux.nvim removal, Flash keybinding changes) which is healthy, but some cleanup of artifacts would improve maintainability.
