local S = core.get_translator(core.get_current_modname())
local compat = falls.compat
local has_mcl_formspec = rawget(_G, "mcl_formspec") ~= nil

--
-- Helper Functions (Timers & Formspecs)
--

local function waterfall_timer(pos)
	local meta = core.get_meta(pos)
	local id   = core.add_particlespawner({
		amount     = 325,
		time       = 10,
		minpos     = core.deserialize(meta:get_string("minpos")),
		maxpos     = core.deserialize(meta:get_string("maxpos")),
		minvel     = core.deserialize(meta:get_string("minvel")),
		maxvel     = core.deserialize(meta:get_string("maxvel")),
		minacc     = core.deserialize(meta:get_string("minacc")),
		maxacc     = core.deserialize(meta:get_string("maxacc")),
		minexptime = 3,
		maxexptime = 3,
		minsize    = 0.5,
		maxsize    = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical   = false,
		texture    = "water_white.png",
	})
	meta:set_int("spawner", id)
	return 1
end

local function waterfall_formspec(direction, height, distance, spread)
	local formspec =
		"size[5.5,5]" ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"label[1,0.5;Direction]" ..
		"dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;" .. direction .. "]" ..
		"label[1,2.5;Height]" ..
		"dropdown[1,3;1.5,1;height;short,mid,tall...;" .. height .. "]" ..
		"label[3,0.5;Distance]" ..
		"dropdown[3,1;1.5,1;distance;short,mid,far;" .. distance .. "]" ..
		"label[3,2.5;Spread]" ..
		"dropdown[3,3;1.5,1;spread;narrow,normal,wide...;" .. spread .. "]" ..
		"button_exit[2,4;2,1;update;Update]"
	return formspec
end

local function basin_timer(pos)
	local meta = core.get_meta(pos)
	local id = core.add_particlespawner({
		amount = 400,
		time   = 10,
		minpos = core.deserialize(meta:get_string("minpos")),
		maxpos = core.deserialize(meta:get_string("maxpos")),
		minvel = core.deserialize(meta:get_string("minvel")),
		maxvel = core.deserialize(meta:get_string("maxvel")),
		minacc = core.deserialize(meta:get_string("minacc")),
		maxacc = core.deserialize(meta:get_string("maxacc")),
		minexptime = 1,
		maxexptime = 2,
		minsize = 0.5,
		maxsize = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical = false,
		texture  = "water_blue.png",
	})
	meta:set_int("spawner", id)
	return 1
end

local function basin_formspec(direction, height, distance, spread)
	local formspec =
		"size[5.5,5]" ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"label[1,0.5;Direction]" ..
		"dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;" .. direction .. "]" ..
		"label[1,2.5;Height]" ..
		"dropdown[1,3;1.5,1;height;short,mid,tall...;" .. height .. "]" ..
		"label[3,0.5;Distance]" ..
		"dropdown[3,1;1.5,1;distance;short,mid,far;" .. distance .. "]" ..
		"label[3,2.5;Spread]" ..
		"dropdown[3,3;1.5,1;spread;narrow,normal,wide...;" .. spread .. "]" ..
		"button_exit[2,4;2,1;update;Update]"
	return formspec
end

local function fountain_timer(pos)
	local id = core.add_particlespawner({
		amount  = 400,
		time    = 10,
		minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
		maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
		minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
		minacc  = {x = -1, y = -7, z = -1}, maxacc = {x = 1, y = -7, z = 1},
		minexptime = 1,
		maxexptime = 2,
		minsize = 0.5,
		maxsize = 1,
		collisiondetection = false,
		collision_removal = false,
		vertical = false,
		texture = "water_blue.png",
	})
	local meta = core.get_meta(pos)
	meta:set_int("spawner", id)
	return 1
end

local function lavafall_timer(pos)
	local meta = core.get_meta(pos)
	local id   = core.add_particlespawner({
		amount     = 325,
		time       = 10,
		minpos     = core.deserialize(meta:get_string("minpos")),
		maxpos     = core.deserialize(meta:get_string("maxpos")),
		minvel     = core.deserialize(meta:get_string("minvel")),
		maxvel     = core.deserialize(meta:get_string("maxvel")),
		minacc     = core.deserialize(meta:get_string("minacc")),
		maxacc     = core.deserialize(meta:get_string("maxacc")),
		minexptime = 3,
		maxexptime = 3,
		minsize    = 0.5,
		maxsize    = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical   = false,
		texture    = "lava_white.png",
	})
	meta:set_int("spawner", id)
	return 1
end

local function lavafall_formspec(direction, height, distance, spread)
	local formspec =
		"size[5.5,5]" ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"label[1,0.5;Direction]" ..
		"dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;" .. direction .. "]" ..
		"label[1,2.5;Height]" ..
		"dropdown[1,3;1.5,1;height;short,mid,tall...;" .. height .. "]" ..
		"label[3,0.5;Distance]" ..
		"dropdown[3,1;1.5,1;distance;short,mid,far;" .. distance .. "]" ..
		"label[3,2.5;Spread]" ..
		"dropdown[3,3;1.5,1;spread;narrow,normal,wide...;" .. spread .. "]" ..
		"button_exit[2,4;2,1;update;Update]"
	return formspec
end

local function lava_basin_timer(pos)
	local meta = core.get_meta(pos)
	local id = core.add_particlespawner({
		amount = 400,
		time   = 10,
		minpos = core.deserialize(meta:get_string("minpos")),
		maxpos = core.deserialize(meta:get_string("maxpos")),
		minvel = core.deserialize(meta:get_string("minvel")),
		maxvel = core.deserialize(meta:get_string("maxvel")),
		minacc = core.deserialize(meta:get_string("minacc")),
		maxacc = core.deserialize(meta:get_string("maxacc")),
		minexptime = 1,
		maxexptime = 2,
		minsize = 0.5,
		maxsize = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical = false,
		texture  = "lava_blue.png",
	})
	meta:set_int("spawner", id)
	return 1
