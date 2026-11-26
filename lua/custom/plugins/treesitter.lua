return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main', -- The frozen master branch does not support Neovim 0.12.
  lazy = false, -- The main branch does not support lazy-loading.
  build = ':TSUpdate',
  config = function()
    -- nvim-treesitter installs parsers and queries. Neovim itself does the highlighting.
    -- Needs `tree-sitter-cli` and a C compiler.
    require('nvim-treesitter').install {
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
    }

    -- Enable highlighting and indentation for every filetype that has a parser.
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('config-treesitter', { clear = true }),
      callback = function(ev)
        if not pcall(vim.treesitter.start, ev.buf) then
          return
        end
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })

    -- Incremental selection with the built-in `an` (outward) and `in` (inward) maps.
    vim.keymap.set('n', '<C-space>', 'van', { remap = true, desc = 'Start treesitter selection' })
    vim.keymap.set('x', '<C-space>', 'an', { remap = true, desc = 'Expand treesitter selection' })
    vim.keymap.set('x', '<bs>', 'in', { remap = true, desc = 'Shrink treesitter selection' })
  end,
}
