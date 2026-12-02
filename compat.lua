falls = rawget(_G, "falls") or {}

local function first_existing_item(candidates)
	for _, name in ipairs(candidates) do
		if core.registered_items[name] then
			return name
		end
	end
	return nil
end

local function first_existing_node(candidates)
	for _, name in ipairs(candidates) do
		if core.registered_nodes[name] then
			return name
		end
	end
	return nil
end

local function make_set(list)
	local s = {}
	for _, name in ipairs(list) do
		if name and core.registered_items[name] then
			s[name] = true
		end
	end
	return s
end

local is_mcl = core.get_modpath("mcl_core") ~= nil
local is_nc  = (core.get_modpath("nc_terrain") ~= nil or core.get_modpath("nc_api") ~= nil) and not is_mcl
local is_mtg = core.get_modpath("default") ~= nil and not is_mcl and not is_nc

local has_default = rawget(_G, "default") ~= nil
local has_mcl_sounds = rawget(_G, "mcl_sounds") ~= nil
local has_nodecore = rawget(_G, "nodecore") ~= nil

local compat = {
	is_mcl = is_mcl,
	is_nc  = is_nc,
	is_mtg = is_mtg,

	first_item = first_existing_item,
	first_node = first_existing_node,

	water_source = first_existing_node({
		"default:water_source",
		"mcl_core:water_source",
		"nc_terrain:water_source",
	}),
	water_flowing = first_existing_node({
		"default:water_flowing",
		"mcl_core:water_flowing",
		"nc_terrain:water_flowing",
	}),
	river_water_source = first_existing_node({
		"default:river_water_source",
		"mclx_core:river_water_source",
	}),
	river_water_flowing = first_existing_node({
		"default:river_water_flowing",
		"mclx_core:river_water_flowing",
	}),
	lava_source = first_existing_node({
		"default:lava_source",
		"mcl_core:lava_source",
		"nc_terrain:lava_source",
	}),
	lava_flowing = first_existing_node({
		"default:lava_flowing",
		"mcl_core:lava_flowing",
		"nc_terrain:lava_flowing",
	}),

	gravel = first_existing_node({
		"default:gravel",
		"mcl_core:gravel",
		"nc_terrain:gravel",
	}),
	sand = first_existing_node({
		"default:sand",
		"mcl_core:sand",
		"nc_terrain:sand",
	}),
	glass = first_existing_node({
		"default:glass",
		"mcl_core:glass",
		"nc_optics:glass_opaque",
		"nc_optics:glass",
		"nc_optics:glass_crude",
	}),

	bucket_empty = first_existing_item({
		"bucket:bucket_empty",
		"mcl_buckets:bucket_empty",
	}),
	bucket_water = first_existing_item({
		"bucket:bucket_water",
		"mcl_buckets:bucket_water",
	}),
	bucket_lava = first_existing_item({
		"bucket:bucket_lava",
		"mcl_buckets:bucket_lava",
	}),

	gui_bg     = (has_default and default.gui_bg)     or "",
	gui_bg_img = (has_default and default.gui_bg_img) or "",
	gui_slots  = (has_default and default.gui_slots)  or "",

	stack_max = is_mcl and 64 or 99,
}

compat.water_buckets_set = make_set({
	"bucket:bucket_water",
	"bucket:bucket_river_water",
	"mcl_buckets:bucket_water",
	"mcl_buckets:bucket_river_water",
	"nc_sponge:sponge_wet",
	"nc_terrain:water_source",
})

compat.lava_buckets_set = make_set({
	"bucket:bucket_lava",
	"mcl_buckets:bucket_lava",
	"nc_terrain:lava_source",
})

if is_mcl then
	compat.fuel_items_set = make_set({
		"mcl_nether:quartz",
		"mcl_redstone:redstone",
		"mesecons:redstone",
	})
elseif is_nc then
	compat.fuel_items_set = make_set({
		"nc_lux:cobble",
		"nc_lode:prill_annealed",
		"nc_fire:lump_coal",
		"nc_terrain:gravel",
	})
elseif core.get_modpath("quartz") and core.get_modpath("moreores") and core.get_modpath("titanium") then
	compat.fuel_items_set = make_set({
		"quartz:quartz_crystal",
	})
else
	compat.fuel_items_set = make_set({
		"default:mese_crystal_fragment",
	})
end

function compat.sound_water()
	if has_default and default.node_sound_water_defaults then
		return default.node_sound_water_defaults()
	elseif has_mcl_sounds and mcl_sounds.node_sound_water_defaults then
		return mcl_sounds.node_sound_water_defaults()
	elseif has_nodecore and nodecore.sounds then
		return nodecore.sounds("nc_terrain_watery")
	end
	return {}
