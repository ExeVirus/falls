local settings = Settings(core.get_modpath("falls").."/settings.txt")
local MP = core.get_modpath(core.get_current_modname())

dofile(MP.."/nodes.lua")
dofile(MP.."/natural_nodes.lua")
dofile(MP.."/mapgen.lua")