end

local function lava_basin_formspec(direction, height, distance, spread)
	local formspec =
		"size[5.5,5]" ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"label[1,0.5;Direction]" ..
		"dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;" .. direction .. "]" ..
		"label[1,2.5;Height]" ..
		"dropdown[1,3;1.5,1;height;short,mid,tall...;" .. height .. "]" ..
		"label[3,0.5;Distance]" ..
		"dropdown[3,1;1.5,1;distance;short,mid,far;" .. distance .. "]" ..
		"label[3,2.5;Spread]" ..
		"dropdown[3,3;1.5,1;spread;narrow,normal,wide...;" .. spread .. "]" ..
		"button_exit[2,4;2,1;update;Update]"
	return formspec
end

local function lava_fountain_timer(pos)
	local id = core.add_particlespawner({
		amount  = 400,
		time    = 10,
		minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
		maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
		minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
		minacc  = {x = -1, y = -7, z = -1}, maxacc = {x = 1, y = -7, z = 1},
		minexptime = 1,
		maxexptime = 2,
		minsize = 0.5,
		maxsize = 1,
		collisiondetection = false,
		collision_removal = false,
		vertical = false,
		texture = "lava_blue.png",
	})
	local meta = core.get_meta(pos)
	meta:set_int("spawner", id)
	return 1
end

-- Shared handlers for configurable fall & basin nodes
local function make_fall_on_receive_fields(texture, formspec_fn)
	return function(pos, formname, fields, player)
		if not player or core.is_protected(pos, player:get_player_name()) then
			return
		end
		local meta = core.get_meta(pos)
		if fields.update then
			local dir_deg = tonumber(fields.direction) or 0
			local spread, spread_pos, minfall, maxfall, distance
			local ht, spd
			if fields.spread == "narrow" then
				spread     = 0.1
				spread_pos = 0.2
				spd        = 1
			elseif fields.spread == "normal" then
				spread     = 0.2
				spread_pos = 0.4
				spd        = 2
			else
				spread     = 1
				spread_pos = 0.5
				spd        = 3
			end

			if fields.height == "short" then
				minfall = -2.1
				maxfall = -3
				ht      = 1
			elseif fields.height == "mid" then
				minfall = -4.3
				maxfall = -6
				ht      = 2
			else
				minfall = -4.3
				maxfall = -6
				ht      = 3
			end

			if fields.distance == "short" then
				distance = 1
			elseif fields.distance == "mid" then
				distance = 2
			else
				distance = 3
			end

			meta:set_string("minpos", core.serialize({x = pos.x - spread_pos, y = pos.y + 0.5, z = pos.z - spread_pos}))
			meta:set_string("maxpos", core.serialize({x = pos.x + spread_pos, y = pos.y + 0.5, z = pos.z + spread_pos}))
			meta:set_string("minvel", core.serialize({
				x = math.cos(math.rad(dir_deg)) * distance,
				y = 0,
				z = math.sin(math.rad(dir_deg)) * distance
			}))
			meta:set_string("maxvel", core.serialize({
				x = math.cos(math.rad(dir_deg)) * 2 * distance,
				y = 0,
				z = math.sin(math.rad(dir_deg)) * 2 * distance
			}))
			meta:set_string("minacc", core.serialize({
				x = -math.cos(math.rad(dir_deg)) * distance + math.sin(dir_deg) * -spread,
				y = minfall,
				z = -math.sin(math.rad(dir_deg)) * distance + math.cos(dir_deg) * spread
			}))
			meta:set_string("maxacc", core.serialize({
				x = -math.cos(math.rad(dir_deg)) * distance * 1.5 + math.sin(dir_deg) * spread,
				y = maxfall,
				z = -math.sin(math.rad(dir_deg)) * distance * 1.5 + math.cos(dir_deg) * -spread
			}))
			core.delete_particlespawner(meta:get_int("spawner"))
			local id = core.add_particlespawner({
				amount  = 325,
				time    = 10,
				minpos  = core.deserialize(meta:get_string("minpos")),
				maxpos  = core.deserialize(meta:get_string("maxpos")),
				minvel  = core.deserialize(meta:get_string("minvel")),
				maxvel  = core.deserialize(meta:get_string("maxvel")),
				minacc  = core.deserialize(meta:get_string("minacc")),
				maxacc  = core.deserialize(meta:get_string("maxacc")),
				minexptime = 1,
				maxexptime = 2,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal = false,
				vertical = false,
				texture = texture,
			})
			meta:set_int("spawner", id)
			compat.start_node_timer(pos, 10.0)
			meta:set_string("formspec", formspec_fn((dir_deg + 45) / 45, ht, distance, spd))
		end
	end
end

