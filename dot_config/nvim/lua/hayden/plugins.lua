local plugin_dir = vim.fn.stdpath('config') .. '/lua/hayden/plugins'
local files = vim.fn.glob(plugin_dir .. '/*.lua', false, true)

-- Initialize Mason before Java's JLS integration.
require('hayden.plugins.lsp')

for _, file in ipairs(files) do
  local name = vim.fs.basename(file):gsub('%.lua$', '')
  if name ~= 'lsp' then
    require('hayden.plugins.' .. name)
  end
end
