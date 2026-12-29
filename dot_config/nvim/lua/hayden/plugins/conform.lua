vim.pack.add({ 'https://github.com/stevearc/conform.nvim' })

require('conform').setup({
  notify_on_error = false,
  default_format_opts = { lsp_format = 'fallback' },
  formatters = {
    qmlformat = { command = '/usr/lib/qt6/bin/qmlformat' },
  },
  formatters_by_ft = {
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    python = { 'ruff_format' },
    markdown = { 'prettier' },
    css = { 'prettier' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    lua = { 'stylua' },
    cpp = { 'clang-format' },
    c = { 'clang-format' },
    qml = { 'qmlformat' },
  },
})
