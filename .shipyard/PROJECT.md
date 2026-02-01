# Neovim Config Full Overhaul

## Description

Comprehensive overhaul of a Kickstart.nvim-based Neovim configuration (64 plugins, ~2300 lines of Lua) running on Neovim 0.11.5 / macOS. The goal is to fix broken functionality, remove unused AI plugins, modernize the completion engine, expand LSP coverage for full-stack + infrastructure development, consolidate plugins via partial snacks.nvim migration, and clean up technical debt.

The configuration serves a developer working across JavaScript/TypeScript, Python, Go, Terraform, Ansible, Docker, Bash, and YAML.

## Goals

1. Fix all P0/P1 issues identified in codebase analysis (broken dashboard, missing dependencies, plugin conflicts)
2. Remove Avante and Copilot plugins; keep Claude Code as sole AI integration
3. Migrate completion engine from nvim-cmp to blink.cmp
4. Auto-install comprehensive LSP servers via Mason (lua_ls, ts_ls, pyright, gopls, terraformls, bashls, yamlls, jsonls, dockerls, rust_analyzer, ansiblels, tailwindcss, eslint, html/css LSPs)
5. Partial snacks.nvim migration: replace alpha-nvim, lazygit.nvim, indent-blankline.nvim, noice.nvim + nui.nvim + nvim-notify with snacks equivalents
6. Keep Telescope for fuzzy finding (preserve extension ecosystem)
7. Keep grug-far for search/replace
8. Add missing Treesitter parsers for all supported languages
9. Clean up dead code, remove Kickstart header, fix commented blocks
10. Optimize lazy loading and startup performance

## Non-Goals

- Switching away from lazy.nvim plugin manager
- Switching colorscheme (tokyonight stays)
- Adding new workflow plugins not mentioned above
- Supporting Neovim versions below 0.11
- Cross-platform support (macOS only)

## Requirements

### Fix Broken Functionality
- Fix alpha dashboard buttons (NvimTreeToggle -> Oil, SessionRestore -> persistence)
- Add all used formatters/linters to Mason ensure_installed (prettier, black, isort, eslint_d, pylint, terraform_fmt)
- Remove Neovim 0.10 compatibility shim in init.lua

### AI Integration Cleanup
- Remove `lua/custom/plugins/ai.lua` (Avante + Copilot + all dependencies)
- Remove copilot.lua, fzf-lua, mini.pick, img-clip.nvim, nui.nvim (Avante deps)
- Keep claudecode.nvim with current configuration
- Update which-key groups if needed

### Completion Engine Migration
- Replace nvim-cmp with blink.cmp
- Remove: nvim-cmp, cmp-buffer, cmp-path, cmp-nvim-lsp, cmp_luasnip, lspkind.nvim
- Configure blink.cmp with LSP, buffer, path, and snippet sources
- Maintain LuaSnip + friendly-snippets for snippets
- Integrate with autopairs

### LSP Expansion
- Add to Mason ensure_installed: ts_ls, pyright, gopls, terraformls, bashls, yamlls, jsonls, dockerls, rust_analyzer, ansiblels, tailwindcss, eslint, html, cssls
- Add LSP server configurations where needed
- Ensure formatters/linters also auto-installed

### Snacks.nvim Partial Migration
- Replace alpha-nvim -> snacks.dashboard
- Replace lazygit.nvim -> snacks.lazygit
- Replace indent-blankline.nvim -> snacks.indent
- Replace noice.nvim + nui.nvim + nvim-notify -> snacks.notifier + snacks.input
- Configure snacks terminal (already partially done)
- Remove replaced plugin files

### Code Cleanup
- Remove Kickstart template header from init.lua (lines 1-85)
- Remove commented LSP server block
- Remove OCaml-specific folder skip in oil.nvim
- Fix global function (_G.CustomOilBar) -> module-local
- Remove dressing.nvim (replaced by snacks.input)
- Add Python, Go, TypeScript, JavaScript, Rust, CSS, HTML to Treesitter ensure_installed

### Performance Optimization
- Remove BufEnter from linting triggers (keep BufWritePost, InsertLeave)
- Increase formatting timeout to 2000ms
- Review VeryLazy loading for staggering opportunities
- Ensure snacks features are lazy-loaded appropriately

## Non-Functional Requirements

- Startup time should not increase (target: maintain or improve)
- All keybindings must remain functional or be documented if changed
- Configuration must work on Neovim 0.11.5+
- All Mason-managed tools should auto-install on first launch

## Success Criteria

1. `nvim` starts without errors
2. `:checkhealth` passes for all configured plugins
3. `:Lazy` shows all plugins loaded successfully
4. Dashboard displays correctly with working buttons
5. Completion works via blink.cmp in all configured file types
6. LSP attaches correctly for Lua, TypeScript, Python, Go, Terraform, Bash, YAML, JSON, Docker, Rust
7. Claude Code integration works (`<leader>cc`)
8. Telescope fuzzy finding works (`<leader>ff`, `<leader>fs`)
9. snacks dashboard, lazygit, indent, notifications all functional
10. Format-on-save works for all configured file types
11. No Avante/Copilot plugin references remain

## Constraints

- macOS only (no cross-platform considerations)
- Nerd Font required (hard dependency)
- External tools (ripgrep, fd, lazygit, git) assumed pre-installed
- Must maintain git history (incremental commits, not a rewrite)
