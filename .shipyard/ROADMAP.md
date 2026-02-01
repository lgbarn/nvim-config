# Roadmap: Neovim Configuration Overhaul

## Milestone: Production-Grade Neovim for Full-Stack Infrastructure Development

Transform a Kickstart.nvim-derived configuration (64 plugins, ~2300 lines Lua) into a
clean, purpose-built Neovim setup for full-stack and infrastructure development across
JS/TS, Python, Go, Terraform, Ansible, Docker, Bash, YAML, and Rust. The overhaul fixes
all broken functionality, removes unused AI plugins, modernizes the completion engine,
expands LSP coverage, consolidates UI plugins via snacks.nvim, and eliminates technical
debt.

**Success criteria**: `nvim` starts without errors, `:checkhealth` passes for all
configured plugins, completion and LSP work for all target languages, no Avante/Copilot
references remain, dashboard and notifications use snacks.nvim, and format-on-save works
for all configured file types.

---

## Phase 1: Fix Foundation

**Description**: Fix all P0/P1 broken functionality so the config is stable before any
structural changes. This covers the broken dashboard commands, missing Mason tool
installations, and the stale Neovim 0.10 compatibility shim. After this phase the
existing config works correctly on Neovim 0.11.5.

**Estimated complexity**: S (Small)

**Dependencies**: None

**Scope**:
- Fix alpha dashboard buttons: `NvimTreeToggle` -> `Oil`, `SessionRestore` -> `persistence.load()`
- Add all used formatters/linters to Mason `ensure_installed` (prettier, black, isort, eslint_d, pylint, terraform_fmt, stylua)
- Remove the Neovim 0.10 compatibility shim (`client_supports_method` function in init.lua)
- Fix snacks.nvim lazy loading so ClaudeCode terminal works on first invocation

**Files touched**:
- `lua/custom/plugins/alpha.lua`
- `init.lua` (Mason ensure_installed list + remove 0.10 shim)
- `lua/custom/plugins/snacks.lua`

**Verification**:
- `nvim` starts without errors
- Dashboard buttons execute correct commands
- `:Mason` shows all formatters/linters installed
- `<leader>cc` opens Claude Code terminal on first try

**Risk**: Low. These are isolated fixes with no cross-cutting dependencies.

---

## Phase 2: Remove AI Plugins

