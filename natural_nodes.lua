local S = core.get_translator(core.get_current_modname())
local compat = falls.compat

falls = rawget(_G, "falls") or {}
falls._last_spawn = falls._last_spawn or {}

local SPAWNER_TIME   = 20
local TIMER_INTERVAL = 8.0
local LINK_COOLDOWN  = 9.0

local CARDINALS = {
	{ dx =  1, dz =  0 },
	{ dx =  0, dz =  1 },
	{ dx = -1, dz =  0 },
	{ dx =  0, dz = -1 },
}

--
-- Shared Particle Spawner Starter (used by timers, LBMs, and mapgen)
--

function falls.start_spawner_from_meta(pos, default_texture, default_amount, default_exptime_min, default_exptime_max, default_minsize, default_maxsize)
	local meta = core.get_meta(pos)
	local minpos = core.deserialize(meta:get_string("minpos"))
	local maxpos = core.deserialize(meta:get_string("maxpos"))
	local minvel = core.deserialize(meta:get_string("minvel"))
	local maxvel = core.deserialize(meta:get_string("maxvel"))
	local minacc = core.deserialize(meta:get_string("minacc"))
	local maxacc = core.deserialize(meta:get_string("maxacc"))
	if not (minpos and maxpos and minvel and maxvel and minacc and maxacc) then
		return false
	end

	local exptime_min = meta:get_float("minexptime")
	local exptime_max = meta:get_float("maxexptime")
	if exptime_min <= 0 then exptime_min = default_exptime_min or 1.5 end
	if exptime_max <= 0 then exptime_max = default_exptime_max or 2.5 end

	local amount = meta:get_int("amount")
	if amount <= 0 then amount = default_amount or 650 end
	local scaled_amount = math.min(65535, math.max(1, math.floor(amount * (SPAWNER_TIME / 10))))

	local minsize = meta:get_float("minsize")
	local maxsize = meta:get_float("maxsize")
	if minsize <= 0 then minsize = default_minsize or 1.2 end
	if maxsize <= 0 then maxsize = default_maxsize or 1.8 end

	local glow = meta:get_int("glow")
	local texture = meta:get_string("texture")
	if texture == "" then texture = default_texture or "water_white.png" end

	local old_id = meta:get_int("spawner")
	if old_id and old_id > 0 then
		core.delete_particlespawner(old_id)
	end

	local id = core.add_particlespawner({
		amount = scaled_amount,
		time = SPAWNER_TIME,
		minpos = minpos,
		maxpos = maxpos,
		minvel = minvel,
		maxvel = maxvel,
		minacc = minacc,
		maxacc = maxacc,
		minexptime = exptime_min,
		maxexptime = exptime_max,
		minsize = minsize,
		maxsize = maxsize,
		collisiondetection = false,
		collision_removal = false,
		vertical = false,
		glow = glow,
		texture = texture,
	})
	meta:set_int("spawner", id)
	falls._last_spawn[core.hash_node_position(pos)] = os.clock()
	return true
end

local function is_natural_falls_node(name)
	return name == "falls:waterfall_natural"
		or name == "falls:basin_natural"
		or name == "falls:river_basin_natural"
end

function falls.refresh_linked_spawner(pos, meta_key)
	local meta = core.get_meta(pos)
	local linked_str = meta:get_string(meta_key)
	if linked_str == "" then
		return
	end
	local lpos = core.deserialize(linked_str)
	if not lpos then
		return
	end
	local lnode = core.get_node_or_nil(lpos)
	if not lnode or not is_natural_falls_node(lnode.name) then
		return
	end
	local lhash = core.hash_node_position(lpos)
	local last = falls._last_spawn[lhash]
	if last and (os.clock() - last) < LINK_COOLDOWN then
		return
	end
	falls.start_spawner_from_meta(lpos)
end

--
-- River Rapid Helpers (Detection, Spawning, and Auto-Removal)
--

local river_src_name  = compat.river_water_source
local river_flow_name = compat.river_water_flowing

local function is_river_liquid(name)
	return (river_src_name and name == river_src_name)
		or (river_flow_name and name == river_flow_name)
		or name == "falls:river_basin_natural"
end

