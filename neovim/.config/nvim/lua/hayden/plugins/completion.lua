vim.pack.add({
  { src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range('2.*') },
  'https://github.com/rafamadriz/friendly-snippets',
  { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('1.*') },
})

require('luasnip.loaders.from_vscode').lazy_load()
require('blink.cmp').setup({
  keymap = { preset = 'super-tab' },
  appearance = { nerd_font_variant = 'mono' },
  completion = { documentation = { auto_show = false } },
  sources = { default = { 'lsp', 'path', 'snippets' } },
  snippets = { preset = 'luasnip' },
  fuzzy = { implementation = 'lua' },
  signature = { enabled = true },
})
