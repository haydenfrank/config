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
  qmlls = {
    cmd = { '/usr/lib/qt6/bin/qmlls', '-E' },
    cmd_env = { QML_IMPORT_PATH = vim.fn.expand('~/.config/quickshell/.qmlls-imports') .. ':/usr/lib/qt6/qml:/usr/bin' },
    root_markers = { '.qmlls.ini', 'shell.qml', '.git' },
  },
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
    'marksman', 'jls', 'lua-language-server', 'stylua',
    'tree-sitter-cli',
  },
})

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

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
