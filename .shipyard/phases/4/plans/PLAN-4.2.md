---
phase: expand-lsp-treesitter
plan: "4.2"
wave: 1
dependencies: []
must_haves:
  - Add python, go, typescript, javascript, tsx, rust, css, html, dockerfile, hcl, toml parsers
  - Keep all existing parsers
files_touched:
  - lua/custom/plugins/treesitter.lua
tdd: false
---

# Plan 4.2 -- Add Treesitter parsers for all target languages

Add missing Treesitter parsers to `ensure_installed` in treesitter.lua so that
syntax highlighting, indentation, and incremental selection work for all target
languages.

## Tasks

<task id="1" files="lua/custom/plugins/treesitter.lua" tdd="false">
  <action>
    In `lua/custom/plugins/treesitter.lua`, replace the `ensure_installed` list
    (lines 17-28) with an expanded list that includes all target language parsers.

    Replace:
    ```lua
      ensure_installed = {
        'bash',
        'json',
        'lua',
        'markdown',
        'markdown_inline',
        'query',
        'terraform',
        'vim',
        'vimdoc',
        'yaml',
      },
    ```

    With:
    ```lua
      ensure_installed = {
        'bash',
        'css',
        'dockerfile',
        'go',
        'hcl',
        'html',
        'javascript',
        'json',
        'lua',
        'markdown',
        'markdown_inline',
        'python',
        'query',
        'rust',
        'terraform',
        'toml',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'yaml',
      },
    ```

    The list is alphabetically sorted for readability. New additions:
    - `css` -- CSS files
    - `dockerfile` -- Dockerfiles
    - `go` -- Go source files
    - `hcl` -- HCL/Terraform variable files
    - `html` -- HTML files
    - `javascript` -- JavaScript files
    - `python` -- Python files (fixes Concern #7)
    - `rust` -- Rust source files
    - `toml` -- TOML config files (Cargo.toml, pyproject.toml, etc.)
    - `tsx` -- TypeScript JSX files
    - `typescript` -- TypeScript files
  </action>
  <verify>grep -c "'" /Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua | head -1 && grep -E "python|typescript|go|rust|css|html|dockerfile" /Users/lgbarn/.config/nvim/lua/custom/plugins/treesitter.lua</verify>
  <done>The `ensure_installed` list contains all 21 parsers (10 original + 11 new). List is alphabetically sorted.</done>
</task>
