vim.pack.add({
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/daedlock/matugen.nvim',
})

local matugen = require('matugen')
matugen.setup({
  colors_path = vim.fn.expand('~/.config/nvim/colors.json'),
})

vim.cmd.colorscheme('matugen')

local function reload_lualine()
  require('lualine').setup({
    options = { theme = matugen.lualine() },
  })
end

reload_lualine()
vim.api.nvim_create_autocmd('User', {
  pattern = 'MatugenReloaded',
  callback = function()
    vim.schedule(reload_lualine)
  end,
})
