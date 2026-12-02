local MP = core.get_modpath(core.get_current_modname())
falls = rawget(_G, "falls") or {}
falls.settings = Settings(MP .. "/settings.txt")

dofile(MP .. "/compat.lua")
dofile(MP .. "/nodes.lua")
dofile(MP .. "/natural_nodes.lua")
dofile(MP .. "/mapgen.lua")