-- Returns: valid (true/false/nil if unloaded), flow_dx, flow_dz, steep
local function analyze_river_flowing(flow_pos, flow_node)
	local below = core.get_node_or_nil({ x = flow_pos.x, y = flow_pos.y - 1, z = flow_pos.z })
	if not below then
		return nil
	end

	local over_river = is_river_liquid(below.name)
	local steep = (river_flow_name ~= nil and below.name == river_flow_name)

	if below.name == "air" then
		local below2 = core.get_node_or_nil({ x = flow_pos.x, y = flow_pos.y - 2, z = flow_pos.z })
		if not below2 then
			return nil
		end
		if is_river_liquid(below2.name) then
			over_river = true
			steep = true
		end
	end

	local flow_dx, flow_dz = 0, 0
	local flows_into_river = false
	local my_level = (flow_node.param2 or 0) % 8

	for _, d in ipairs(CARDINALS) do
		local npos = { x = flow_pos.x + d.dx, y = flow_pos.y, z = flow_pos.z + d.dz }
		local nnode = core.get_node_or_nil(npos)
		if nnode then
			if (river_src_name and nnode.name == river_src_name)
				or (river_flow_name and nnode.name == river_flow_name and ((nnode.param2 or 0) % 8) > my_level)
			then
				flow_dx = flow_dx - d.dx
				flow_dz = flow_dz - d.dz
			elseif nnode.name == "air" or (river_flow_name and nnode.name == river_flow_name) then
				local nb_dn = core.get_node_or_nil({ x = npos.x, y = flow_pos.y - 1, z = npos.z })
				if nb_dn and is_river_liquid(nb_dn.name) then
					flows_into_river = true
					flow_dx = flow_dx + d.dx * 0.5
					flow_dz = flow_dz + d.dz * 0.5
				end
			end
		end
	end

	if not over_river and not flows_into_river then
		return false
	end

	return true, flow_dx, flow_dz, steep
end

local function try_place_river_rapid(flow_pos, flow_node)
	local above_pos = { x = flow_pos.x, y = flow_pos.y + 1, z = flow_pos.z }
	local above = core.get_node_or_nil(above_pos)
	if not above or above.name ~= "air" then
		return
	end

	local valid, flow_dx, flow_dz, steep = analyze_river_flowing(flow_pos, flow_node)
	if not valid then
		return
	end

	core.set_node(above_pos, { name = "falls:river_rapid_natural" })
	local meta = core.get_meta(above_pos)

	local fx, fz = 0, 0
	local flen = math.sqrt(flow_dx * flow_dx + flow_dz * flow_dz)
	if flen > 0 then
		fx = flow_dx / flen
		fz = flow_dz / flen
	end

	-- Keep the spawn box strictly inside the angled flowing node (never onto flat neighbors)
	local cx = flow_pos.x + fx * 0.06
	local cz = flow_pos.z + fz * 0.06
	local h_box = 0.25
	local min_x = cx - h_box
	local max_x = cx + h_box
	local min_z = cz - h_box
	local max_z = cz + h_box

	local min_y = flow_pos.y - (steep and 0.28 or 0.10)
	local max_y = flow_pos.y + (steep and 0.16 or 0.14)

	local push = steep and 1.25 or 0.85
	local h_spread = 0.30
	local min_vy = steep and 1.30 or 0.85
	local max_vy = steep and 2.30 or 1.65
	local min_exp = steep and 0.45 or 0.35
	local max_exp = steep and 0.80 or 0.65
	local max_sz = steep and 1.05 or 0.85
	local amt = steep and 110 or 75

	meta:set_string("minpos", core.serialize({ x = min_x, y = min_y, z = min_z }))
	meta:set_string("maxpos", core.serialize({ x = max_x, y = max_y, z = max_z }))
	meta:set_string("minvel", core.serialize({ x = fx * push * 0.6 - h_spread, y = min_vy, z = fz * push * 0.6 - h_spread }))
	meta:set_string("maxvel", core.serialize({ x = fx * push * 1.4 + h_spread, y = max_vy, z = fz * push * 1.4 + h_spread }))
	meta:set_string("minacc", core.serialize({ x = -0.3, y = -7.5, z = -0.3 }))
	meta:set_string("maxacc", core.serialize({ x =  0.3, y = -7.5, z =  0.3 }))
	meta:set_float("minexptime", min_exp)
	meta:set_float("maxexptime", max_exp)
	meta:set_float("minsize", 0.40)
	meta:set_float("maxsize", max_sz)
	meta:set_int("glow", 1)
	meta:set_int("amount", amt)
	meta:set_string("texture", "water_white.png")

	falls.start_spawner_from_meta(above_pos, "water_white.png", amt, min_exp, max_exp, 0.40, max_sz)
	compat.start_node_timer(above_pos, TIMER_INTERVAL)
