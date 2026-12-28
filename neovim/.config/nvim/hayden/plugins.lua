local plugin_dir = vim.fn.stdpath('config') .. '/lua/hayden/plugins'

for _, file in ipairs(vim.fn.glob(plugin_dir .. '/*.lua', false, true)) do
  local name = vim.fs.basename(file):gsub('%.lua$', '')
  require('hayden.plugins.' .. name)
end
