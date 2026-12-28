vim.diagnostic.config({
  update_in_insert = false,
  severity_sort = true,
  virtual_text = true,
  virtual_lines = false,
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  signs = true,
  float = {
    border = 'rounded',
    source = 'always',
  },
})
