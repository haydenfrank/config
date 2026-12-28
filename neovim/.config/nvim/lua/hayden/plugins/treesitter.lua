vim.pack.add({
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
})

local parsers = {
  'bash', 'c', 'cpp', 'css', 'javascript', 'typescript', 'tsx', 'python',
  'markdown', 'markdown_inline', 'lua', 'qmljs', 'java', 'cmake', 'vim', 'vimdoc', 'query',
}

require('nvim-treesitter').install(parsers)

vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local language = vim.treesitter.language.get_lang(args.match)
    if not language then return end
    if vim.treesitter.language.add(language) then
      vim.treesitter.start(args.buf, language)
    end
  end,
})