local function make_basin_on_receive_fields(texture, formspec_fn)
	return function(pos, formname, fields, player)
		if not player or core.is_protected(pos, player:get_player_name()) then
			return
		end
		local meta = core.get_meta(pos)
		if fields.update then
			local dir_deg = tonumber(fields.direction) or 0
			local spread, spread_pos, minheight, maxheight, fallback, distance
			local ht, spd
			if fields.spread == "narrow" then
				spread     = 0.5
				spread_pos = 0.1
				spd        = 1
			elseif fields.spread == "normal" then
				spread     = 1
				spread_pos = 0.2
				spd        = 2
			else
				spread     = 1.2
				spread_pos = 0.4
				spd        = 3
			end

			if fields.height == "short" then
				minheight = 2.5
				maxheight = 3
				fallback  = -5
				ht        = 1
			elseif fields.height == "mid" then
				minheight = 5
				maxheight = 6
				fallback  = -7
				ht        = 2
			else
				minheight = 8
				maxheight = 10
				fallback  = -9
				ht        = 3
			end

			if fields.distance == "short" then
				distance = 1
			elseif fields.distance == "mid" then
				distance = 2
			else
				distance = 3
			end

			meta:set_string("minpos", core.serialize({x = pos.x - spread_pos, y = pos.y + 0.5, z = pos.z - spread_pos}))
			meta:set_string("maxpos", core.serialize({x = pos.x + spread_pos, y = pos.y + 0.5, z = pos.z + spread_pos}))
			meta:set_string("minvel", core.serialize({x = 0, y = minheight, z = 0}))
			meta:set_string("maxvel", core.serialize({x = 0, y = maxheight, z = 0}))
			meta:set_string("minacc", core.serialize({
				x = math.sin(math.rad(dir_deg)) * distance + math.cos(dir_deg) * -spread,
				y = fallback,
				z = math.cos(math.rad(dir_deg)) * distance + math.sin(dir_deg) * spread
			}))
			meta:set_string("maxacc", core.serialize({
				x = math.sin(math.rad(dir_deg)) * distance + math.cos(dir_deg) * spread,
				y = fallback,
				z = math.cos(math.rad(dir_deg)) * distance + math.sin(dir_deg) * -spread
			}))
			core.delete_particlespawner(meta:get_int("spawner"))
			local id = core.add_particlespawner({
				amount  = 400,
				time    = 10,
				minpos  = core.deserialize(meta:get_string("minpos")),
				maxpos  = core.deserialize(meta:get_string("maxpos")),
				minvel  = core.deserialize(meta:get_string("minvel")),
				maxvel  = core.deserialize(meta:get_string("maxvel")),
				minacc  = core.deserialize(meta:get_string("minacc")),
				maxacc  = core.deserialize(meta:get_string("maxacc")),
				minexptime = 1,
				maxexptime = 2,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal  = false,
				vertical = false,
				texture  = texture,
			})
			meta:set_int("spawner", id)
			compat.start_node_timer(pos, 10.0)
			meta:set_string("formspec", formspec_fn((dir_deg + 45) / 45, ht, distance, spd))
		end
	end
end

--
-- Craftitems (Turbulent Buckets)
--

core.register_craftitem("falls:bucket_turbulent", {
	description     = S("Turbulent Water Bucket"),
	inventory_image = "bucket_turbulent.png",
	stack_max       = compat.stack_max,
})

core.register_craftitem("falls:lava_turbulent", {
	description     = S("Turbulent Lava Bucket"),
	inventory_image = "lava_turbulent.png",
	stack_max       = compat.stack_max,
})

--
-- Nodes
--

compat.register_node("falls:waterfall_block_inv", compat.with_mcl_hardness({
	drawtype        = "airlike",
	description     = S("Invisible Waterfall Block"),
	paramtype       = "light",
	inventory_image = "waterfall_block_inv.png",
	walkable        = false,
	groups          = compat.fragile_groups(),
	sounds          = compat.sound_water(),

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4}))
		meta:set_string("minvel", core.serialize({x = 1, y = 0, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 2, y = 0, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -4.3, z = 0}))
		meta:set_string("maxacc", core.serialize({x = -1, y = -6, z = 0}))

		meta:set_string("formspec", waterfall_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount     = 325,
			time       = 10,
			minpos     = {x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4},
			maxpos     = {x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4},
			minvel     = {x = 1, y = 0, z = 0}, maxvel = {x = 2, y = 0, z = 0},
			minacc     = {x = -1, y = -4.3, z = 0}, maxacc = {x = -1, y = -6, z = 0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical   = false,
			texture    = "water_white.png",
		})

		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_fall_on_receive_fields("water_white.png", waterfall_formspec),
}, 0.3, 0.3), waterfall_timer)

compat.register_node("falls:waterfall_block", compat.with_mcl_hardness({
	drawtype    = "glasslike",
	description = S("Waterfall Block"),
	tiles       = {"waterfall_block.png"},
	alpha       = 160,
	paramtype   = "light",
	walkable    = false,
	drowning    = 1,
	climbable   = true,
	groups      = compat.fragile_groups(),
	sounds      = compat.sound_water(),
	post_effect_color = {a = 103, r = 30, g = 60, b = 95},

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4}))
		meta:set_string("minvel", core.serialize({x = 1, y = 0, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 2, y = 0, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -4.3, z = 0}))
		meta:set_string("maxacc", core.serialize({x = -1, y = -6, z = 0}))

		meta:set_string("formspec", waterfall_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount     = 325,
			time       = 10,
			minpos     = {x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4},
			maxpos     = {x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4},
			minvel     = {x = 1, y = 0, z = 0}, maxvel = {x = 2, y = 0, z = 0},
			minacc     = {x = -1, y = -4.3, z = 0}, maxacc = {x = -1, y = -6, z = 0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical   = false,
			texture    = "water_white.png",
		})

		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_fall_on_receive_fields("water_white.png", waterfall_formspec),
}, 0.3, 0.3), waterfall_timer)

compat.register_node("falls:basin", compat.with_mcl_hardness({
	drawtype    = "glasslike",
	description = S("Waterfall Basin"),
	tiles       = {"waterfall_basin.png"},
	walkable    = false,
	paramtype   = "light",
	climbable   = true,
	groups      = compat.fragile_groups(),
	drowning    = 1,
	alpha       = 160,
	sounds      = compat.sound_water(),
	post_effect_color = {a = 103, r = 30, g = 60, b = 95},

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2}))
		meta:set_string("minvel", core.serialize({x = 0, y = 5, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 0, y = 6, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -7, z = 1}))
		meta:set_string("maxacc", core.serialize({x = 1, y = -7, z = 1}))

		meta:set_string("formspec", basin_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2},
			maxpos  = {x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2},
			minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = 1}, maxacc = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "water_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_basin_on_receive_fields("water_blue.png", basin_formspec),
}, 0.3, 0.3), basin_timer)

