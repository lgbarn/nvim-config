# Security Audit Report
**Phase:** 5 - Snacks.nvim Partial Migration
**Date:** 2026-02-01
**Scope:** 7 files changed (71 insertions, 100 deletions)

## Summary
**Verdict:** PASS
**Critical findings:** 0
**Important findings:** 1
**Advisory findings:** 2

---

## Important Findings

### 1. Shell Command Injection Surface via `io.popen` in `get_first_name()`
- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua:3`
- **Category:** CWE-78 (OS Command Injection) / OWASP A03:2021 Injection
- **Description:** The function `get_first_name()` calls `io.popen` with a hardcoded shell pipeline:
  ```lua
  local handle = io.popen [[dscl . -read /Users/$(whoami) RealName 2>/dev/null | tail -1 | awk '{print $1}']]
  ```
  The command itself contains no user-controlled input -- `$(whoami)` is resolved by the shell from the process UID, not from any external/user-supplied variable. The command string is a Lua long-string literal (`[[ ]]`), so no Lua string interpolation occurs. The pipeline reads from the local macOS directory service (`dscl`), pipes through `tail` and `awk`, and returns the result.

  **Why this is Important rather than Critical:**
  - There is no user-controlled input flowing into this command. The `$(whoami)` expansion is shell-internal and reflects the process owner, which is not attacker-controlled in a local Neovim config context.
  - The `io.popen` call happens at Lua module load time (line 15: `local first_name = get_first_name()`), meaning it runs once when the plugin file is first required -- not on every dashboard render.
  - The return value is only used for string concatenation in a dashboard greeting (line 37). It is not passed to further shell commands, file operations, or network calls.
  - However, `io.popen` spawns a subshell and is an inherently powerful API. If the Neovim config were ever loaded in a context where the working directory or `PATH` is attacker-controlled, the `dscl`, `tail`, or `awk` binaries could be hijacked.

- **Risk:** In the current deployment model (personal macOS Neovim config), the practical risk is negligible. The concern is architectural: using `io.popen` in a config file creates a precedent that could be more dangerous if the pattern is copied or extended with dynamic input.
- **Remediation:** Consider replacing the shell pipeline with a pure Lua/Neovim approach that avoids spawning a subshell:
  ```lua
  -- Alternative using vim.fn.system (still spawns a process, but more idiomatic):
  local result = vim.fn.system('id -F 2>/dev/null')
  -- Or use vim.uv (libuv) for async process spawning with explicit argv (no shell):
  -- vim.uv.spawn('dscl', { args = { ... } }, callback)
  ```
  Using `vim.fn.system` with a single string still invokes a shell, but using `vim.uv.spawn` with an explicit argv table avoids shell interpretation entirely, eliminating any injection surface.
- **Reference:** CWE-78, OWASP A03:2021

---

## Advisory Findings

### 1. Module-level side effect: process spawned at require-time
- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/snacks.lua:15`
- **Description:** `local first_name = get_first_name()` executes at module load time, spawning a shell process during Neovim startup. This is a side effect at the top level of a module. With `lazy = false` and `priority = 1000` (line 20-21), this shell command runs very early in the startup sequence. If `dscl` hangs or the directory service is slow, it will block Neovim startup with no timeout.
- **Suggestion:** Consider deferring the call using `vim.schedule` or computing the name lazily (only when the dashboard is actually rendered). Alternatively, cache the result to a local file so the shell command only runs once.

### 2. New dependency `telescope-ui-select.nvim` is low-risk
- **Location:** `/Users/lgbarn/.config/nvim/lua/custom/plugins/telescope.lua:10`
- **Description:** `nvim-telescope/telescope-ui-select.nvim` is added as a dependency. This is a well-maintained, official Telescope extension from the nvim-telescope organization. It replaces `dressing.nvim` for `vim.ui.select` integration. The plugin is purely a UI wrapper and does not perform network calls, file system operations, or shell execution.
- **Suggestion:** No action required. This is noted for completeness.

---

## Dependency Status

| Package | Version | Known CVEs | Status |
|---------|---------|-----------|--------|
| folke/snacks.nvim | Pinned via lazy-lock.json | None known | OK |
| nvim-telescope/telescope-ui-select.nvim | Pinned via lazy-lock.json | None known | OK |

**Removed dependencies (net security improvement):**

| Removed Package | Reason |
|----------------|--------|
| goolord/alpha-nvim | Replaced by snacks.dashboard |
| kdheepak/lazygit.nvim | Replaced by snacks.lazygit |
| lukas-reineke/indent-blankline.nvim | Replaced by snacks.indent |
| folke/noice.nvim | Replaced by snacks.notifier |
| MunifTanjim/nui.nvim | Was noice.nvim dependency |
| rcarriga/nvim-notify | Was noice.nvim dependency |
| stevearc/dressing.nvim | Replaced by snacks.input + telescope-ui-select |

Consolidating 7 separate plugins into snacks.nvim modules reduces the overall attack surface and supply-chain risk.

---

## IaC Status

Not applicable -- no infrastructure-as-code files were changed in this phase.

---

## Docker Security

Not applicable -- no Dockerfiles or container configurations were changed in this phase.

---

## Cross-Task Observations

### Positive: Reduced supply-chain surface
The consolidation of 7 plugins (alpha-nvim, lazygit.nvim, indent-blankline.nvim, noice.nvim, nui.nvim, nvim-notify, dressing.nvim) into snacks.nvim modules and telescope-ui-select.nvim is a net security improvement. Fewer third-party dependencies means fewer repositories to trust, fewer maintainers with commit access, and fewer potential supply-chain compromise vectors.

### Positive: No secrets or credentials
No API keys, tokens, passwords, connection strings, private keys, or encoded credentials were found in any changed file. No `.env` files or equivalent were committed.

### Positive: No network exposure
None of the new snacks.nvim modules (dashboard, indent, input, lazygit, notifier) make network calls. The lazygit module spawns a terminal with the `lazygit` binary, which itself connects to git remotes, but this is expected behavior and is user-initiated (via `<leader>lg` keybinding).

### Neutral: io.popen pattern carried forward from alpha.lua
The `get_first_name()` function with `io.popen` was inherited verbatim from the deleted `alpha.lua` (lines 10-22 of the old file). This phase did not introduce new shell execution -- it migrated an existing pattern. The Important finding above documents this for the record, but it is not a regression.

### Configuration security
- No debug modes are enabled.
- No verbose error messages are exposed to external consumers (this is a local Neovim config).
- No CORS, security headers, or network-facing configuration applies to this project.
- The `snacks.notifier` module replaces noice.nvim for notifications; notifications are local UI elements with no security implications.