end

function compat.sound_stone()
	if has_default and default.node_sound_stone_defaults then
		return default.node_sound_stone_defaults()
	elseif has_mcl_sounds and mcl_sounds.node_sound_stone_defaults then
		return mcl_sounds.node_sound_stone_defaults()
	elseif has_nodecore and nodecore.sounds then
		return nodecore.sounds("nc_terrain_stony")
	end
	return {}
end

function compat.sound_glass()
	if has_default and default.node_sound_glass_defaults then
		return default.node_sound_glass_defaults()
	elseif has_mcl_sounds and mcl_sounds.node_sound_glass_defaults then
		return mcl_sounds.node_sound_glass_defaults()
	elseif has_nodecore and nodecore.sounds then
		return nodecore.sounds("nc_optics_glassy")
	end
	return {}
end

function compat.fragile_groups(extra)
	local g = {}
	if extra then
		for k, v in pairs(extra) do
			g[k] = v
		end
	end
	if is_mcl then
		g.handy = 1
		g.dig_immediate = 3
		g.deco_block = 1
	elseif is_nc then
		g.crumbly = 1
		g.snappy = 1
		g.oddly_breakable_by_hand = 3
	else
		g.oddly_breakable_by_hand = 3
	end
	return g
end

function compat.machine_groups(extra)
	local g = {}
	if extra then
		for k, v in pairs(extra) do
			g[k] = v
		end
	end
	if is_mcl then
		g.pickaxey = 1
		g.building_block = 1
		g.material_stone = 1
	else
		g.cracky = 2
	end
	return g
end

function compat.with_mcl_hardness(def, hardness, blast_resistance)
	if is_mcl then
		def._mcl_hardness = hardness
		def._mcl_blast_resistance = blast_resistance or hardness
	end
	return def
end

-- NodeCore disallows `on_timer` in `core.register_node`; use a globalstep scheduler there.
if is_nc then
	falls._nc_timer_callbacks = falls._nc_timer_callbacks or {}
	falls._nc_timers = falls._nc_timers or {}
	local timer_clock = 0
	local step_accum = 0

	core.register_globalstep(function(dtime)
		timer_clock = timer_clock + dtime
		step_accum = step_accum + dtime
		if step_accum < 0.25 then
			return
		end
		step_accum = 0

		local due_list = {}
		for hash, entry in pairs(falls._nc_timers) do
			if timer_clock >= entry.due then
				due_list[#due_list + 1] = { hash = hash, entry = entry }
			end
		end

		for i = 1, #due_list do
			local hash = due_list[i].hash
			local entry = due_list[i].entry
			if falls._nc_timers[hash] == entry then
				local node = core.get_node_or_nil(entry.pos)
				if not node or node.name ~= entry.nodename then
					falls._nc_timers[hash] = nil
				else
					local cb = falls._nc_timer_callbacks[entry.nodename]
					if cb and cb(entry.pos) then
						if falls._nc_timers[hash] == entry then
							entry.due = timer_clock + entry.interval
						end
					else
						if falls._nc_timers[hash] == entry then
							falls._nc_timers[hash] = nil
						end
					end
				end
			end
		end
	end)

	function compat.register_node(name, def, on_timer_cb)
		if on_timer_cb then
			falls._nc_timer_callbacks[name] = on_timer_cb
			local orig_destruct = def.on_destruct
			def.on_destruct = function(pos, ...)
				falls._nc_timers[core.hash_node_position(pos)] = nil
				if orig_destruct then
					return orig_destruct(pos, ...)
				end
			end
		end
		def.on_timer = nil
		core.register_node(name, def)
	end

	function compat.start_node_timer(pos, delay)
		local node = core.get_node_or_nil(pos)
		if not node then
			return
		end
		if not falls._nc_timer_callbacks[node.name] then
			return
		end
		local hash = core.hash_node_position(pos)
		falls._nc_timers[hash] = {
			pos = { x = pos.x, y = pos.y, z = pos.z },
			nodename = node.name,
			interval = delay,
			due = timer_clock + delay,
		}
	end
else
	function compat.register_node(name, def, on_timer_cb)
		if on_timer_cb then
			def.on_timer = on_timer_cb
		end
		core.register_node(name, def)
	end

	function compat.start_node_timer(pos, delay)
		core.get_node_timer(pos):start(delay)
	end
end

falls.compat = compat