compat.register_node("falls:basin_inv", compat.with_mcl_hardness({
	drawtype        = "airlike",
	description     = S("Invisible Waterfall Basin"),
	inventory_image = "waterfall_basin.png",
	paramtype       = "light",
	walkable        = false,
	groups          = compat.fragile_groups(),
	sounds          = compat.sound_water(),

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2}))
		meta:set_string("minvel", core.serialize({x = 0, y = 5, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 0, y = 6, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -7, z = 1}))
		meta:set_string("maxacc", core.serialize({x = 1, y = -7, z = 1}))

		meta:set_string("formspec", basin_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2},
			maxpos  = {x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2},
			minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = 1}, maxacc = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "water_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_basin_on_receive_fields("water_blue.png", basin_formspec),
}, 0.3, 0.3), basin_timer)

compat.register_node("falls:fountain", compat.with_mcl_hardness({
	description       = S("Fountain"),
	drawtype          = "plantlike",
	tiles             = {"fountain.png"},
	inventory_image   = "fountain_inventory.png",
	groups            = compat.fragile_groups(),
	sounds            = compat.sound_stone(),
	use_texture_alpha = true,
	paramtype         = "light",

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
			maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
			minvel  = {x = 0, y = 5, z = 0},
			maxvel  = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = -1},
			maxacc  = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal = false,
			vertical = false,
			texture = "water_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,
}, 0.5, 0.5), fountain_timer)

compat.register_node("falls:lavafall_block", compat.with_mcl_hardness({
	drawtype    = "glasslike",
	description = S("Lavafall Block"),
	tiles       = {"lavafall_block.png"},
	alpha       = 160,
	paramtype   = "light",
	light_source = 10,
	walkable    = false,
	drowning    = 1,
	climbable   = true,
	groups      = compat.fragile_groups(),
	sounds      = compat.sound_water(),
	post_effect_color = {a = 103, r = 180, g = 60, b = 15},

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4}))
		meta:set_string("minvel", core.serialize({x = 1, y = 0, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 2, y = 0, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -4.3, z = 0}))
		meta:set_string("maxacc", core.serialize({x = -1, y = -6, z = 0}))

		meta:set_string("formspec", lavafall_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount     = 325,
			time       = 10,
			minpos     = {x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4},
			maxpos     = {x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4},
			minvel     = {x = 1, y = 0, z = 0}, maxvel = {x = 2, y = 0, z = 0},
			minacc     = {x = -1, y = -4.3, z = 0}, maxacc = {x = -1, y = -6, z = 0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical   = false,
			texture    = "lava_white.png",
		})

		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_fall_on_receive_fields("lava_white.png", lavafall_formspec),
}, 0.3, 0.3), lavafall_timer)

compat.register_node("falls:lavafall_block_inv", compat.with_mcl_hardness({
	drawtype        = "airlike",
	description     = S("Invisible Lavafall Block"),
	inventory_image = "lavafall_block.png",
	paramtype       = "light",
	light_source    = 10,
	walkable        = false,
	groups          = compat.fragile_groups(),
	sounds          = compat.sound_water(),

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4}))
		meta:set_string("minvel", core.serialize({x = 1, y = 0, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 2, y = 0, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -4.3, z = 0}))
		meta:set_string("maxacc", core.serialize({x = -1, y = -6, z = 0}))

		meta:set_string("formspec", lavafall_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount     = 325,
			time       = 10,
			minpos     = {x = pos.x - 0.4, y = pos.y + 0.5, z = pos.z - 0.4},
			maxpos     = {x = pos.x + 0.4, y = pos.y + 0.5, z = pos.z + 0.4},
			minvel     = {x = 1, y = 0, z = 0}, maxvel = {x = 2, y = 0, z = 0},
			minacc     = {x = -1, y = -4.3, z = 0}, maxacc = {x = -1, y = -6, z = 0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical   = false,
			texture    = "lava_white.png",
		})

		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_fall_on_receive_fields("lava_white.png", lavafall_formspec),
}, 0.3, 0.3), lavafall_timer)

compat.register_node("falls:lava_basin", compat.with_mcl_hardness({
	drawtype    = "glasslike",
	description = S("Lavafall Basin"),
	tiles       = {"lavafall_basin.png"},
	walkable    = false,
	paramtype   = "light",
	light_source = 10,
	climbable   = true,
	groups      = compat.fragile_groups(),
	drowning    = 1,
	alpha       = 160,
	sounds      = compat.sound_water(),
	post_effect_color = {a = 103, r = 180, g = 60, b = 15},

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2}))
		meta:set_string("minvel", core.serialize({x = 0, y = 5, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 0, y = 6, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -7, z = 1}))
		meta:set_string("maxacc", core.serialize({x = 1, y = -7, z = 1}))

		meta:set_string("formspec", lava_basin_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2},
			maxpos  = {x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2},
			minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = 1}, maxacc = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "lava_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_basin_on_receive_fields("lava_blue.png", lava_basin_formspec),
}, 0.3, 0.3), lava_basin_timer)

compat.register_node("falls:lava_basin_inv", compat.with_mcl_hardness({
	drawtype        = "airlike",
	description     = S("Invisible Lavafall Basin"),
	inventory_image = "lavafall_basin.png",
	paramtype       = "light",
	light_source    = 10,
	walkable        = false,
	groups          = compat.fragile_groups(),
	sounds          = compat.sound_water(),

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("minpos", core.serialize({x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2}))
		meta:set_string("maxpos", core.serialize({x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2}))
		meta:set_string("minvel", core.serialize({x = 0, y = 5, z = 0}))
		meta:set_string("maxvel", core.serialize({x = 0, y = 6, z = 0}))
		meta:set_string("minacc", core.serialize({x = -1, y = -7, z = 1}))
		meta:set_string("maxacc", core.serialize({x = 1, y = -7, z = 1}))

		meta:set_string("formspec", lava_basin_formspec(1, 2, 1, 2))

		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.2, y = pos.y + 0.5, z = pos.z - 0.2},
			maxpos  = {x = pos.x + 0.2, y = pos.y + 0.5, z = pos.z + 0.2},
			minvel  = {x = 0, y = 5, z = 0}, maxvel = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = 1}, maxacc = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "lava_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,

	on_receive_fields = make_basin_on_receive_fields("lava_blue.png", lava_basin_formspec),
}, 0.3, 0.3), lava_basin_timer)

