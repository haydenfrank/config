vim.pack.add({
  'https://github.com/NMAC427/guess-indent.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/folke/todo-comments.nvim',
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/xiyaowong/transparent.nvim',
})

require('guess-indent').setup({})
require('gitsigns').setup({
  signs = {
    add = { text = '+' }, change = { text = '~' }, delete = { text = '_' },
    topdelete = { text = '‾' }, changedelete = { text = '~' },
  },
})
require('which-key').setup({
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { '<leader>s', group = '[S]earch' },
  },
})
require('todo-comments').setup({ signs = false })
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.ai').setup({ n_lines = 500 })
require('mini.surround').setup()
require('mini.diff').setup({
  view = {
    style = 'number',
  },
})
require('transparent').setup({})
