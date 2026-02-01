---
phase: 6-cleanup
plan: "6.3"
wave: 2
dependencies: ["6.1", "6.2"]
must_haves:
  - Rewrite SPEC.md to reflect post-Phase-6 configuration state
  - Final headless verification and startup time measurement
files_touched:
  - SPEC.md
tdd: false
---

# PLAN 6.3 -- SPEC.md Update and Final Verification

## Context

SPEC.md is significantly outdated after Phases 2-6. It references 7 deleted plugins
(ai.lua, alpha.lua, dressing.lua, indent-blankline.lua, lazygit.lua, noice.lua, nvim-cmp.lua),
claims ~55 plugins, lists Copilot/Avante as active AI tools, shows only lua_ls as enabled,
says treesitter has 10 parsers (actually 20), and does not mention blink.cmp or snacks.nvim
consolidation. This plan rewrites SPEC.md to match the actual post-Phase-6 state.

This plan depends on Wave 1 (PLAN 6.1 and 6.2) completing first, since SPEC.md must
reflect the cleanup changes (augroup renames, timeout change, lint triggers, etc.).

---

## Task 1: Rewrite SPEC.md

<task id="1" files="SPEC.md" tdd="false">
  <action>
  Replace the entire contents of `/Users/lgbarn/.config/nvim/SPEC.md` with the document below.

  Key changes from the old SPEC.md:
  - Directory structure: 23 plugin files (22 custom + init.lua), not 29
  - Removed references to deleted plugins: ai.lua, alpha.lua, dressing.lua, indent-blankline.lua, lazygit.lua, noice.lua, nvim-cmp.lua
  - Added blink-cmp.lua to directory listing
  - Plugin count updated (recount from lazy-lock.json after build)
  - AI Integration: Claude Code only (Copilot and Avante removed)
  - LSP servers: all 15 now enabled (not just lua_ls)
  - Completion: blink.cmp (not nvim-cmp)
  - Linting triggers: BufWritePost, InsertLeave (BufEnter removed)
  - Formatting timeout: 2000ms (was 1000ms)
  - Treesitter: 20 parsers (was 10)
  - Telescope: file_ignore_patterns for sensitive files
  - snacks.nvim consolidation documented (dashboard, indent, input, lazygit, notifier)
  - Cleanup log updated with Phases 2-6
  - Known Concerns updated (no more AI plugin conflicts)
  - Augroups: config-* prefix (not kickstart-*)

  ```markdown
  # Neovim Configuration Specification

  > Personal reference document for maintenance and future development.
  > macOS-only. Infrastructure/DevOps focus.

  ---

  ## Table of Contents

  1. [Overview](#overview)
  2. [Requirements](#requirements)
  3. [Architecture](#architecture)
  4. [Plugin Ecosystem](#plugin-ecosystem)
  5. [AI Integration](#ai-integration)
  6. [LSP & Development Tooling](#lsp--development-tooling)
  7. [Keymap Taxonomy](#keymap-taxonomy)
  8. [Git Workflow](#git-workflow)
  9. [Terraform Workflow](#terraform-workflow)
  10. [UI & UX](#ui--ux)
  11. [Session Management](#session-management)
  12. [Known Concerns](#known-concerns)
  13. [Cleanup Log](#cleanup-log)
  14. [Maintenance](#maintenance)

  ---

  ## Overview

  ### Purpose

  This Neovim configuration provides a modern development environment optimized for Infrastructure/DevOps work, including:

  - Terraform/OpenTofu infrastructure code
  - Python scripting and automation
  - Bash/shell scripting
  - Lua (Neovim configuration/plugin development)
  - Occasional web development (JavaScript/TypeScript)

  ### Philosophy

  - **AI-Assisted Development**: Claude Code for architecture, multi-file refactoring, and complex tasks
  - **Modal Awareness**: Statusline colors are the primary visual indicator for current mode
  - **Per-Plugin Organization**: Each plugin has its own configuration file for easy maintenance
  - **Lazy Loading**: Maximize startup performance through event-based plugin loading
  - **Session Persistence**: Always restore previous session state on startup

  ### Scope

  - **Platform**: macOS only (no cross-platform considerations)
  - **Upstream**: Fully independent from kickstart.nvim (no upstream tracking)
  - **Audience**: Personal reference for maintenance

  ---

  ## Requirements

  ### System Dependencies

  | Dependency | Required | Notes |
  |------------|----------|-------|
  | Neovim | >= 0.10 | Supports both 0.10 (stable) and 0.11+ |
  | Nerd Font | **Yes** | Hard requirement for icons/glyphs |
  | Git | Yes | Version control integration |
  | Node.js | Yes | For prettier, eslint_d, and LSP servers |
  | Python 3 | Yes | For black, isort, pylint |
  | Terraform | Yes | For terraform_fmt |
  | LazyGit | Recommended | Git UI (`<leader>lg`) |

  ### External Tools (Auto-installed via Mason)

  | Tool | Purpose |
  |------|---------|
  | stylua | Lua formatting |
  | prettier | JS/TS/Web formatting |
  | black | Python formatting |
  | isort | Python import sorting |
  | eslint_d | JS/TS linting |
  | pylint | Python linting |

  ---

  ## Architecture

  ### Directory Structure

  ```
  ~/.config/nvim/
  +-- init.lua                    # Core config: options, keymaps, autocommands, LSP, lazy.nvim
  +-- lazy-lock.json              # Plugin version lock file
  +-- SPEC.md                     # This specification
  +-- lua/
      +-- custom/
      |   +-- plugins/            # 23 files (init.lua + 22 plugin configs)
      |       +-- init.lua        # Loads plenary.nvim
      |       +-- auto-session.lua # persistence.nvim session management
      |       +-- autopairs.lua   # Auto-pairing
      |       +-- blink-cmp.lua   # Completion engine (blink.cmp)
      |       +-- bufferline.lua  # Buffer/tab line
      |       +-- claudecode.lua  # Claude Code AI
      |       +-- colorscheme.lua # TokyoNight theme
      |       +-- comment.lua     # Commenting (ts-comments + Comment.nvim)
      |       +-- flash.lua       # Motion/jumping
      |       +-- formatting.lua  # conform.nvim
      |       +-- gitsigns.lua    # Git integration
      |       +-- grug-far.lua    # Search & replace
      |       +-- linting.lua     # nvim-lint
      |       +-- lualine.lua     # Statusline
      |       +-- oil.lua         # File explorer (buffer-based)
      |       +-- precommit.lua   # Pre-commit hooks
      |       +-- snacks.lua      # Dashboard, indent, input, lazygit, notifier, terminal
      |       +-- telescope.lua   # Fuzzy finder
      |       +-- todo-comments.lua # TODO highlighting
      |       +-- treesitter.lua  # Syntax parsing
      |       +-- trouble.lua     # Diagnostics list
      |       +-- vim-maximizer.lua # Split maximizing
      |       +-- which-key.lua   # Keybinding help
      +-- kickstart/
          +-- plugins/
              +-- debug.lua       # nvim-dap debugging
  ```

  ### Plugin Manager: lazy.nvim

  **Loading Strategies Used:**

  | Strategy | Example | Use Case |
  |----------|---------|----------|
  | `event` | `BufReadPre` | Load when file opened |
  | `event` | `VeryLazy` | Load after startup (bufferline, which-key, flash) |
  | `cmd` | `ClaudeCode` | Load on command |
  | `keys` | `<leader>lg` | Load on keypress |
  | `ft` | `lua` | Load for filetype |
  | `priority` | colorscheme, snacks | Load early |

  ---

  ## Plugin Ecosystem

  ### Plugin Summary

  #### Core

  | Plugin | Purpose |
  |--------|---------|
  | lazy.nvim | Plugin manager |
  | plenary.nvim | Utility library |
  | nvim-web-devicons | File icons |

  #### LSP & Completion

  | Plugin | Purpose |
  |--------|---------|
  | nvim-lspconfig | LSP configuration |
  | mason.nvim | Tool installer |
  | mason-lspconfig.nvim | Mason + LSP bridge |
  | mason-tool-installer.nvim | Tool auto-install |
  | blink.cmp | Completion engine |
  | LuaSnip | Snippet engine |
  | friendly-snippets | Snippet library |
  | lazydev.nvim | Neovim Lua API support |
  | fidget.nvim | LSP progress notifications |

  #### Syntax & Parsing

  | Plugin | Purpose |
  |--------|---------|
  | nvim-treesitter | Syntax parsing (20 parsers) |
  | ts-comments.nvim | Context-aware commenting |
  | Comment.nvim | Toggle comments |

  #### File Navigation

  | Plugin | Purpose |
  |--------|---------|
  | telescope.nvim | Fuzzy finder |
  | telescope-fzf-native.nvim | Native FZF backend |
  | telescope-frecency.nvim | Smart file ordering |
  | telescope-ui-select.nvim | UI select integration |
  | oil.nvim | Buffer-based file explorer |

  #### Git Integration

  | Plugin | Purpose |
  |--------|---------|
  | gitsigns.nvim | In-buffer git status |
  | pre-commit.nvim | Hook enforcement |

  #### AI

  | Plugin | Purpose |
  |--------|---------|
  | claudecode.nvim | Claude Code integration |

  #### Formatting & Linting

  | Plugin | Purpose |
  |--------|---------|
  | conform.nvim | Unified formatter interface |
  | nvim-lint | Async linting |

  #### UI

  | Plugin | Purpose |
  |--------|---------|
  | tokyonight.nvim | Colorscheme |
  | lualine.nvim | Mode-aware statusline |
  | bufferline.nvim | Tab-style buffer line |
  | which-key.nvim | Keymap discovery |
  | snacks.nvim | Dashboard, indent guides, input UI, lazygit, notifications, terminal |

  #### Editing & Utilities

  | Plugin | Purpose |
  |--------|---------|
  | nvim-autopairs | Bracket/quote pairs |
  | flash.nvim | Fast jumping |
  | vim-maximizer | Split maximize |
  | mini.nvim | Better a/i text objects |
  | trouble.nvim | Diagnostic list view |
  | todo-comments.nvim | TODO highlighting |
  | grug-far.nvim | Project-wide search/replace |
  | persistence.nvim | Session auto-save/restore |
  | guess-indent.nvim | Auto-detect indentation |
  | nvim-dap + UI | Debugging (Go, Python, Lua, Bash) |

  ---

  ## AI Integration

  Claude Code is the sole AI integration. Copilot and Avante were removed to simplify the stack.

  **Plugin**: claudecode.nvim

  **Keymaps:**

  | Key | Action | Mode |
  |-----|--------|------|
  | `<leader>cc` | Toggle Claude Code | n |
  | `<leader>cf` | Focus Claude Code | n |
  | `<leader>cm` | Select Model | n |
  | `<leader>cs` | Send Selection | v |
  | `<leader>ca` | Accept Changes | n |
  | `<leader>cd` | Reject Changes | n |

  ---

  ## LSP & Development Tooling

  ### LSP Servers (all enabled)

  | Server | Language |
  |--------|----------|
  | lua_ls | Lua (with callSnippet) |
  | ts_ls | TypeScript/JavaScript |
  | pyright | Python |
  | gopls | Go |
  | terraformls | Terraform |
  | bashls | Bash |
  | yamlls | YAML (with schemaStore) |
  | jsonls | JSON |
  | dockerls | Dockerfile |
  | rust_analyzer | Rust |
  | ansiblels | Ansible |
  | tailwindcss | Tailwind CSS |
  | eslint | ESLint |
  | html | HTML |
  | cssls | CSS |

  ### Formatters (conform.nvim)

  | Filetype | Formatter(s) |
  |----------|--------------|
  | javascript, typescript, jsx, tsx | prettier |
  | svelte, css, html, json, yaml | prettier |
  | markdown, graphql, liquid | prettier |
  | lua | stylua |
  | python | isort, black (sequential) |
  | terraform, tf | terraform_fmt |

  **Behavior:**
  - Format on save (sync, 2s timeout)
  - LSP fallback enabled
  - Manual: `<leader>mp`

  ### Linters (nvim-lint)

  | Filetype | Linter |
  |----------|--------|
  | javascript, typescript, jsx, tsx, svelte | eslint_d |
  | python | pylint |

  **Triggers:** BufWritePost, InsertLeave

  ### Treesitter

  **Installed Parsers (20):**
  ```
  bash, css, dockerfile, go, hcl, html, javascript, json, lua,
  markdown, markdown_inline, python, query, rust, terraform, toml,
  tsx, typescript, vim, vimdoc, yaml
  ```

  ### Debugging (nvim-dap)

  Located in `lua/kickstart/plugins/debug.lua`.

  **Supported:** Go (delve), Python (debugpy), Lua (one-small-step-for-vimkind), Bash (bash-debug-adapter)

  | Key | Action |
  |-----|--------|
  | F5 | Start/Continue |
  | F1 | Step Into |
  | F2 | Step Over |
  | F3 | Step Out |
  | `<leader>b` | Toggle Breakpoint |
  | `<leader>B` | Conditional Breakpoint |
  | F7 | Toggle DAP UI |

  ---

  ## Keymap Taxonomy

  ### Leader Key Groups

  | Prefix | Domain |
  |--------|--------|
  | `<leader>c` | Claude Code |
  | `<leader>f` | Find (Telescope) |
  | `<leader>h` | Git hunks |
  | `<leader>l` | Lint |
  | `<leader>m` | Format |
  | `<leader>p` | Pre-commit |
  | `<leader>q` | Quickfix |
  | `<leader>s` | Split/Search |
  | `<leader>t` | Toggle |
  | `<leader>w` | Workspace/Session |
  | `<leader>x` | Trouble (diagnostics) |

  ### Global Keymaps (init.lua)

  | Key | Action | Mode |
  |-----|--------|------|
  | `<Esc>` | Clear search highlights | n |
  | `<leader>q` | Diagnostic quickfix | n |
  | `<Esc><Esc>` | Exit terminal mode | t |
  | `<C-h/j/k/l>` | Split navigation | n |

  ### LSP Keymaps (on attach)

  | Key | Action | Mode |
  |-----|--------|------|
  | `grn` | Rename symbol | n |
  | `gra` | Code action | n, x |
  | `grr` | Find references (Telescope) | n |
  | `gri` | Find implementations | n |
  | `grd` | Go to definition | n |
  | `grD` | Go to declaration | n |
  | `gO` | Document symbols | n |
  | `gW` | Workspace symbols | n |
  | `grt` | Type definition | n |
  | `<leader>th` | Toggle inlay hints | n |

  ### Telescope (`<leader>f*`)

  | Key | Action |
  |-----|--------|
  | `<leader>ff` | Find files in cwd |
  | `<leader>fr` | Frecency (frequent files) |
  | `<leader>fo` | Old files (recent) |
  | `<leader>fs` | Live grep |
  | `<leader>fc` | Grep word under cursor |
  | `<leader>ft` | Find TODOs |

  **Sensitive file exclusions:** `.env`, `.tfstate`, `.pem`, `.key` patterns are excluded from file search results.

  ### File Explorer (oil.nvim)

  | Key | Action |
  |-----|--------|
  | `-` | Open parent directory |
  | `<leader>-` | Open parent (floating) |
  | `<M-h>` | Open in split |

  ### Git (`<leader>h*`, `<leader>lg`)

  | Key | Action | Mode |
  |-----|--------|------|
  | `]h` / `[h` | Next/prev hunk | n |
  | `<leader>hs` | Stage hunk | n, v |
  | `<leader>hr` | Reset hunk | n, v |
  | `<leader>hS` | Stage buffer | n |
  | `<leader>hR` | Reset buffer | n |
  | `<leader>hu` | Undo stage hunk | n |
  | `<leader>hp` | Preview hunk | n |
  | `<leader>hb` | Blame line | n |
  | `<leader>hB` | Toggle line blame | n |
  | `<leader>hd` | Diff this | n |
  | `<leader>hD` | Diff this ~ | n |
  | `ih` | Select hunk | o, x |
  | `<leader>lg` | Open LazyGit | n |

  ### Trouble (`<leader>x*`)

  | Key | Action |
  |-----|--------|
  | `<leader>xw` | Workspace diagnostics |
  | `<leader>xd` | Document diagnostics |
  | `<leader>xq` | Quickfix list |
  | `<leader>xl` | Location list |

  ### Other Keymaps

  | Key | Action | Mode |
  |-----|--------|------|
  | `s` / `S` | Flash jump / treesitter | n, x, o |
  | `<leader>mp` | Format file/range | n, v |
  | `<leader>l` | Trigger linting | n |
  | `<leader>sr` | Open grug-far | n, v |
  | `<leader>sm` | Maximize/minimize split | n |
  | `<leader>pc` | Run pre-commit | n |
  | `]t` / `[t` | Next/prev TODO | n |
  | `<C-space>` | Init/expand selection | n |
  | `<BS>` | Shrink selection | n |

  ### Session (`<leader>w*`)

  | Key | Action |
  |-----|--------|
  | `<leader>wr` | Restore session for cwd |
  | `<leader>ws` | Save session for cwd |
  | `<leader>wl` | Restore last session |

  ---

  ## Git Workflow

  ### Branch Naming

  | Prefix | Use Case |
  |--------|----------|
  | `feature/` | New functionality |
  | `fix/` | Bug fixes |
  | `chore/` | Maintenance |
  | `docs/` | Documentation |
  | `refactor/` | Code refactoring |

  ### Commit Messages

  Use imperative mood: `Add`, `Fix`, `Update`, `Remove`, `Refactor`. Keep first line under 72 characters.

  ### Protected Branches

  Pre-commit guards prevent direct commits on `main`, `master`, `prod`.

  ---

  ## Terraform Workflow

  - **Navigation**: `<leader>ff` for `.tf` files, `<leader>fs` for resource names, `<leader>fc` for word under cursor
  - **Formatting**: `terraform_fmt` on save (2s timeout) or manual `<leader>mp`
  - **State files**: Never commit. Excluded from Telescope via `file_ignore_patterns`.

  ---

  ## UI & UX

  ### Modal Awareness

  Statusline color changes per mode (lualine.nvim):

  | Mode | Color |
  |------|-------|
  | Normal | Blue (#65D1FF) |
  | Insert | Green (#3EFFDC) |
  | Visual | Violet (#FF61EF) |
  | Command | Yellow (#FFDA7B) |
  | Replace | Red (#FF4A4A) |

  ### TokyoNight Customization

  Custom dark blue variant with background #011628.

  ### Dashboard

  snacks.nvim dashboard with personalized greeting (macOS first name via `dscl`), NEOVIM ASCII art, and quick-action buttons.

  ### Diagnostic Display

  | Severity | Underline | Virtual Text |
  |----------|-----------|--------------|
  | ERROR | Yes | Yes |
  | WARN | No | Yes |
  | INFO | No | Yes |
  | HINT | No | Yes |

  ---

  ## Session Management

  **Plugin:** persistence.nvim (file: `auto-session.lua`)

  - Auto-restore on startup when no files specified
  - Stores: buffers, curdir, tabpages, winsize
  - Location: `~/.local/state/nvim/sessions/`

  ---

  ## Known Concerns

  ### Navigation

  - oil.nvim disables C-hjkl within oil buffers to avoid conflicts with split navigation
  - Flash remapped to `s`/`S` to avoid collision with `<leader>f*` (Telescope)

  ### LSP

  - Custom `gr*` mappings override some Neovim defaults (intentional for Telescope integration)

  ### Performance

  - Strategy: lazy loading with event-based triggers
  - Monitor with `:Lazy profile`
  - snacks.nvim loads eagerly (`priority = 1000, lazy = false`) for dashboard rendering

  ---

  ## Cleanup Log

  | Phase | Changes |
  |-------|---------|
  | Phase 1 | Removed hardtime.nvim, tmux.nvim, nvim-tree, nvim-ts-autotag. Reduced treesitter to 10 parsers. Remapped Flash to s/S. |
  | Phase 2 | Removed Avante + Copilot (ai.lua deleted). Replaced nvim-cmp with blink.cmp. |
  | Phase 3 | Consolidated 5 plugins into snacks.nvim (alpha, indent-blankline, dressing, lazygit, noice). Expanded treesitter to 20 parsers. |
  | Phase 4 | Added LSP servers (ts_ls, pyright, gopls, terraformls, bashls, yamlls, jsonls, dockerls, rust_analyzer, ansiblels, tailwindcss, eslint, html, cssls). Added formatters and linters. |
  | Phase 5 | Claude Code integration (claudecode.nvim). |
  | Phase 6 | Removed Kickstart header and tutorial comments from init.lua. Renamed augroups from kickstart-* to config-*. Fixed oil.nvim global function. Removed BufEnter from lint triggers. Increased format timeout to 2s. Added Telescope file_ignore_patterns. Deferred bufferline loading. Fixed guess-indent.nvim setup. |

  ---

  ## Maintenance

  ### Update Process

  1. Run `:Lazy update`
  2. Check `:Lazy log` for breaking changes
  3. Test: LSP, completion, formatting, Telescope
  4. Commit `lazy-lock.json` if stable

  ### Testing

  1. **Headless check:** `nvim --headless -c "lua print('OK')" -c "qa!"`
  2. **Startup profile:** `:Lazy profile`
  3. **LSP:** Open a file, verify `:LspInfo`, test completion and formatting
  4. **Keybindings:** `<leader>ff`, `-`, `<leader>cc`, `grr`

  ### Recovery

  ```bash
  # Disable custom plugins
  mv ~/.config/nvim/lua/custom/plugins ~/.config/nvim/lua/custom/plugins.disabled

  # Full reset
  rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim

  # Restore plugin versions
  cp backup-lazy-lock.json ~/.config/nvim/lazy-lock.json
  nvim --headless -c "Lazy restore" -c "q"
  ```

  ---

  *Last updated: Phase 6 cleanup complete*
  ```
  </action>
  <verify>grep -q 'blink.cmp' /Users/lgbarn/.config/nvim/SPEC.md && grep -q 'snacks.nvim' /Users/lgbarn/.config/nvim/SPEC.md && ! grep -q 'nvim-cmp' /Users/lgbarn/.config/nvim/SPEC.md && ! grep -q 'avante' /Users/lgbarn/.config/nvim/SPEC.md && ! grep -q 'copilot' /Users/lgbarn/.config/nvim/SPEC.md && echo "PASS" || echo "FAIL"</verify>
  <done>SPEC.md references blink.cmp (not nvim-cmp), claudecode.nvim (not Copilot/Avante), 20 treesitter parsers, 2000ms format timeout, BufWritePost/InsertLeave lint triggers, and file_ignore_patterns in Telescope.</done>
</task>

## Task 2: Final comprehensive verification

<task id="2" files="" tdd="false">
  <action>
  Run a comprehensive verification suite to confirm the entire Phase 6 cleanup is correct:

  ```bash
  # 1. Headless Neovim startup -- must produce no errors
  nvim --headless -c "lua print('startup OK')" -c "qa!" 2>&1

  # 2. Startup time measurement
  nvim --headless --startuptime /tmp/nvim-startup.log -c "qa!" 2>&1
  tail -1 /tmp/nvim-startup.log

  # 3. Grep for stale references across all Lua files
  echo "--- Checking for stale references ---"
  grep -rn 'kickstart' ~/.config/nvim/init.lua ~/.config/nvim/lua/ 2>/dev/null | grep -v 'kickstart/plugins/debug' | grep -v 'kickstart.plugins.debug' || echo "PASS: no stale kickstart references"
  grep -rn 'CustomOilBar' ~/.config/nvim/lua/ 2>/dev/null || echo "PASS: no CustomOilBar references"
  grep -rn 'BufEnter' ~/.config/nvim/lua/custom/plugins/linting.lua 2>/dev/null || echo "PASS: no BufEnter in linting"
  grep -rn 'tmux.nvim' ~/.config/nvim/init.lua 2>/dev/null || echo "PASS: no tmux.nvim references"
  grep -rn 'copilot\|avante\|nvim-cmp' ~/.config/nvim/SPEC.md 2>/dev/null || echo "PASS: no stale plugin names in SPEC"

  # 4. Verify file counts
  echo "--- Plugin file count ---"
  ls ~/.config/nvim/lua/custom/plugins/*.lua | wc -l
  ```

  If any check fails, fix the issue before marking done.
  </action>
  <verify>nvim --headless -c "lua print('final OK')" -c "qa!" 2>&1 | grep -q "final OK" && echo "PASS" || echo "FAIL"</verify>
  <done>Neovim starts without errors. No stale references to kickstart (outside debug.lua require), CustomOilBar, tmux.nvim, copilot, avante, or nvim-cmp. Startup time is measured and acceptable. Plugin file count is 23.</done>
</task>