compat.register_node("falls:lava_fountain", compat.with_mcl_hardness({
	description       = S("Lava Fountain"),
	drawtype          = "plantlike",
	tiles             = {"lava_fountain.png"},
	inventory_image   = "lava_fountain_inventory.png",
	groups            = compat.fragile_groups(),
	sounds            = compat.sound_stone(),
	use_texture_alpha = true,
	paramtype         = "light",
	light_source      = 10,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int("spawner"))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
			maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
			minvel  = {x = 0, y = 5, z = 0},
			maxvel  = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = -1},
			maxacc  = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal = false,
			vertical = false,
			texture = "lava_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,
}, 0.5, 0.5), lava_fountain_timer)

--
-- Whirlpool Machine Nodes (Unified across MTG, MineClone, and NodeCore)
--

local fuel_hint_tex = "mese_fragment_transparent.png"
if compat.is_mcl or (core.get_modpath("quartz") and core.get_modpath("moreores") and core.get_modpath("titanium")) then
	fuel_hint_tex = "quartz_crystal_transparent.png"
end

local function whirlpool_player_inv_fs()
	if compat.is_mcl then
		local slot_bg = has_mcl_formspec and mcl_formspec.get_itemslot_bg or function() return "" end
		return
			slot_bg(2.75, 0.5, 1, 1) ..
			slot_bg(2.75, 2.5, 1, 1) ..
			slot_bg(5.75, 1.5, 1, 1) ..
			slot_bg(0, 4.5, 9, 1) ..
			slot_bg(0, 5.75, 9, 3) ..
			"list[current_player;main;0,4.5;9,1;]" ..
			"list[current_player;main;0,5.75;9,3;9]"
	elseif compat.is_nc then
		return
			"list[current_player;main;0,4.25;8,1;]"
	else
		return
			"list[current_player;main;0,4.25;8,1;]" ..
			"list[current_player;main;0,5.5;8,3;8]"
	end
end

local function whirlpool_formspec_size()
	if compat.is_mcl then
		return "size[9,9.25]"
	elseif compat.is_nc then
		return "size[8,5.75]"
	else
		return "size[8,9]"
	end
end

local function whirlpool_slot_x_offset()
	return compat.is_mcl and 0.5 or 0
end

local function active_formspec(spin_percent)
	local dx = whirlpool_slot_x_offset()
	return
		whirlpool_formspec_size() ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"image_button[" .. (3.5 + dx) .. ",1;1.5,2;lever_flip.png;lever;]" ..
		"list[current_name;src;" .. (2.25 + dx) .. ",0.5;1,1;]" ..
		"image[" .. (2.25 + dx) .. ",0.5;1,1;bucket_water_transparent.png]" ..
		"image[" .. (2.25 + dx) .. ",1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc^[lowpart:" ..
			math.max(10, 100 - spin_percent) .. ":whirlpool_machine_side_overlay.png]" ..
		"list[current_name;fuel;" .. (2.25 + dx) .. ",2.5;1,1;]" ..
		"image[" .. (2.25 + dx) .. ",2.5;1,1;" .. fuel_hint_tex .. "]" ..
		"list[current_name;dst;" .. (5.25 + dx) .. ",1.5;1,1;]" ..
		whirlpool_player_inv_fs() ..
		"listring[current_name;dst]" ..
		"listring[current_player;main]" ..
		"listring[current_name;src]" ..
		"listring[current_player;main]" ..
		"listring[current_name;fuel]" ..
		"listring[current_player;main]"
end

local function make_inactive_formspec()
	local dx = whirlpool_slot_x_offset()
	return
		whirlpool_formspec_size() ..
		compat.gui_bg ..
		compat.gui_bg_img ..
		compat.gui_slots ..
		"label[" .. (3.75 + dx) .. ",0.6;Initiate]" ..
		"image_button[" .. (3.5 + dx) .. ",1;1.5,2;lever.png;lever;]" ..
		"list[current_name;src;" .. (2.25 + dx) .. ",0.5;1,1;]" ..
		"image[" .. (2.25 + dx) .. ",0.5;1,1;bucket_water_transparent.png]" ..
		"image[" .. (2.25 + dx) .. ",1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc]" ..
		"list[current_name;fuel;" .. (2.25 + dx) .. ",2.5;1,1;]" ..
		"image[" .. (2.25 + dx) .. ",2.5;1,1;" .. fuel_hint_tex .. "]" ..
		"list[current_name;dst;" .. (5.25 + dx) .. ",1.5;1,1;]" ..
		whirlpool_player_inv_fs() ..
		"listring[current_name;dst]" ..
		"listring[current_player;main]" ..
		"listring[current_name;src]" ..
		"listring[current_player;main]" ..
		"listring[current_name;fuel]" ..
		"listring[current_player;main]"
end

local inactive_formspec = make_inactive_formspec()

local function can_dig(pos, player)
	local meta = core.get_meta(pos)
	local inv  = meta:get_inventory()
	return inv:is_empty("fuel") and inv:is_empty("dst") and inv:is_empty("src")
end