end

-- Returns: true if valid, false if removed, nil if underlying node is temporarily unloaded
local function validate_or_cleanup_rapid(pos)
	local flow_pos = { x = pos.x, y = pos.y - 1, z = pos.z }
	local fnode = core.get_node_or_nil(flow_pos)
	if not fnode then
		return nil
	end
	if not river_flow_name or fnode.name ~= river_flow_name then
		core.remove_node(pos)
		return false
	end
	local valid = analyze_river_flowing(flow_pos, fnode)
	if valid == nil then
		return nil
	end
	if not valid then
		core.remove_node(pos)
		return false
	end
	return true
end

--
-- Optional: Numeric Formspec Helper for Player-Placed Waterfall Blocks
--

function falls.waterfall_numeric_formspec(angle, height, distance, spread)
	return "size[5.5,5]" ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"field[0.8,1.0;2.0,1;direction;Direction (deg);" .. core.formspec_escape(tostring(angle)) .. "]" ..
		"field[3.1,1.0;2.0,1;height;Height (blocks);" .. core.formspec_escape(tostring(height)) .. "]" ..
		"field[0.8,2.5;2.0,1;distance;Distance (blocks);" .. core.formspec_escape(tostring(distance)) .. "]" ..
		"field[3.1,2.5;2.0,1;spread;Spread (blocks);" .. core.formspec_escape(tostring(spread)) .. "]" ..
		"button_exit[1.75,3.8;2,1;update;Update]"
end

function falls.compute_waterfall_kinematics(pos, angle_deg, height, distance, spread, width_half)
	local g = 8.0
	local h = math.max(1, height)
	local d = math.max(0.5, distance)
	local sp = math.max(0.05, spread)
	local wh = width_half or 0.55

	local t = math.sqrt((2 * h) / g)
	local v0 = d / t
	local rad = math.rad(angle_deg)
	local dx = math.cos(rad)
	local dz = math.sin(rad)
	local px = -dz
	local pz = dx

	-- Spawn slightly forward of the falling water sheet so spray isn't hidden inside water_flowing
	local spawn_cx = pos.x + dx * 0.45
	local spawn_cz = pos.z + dz * 0.45

	local minpos = {
		x = spawn_cx - math.abs(px) * wh - 0.15,
		y = pos.y + 0.55,
		z = spawn_cz - math.abs(pz) * wh - 0.15,
	}
	local maxpos = {
		x = spawn_cx + math.abs(px) * wh + 0.15,
		y = pos.y + 0.95,
		z = spawn_cz + math.abs(pz) * wh + 0.15,
	}
	local minvel = { x = dx * v0 * 0.88, y = -0.3, z = dz * v0 * 0.88 }
	local maxvel = { x = dx * v0 * 1.12, y =  0.2, z = dz * v0 * 1.12 }
	local minacc = { x = -math.abs(px) * sp * 0.5, y = -g * 1.05, z = -math.abs(pz) * sp * 0.5 }
	local maxacc = { x =  math.abs(px) * sp * 0.5, y = -g * 0.95, z =  math.abs(pz) * sp * 0.5 }
	local amount = math.min(1000, math.max(400, math.floor(h * 24)))

	return {
		minpos = minpos,
		maxpos = maxpos,
		minvel = minvel,
		maxvel = maxvel,
		minacc = minacc,
		maxacc = maxacc,
		minexptime = t * 0.94,
		maxexptime = t * 1.08,
		amount = amount,
	}
end

local water_def = compat.water_source and core.registered_nodes[compat.water_source]
local rwater_def = (river_src_name and core.registered_nodes[river_src_name]) or water_def
local water_sounds = compat.sound_water()
local water_drowning = (water_def and water_def.drowning) or 1
local water_viscosity = (water_def and water_def.liquid_viscosity) or 1
local water_post_color = (water_def and water_def.post_effect_color) or { a = 103, r = 30, g = 60, b = 95 }
local rwater_post_color = (rwater_def and rwater_def.post_effect_color) or { a = 103, r = 30, g = 76, b = 90 }

