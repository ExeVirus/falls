local S = core.get_translator(core.get_current_modname())

falls = rawget(_G, "falls") or {}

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
		amount = amount,
		time = 10,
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
	return true
end

--
-- Optional: Numeric Formspec Helper for Player-Placed Waterfall Blocks
--

function falls.waterfall_numeric_formspec(angle, height, distance, spread)
	return "size[5.5,5]" ..
		default.gui_bg ..
		default.gui_bg_img ..
		default.gui_slots ..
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
	local amount = math.min(700, math.max(400, math.floor(h * 30)))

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

--
-- Natural Waterfall Node (Invisible, water-like, collectible with bucket)
--

core.register_node("falls:waterfall_natural", {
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
	drowning = 1,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:waterfall_natural",
	liquid_alternative_source = "falls:waterfall_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = 1,
	post_effect_color = { a = 103, r = 30, g = 60, b = 95 },
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = default.node_sound_water_defaults(),

	on_timer = function(pos)
		falls.start_spawner_from_meta(pos, "water_white.png", 750, 2.0, 2.5, 1.3, 2.5)
		return true
	end,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
	end,
})

--
-- Natural Waterfall Basin Node (Looks like water_source, splashes upward)
--

local water_def = core.registered_nodes["default:water_source"]
core.register_node("falls:basin_natural", {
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
	drowning = 1,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:basin_natural",
	liquid_alternative_source = "falls:basin_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = 1,
	post_effect_color = { a = 103, r = 30, g = 60, b = 90 },
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = default.node_sound_water_defaults(),

	on_timer = function(pos)
		falls.start_spawner_from_meta(pos, "water_white.png", 600, 1.0, 1.8, 1.0, 2.0)
		return true
	end,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
	end,
})

--
-- Natural River Basin Node (For Valleys river_water_source cascades & rapids)
--

local rwater_def = core.registered_nodes["default:river_water_source"] or water_def
core.register_node("falls:river_basin_natural", {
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
	drowning = 1,
	liquidtype = "source",
	liquid_alternative_flowing = "falls:river_basin_natural",
	liquid_alternative_source = "falls:river_basin_natural",
	liquid_renewable = false,
	liquid_range = 0,
	liquid_viscosity = 1,
	post_effect_color = { a = 103, r = 30, g = 76, b = 90 },
	groups = { water = 3, liquid = 3, cools_lava = 1, not_in_creative_inventory = 1 },
	sounds = default.node_sound_water_defaults(),

	on_timer = function(pos)
		falls.start_spawner_from_meta(pos, "water_white.png", 260, 0.7, 1.2, 0.7, 1.4)
		return true
	end,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		local id = meta:get_int("spawner")
		if id and id > 0 then
			core.delete_particlespawner(id)
		end
	end,
})

--
-- Bucket Integration (Collecting any natural waterfall/basin yields Turbulent Water)
--

if core.get_modpath("bucket") and bucket and bucket.liquids then
	for _, nodename in ipairs({
		"falls:waterfall_natural",
		"falls:basin_natural",
		"falls:river_basin_natural",
	}) do
		bucket.liquids[nodename] = {
			source = nodename,
			flowing = nodename,
			itemname = "falls:bucket_turbulent",
			force_renew = false,
		}
	end
end

--
-- LBMs to Restart Natural Waterfalls & Basins on Chunk Load
--

core.register_lbm({
	name = "falls:trigger_natural_waterfalls",
	nodenames = { "falls:waterfall_natural" },
	run_at_every_load = true,
	action = function(pos)
		falls.start_spawner_from_meta(pos, "water_white.png", 750, 2.0, 2.5, 1.3, 2.5)
		core.get_node_timer(pos):start(10.0)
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
		core.get_node_timer(pos):start(10.0)
	end,
})