local function allow_metadata_inventory_put(pos, listname, index, stack, player)
	if not player or core.is_protected(pos, player:get_player_name()) then
		return 0
	end
	local meta = core.get_meta(pos)
	local inv  = meta:get_inventory()
	local name = stack:get_name()
	if listname == "fuel" then
		if compat.fuel_items_set[name] and inv:is_empty("fuel") then
			return 1
		end
		return 0
	elseif listname == "src" then
		if (compat.water_buckets_set[name] or compat.lava_buckets_set[name]) and inv:is_empty("src") then
			return 1
		end
		return 0
	elseif listname == "dst" then
		return 0
	end
	return 0
end

local function allow_metadata_inventory_move(pos, from_list, from_index, to_list, to_index, count, player)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local stack = inv:get_stack(from_list, from_index)
	return allow_metadata_inventory_put(pos, to_list, to_index, stack, player)
end

local function allow_metadata_inventory_take(pos, listname, index, stack, player)
	if not player or core.is_protected(pos, player:get_player_name()) then
		return 0
	end
	return stack:get_count()
end

local function swap_node(pos, name)
	local node = core.get_node(pos)
	if node.name == name then
		return
	end
	node.name = name
	core.swap_node(pos, node)
end

local function whirlpool_cycle_timer(pos)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local count = meta:get_int("countdown")
	if count > 0 then
		meta:set_string("formspec", active_formspec(count / 10 * 100))
		meta:set_int("countdown", count - 1)
		return true
	else
		meta:set_string("formspec", inactive_formspec)
		swap_node(pos, "falls:whirlpool_machine")
		local set = meta:get_string("whirl_set")
		if set == "water" then
			inv:set_stack("dst", 1, "falls:bucket_turbulent")
		else
			inv:set_stack("dst", 1, "falls:lava_turbulent")
		end
		return false
	end
end

core.register_node("falls:whirlpool_machine", compat.with_mcl_hardness({
	description = S("Whirlpool Machine"),
	tiles = {
		"whirlpool_machine_top.png",
		"whirlpool_machine_top.png",
		"whirlpool_machine_side.png",
		"whirlpool_machine_side.png",
		"whirlpool_machine_back.png",
		"whirlpool_machine_front.png",
	},
	use_texture_alpha = true,
	paramtype2        = "facedir",
	is_ground_content = false,
	groups            = compat.machine_groups(),
	drop              = "falls:whirlpool_machine",
	sounds            = compat.sound_stone(),

	can_dig = can_dig,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string("formspec", inactive_formspec)
		local inv = meta:get_inventory()
		inv:set_size("src",  1)
		inv:set_size("fuel", 1)
		inv:set_size("dst",  1)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if not player or core.is_protected(pos, player:get_player_name()) then
			return
		end
		local meta = core.get_meta(pos)
		local inv  = meta:get_inventory()
		if fields.lever and inv:is_empty("dst") then
			local src_name  = inv:get_stack("src", 1):get_name()
			local fuel_name = inv:get_stack("fuel", 1):get_name()
			if compat.fuel_items_set[fuel_name] then
				local mode = nil
				if compat.water_buckets_set[src_name] then
					mode = "water"
				elseif compat.lava_buckets_set[src_name] then
					mode = "lava"
				end
				if mode then
					meta:set_int("countdown", 10)
					inv:set_stack("src", 1, "")
					inv:set_stack("fuel", 1, "")
					swap_node(pos, "falls:whirlpool_machine_active")
					meta:set_string("formspec", active_formspec(100))
					meta:set_string("whirl_set", mode)
					compat.start_node_timer(pos, 1.0)
				end
			end
		end
	end,

	allow_metadata_inventory_put  = allow_metadata_inventory_put,
	allow_metadata_inventory_move = allow_metadata_inventory_move,
	allow_metadata_inventory_take = allow_metadata_inventory_take,
}, 3.5, 3.5))

compat.register_node("falls:whirlpool_machine_active", compat.with_mcl_hardness({
	description = S("Whirlpool Machine Active"),
	tiles = {
		"whirlpool_machine_top.png",
		"whirlpool_machine_top.png",
		"whirlpool_machine_side.png",
		"whirlpool_machine_side.png",
		{
			image = "whirlpool_machine_back_activated_animated.png",
			animation = {
				type     = "vertical_frames",
				aspect_w = 16,
				aspect_h = 16,
				length   = 1.5,
			},
		},
		{
			image = "whirlpool_machine_front_activated_animated.png",
			animation = {
				type     = "vertical_frames",
				aspect_w = 16,
				aspect_h = 16,
				length   = 1.5,
			},
		},
	},
	use_texture_alpha = true,
	paramtype2        = "facedir",
	light_source      = 8,
	groups            = compat.machine_groups({ not_in_creative_inventory = 1 }),
	is_ground_content = false,
	drop              = "falls:whirlpool_machine",
	sounds            = compat.sound_stone(),

	allow_metadata_inventory_put  = function() return 0 end,
	allow_metadata_inventory_move = function() return 0 end,
	allow_metadata_inventory_take = function() return 0 end,
}, 3.5, 3.5), whirlpool_cycle_timer)

--
-- LBMs
--

