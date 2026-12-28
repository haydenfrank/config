vim.pack.add({
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/daedlock/matugen.nvim',
})

local matugen = require('matugen')
local colors_path = vim.fn.expand('~/.config/nvim/colors.json')

if vim.fn.filereadable(colors_path) == 1 then
  matugen.setup({ colors_path = colors_path })
  vim.cmd.colorscheme('matugen')
else
  vim.notify('Matugen colors.json is missing; waiting for MatugenReloaded', vim.log.levels.WARN)
end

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
