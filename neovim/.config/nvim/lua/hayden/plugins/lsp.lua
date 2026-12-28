vim.pack.add({
  'https://github.com/j-hui/fidget.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
})

require('fidget').setup({})
require('mason').setup({})

local servers = {
  ts_ls = {},
  basedpyright = {},
  cssls = {},
  bashls = {},
  clangd = {},
  marksman = {},
  qmlls = {},
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        workspace = { checkThirdParty = false },
        diagnostics = { globals = { 'vim' } },
        format = { enable = false },
      },
    },
  },
}

require('mason-tool-installer').setup({
  ensure_installed = {
    'typescript-language-server', 'prettier', 'ruff', 'basedpyright',
    'css-lsp', 'bash-language-server', 'shfmt', 'clangd', 'clang-format',
    'marksman', 'qmlls', 'jdtls', 'lua-language-server', 'stylua',
    'tree-sitter-cli',
  },
})

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

-- Mason installs JDTLS declaratively; wait for installation before enabling Java support.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'java',
  group = vim.api.nvim_create_augroup('hayden-java-lsp', { clear = true }),
  callback = function(args)
    local mason_registry = require('mason-registry')
    if mason_registry.is_installed('jdtls') then
      vim.lsp.config('jdtls', {})
      vim.lsp.enable('jdtls', { bufnr = args.buf })
    end
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('hayden-lsp-attach', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local group = vim.api.nvim_create_augroup('hayden-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})