--
-- Natural Waterfall Node (Invisible, water-like, collectible with bucket)
--

compat.register_node("falls:waterfall_natural", {
	description = S("Natural Waterfall"),
	drawtype = "airlike",
	paramtype = "light",
	sunlight_propagates = true,
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	drowning = water_drowning,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:waterfall_natural",
	liquid_alternative_source = "falls:waterfall_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = water_viscosity,
	post_effect_color = water_post_color,
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = water_sounds,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
		falls._last_spawn[core.hash_node_position(pos)] = nil
	end,
}, function(pos)
	falls.start_spawner_from_meta(pos, "water_white.png", 750, 2.0, 2.5, 1.3, 2.5)
	falls.refresh_linked_spawner(pos, "linked_basin")
	return true
end)

--
-- Non-Flowing Lip Water Nodes (Prevents rim water from flooding down stepped hillsides)
--

core.register_node("falls:lip_water_natural", {
	description = S("Natural Waterfall Lip Water"),
	drawtype = "liquid",
	waving = water_def and water_def.waving or 3,
	tiles = water_def and water_def.tiles or { "default_water.png" },
	special_tiles = water_def and water_def.special_tiles or nil,
	use_texture_alpha = water_def and water_def.use_texture_alpha or "blend",
	paramtype = "light",
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	drowning = water_drowning,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:lip_water_natural",
	liquid_alternative_source = "falls:lip_water_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = water_viscosity,
	post_effect_color = water_post_color,
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = water_sounds,
})

core.register_node("falls:river_lip_water_natural", {
	description = S("Natural River Waterfall Lip Water"),
	drawtype = "liquid",
	waving = rwater_def and rwater_def.waving or 3,
	tiles = rwater_def and rwater_def.tiles or { "default_river_water.png" },
	special_tiles = rwater_def and rwater_def.special_tiles or nil,
	use_texture_alpha = rwater_def and rwater_def.use_texture_alpha or "blend",
	paramtype = "light",
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	drowning = water_drowning,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:river_lip_water_natural",
	liquid_alternative_source = "falls:river_lip_water_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = water_viscosity,
	post_effect_color = rwater_post_color,
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = water_sounds,
})

--
-- Natural Waterfall Basin Node (Looks like water_source, splashes upward)
--

compat.register_node("falls:basin_natural", {
	description = S("Natural Waterfall Basin"),
	drawtype = "liquid",
	waving = water_def and water_def.waving or 3,
	tiles = water_def and water_def.tiles or { "default_water.png" },
	special_tiles = water_def and water_def.special_tiles or nil,
	use_texture_alpha = water_def and water_def.use_texture_alpha or "blend",
	paramtype = "light",
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	drowning = water_drowning,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:basin_natural",
	liquid_alternative_source = "falls:basin_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = water_viscosity,
	post_effect_color = water_post_color,
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = water_sounds,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
		falls._last_spawn[core.hash_node_position(pos)] = nil
	end,
}, function(pos)
	falls.start_spawner_from_meta(pos, "water_white.png", 600, 1.0, 1.8, 1.0, 2.0)
	falls.refresh_linked_spawner(pos, "linked_wf")
	return true
end)

--
-- Natural River Basin Node (For Valleys/river_water_source waterfall landings)
--

compat.register_node("falls:river_basin_natural", {
	description = S("Natural River Basin"),
	drawtype = "liquid",
	waving = rwater_def and rwater_def.waving or 3,
	tiles = rwater_def and rwater_def.tiles or { "default_river_water.png" },
	special_tiles = rwater_def and rwater_def.special_tiles or nil,
	use_texture_alpha = rwater_def and rwater_def.use_texture_alpha or "blend",
	paramtype = "light",
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	drowning = water_drowning,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:river_basin_natural",
	liquid_alternative_source = "falls:river_basin_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = water_viscosity,
	post_effect_color = rwater_post_color,
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = water_sounds,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
		falls._last_spawn[core.hash_node_position(pos)] = nil
	end,
}, function(pos)
	falls.start_spawner_from_meta(pos, "water_white.png", 260, 0.7, 1.2, 0.7, 1.4)
	falls.refresh_linked_spawner(pos, "linked_wf")
	return true
end)