core.register_lbm({
	name      = "falls:trigger_waterfalls",
	nodenames = {"falls:waterfall_block", "falls:waterfall_block_inv"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local minpos = core.deserialize(meta:get_string("minpos"))
		if minpos then
			local id = core.add_particlespawner({
				amount = 325,
				time   = 10,
				minpos = minpos,
				maxpos = core.deserialize(meta:get_string("maxpos")),
				minvel = core.deserialize(meta:get_string("minvel")),
				maxvel = core.deserialize(meta:get_string("maxvel")),
				minacc = core.deserialize(meta:get_string("minacc")),
				maxacc = core.deserialize(meta:get_string("maxacc")),
				minexptime = 3,
				maxexptime = 3,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal  = false,
				vertical = false,
				texture = "water_white.png",
			})
			meta:set_int("spawner", id)
		end
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:trigger_basins",
	nodenames = {"falls:basin", "falls:basin_inv"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local minpos = core.deserialize(meta:get_string("minpos"))
		if minpos then
			local id = core.add_particlespawner({
				amount  = 400,
				time    = 10,
				minpos  = minpos,
				maxpos  = core.deserialize(meta:get_string("maxpos")),
				minvel  = core.deserialize(meta:get_string("minvel")),
				maxvel  = core.deserialize(meta:get_string("maxvel")),
				minacc  = core.deserialize(meta:get_string("minacc")),
				maxacc  = core.deserialize(meta:get_string("maxacc")),
				minexptime = 1,
				maxexptime = 2,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal  = false,
				vertical = false,
				texture  = "water_blue.png",
			})
			meta:set_int("spawner", id)
		end
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:trigger_fountains",
	nodenames = {"falls:fountain"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
			maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
			minvel  = {x = 0, y = 5, z = 0},
			maxvel  = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = -1},
			maxacc  = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "water_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:trigger_lavafalls",
	nodenames = {"falls:lavafall_block", "falls:lavafall_block_inv"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local minpos = core.deserialize(meta:get_string("minpos"))
		if minpos then
			local id = core.add_particlespawner({
				amount = 325,
				time   = 10,
				minpos = minpos,
				maxpos = core.deserialize(meta:get_string("maxpos")),
				minvel = core.deserialize(meta:get_string("minvel")),
				maxvel = core.deserialize(meta:get_string("maxvel")),
				minacc = core.deserialize(meta:get_string("minacc")),
				maxacc = core.deserialize(meta:get_string("maxacc")),
				minexptime = 3,
				maxexptime = 3,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal  = false,
				vertical = false,
				texture = "lava_white.png",
			})
			meta:set_int("spawner", id)
		end
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:trigger_lava_basins",
	nodenames = {"falls:lava_basin", "falls:lava_basin_inv"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local minpos = core.deserialize(meta:get_string("minpos"))
		if minpos then
			local id = core.add_particlespawner({
				amount  = 400,
				time    = 10,
				minpos  = minpos,
				maxpos  = core.deserialize(meta:get_string("maxpos")),
				minvel  = core.deserialize(meta:get_string("minvel")),
				maxvel  = core.deserialize(meta:get_string("maxvel")),
				minacc  = core.deserialize(meta:get_string("minacc")),
				maxacc  = core.deserialize(meta:get_string("maxacc")),
				minexptime = 1,
				maxexptime = 2,
				minsize = 0.5,
				maxsize = 1,
				collisiondetection = false,
				collision_removal  = false,
				vertical = false,
				texture  = "lava_blue.png",
			})
			meta:set_int("spawner", id)
		end
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:trigger_lava_fountains",
	nodenames = {"falls:lava_fountain"},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
		local id = core.add_particlespawner({
			amount  = 400,
			time    = 10,
			minpos  = {x = pos.x - 0.1, y = pos.y + 0.5, z = pos.z - 0.1},
			maxpos  = {x = pos.x + 0.1, y = pos.y + 0.5, z = pos.z + 0.1},
			minvel  = {x = 0, y = 5, z = 0},
			maxvel  = {x = 0, y = 6, z = 0},
			minacc  = {x = -1, y = -7, z = -1},
			maxacc  = {x = 1, y = -7, z = 1},
			minexptime = 1,
			maxexptime = 2,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = "lava_blue.png",
		})
		meta:set_int("spawner", id)
		compat.start_node_timer(pos, 10.0)
	end,
})

core.register_lbm({
	name      = "falls:resume_whirlpool_machine",
	nodenames = {"falls:whirlpool_machine_active"},
	run_at_every_load = true,
	action = function(pos)
		compat.start_node_timer(pos, 1.0)
	end,
})

--
-- Crafting Recipes (MTG, MineClone Derivatives, and NodeCore)
--

if compat.is_nc then
	-- NodeCore in-world crafting recipes
	if rawget(_G, "nodecore") and nodecore.register_craft then
		local function register_nc_pummel(label, top_match, top_replace, bot_match, bot_replace)
			if not (core.registered_nodes[top_match] and core.registered_nodes[bot_match]) then
				return
			end
			nodecore.register_craft({
				label = label,
				action = "pummel",
				toolgroups = { thumpy = 1 },
				nodes = {
					{ match = top_match, replace = top_replace },
					{ y = -1, match = bot_match, replace = bot_replace },
				},
			})
		end

		local nc_sponge_wet = "nc_sponge:sponge_wet"
		local nc_sponge_dry = "nc_sponge:sponge"
		local nc_sand       = compat.sand
		local nc_gravel     = compat.gravel
		local nc_glass      = compat.glass
		local nc_lava       = compat.lava_source
		local nc_lode       = compat.first_node({
			"nc_lode:block_annealed",
			"nc_lode:bar_annealed",
			"nc_lode:cobble",
		})
		local nc_catalyst   = compat.first_node({
			"nc_lux:cobble",
			"nc_lux:stone",
		}) or nc_gravel

		if core.registered_nodes[nc_sponge_wet] and core.registered_nodes[nc_sponge_dry] and nc_sand then
			register_nc_pummel("form waterfall basin", nc_sponge_wet, nc_sponge_dry, nc_sand, "falls:basin")
		end
		if nc_catalyst then
			register_nc_pummel("form waterfall block", "falls:basin", "falls:waterfall_block", nc_catalyst, "air")
			register_nc_pummel("form lavafall block", "falls:lava_basin", "falls:lavafall_block", nc_catalyst, "air")
		end
		if nc_glass then
			register_nc_pummel("cloak waterfall block", "falls:waterfall_block", "falls:waterfall_block_inv", nc_glass, "air")
			register_nc_pummel("cloak waterfall basin", "falls:basin", "falls:basin_inv", nc_glass, "air")
			register_nc_pummel("cloak lavafall block", "falls:lavafall_block", "falls:lavafall_block_inv", nc_glass, "air")
			register_nc_pummel("cloak lavafall basin", "falls:lava_basin", "falls:lava_basin_inv", nc_glass, "air")
		end
		if nc_lode then
			register_nc_pummel("form water fountain", "falls:basin", "falls:fountain", nc_lode, "air")
			register_nc_pummel("form lava fountain", "falls:lava_basin", "falls:lava_fountain", nc_lode, "air")
			if nc_glass then
				register_nc_pummel("assemble whirlpool machine", nc_lode, "falls:whirlpool_machine", nc_glass, "air")
			end
		end
		if nc_lava then
			register_nc_pummel("infuse lavafall basin", "falls:basin", "falls:lava_basin", nc_lava, nc_lava)
		end
	end
else
	-- Grid crafting for MTG and MineClone derivatives
	local c_empty   = compat.bucket_empty
	local c_water   = compat.bucket_water
	local c_lava    = compat.bucket_lava
	local c_sand    = compat.sand
	local c_glass   = compat.glass
	local c_catalyst = compat.first_item({
		"default:mese_crystal_fragment",
		"mcl_redstone:redstone",
		"mesecons:redstone",
		"mcl_nether:quartz",
	})
	local c_steel   = compat.first_item({
		"default:steel_ingot",
		"mcl_core:iron_ingot",
	})
	local c_tin     = compat.first_item({
		"default:tin_ingot",
		"mcl_copper:copper_ingot",
		"mcl_core:iron_ingot",
	})
	local c_diamond = compat.first_item({
		"default:diamond",
		"mcl_core:diamond",
	})

	if c_water then
		core.register_craft({
			type   = "shapeless",
			output = c_water .. " 1",
			recipe = {"falls:bucket_turbulent"},
		})
	end

	if c_lava then
		core.register_craft({
			type   = "shapeless",
			output = c_lava .. " 1",
			recipe = {"falls:lava_turbulent"},
		})
	end

	if c_catalyst then
		core.register_craft({
			output = "falls:waterfall_block 1",
			recipe = {
				{c_catalyst},
				{"falls:basin"},
			},
		})

		core.register_craft({
			output = "falls:lavafall_block 1",
			recipe = {
				{c_catalyst},
				{"falls:lava_basin"},
			},
		})
	end

	if c_glass then
		core.register_craft({
			output = "falls:waterfall_block_inv 1",
			recipe = {
				{c_glass},
				{"falls:waterfall_block"},
			},
		})

		core.register_craft({
			output = "falls:basin_inv 1",
			recipe = {
				{"falls:basin"},
				{c_glass},
			},
		})

		core.register_craft({
			output = "falls:lavafall_block_inv 1",
			recipe = {
				{c_glass},
				{"falls:lavafall_block"},
			},
		})

		core.register_craft({
			output = "falls:lava_basin_inv 1",
			recipe = {
				{c_glass},
				{"falls:lava_basin"},
			},
		})
	end

	if c_sand and c_empty then
		core.register_craft({
			output = "falls:basin 1",
			recipe = {
				{"", "falls:bucket_turbulent", ""},
				{c_sand, c_sand, c_sand},
			},
			replacements = {{"falls:bucket_turbulent", c_empty}},
		})

		core.register_craft({
			output = "falls:lava_basin 1",
			recipe = {
				{"", "falls:lava_turbulent", ""},
				{c_sand, c_sand, c_sand},
			},
			replacements = {{"falls:lava_turbulent", c_empty}},
		})
	end

	if c_tin and c_steel and c_diamond and c_empty then
		core.register_craft({
			output = "falls:fountain 1",
			recipe = {
				{c_tin, c_steel, c_tin},
				{"", "falls:bucket_turbulent", ""},
				{c_tin, c_diamond, c_tin},
			},
			replacements = {{"falls:bucket_turbulent", c_empty}},
		})

		core.register_craft({
			output = "falls:lava_fountain 1",
			recipe = {
				{c_tin, c_steel, c_tin},
				{"", "falls:lava_turbulent", ""},
				{c_tin, c_diamond, c_tin},
			},
			replacements = {{"falls:lava_turbulent", c_empty}},
		})
	end

	if core.get_modpath("quartz") and core.get_modpath("moreores") and core.get_modpath("titanium") then
		core.register_craft({
			output = "falls:whirlpool_machine",
			recipe = {
				{"default:steel_ingot", "default:steel_ingot", "default:steel_ingot"},
				{"moreores:mithril_ingot", "default:glass", "moreores:mithril_ingot"},
				{"default:diamond", "titanium:titanium", "default:diamond"},
			},
		})
	elseif c_steel and c_glass and c_diamond then
		local side_ingot = compat.first_item({
			"default:tin_ingot",
			"mcl_core:gold_ingot",
			"mcl_copper:copper_ingot",
			c_steel,
		})
		core.register_craft({
			output = "falls:whirlpool_machine",
			recipe = {
				{c_steel, c_steel, c_steel},
				{side_ingot, c_glass, side_ingot},
				{side_ingot, c_diamond, side_ingot},
			},
		})
	end
end

if core.get_modpath("unified_inventory") and compat.bucket_water and compat.bucket_lava then
	unified_inventory.register_craft_type("whirlpool_mach", {
		description = "Whirlpool Machine",
		icon   = "whirlpool_machine_front.png",
		width  = 1,
		height = 1,
		dynamic_display_size = function(craft)
			return {
				width  = 1,
				height = 1,
			}
		end,
		uses_crafting_grid = true,
	})

	unified_inventory.register_craft({
		output = "falls:bucket_turbulent",
		type   = "whirlpool_mach",
		items  = { compat.bucket_water },
		width  = 3,
	})

	unified_inventory.register_craft({
		output = "falls:lava_turbulent",
		type   = "whirlpool_mach",
		items  = { compat.bucket_lava },
		width  = 3,
	})
end