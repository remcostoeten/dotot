local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Import all configuration modules
local modules = {
  require 'modules.font',
  require 'modules.layout', 
  require 'modules.keys',
  require 'modules.themes',
}

-- Merge all module configurations into main config
for _, module in ipairs(modules) do
  for key, value in pairs(module) do
    if key:sub(1, 1) ~= '_' then  -- Skip private keys (starting with _)
      config[key] = value
    end
  end
end

-- Legacy commands support (if commands module exists)
local ok, commands = pcall(require, 'commands')
if ok then
  wezterm.on('augment-command-palette', function()
    return commands
  end)
end

return config
