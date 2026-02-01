# Testing & Quality Infrastructure

> Testing mechanisms, health checks, validation systems, and quality assurance practices for this Neovim configuration.

---

## Table of Contents

1. [Overview](#overview)
2. [Health Check System](#health-check-system)
3. [Linting & Formatting](#linting--formatting)
4. [CI/CD Pipeline](#cicd-pipeline)
5. [Manual Testing Procedures](#manual-testing-procedures)
6. [Plugin Validation](#plugin-validation)
7. [Debugging Tools](#debugging-tools)
8. [Quality Metrics](#quality-metrics)

---

## Overview

### Testing Philosophy

This Neovim configuration does **not** have traditional unit tests. Instead, it relies on:

1. **Built-in health checks** - Neovim's `:checkhealth` system
2. **Linting and formatting** - Automated code quality via StyLua
3. **Plugin lock files** - Reproducible builds via `lazy-lock.json`
4. **Manual validation** - Real-world usage and visual inspection
5. **CI checks** - GitHub Actions for formatting verification

### Test Coverage

**No automated tests exist for:**
- Plugin configuration correctness
- Keybinding functionality
- LSP integration
- UI rendering

**Quality is ensured through:**
- Consistent code formatting (StyLua)
- Dependency locking (lazy.nvim)
- Health check validation (`:checkhealth`)
- Pre-commit hooks (optional, via precommit.nvim)

---

## Health Check System

### Kickstart Health Check

**File:** `/Users/lgbarn/.config/nvim/lua/kickstart/health.lua`

Custom health check module that validates the environment:

```lua
return {
  check = function()
    vim.health.start 'kickstart.nvim'

    -- Check Neovim version
    check_version()

    -- Check external dependencies
    check_external_reqs()
  end,
}
```

### What It Checks

**1. Neovim Version:**
```lua
local check_version = function()
  if vim.version.ge(vim.version(), '0.10-dev') then
    vim.health.ok(string.format("Neovim version is: '%s'", verstr))
  else
    vim.health.error(string.format("Neovim out of date: '%s'", verstr))
  end
end
```

**2. External Executables:**
```lua
local check_external_reqs = function()
  for _, exe in ipairs { 'git', 'make', 'unzip', 'rg' } do
    local is_executable = vim.fn.executable(exe) == 1
    if is_executable then
      vim.health.ok(string.format("Found executable: '%s'", exe))
    else
      vim.health.warn(string.format("Could not find executable: '%s'", exe))
    end
  end
end
```

**Required tools checked:**
- `git` - Version control
- `make` - Build tool for native extensions
- `unzip` - Archive extraction
- `rg` (ripgrep) - Fast text search

### Running Health Checks

**Command:**
```vim
:checkhealth
```

**Check specific module:**
```vim
:checkhealth kickstart
:checkhealth lazy
:checkhealth mason
:checkhealth telescope
```

**What to look for:**
- ✅ Green "OK" - Everything working
- ⚠️  Yellow "WARN" - Optional feature missing
- ❌ Red "ERROR" - Critical issue

**Example output:**
```
kickstart.nvim
  System Information: {...}
  ✅ Neovim version is: '0.10.0'
  ✅ Found executable: 'git'
  ✅ Found executable: 'make'
  ✅ Found executable: 'unzip'
  ✅ Found executable: 'rg'
```

### Plugin Health Checks

Plugins provide their own health checks:

**Mason:**
- Verifies LSP servers installed
- Checks for broken installations

**Telescope:**
- Validates fzf-native compilation
- Checks for ripgrep availability

**LSP:**
- Per-language server status
- Configuration errors

---

## Linting & Formatting

### StyLua - Lua Formatter

**Configuration:** `/Users/lgbarn/.config/nvim/.stylua.toml`

```toml
column_width = 160
line_endings = "Unix"
indent_type = "Spaces"
indent_width = 2
quote_style = "AutoPreferSingle"
call_parentheses = "None"
```

**Installation:**
- Auto-installed by Mason (see `init.lua` line 541)
- Also available via Homebrew: `brew install stylua`

**Usage:**

```bash
# Check formatting (dry-run)
stylua --check .

# Format all Lua files
stylua .

# Format specific file
stylua init.lua
```

**Integration:**
- **Format on save**: Enabled via conform.nvim
- **Manual format**: `<leader>mp` keymap
- **Timeout**: 1000ms (synchronous formatting)

**Conform.nvim configuration:**
```lua
-- File: lua/custom/plugins/formatting.lua
formatters_by_ft = {
  lua = { 'stylua' },
}
format_on_save = {
  lsp_fallback = true,
  async = false,
  timeout_ms = 1000,
}
```

### Language-Specific Linting

**Linter:** nvim-lint
**Configuration:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/linting.lua`

**Supported languages:**
```lua
lint.linters_by_ft = {
  javascript = { 'eslint_d' },
  typescript = { 'eslint_d' },
  javascriptreact = { 'eslint_d' },
  typescriptreact = { 'eslint_d' },
  svelte = { 'eslint_d' },
  python = { 'pylint' },
}
```

**Auto-lint triggers:**
```lua
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    lint.try_lint()
  end,
})
```

**Manual trigger:**
- Keymap: `<leader>l`
- Command: Runs `lint.try_lint()`

### Language-Specific Formatters

**Conform.nvim configuration:**
```lua
formatters_by_ft = {
  javascript = { 'prettier' },
  typescript = { 'prettier' },
  javascriptreact = { 'prettier' },
  typescriptreact = { 'prettier' },
  svelte = { 'prettier' },
  css = { 'prettier' },
  html = { 'prettier' },
  json = { 'prettier' },
  yaml = { 'prettier' },
  markdown = { 'prettier' },
  graphql = { 'prettier' },
  liquid = { 'prettier' },
  lua = { 'stylua' },
  python = { 'isort', 'black' },  -- Runs in order
  terraform = { 'terraform_fmt' },
  tf = { 'terraform_fmt' },
}
```

---

## CI/CD Pipeline

### GitHub Actions

**File:** `/Users/lgbarn/.config/nvim/.github/workflows/stylua.yml`

```yaml
name: Check Lua Formatting
on: pull_request_target

jobs:
  stylua-check:
    if: github.repository == 'nvim-lua/kickstart.nvim'
    name: Stylua Check
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v2
        with:
          ref: ${{ github.event.pull_request.head.sha }}
      - name: Stylua Check
        uses: JohnnyMorganz/stylua-action@v3
        with:
          token: ${{ secrets.GITHUB_TOKEN }}
          version: latest
          args: --check .
```

**What it does:**
1. Triggered on pull requests
2. Checks out PR code
3. Runs `stylua --check .` to verify formatting
4. Fails CI if any files need formatting

**Note:** The workflow references `nvim-lua/kickstart.nvim`, which is the upstream repository. For this fork, the check won't run unless the repository condition is updated.

### No Other CI Checks

**What's NOT tested in CI:**
- Plugin loading
- Keybinding functionality
- LSP server integration
- Neovim version compatibility
- External dependency availability

---

## Manual Testing Procedures

### Pre-Release Checklist

**Before committing changes:**

1. **Format all code:**
   ```bash
   stylua .
   ```

2. **Run health checks:**
   ```vim
   :checkhealth
   ```

3. **Test plugin loading:**
   ```vim
   :Lazy
   ```
   - Verify all plugins loaded successfully
   - Check for errors in Lazy UI

4. **Test LSP:**
   ```vim
   :LspInfo
   ```
   - Verify language servers attach
   - Test go-to-definition, references, etc.

5. **Test formatters:**
   - Open a file
   - Press `<leader>mp`
   - Verify formatting works

6. **Test linters:**
   - Introduce an intentional error
   - Press `<leader>l`
   - Verify diagnostics appear

### After Plugin Updates

**When running `:Lazy update`:**

1. **Read changelog:** Check for breaking changes
2. **Test affected features:** Manually verify functionality
3. **Check health:** `:checkhealth <plugin>`
4. **Commit lock file:** `git add lazy-lock.json`

### New Plugin Installation

**Process:**

1. **Create plugin file:**
   ```bash
   touch lua/custom/plugins/new-plugin.lua
   ```

2. **Add configuration:**
   ```lua
   return {
     'author/plugin-name',
     config = function()
       require('plugin-name').setup {}
     end,
   }
   ```

3. **Restart Neovim:**
   ```bash
   nvim
   ```
   - Lazy.nvim auto-installs new plugins

4. **Verify installation:**
   ```vim
   :Lazy
   ```

5. **Test functionality:**
   - Exercise plugin features
   - Check for errors with `:messages`

6. **Format code:**
   ```bash
   stylua lua/custom/plugins/new-plugin.lua
   ```

7. **Update documentation:**
   - Add to `README.md` plugin table
   - Update `SPEC.md` if needed

---

## Plugin Validation

### Plugin Lock File

**File:** `/Users/lgbarn/.config/nvim/lazy-lock.json`

**Purpose:**
- Locks all plugin versions
- Ensures reproducible builds
- Prevents surprise updates

**Format:**
```json
{
  "Comment.nvim": { "branch": "master", "commit": "abc123..." },
  "telescope.nvim": { "branch": "0.1.x", "commit": "def456..." }
}
```

**Management:**

```vim
" Update all plugins
:Lazy update

" Sync to lock file
:Lazy restore

" Check lock status
:Lazy
```

**Best practice:**
- Commit `lazy-lock.json` to git
- Review changes before committing updates
- Test after bulk updates

### Dependency Resolution

**Lazy.nvim handles:**
- Automatic dependency installation
- Load order based on dependencies
- Circular dependency detection

**Example from nvim-cmp:**
```lua
dependencies = {
  'hrsh7th/cmp-buffer',
  'hrsh7th/cmp-path',
  'hrsh7th/cmp-nvim-lsp',
  -- ...
}
```

All dependencies auto-install when parent plugin loads.

---

## Debugging Tools

### Debug Adapter Protocol (DAP)

**File:** `/Users/lgbarn/.config/nvim/lua/kickstart/plugins/debug.lua`

**Supported languages:**
- Go (delve)
- Python (debugpy)
- Lua/Neovim (one-small-step-for-vimkind)
- Bash (bash-debug-adapter)

**Key bindings:**
```lua
<F5>         -- Start/Continue debugging
<F1>         -- Step Into
<F2>         -- Step Over
<F3>         -- Step Out
<leader>b    -- Toggle Breakpoint
<leader>B    -- Set Conditional Breakpoint
<F7>         -- Toggle Debug UI
```

**Usage:**
1. Set breakpoint: `<leader>b`
2. Start debugger: `<F5>`
3. Step through code: `<F1>/<F2>/<F3>`
4. Inspect variables in DAP UI

**Installation:**
```lua
ensure_installed = {
  'delve',   -- Go
  'python',  -- Python (debugpy)
  'bash',    -- Bash
}
```

Auto-installed via `mason-nvim-dap`.

### Diagnostic Tools

**Built-in Neovim:**
```vim
:messages        " View all messages
:Telescope diagnostics  " Search diagnostics
:Trouble         " Open diagnostics list
```

**LSP-specific:**
```vim
:LspInfo         " Show attached LSP clients
:LspLog          " View LSP log file
:LspRestart      " Restart LSP server
```

**Plugin debugging:**
```vim
:Lazy log        " View lazy.nvim log
:Lazy profile    " Profile startup time
```

---

## Quality Metrics

### Code Organization Metrics

**Plugin files:** 29 individual configuration files
**Lines per file:** Generally 20-200 lines
**Total config:** ~627 lines in `init.lua` + ~800+ in plugins

**Modularity score:** ✅ Excellent
- One file per plugin
- Clear separation of concerns
- No circular dependencies

### Formatting Compliance

**StyLua compliance:** 100% (enforced by format-on-save)

**Indentation:** 2 spaces (consistent)
**Line endings:** Unix (LF)
**Quote style:** Single quotes (preferred)
**Max line width:** 160 characters

### Documentation Coverage

**Inline comments:** ✅ Comprehensive
- Major sections documented
- Keybindings described
- Complex logic explained

**External docs:**
- `README.md` - User guide
- `SPEC.md` - Detailed specification
- `CONVENTIONS.md` - Style guide
- `TESTING.md` - This document

### Plugin Update Frequency

**Lock file:** Last updated Jan 2, 2026
**Approach:** Conservative
- Manual updates via `:Lazy update`
- Test before committing lock file
- Review changelogs for breaking changes

---

## Pre-Commit Hooks (Optional)

### Pre-Commit Plugin

**File:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/precommit.lua`

**Integration:** ttibsi/pre-commit.nvim

**Features:**
- Runs pre-commit checks on current file
- Blocks on protected branches (main, master, prod)
- Manual trigger only (not automatic)

**Usage:**
```vim
:Precommit           " Run pre-commit on current file
<leader>pc          " Keymap for pre-commit
```

**Protected branch guard:**
```lua
local function on_protected_branch()
  local branch = vim.fn.systemlist({ 'git', 'rev-parse', '--abbrev-ref', 'HEAD' })[1]
  local protected = { main = true, master = true, prod = true }
  return protected[branch] ~= nil
end
```

**Safety:**
- Warns if on protected branch
- Prevents accidental commits to main/master
- Encourages feature branch workflow

---

## Testing Gaps & Future Improvements

### Current Limitations

**No tests for:**
1. Plugin configuration correctness
2. Keymap conflicts
3. Performance regressions
4. Cross-platform compatibility (macOS only)
5. Neovim version compatibility (0.10 vs 0.11)

### Potential Improvements

**1. Automated Integration Tests:**
- Use `plenary.nvim` test framework
- Test plugin loading
- Verify keybindings work

**2. Performance Benchmarks:**
- Startup time tracking
- Plugin load time profiling
- LSP response time monitoring

**3. Expanded CI:**
- Multiple Neovim versions
- Full health check validation
- Link checking in documentation

**4. Pre-Commit Automation:**
- Auto-format on commit
- Run StyLua check
- Validate plugin specs

**5. Configuration Validation:**
- JSON schema for plugin specs
- Keymap conflict detection
- Dependency graph validation

---

## Summary

### Current State

This configuration uses a **lightweight, manual testing approach**:

✅ **Strengths:**
- Health checks catch environment issues
- StyLua ensures code consistency
- Plugin locking provides reproducibility
- Real-world usage validates functionality

⚠️ **Weaknesses:**
- No automated functional tests
- Manual verification required
- CI only checks formatting
- No performance benchmarks

### Recommended Testing Workflow

1. **Before changes:** Run `:checkhealth`
2. **During development:** Format with StyLua
3. **After changes:**
   - Test manually
   - Run `:Lazy`
   - Check `:messages`
4. **Before commit:**
   - Format all files: `stylua .`
   - Verify no errors
   - Update docs if needed
5. **After plugin updates:**
   - Test affected features
   - Commit `lazy-lock.json`

### Philosophy

This configuration prioritizes **developer experience** over test coverage. Quality is maintained through:

- Consistent formatting (StyLua)
- Dependency management (lazy.nvim)
- Health validation (`:checkhealth`)
- Real-world usage and iteration

For a personal Neovim configuration, this pragmatic approach strikes a good balance between quality and maintainability.