--
-- Natural River Rapid Emitter (Airlike, sits above angled/sloped river_water_flowing)
--

compat.register_node("falls:river_rapid_natural", {
	description = S("Natural River Rapid"),
	drawtype = "airlike",
	paramtype = "light",
	sunlight_propagates = true,
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	drop = "",
	groups = { not_in_creative_inventory = 1 },

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
		falls._last_spawn[core.hash_node_position(pos)] = nil
	end,
}, function(pos)
	local ok = validate_or_cleanup_rapid(pos)
	if ok == false then
		return false
	end
	if ok == true then
		falls.start_spawner_from_meta(pos, "water_white.png", 75, 0.35, 0.65, 0.4, 0.85)
	end
	return true
end)

--
-- Bucket Integration (MTG `bucket` & MineClone `mcl_buckets`)
--

local natural_liquid_nodes = {
	"falls:waterfall_natural",
	"falls:lip_water_natural",
	"falls:river_lip_water_natural",
	"falls:basin_natural",
	"falls:river_basin_natural",
}

if core.get_modpath("bucket") and rawget(_G, "bucket") and bucket.liquids then
	for _, nodename in ipairs(natural_liquid_nodes) do
		bucket.liquids[nodename] = {
			source = nodename,
			flowing = nodename,
			itemname = "falls:bucket_turbulent",
			force_renew = false,
		}
	end
end

if core.get_modpath("mcl_buckets") and rawget(_G, "mcl_buckets") and mcl_buckets.liquids then
	for _, nodename in ipairs(natural_liquid_nodes) do
		mcl_buckets.liquids[nodename] = {
			source = nodename,
			flowing = nodename,
			itemname = "falls:bucket_turbulent",
			force_renew = false,
		}
	end
end

--
-- LBMs & ABM to Spawn/Restart Natural Waterfalls, Basins & Rapids
--

core.register_lbm({
	name = "falls:trigger_natural_waterfalls",
	nodenames = { "falls:waterfall_natural" },
	run_at_every_load = true,
	action = function(pos)
		falls.start_spawner_from_meta(pos, "water_white.png", 750, 2.0, 2.5, 1.3, 2.5)
		falls.refresh_linked_spawner(pos, "linked_basin")
		compat.start_node_timer(pos, TIMER_INTERVAL)
	end,
})

core.register_lbm({
	name = "falls:trigger_natural_basins",
	nodenames = { "falls:basin_natural", "falls:river_basin_natural" },
	run_at_every_load = true,
	action = function(pos, node)
		local is_river = (node.name == "falls:river_basin_natural")
		local def_amt = is_river and 260 or 600
		local min_s = is_river and 0.7 or 1.0
		local max_s = is_river and 1.4 or 2.0
		falls.start_spawner_from_meta(pos, "water_white.png", def_amt, 0.8, 1.8, min_s, max_s)
		falls.refresh_linked_spawner(pos, "linked_wf")
		compat.start_node_timer(pos, TIMER_INTERVAL)
	end,
})

core.register_lbm({
	name = "falls:trigger_river_rapids",
	nodenames = { "falls:river_rapid_natural" },
	run_at_every_load = true,
	action = function(pos)
		local ok = validate_or_cleanup_rapid(pos)
		if ok == false then
			return
		end
		if ok == true then
			falls.start_spawner_from_meta(pos, "water_white.png", 75, 0.35, 0.65, 0.4, 0.85)
		end
		compat.start_node_timer(pos, TIMER_INTERVAL)
	end,
})

if river_flow_name and core.registered_nodes[river_flow_name] then
	core.register_lbm({
		name = "falls:spawn_river_rapids",
		nodenames = { river_flow_name },
		run_at_every_load = true,
		action = function(pos, node)
			try_place_river_rapid(pos, node)
		end,
	})

	core.register_abm({
		label = "Spawn river rapid emitters on newly-flowed river water",
		nodenames = { river_flow_name },
		neighbors = { "air" },
		interval = 4,
		chance = 1,
		catch_up = false,
		action = function(pos, node)
			try_place_river_rapid(pos, node)
		end,
	})
end