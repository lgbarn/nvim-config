# Plan 2.1 Summary: Delete AI Plugin File

## Status: COMPLETE

## Task: Delete `lua/custom/plugins/ai.lua`

### What was done
Deleted the file `lua/custom/plugins/ai.lua`, which contained plugin specs for:
- `yetone/avante.nvim` (with `make` build step, copilot provider config)
- `zbirenbaum/copilot.lua` (Avante dependency)
- `HakonHarnes/img-clip.nvim` (Avante image pasting support)
- `echasnovski/mini.pick` (Avante file selector)
- `ibhagwan/fzf-lua` (Avante file selector)

### Verification Results
| Check                                      | Result |
|--------------------------------------------|--------|
| `ai.lua` no longer exists                  | PASS   |
| No `avante` or `copilot` refs in `lua/`    | PASS   |
| `nui.nvim` still referenced (in noice.lua) | PASS   |
| `claudecode.lua` intact                    | PASS   |

### Shared Dependencies Retained
These dependencies were listed in `ai.lua` but are also declared by other plugin specs, so Lazy will keep them:
- `nvim-treesitter/nvim-treesitter`
- `stevearc/dressing.nvim`
- `nvim-lua/plenary.nvim`
- `MunifTanjim/nui.nvim` (also in `noice.lua`)
- `nvim-telescope/telescope.nvim`
- `hrsh7th/nvim-cmp`
- `nvim-tree/nvim-web-devicons`

### Commit
`bb855e4` -- `shipyard(phase-2): delete ai.lua (remove Avante + Copilot)`

### Deviations
None. Plan executed as specified.
