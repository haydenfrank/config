local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear [S]earch highlight' })
map('n', '<leader>q', vim.diagnostic.setqflist, { desc = 'Open diagnostic [Q]uickfix' })
map('n', '<C-h>', '<C-w>h', { desc = 'Move focus [L]eft' })
map('n', '<C-j>', '<C-w>j', { desc = 'Move focus [D]own' })
map('n', '<C-k>', '<C-w>k', { desc = 'Move focus [U]p' })
map('n', '<C-l>', '<C-w>l', { desc = 'Move focus [R]ight' })

-- Deleting never writes to an unnamed register.
map({ 'n', 'v' }, 'd', '"_d', { desc = 'Delete without [C]opying' })
map('n', 'dd', '"_dd', { desc = 'Delete line without [C]opying' })
map('n', 'D', '"_D', { desc = 'Delete to end without [C]opying' })

map('n', '<leader>cd', function()
  vim.cmd('Explore ' .. vim.fn.expand('%:p:h'))
end, { desc = 'Open [C]urrent [D]irectory in netrw' })
map({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, { desc = 'Open [C]ode [A]ction' })
map('n', '<leader>rn', vim.lsp.buf.rename, { desc = '[R]e[n]ame symbol' })
map('n', '<leader>gd', vim.lsp.buf.definition, { desc = '[G]oto [D]efinition' })
map('n', '<leader>f', function()
  require('conform').format({ async = true, lsp_format = 'fallback' })
end, { desc = '[F]ormat buffer' })
map('n', '<leader>vd', function()
  require('mini.diff').toggle_overlay(0)
end, { desc = '[V]iew git [D]iff inline' })