**Description**: Remove Avante, Copilot, and all their dependencies. This reduces the
plugin count and eliminates the AI plugin overlap (Concern #2, #3) before adding anything
new. Claude Code (claudecode.nvim) remains as the sole AI integration.

**Estimated complexity**: S (Small)

**Dependencies**: Phase 1 (foundation must be stable first)

**Scope**:
- Delete `lua/custom/plugins/ai.lua` entirely (Avante + Copilot + all deps)
- Confirm removal of transitive dependencies no longer needed:
  - `copilot.lua` (Avante dep)
  - `fzf-lua` (Avante dep, not used by Telescope)
  - `mini.pick` (Avante dep)
  - `img-clip.nvim` (Avante dep)
  - `nui.nvim` (Avante dep; also noice.nvim dep -- defer nui removal to Phase 5)
- Update which-key groups if any Avante keybinding groups exist
- Run `:Lazy clean` to remove orphaned plugin directories

**Files touched**:
- `lua/custom/plugins/ai.lua` (delete)
- `lua/custom/plugins/which-key.lua` (audit for Avante groups)

**Verification**:
- `nvim` starts without errors
- `:Lazy` shows reduced plugin count (no Avante, Copilot, fzf-lua, mini.pick, img-clip)
- `<leader>cc` still works (Claude Code unaffected)
- No references to "avante" or "copilot" in any Lua file under `lua/`

**Risk**: Low. Avante is self-contained in a single file with explicit dependencies.

---

## Phase 3: Migrate Completion Engine (nvim-cmp -> blink.cmp)

**Description**: Replace nvim-cmp and its ecosystem with blink.cmp. This must happen
before LSP expansion (Phase 4) because new LSP servers need a working completion engine.
blink.cmp has built-in LSP, buffer, path, and snippet sources, reducing the dependency
count.

**Estimated complexity**: M (Medium)

**Dependencies**: Phase 2 (AI plugins removed so there are no Copilot completion conflicts)

**Scope**:
- Remove nvim-cmp and all cmp-* source plugins:
  - `nvim-cmp`, `cmp-buffer`, `cmp-path`, `cmp-nvim-lsp`, `cmp_luasnip`, `lspkind.nvim`
- Create `lua/custom/plugins/blink-cmp.lua` with:
  - LSP, buffer, path, and snippet sources
  - LuaSnip integration (keep LuaSnip + friendly-snippets)
  - lazydev source integration for Neovim Lua development
  - Keybindings matching current muscle memory (`<C-k>`/`<C-j>` navigate, `<C-Space>` trigger, `<CR>` confirm)
- Update autopairs integration to work with blink.cmp instead of nvim-cmp
- Update init.lua: replace `cmp_nvim_lsp.default_capabilities()` with blink.cmp's capability provider

**Files touched**:
- `lua/custom/plugins/nvim-cmp.lua` (delete)
- `lua/custom/plugins/blink-cmp.lua` (create)
- `lua/custom/plugins/autopairs.lua` (update integration)
- `init.lua` (update LSP capabilities)

**Verification**:
- Completion popup appears in any Lua file with LSP suggestions
- `<C-Space>` triggers completion manually
- Snippet expansion works (type a snippet prefix, confirm, tab through stops)
- Path completion works (type `./` in insert mode)
- Buffer completion works (words from current buffer appear)
- Autopairs still auto-close after completion confirm

**Risk**: Medium. Completion engine migration touches LSP config in init.lua and
autopairs. Keybinding translation requires care. blink.cmp's API differs from nvim-cmp.

---

## Phase 4: Expand LSP and Treesitter Coverage

**Description**: Auto-install LSP servers for all target languages via Mason and add
missing Treesitter parsers. This is the core value-add for the full-stack/infrastructure
developer workflow.

**Estimated complexity**: M (Medium)

**Dependencies**: Phase 3 (completion engine must be working so new LSP servers can provide completions)

**Scope**:
- Add LSP servers to Mason ensure_installed and configure in init.lua `servers` table:
  - `ts_ls` (TypeScript/JavaScript)
  - `pyright` (Python)
  - `gopls` (Go)
  - `terraformls` (Terraform)
  - `bashls` (Bash)
  - `yamlls` (YAML with schema support)
  - `jsonls` (JSON with schema support)
  - `dockerls` (Dockerfile)
  - `rust_analyzer` (Rust)
  - `ansiblels` (Ansible)
  - `tailwindcss` (Tailwind CSS)
  - `eslint` (ESLint language server)
  - `html` (HTML)
  - `cssls` (CSS)
- Clean up commented LSP server block in init.lua (Concern #14)
- Add Treesitter parsers to `ensure_installed`:
  - `python`, `go`, `typescript`, `javascript`, `tsx`, `rust`, `css`, `html`, `dockerfile`, `hcl`, `toml`
- Add LSP-specific settings where needed (yamlls schemas, gopls build flags, etc.)

**Files touched**:
- `init.lua` (servers table, Mason ensure_installed, remove commented block)
- `lua/custom/plugins/treesitter.lua` (add parsers)

**Verification**:
- Open a `.ts` file: `:LspInfo` shows ts_ls attached
- Open a `.py` file: `:LspInfo` shows pyright attached
- Open a `.go` file: `:LspInfo` shows gopls attached
- Open a `.tf` file: `:LspInfo` shows terraformls attached
- Open a `.sh` file: `:LspInfo` shows bashls attached
- Open a `.yaml` file: `:LspInfo` shows yamlls attached
- Treesitter highlighting works for Python, Go, TypeScript, Rust, HTML, CSS
- Completion works in all of the above file types

**Risk**: Medium. Many LSP servers have unique configuration needs. yamlls and jsonls
need schema configuration. ansiblels needs filetype detection. Some servers may conflict
(eslint + ts_ls both handle JS/TS).

---

## Phase 5: Snacks.nvim Partial Migration

**Description**: Consolidate UI plugins by replacing alpha-nvim, lazygit.nvim,
indent-blankline.nvim, noice.nvim (+ nui.nvim + nvim-notify), and dressing.nvim with
snacks.nvim equivalents. This phase is independent of LSP expansion and can run in
parallel with Phase 4 if needed.

**Estimated complexity**: M (Medium)

**Dependencies**: Phase 2 (AI plugins removed so nui.nvim is only used by noice, making removal safe)

**Scope**:
- Expand `lua/custom/plugins/snacks.lua` to configure:
  - `snacks.dashboard` (replace alpha-nvim): migrate ASCII art header, quick action buttons, session restore
  - `snacks.lazygit` (replace lazygit.nvim): preserve `<leader>lg` keybinding
  - `snacks.indent` (replace indent-blankline.nvim): preserve visual indent guides
  - `snacks.notifier` (replace nvim-notify): notification UI
  - `snacks.input` (replace dressing.nvim): enhanced vim.ui.input/select
  - `snacks.terminal`: already partially configured, ensure it works standalone
- Change snacks.nvim loading from `lazy = true` to `lazy = false` or proper event triggers (it now provides core UI)
- Delete replaced plugin files:
  - `lua/custom/plugins/alpha.lua`
  - `lua/custom/plugins/lazygit.lua`
  - `lua/custom/plugins/indent-blankline.lua`
  - `lua/custom/plugins/noice.lua`
  - `lua/custom/plugins/dressing.lua`
- Remove orphaned dependencies: `nui.nvim`, `nvim-notify`

**Files touched**:
- `lua/custom/plugins/snacks.lua` (major expansion)
- `lua/custom/plugins/alpha.lua` (delete)
- `lua/custom/plugins/lazygit.lua` (delete)
- `lua/custom/plugins/indent-blankline.lua` (delete)
- `lua/custom/plugins/noice.lua` (delete)
- `lua/custom/plugins/dressing.lua` (delete)

**Verification**:
- `nvim` without arguments shows snacks dashboard with ASCII art and working buttons
- `<leader>lg` opens lazygit via snacks
- Indent guides visible in any indented file
- `:lua vim.notify("test")` shows snacks notification (not default)
- `:lua vim.ui.input({prompt="Test:"}, function(v) print(v) end)` uses snacks input
- `:Lazy` shows no alpha-nvim, lazygit.nvim, indent-blankline, noice, nui, nvim-notify, dressing
- `<leader>cc` Claude Code terminal still works

**Risk**: Medium-High. Dashboard migration requires porting custom ASCII art and button
logic. Replacing noice.nvim changes cmdline/message UI behavior. snacks.nvim loading
strategy affects ClaudeCode terminal. This is the highest-risk phase.

---

## Phase 6: Code Cleanup and Optimization

**Description**: Remove technical debt, dead code, and optimize performance. This phase
comes last because all functional changes are complete, so cleanup does not interfere with
active development.

**Estimated complexity**: S (Small)

**Dependencies**: Phase 4, Phase 5 (all functional changes must be complete)

**Scope**:
- Remove Kickstart template header from init.lua (lines 1-85)
- Remove OCaml-specific folder skip in oil.nvim (`dev-tools.locks`, `dune.lock`, `_build`)
- Fix `_G.CustomOilBar` global function to module-local
- Remove `BufEnter` from linting triggers (keep `BufWritePost`, `InsertLeave`)
- Increase formatting timeout from 1000ms to 2000ms
- Add sensitive file exclusions to Telescope (`file_ignore_patterns` for `.env`, `.tfstate`, `.pem`, `.key`)
- Review and optimize VeryLazy plugin loading (stagger where possible)
- Verify final plugin count and startup time
- Update SPEC.md to reflect new configuration state

**Files touched**:
- `init.lua` (remove header, general cleanup)
- `lua/custom/plugins/oil.lua` (remove OCaml folders, fix global function)
- `lua/custom/plugins/linting.lua` (remove BufEnter trigger)
- `lua/custom/plugins/formatting.lua` (increase timeout)
- `lua/custom/plugins/telescope.lua` (add file_ignore_patterns)
- `SPEC.md` (update to match reality)

**Verification**:
- `nvim` starts without errors
- `:checkhealth` passes for all plugins
- `nvim --startuptime /tmp/startup.log` shows no regression (target: same or better)
- `grep -r "NvimTree\|avante\|copilot\|nvim-cmp" lua/` returns no results
- No `_G.` function definitions outside init.lua
- Linting does not trigger on buffer switch
- Format-on-save works on large Terraform files without timeout

**Risk**: Low. These are isolated, incremental improvements with clear before/after states.

---

## Phase Summary

| Phase | Title | Size | Depends On | Parallelizable With |
|-------|-------|------|------------|---------------------|
| 1 | Fix Foundation | S | -- | -- |
| 2 | Remove AI Plugins | S | 1 | -- |
| 3 | Migrate Completion Engine | M | 2 | -- |
| 4 | Expand LSP and Treesitter | M | 3 | 5 |
| 5 | Snacks.nvim Partial Migration | M | 2 | 4 |
| 6 | Code Cleanup and Optimization | S | 4, 5 | -- |

**Dependency graph**:
```
Phase 1 (Fix Foundation)
  |
Phase 2 (Remove AI Plugins)
  |
  +---> Phase 3 (Completion Engine) ---> Phase 4 (LSP Expansion) ---+
  |                                                                  |
  +---> Phase 5 (Snacks Migration) ---------------------------------+--> Phase 6 (Cleanup)
```

**Total estimated scope**: 4 Small + 3 Medium = roughly 6-8 focused sessions.

**Highest risk phase**: Phase 5 (Snacks Migration) -- most files deleted, most UI behavior
changed, and snacks loading strategy affects ClaudeCode. Execute with care and verify each
sub-replacement independently.

**Fail-fast ordering**: Foundation fixes first (Phase 1) surface any hidden issues early.
AI removal (Phase 2) simplifies the codebase before adding complexity. Completion engine
(Phase 3) before LSP expansion (Phase 4) ensures the pipeline works end-to-end before
scaling it out.
