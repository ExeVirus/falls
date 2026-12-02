local S = core.get_translator(core.get_current_modname())

--
-- Helper Functions (Timers & Formspecs)
--

local function waterfall_timer(pos)
	local meta = core.get_meta(pos)
	local id   = core.add_particlespawner({
		amount     = 325,
		time       = 10,
		minpos 	   = core.deserialize(meta:get_string('minpos')),
		maxpos     = core.deserialize(meta:get_string('maxpos')),
		minvel     = core.deserialize(meta:get_string('minvel')),
		maxvel     = core.deserialize(meta:get_string('maxvel')),
		minacc     = core.deserialize(meta:get_string('minacc')),
		maxacc     = core.deserialize(meta:get_string('maxacc')),
		minexptime = 3,
		maxexptime = 3,
		minsize    = 0.5,
		maxsize    = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical   = false,
		texture    = 'water_white.png',
	})
	meta:set_int('spawner', id)
	return 1
end

local function waterfall_formspec(direction, height, distance, spread)
	local formspec =
		'size[5.5,5]'..
		default.gui_bg..
		default.gui_bg_img..
		default.gui_slots..
		'label[1,0.5;Direction]'..
		'dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;'.. direction ..']'..
		'label[1,2.5;Height]'..
		'dropdown[1,3;1.5,1;height;short,mid,tall...;'.. height ..']'..
		'label[3,0.5;Distance]'..
		'dropdown[3,1;1.5,1;distance;short,mid,far;'.. distance ..']'..
		'label[3,2.5;Spread]'..
		'dropdown[3,3;1.5,1;spread;narrow,normal,wide...;'.. spread ..']'..
		'button_exit[2,4;2,1;update;Update]'
	return formspec
end

local function basin_timer(pos)
	local meta = core.get_meta(pos)
	local id = core.add_particlespawner({
        amount = 400,
        time   = 10,
		minpos = core.deserialize(meta:get_string('minpos')),
		maxpos = core.deserialize(meta:get_string('maxpos')),
		minvel = core.deserialize(meta:get_string('minvel')),
		maxvel = core.deserialize(meta:get_string('maxvel')),
		minacc = core.deserialize(meta:get_string('minacc')),
		maxacc = core.deserialize(meta:get_string('maxacc')),
		minexptime = 1,
        maxexptime = 2,
		minsize = 0.5,
        maxsize = 1,
		collisiondetection = false,
        collision_removal  = false,
		vertical = false,
		texture  = 'water_blue.png',
    })
	meta:set_int('spawner', id)
	return 1
end

local function basin_formspec(direction, height, distance, spread)
	local formspec =
		'size[5.5,5]'..
        default.gui_bg..
        default.gui_bg_img..
        default.gui_slots..
        'label[1,0.5;Direction]'..
        'dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;'.. direction ..']'..
        'label[1,2.5;Height]'..
        'dropdown[1,3;1.5,1;height;short,mid,tall...;'.. height ..']'..
        'label[3,0.5;Distance]'..
        'dropdown[3,1;1.5,1;distance;short,mid,far;'.. distance ..']'..
        'label[3,2.5;Spread]'..
        'dropdown[3,3;1.5,1;spread;narrow,normal,wide...;'.. spread ..']'..
        'button_exit[2,4;2,1;update;Update]'
	return formspec
end

local function fountain_timer(pos)
	local id = core.add_particlespawner({
        amount  = 400,
        time    = 10,
		minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
		maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
		minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
		minacc  = {x=-1,y=-7,z=-1}, maxacc={x=1,y=-7,z=1},
		minexptime = 1,
        maxexptime = 2,
		minsize = 0.5,
        maxsize = 1,
		collisiondetection = false,
        collision_removal = false,
		vertical = false,
		texture = 'water_blue.png',
    })
	local meta = core.get_meta(pos)
	meta:set_int('spawner', id)
	return 1
end

local function lavafall_timer(pos)
	local meta = core.get_meta(pos)
	local id   = core.add_particlespawner({
		amount     = 325,
		time       = 10,
		minpos 	   = core.deserialize(meta:get_string('minpos')),
		maxpos     = core.deserialize(meta:get_string('maxpos')),
		minvel     = core.deserialize(meta:get_string('minvel')),
		maxvel     = core.deserialize(meta:get_string('maxvel')),
		minacc     = core.deserialize(meta:get_string('minacc')),
		maxacc     = core.deserialize(meta:get_string('maxacc')),
		minexptime = 3,
		maxexptime = 3,
		minsize    = 0.5,
		maxsize    = 1,
		collisiondetection = false,
		collision_removal  = false,
		vertical   = false,
		texture    = 'lava_white.png',
	})
	meta:set_int('spawner', id)
	return 1
end

local function lavafall_formspec(direction, height, distance, spread)
	local formspec =
		'size[5.5,5]'..
		default.gui_bg..
		default.gui_bg_img..
		default.gui_slots..
		'label[1,0.5;Direction]'..
		'dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;'.. direction ..']'..
		'label[1,2.5;Height]'..
		'dropdown[1,3;1.5,1;height;short,mid,tall...;'.. height ..']'..
		'label[3,0.5;Distance]'..
		'dropdown[3,1;1.5,1;distance;short,mid,far;'.. distance ..']'..
		'label[3,2.5;Spread]'..
		'dropdown[3,3;1.5,1;spread;narrow,normal,wide...;'.. spread ..']'..
		'button_exit[2,4;2,1;update;Update]'
	return formspec
end

local function lava_basin_timer(pos)
	local meta = core.get_meta(pos)
	local id = core.add_particlespawner({
        amount = 400,
        time   = 10,
		minpos = core.deserialize(meta:get_string('minpos')),
		maxpos = core.deserialize(meta:get_string('maxpos')),
		minvel = core.deserialize(meta:get_string('minvel')),
		maxvel = core.deserialize(meta:get_string('maxvel')),
		minacc = core.deserialize(meta:get_string('minacc')),
		maxacc = core.deserialize(meta:get_string('maxacc')),
		minexptime = 1,
        maxexptime = 2,
		minsize = 0.5,
        maxsize = 1,
		collisiondetection = false,
        collision_removal  = false,
		vertical = false,
		texture  = 'lava_blue.png',
    })
	meta:set_int('spawner', id)
	return 1
end

local function lava_basin_formspec(direction, height, distance, spread)
	local formspec =
		'size[5.5,5]'..
        default.gui_bg..
        default.gui_bg_img..
        default.gui_slots..
        'label[1,0.5;Direction]'..
        'dropdown[1,1;1.5,1;direction;0,45,90,135,180,225,270,315;'.. direction ..']'..
        'label[1,2.5;Height]'..
        'dropdown[1,3;1.5,1;height;short,mid,tall...;'.. height ..']'..
        'label[3,0.5;Distance]'..
        'dropdown[3,1;1.5,1;distance;short,mid,far;'.. distance ..']'..
        'label[3,2.5;Spread]'..
        'dropdown[3,3;1.5,1;spread;narrow,normal,wide...;'.. spread ..']'..
        'button_exit[2,4;2,1;update;Update]'
	return formspec
end

local function lava_fountain_timer(pos)
	local id = core.add_particlespawner({
        amount  = 400,
        time    = 10,
		minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
		maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
		minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
		minacc  = {x=-1,y=-7,z=-1}, maxacc={x=1,y=-7,z=1},
		minexptime = 1,
        maxexptime = 2,
		minsize = 0.5,
        maxsize = 1,
		collisiondetection = false,
        collision_removal = false,
		vertical = false,
		texture = 'lava_blue.png',
    })
	local meta = core.get_meta(pos)
	meta:set_int('spawner', id)
	return 1
end

--
-- Craftitems (Turbulent Buckets)
--

core.register_craftitem('falls:bucket_turbulent', {
	description 	= 'Turbulent Water Bucket',
	inventory_image = 'bucket_turbulent.png',
	stack_max = 99,
})

core.register_craftitem('falls:lava_turbulent', {
	description 	= 'Turbulent Lava Bucket',
	inventory_image = 'lava_turbulent.png',
	stack_max = 99,
})

--
-- Nodes
--

core.register_node('falls:waterfall_block_inv', {
	drawtype 	= 'airlike',
	description = S('Invisible Waterfall Block'),
	paramtype 	= 'light',
    inventory_image = "waterfall_block_inv.png",
	walkable  	= false,
	groups 		= {oddly_breakable_by_hand=3},
	sounds 		= default.node_sound_water_defaults(),
	
    on_timer = waterfall_timer,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.4, y=pos.y+0.5, z=pos.z-.4}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.4, y=pos.y+0.5, z=pos.z+.4}))
		meta:set_string('minvel', core.serialize({x=1, y=0, z=0}))
		meta:set_string('maxvel', core.serialize({x=2, y=0, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-4.3, z=0}))
		meta:set_string('maxacc', core.serialize({x=-1, y=-6, z=0}))

		--set formspec to 0 degrees, mid height, short distance, mid spread
		meta:set_string('formspec', waterfall_formspec(1,2,1,2))

        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos   = {x=pos.x-.4,y=pos.y+0.5,z=pos.z-.4},
			maxpos   = {x=pos.x+.4,y=pos.y+0.5,z=pos.z+.4},
			minvel   = {x=1,y=0,z=0}, maxvel={x=2,y=0,z=0},
			minacc   = {x=-1,y=-4.3,z=0}, maxacc={x=-1,y=-6,z=0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = 'water_white.png',
		})

		--set ID for destruct later
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minfall, maxfall, distance
			local ht,spd --for updating the formspec dropdowns
			if(fields.spread == 'narrow') then
				spread 	   = 0.1
				spread_pos = 0.2
				spd 	   = 1
			elseif(fields.spread == 'normal') then
				spread 	   = 0.2
				spread_pos = 0.4
				spd        = 2
			else
				spread     = 1
				spread_pos = 0.5
				spd        = 3
			end

			if(fields.height == 'short') then
				minfall = -2.1
				maxfall = -3
				ht      = 1
			elseif(fields.height == 'mid') then
				minfall = -4.3
				maxfall = -6
				ht      = 2
			else
				minfall = -4.3
				maxfall = -6
				ht      = 3
			end

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * distance,
                y = 0,
                z = math.sin(math.rad(fields.direction)) * distance
            }))
			meta:set_string('maxvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * 2 * distance,
				y = 0,
				z = math.sin(math.rad(fields.direction)) * 2 * distance
            }))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance + math.sin(fields.direction) * -spread,
				y = minfall,
				z = -math.sin(math.rad(fields.direction)) * distance + math.cos(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance * 1.5 + math.sin(fields.direction) * spread,
				y = maxfall,
				z = -math.sin(math.rad(fields.direction)) * distance * 1.5 + math.cos(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 325,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection=false,
                collision_removal=false,
                vertical=false,
                texture='water_white.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                waterfall_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:waterfall_block', {
	drawtype 	= 'glasslike',
	description = S('Waterfall Block'),
	tiles     	= {'waterfall_block.png'},
	alpha     	= 160,
	paramtype 	= 'light',
	walkable  	= false,
	drowning  	= 1,
	climbable 	= true,
	groups 		= {oddly_breakable_by_hand=3},
	sounds 		= default.node_sound_water_defaults(),
	post_effect_color = {a = 103, r = 30, g = 60, b = 95},

    on_timer = waterfall_timer,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.4, y=pos.y+0.5, z=pos.z-.4}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.4, y=pos.y+0.5, z=pos.z+.4}))
		meta:set_string('minvel', core.serialize({x=1, y=0, z=0}))
		meta:set_string('maxvel', core.serialize({x=2, y=0, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-4.3, z=0}))
		meta:set_string('maxacc', core.serialize({x=-1, y=-6, z=0}))

		--set formspec to 0 degrees, mid height, short distance, mid spread
		meta:set_string('formspec', waterfall_formspec(1,2,1,2))

        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos   = {x=pos.x-.4,y=pos.y+0.5,z=pos.z-.4},
			maxpos   = {x=pos.x+.4,y=pos.y+0.5,z=pos.z+.4},
			minvel   = {x=1,y=0,z=0}, maxvel={x=2,y=0,z=0},
			minacc   = {x=-1,y=-4.3,z=0}, maxacc={x=-1,y=-6,z=0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = 'water_white.png',
		})

		--set ID for destruct later
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minfall, maxfall, distance
			local ht,spd --for updating the formspec dropdowns
			if(fields.spread == 'narrow') then
				spread 	   = 0.1
				spread_pos = 0.2
				spd 	   = 1
			elseif(fields.spread == 'normal') then
				spread 	   = 0.2
				spread_pos = 0.4
				spd        = 2
			else
				spread     = 1
				spread_pos = 0.5
				spd        = 3
			end

			if(fields.height == 'short') then
				minfall = -2.1
				maxfall = -3
				ht      = 1
			elseif(fields.height == 'mid') then
				minfall = -4.3
				maxfall = -6
				ht      = 2
			else
				minfall = -4.3
				maxfall = -6
				ht      = 3
			end

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * distance,
                y = 0,
                z = math.sin(math.rad(fields.direction)) * distance
            }))
			meta:set_string('maxvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * 2 * distance,
				y = 0,
				z = math.sin(math.rad(fields.direction)) * 2 * distance
            }))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance + math.sin(fields.direction) * -spread,
				y = minfall,
				z = -math.sin(math.rad(fields.direction)) * distance + math.cos(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance * 1.5 + math.sin(fields.direction) * spread,
				y = maxfall,
				z = -math.sin(math.rad(fields.direction)) * distance * 1.5 + math.cos(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 325,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection=false,
                collision_removal=false,
                vertical=false,
                texture='water_white.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                waterfall_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:basin', {
	drawtype    = 'glasslike',
	description = S('Waterfall Basin'),
	tiles       = {'waterfall_basin.png'},
	walkable    = false,
	paramtype 	= 'light',
    climbable   = true,
	groups      = {oddly_breakable_by_hand=3},
	drowning    = 1,
	alpha       = 160,
	sounds      = default.node_sound_water_defaults(),
    post_effect_color = {a = 103, r = 30, g = 60, b = 95},

    on_timer = basin_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.2, y=pos.y+0.5, z=pos.z-.2}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.2, y=pos.y+0.5, z=pos.z+.2}))
		meta:set_string('minvel', core.serialize({x=0, y=5, z=0}))
		meta:set_string('maxvel', core.serialize({x=0, y=6, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-7, z=1}))
		meta:set_string('maxacc', core.serialize({x=1, y=-7, z=1}))

		meta:set_string('formspec', basin_formspec(1,2,1,2))

        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.2,y=pos.y+0.5,z=pos.z-.2},
            maxpos  = {x=pos.x+.2,y=pos.y+0.5,z=pos.z+.2},
            minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=1}, maxacc={x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'water_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minheight, maxheight, fallback, distance
			local ht,spd
			if(fields.spread == 'narrow') then
				spread     = 0.5
				spread_pos = 0.1
				spd        = 1
			elseif(fields.spread == 'normal') then
				spread     = 1
				spread_pos = 0.2
				spd        = 2
			else
				spread     = 1.2
				spread_pos = 0.4
				spd        = 3
			end

			if(fields.height == 'short') then
				minheight = 2.5
				maxheight = 3
				fallback  = -5
				ht        = 1
			elseif(fields.height == 'mid') then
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

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({x=0, y=minheight, z=0}))
			meta:set_string('maxvel', core.serialize({x=0, y=maxheight, z=0}))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * -spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 400,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection = false,
                collision_removal  = false,
                vertical = false,
                texture  = 'water_blue.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                basin_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:basin_inv', {
	drawtype    = 'airlike',
	description = S('Invisible Waterfall Basin'),
	inventory_image = "waterfall_basin.png",
	paramtype 	= 'light',
	groups      = {oddly_breakable_by_hand=3},
	sounds      = default.node_sound_water_defaults(),

    on_timer = basin_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.2, y=pos.y+0.5, z=pos.z-.2}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.2, y=pos.y+0.5, z=pos.z+.2}))
		meta:set_string('minvel', core.serialize({x=0, y=5, z=0}))
		meta:set_string('maxvel', core.serialize({x=0, y=6, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-7, z=1}))
		meta:set_string('maxacc', core.serialize({x=1, y=-7, z=1}))

		meta:set_string('formspec', basin_formspec(1,2,1,2))

        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.2,y=pos.y+0.5,z=pos.z-.2},
            maxpos  = {x=pos.x+.2,y=pos.y+0.5,z=pos.z+.2},
            minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=1}, maxacc={x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'water_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minheight, maxheight, fallback, distance
			local ht,spd
			if(fields.spread == 'narrow') then
				spread     = 0.5
				spread_pos = 0.1
				spd        = 1
			elseif(fields.spread == 'normal') then
				spread     = 1
				spread_pos = 0.2
				spd        = 2
			else
				spread     = 1.2
				spread_pos = 0.4
				spd        = 3
			end

			if(fields.height == 'short') then
				minheight = 2.5
				maxheight = 3
				fallback  = -5
				ht        = 1
			elseif(fields.height == 'mid') then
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

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({x=0, y=minheight, z=0}))
			meta:set_string('maxvel', core.serialize({x=0, y=maxheight, z=0}))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * -spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 400,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection = false,
                collision_removal  = false,
                vertical = false,
                texture  = 'water_blue.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                basin_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:fountain', {
	description     = S('Fountain'),
	drawtype        = 'plantlike',
	tiles           = {'fountain.png'},
	inventory_image = 'fountain_inventory.png',
	groups          = {oddly_breakable_by_hand=3},
	sounds          = default.node_sound_stone_defaults(),
    use_texture_alpha = true,
	paramtype 	= 'light',

    on_timer = fountain_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
            maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
            minvel  = {x=0,y=5,z=0},
            maxvel  = {x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=-1},
            maxacc  = {x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal = false,
            vertical = false,
            texture = 'water_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_node('falls:lavafall_block', {
	drawtype 	= 'glasslike',
	description = S('Lavafall Block'),
	tiles     	= {'lavafall_block.png'},
	alpha     	= 160,
	paramtype 	= 'light',
	walkable  	= false,
	drowning  	= 1,
	climbable 	= true,
	groups 		= {oddly_breakable_by_hand=3},
	sounds 		= default.node_sound_water_defaults(),
	post_effect_color = {a = 103, r = 30, g = 60, b = 95},

    on_timer = lavafall_timer,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.4, y=pos.y+0.5, z=pos.z-.4}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.4, y=pos.y+0.5, z=pos.z+.4}))
		meta:set_string('minvel', core.serialize({x=1, y=0, z=0}))
		meta:set_string('maxvel', core.serialize({x=2, y=0, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-4.3, z=0}))
		meta:set_string('maxacc', core.serialize({x=-1, y=-6, z=0}))

		--set formspec to 0 degrees, mid height, short distance, mid spread
		meta:set_string('formspec', lavafall_formspec(1,2,1,2))

        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos   = {x=pos.x-.4,y=pos.y+0.5,z=pos.z-.4},
			maxpos   = {x=pos.x+.4,y=pos.y+0.5,z=pos.z+.4},
			minvel   = {x=1,y=0,z=0}, maxvel={x=2,y=0,z=0},
			minacc   = {x=-1,y=-4.3,z=0}, maxacc={x=-1,y=-6,z=0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = 'lava_white.png',
		})

		--set ID for destruct later
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minfall, maxfall, distance
			local ht,spd --for updating the formspec dropdowns
			if(fields.spread == 'narrow') then
				spread 	   = 0.1
				spread_pos = 0.2
				spd 	   = 1
			elseif(fields.spread == 'normal') then
				spread 	   = 0.2
				spread_pos = 0.4
				spd        = 2
			else
				spread     = 1
				spread_pos = 0.5
				spd        = 3
			end

			if(fields.height == 'short') then
				minfall = -2.1
				maxfall = -3
				ht      = 1
			elseif(fields.height == 'mid') then
				minfall = -4.3
				maxfall = -6
				ht      = 2
			else
				minfall = -4.3
				maxfall = -6
				ht      = 3
			end

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * distance,
                y = 0,
                z = math.sin(math.rad(fields.direction)) * distance
            }))
			meta:set_string('maxvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * 2 * distance,
				y = 0,
				z = math.sin(math.rad(fields.direction)) * 2 * distance
            }))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance + math.sin(fields.direction) * -spread,
				y = minfall,
				z = -math.sin(math.rad(fields.direction)) * distance + math.cos(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance * 1.5 + math.sin(fields.direction) * spread,
				y = maxfall,
				z = -math.sin(math.rad(fields.direction)) * distance * 1.5 + math.cos(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 325,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection=false,
                collision_removal=false,
                vertical=false,
                texture='lava_white.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                lavafall_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:lavafall_block_inv', {
	drawtype 	= 'airlike',
	description = S('Invisible Lavafall Block'),
	inventory_image  = 'lavafall_block.png',
	paramtype 	= 'light',
	groups 		= {oddly_breakable_by_hand=3},
	sounds 		= default.node_sound_water_defaults(),

    on_timer = lavafall_timer,

	on_destruct = function(pos)
		local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.4, y=pos.y+0.5, z=pos.z-.4}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.4, y=pos.y+0.5, z=pos.z+.4}))
		meta:set_string('minvel', core.serialize({x=1, y=0, z=0}))
		meta:set_string('maxvel', core.serialize({x=2, y=0, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-4.3, z=0}))
		meta:set_string('maxacc', core.serialize({x=-1, y=-6, z=0}))

		--set formspec to 0 degrees, mid height, short distance, mid spread
		meta:set_string('formspec', lavafall_formspec(1,2,1,2))

        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos   = {x=pos.x-.4,y=pos.y+0.5,z=pos.z-.4},
			maxpos   = {x=pos.x+.4,y=pos.y+0.5,z=pos.z+.4},
			minvel   = {x=1,y=0,z=0}, maxvel={x=2,y=0,z=0},
			minacc   = {x=-1,y=-4.3,z=0}, maxacc={x=-1,y=-6,z=0},
			minexptime = 3,
			maxexptime = 3,
			minsize    = 0.5,
			maxsize    = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture  = 'lava_white.png',
		})

		--set ID for destruct later
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minfall, maxfall, distance
			local ht,spd --for updating the formspec dropdowns
			if(fields.spread == 'narrow') then
				spread 	   = 0.1
				spread_pos = 0.2
				spd 	   = 1
			elseif(fields.spread == 'normal') then
				spread 	   = 0.2
				spread_pos = 0.4
				spd        = 2
			else
				spread     = 1
				spread_pos = 0.5
				spd        = 3
			end

			if(fields.height == 'short') then
				minfall = -2.1
				maxfall = -3
				ht      = 1
			elseif(fields.height == 'mid') then
				minfall = -4.3
				maxfall = -6
				ht      = 2
			else
				minfall = -4.3
				maxfall = -6
				ht      = 3
			end

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * distance,
                y = 0,
                z = math.sin(math.rad(fields.direction)) * distance
            }))
			meta:set_string('maxvel', core.serialize({
                x = math.cos(math.rad(fields.direction)) * 2 * distance,
				y = 0,
				z = math.sin(math.rad(fields.direction)) * 2 * distance
            }))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance + math.sin(fields.direction) * -spread,
				y = minfall,
				z = -math.sin(math.rad(fields.direction)) * distance + math.cos(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = -math.cos(math.rad(fields.direction)) * distance * 1.5 + math.sin(fields.direction) * spread,
				y = maxfall,
				z = -math.sin(math.rad(fields.direction)) * distance * 1.5 + math.cos(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 325,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection=false,
                collision_removal=false,
                vertical=false,
                texture='lava_white.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                lavafall_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:lava_basin', {
	drawtype    = 'glasslike',
	description = S('Waterfall Basin'),
	tiles       = {'lavafall_basin.png'},
	walkable    = false,
	paramtype 	= 'light',
    climbable   = true,
	groups      = {oddly_breakable_by_hand=3},
	drowning    = 1,
	alpha       = 160,
	sounds      = default.node_sound_water_defaults(),
    post_effect_color = {a = 103, r = 30, g = 60, b = 95},

    on_timer = lava_basin_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.2, y=pos.y+0.5, z=pos.z-.2}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.2, y=pos.y+0.5, z=pos.z+.2}))
		meta:set_string('minvel', core.serialize({x=0, y=5, z=0}))
		meta:set_string('maxvel', core.serialize({x=0, y=6, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-7, z=1}))
		meta:set_string('maxacc', core.serialize({x=1, y=-7, z=1}))

		meta:set_string('formspec', lava_basin_formspec(1,2,1,2))

        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.2,y=pos.y+0.5,z=pos.z-.2},
            maxpos  = {x=pos.x+.2,y=pos.y+0.5,z=pos.z+.2},
            minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=1}, maxacc={x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'lava_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minheight, maxheight, fallback, distance
			local ht,spd
			if(fields.spread == 'narrow') then
				spread     = 0.5
				spread_pos = 0.1
				spd        = 1
			elseif(fields.spread == 'normal') then
				spread     = 1
				spread_pos = 0.2
				spd        = 2
			else
				spread     = 1.2
				spread_pos = 0.4
				spd        = 3
			end

			if(fields.height == 'short') then
				minheight = 2.5
				maxheight = 3
				fallback  = -5
				ht        = 1
			elseif(fields.height == 'mid') then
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

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({x=0, y=minheight, z=0}))
			meta:set_string('maxvel', core.serialize({x=0, y=maxheight, z=0}))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * -spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 400,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection = false,
                collision_removal  = false,
                vertical = false,
                texture  = 'lava_blue.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                lava_basin_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:lava_basin_inv', {
	drawtype    = 'airlike',
	description = S('Invisible Lavafall Basin'),
	inventory_image  = 'lavafall_basin.png',
	groups      = {oddly_breakable_by_hand=3},
	sounds      = default.node_sound_water_defaults(),

    on_timer = lava_basin_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('minpos', core.serialize({x=pos.x-.2, y=pos.y+0.5, z=pos.z-.2}))
		meta:set_string('maxpos', core.serialize({x=pos.x+.2, y=pos.y+0.5, z=pos.z+.2}))
		meta:set_string('minvel', core.serialize({x=0, y=5, z=0}))
		meta:set_string('maxvel', core.serialize({x=0, y=6, z=0}))
		meta:set_string('minacc', core.serialize({x=-1, y=-7, z=1}))
		meta:set_string('maxacc', core.serialize({x=1, y=-7, z=1}))

		meta:set_string('formspec', lava_basin_formspec(1,2,1,2))

        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.2,y=pos.y+0.5,z=pos.z-.2},
            maxpos  = {x=pos.x+.2,y=pos.y+0.5,z=pos.z+.2},
            minvel  = {x=0,y=5,z=0}, maxvel={x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=1}, maxacc={x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'lava_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,

	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		if(fields.update) then
			local spread, spread_pos, minheight, maxheight, fallback, distance
			local ht,spd
			if(fields.spread == 'narrow') then
				spread     = 0.5
				spread_pos = 0.1
				spd        = 1
			elseif(fields.spread == 'normal') then
				spread     = 1
				spread_pos = 0.2
				spd        = 2
			else
				spread     = 1.2
				spread_pos = 0.4
				spd        = 3
			end

			if(fields.height == 'short') then
				minheight = 2.5
				maxheight = 3
				fallback  = -5
				ht        = 1
			elseif(fields.height == 'mid') then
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

			if(fields.distance == 'short') then
				distance = 1
			elseif(fields.distance == 'mid') then
				distance = 2
			else
				distance = 3
			end

			meta:set_string('minpos', core.serialize({x=pos.x-spread_pos, y=pos.y+0.5, z=pos.z-spread_pos}))
			meta:set_string('maxpos', core.serialize({x=pos.x+spread_pos, y=pos.y+0.5, z=pos.z+spread_pos}))
			meta:set_string('minvel', core.serialize({x=0, y=minheight, z=0}))
			meta:set_string('maxvel', core.serialize({x=0, y=maxheight, z=0}))
            --At 0 degrees, direction is +z and spread is perpendicular to direction
			meta:set_string('minacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * -spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * spread
            }))
			meta:set_string('maxacc', core.serialize({
				x = math.sin(math.rad(fields.direction)) * distance+math.cos(fields.direction) * spread,
				y = fallback,
				z = math.cos(math.rad(fields.direction)) * distance+math.sin(fields.direction) * -spread
            }))
			core.delete_particlespawner(meta:get_int('spawner'))
			local id = core.add_particlespawner({
                amount  = 400,
                time    = 10,
                minpos  = core.deserialize(meta:get_string('minpos')),
                maxpos  = core.deserialize(meta:get_string('maxpos')),
                minvel  = core.deserialize(meta:get_string('minvel')),
                maxvel  = core.deserialize(meta:get_string('maxvel')),
                minacc  = core.deserialize(meta:get_string('minacc')),
                maxacc  = core.deserialize(meta:get_string('maxacc')),
                minexptime = 1,
                maxexptime = 2,
                minsize = 0.5,
                maxsize = 1,
                collisiondetection = false,
                collision_removal  = false,
                vertical = false,
                texture  = 'lava_blue.png',
            })
			meta:set_int('spawner', id)
			core.get_node_timer(pos):start(10.0)
			meta:set_string('formspec',
                lava_basin_formspec((fields.direction + 45) / 45, ht, distance, spd))
		end
	end,
})

core.register_node('falls:lava_fountain', {
	description     = S('Lava Fountain'),
	drawtype        = 'plantlike',
	tiles           = {'lava_fountain.png'},
	inventory_image = 'lava_fountain_inventory.png',
	groups          = {oddly_breakable_by_hand=3},
	sounds          = default.node_sound_stone_defaults(),
    use_texture_alpha = true,
	paramtype 	= 'light',

    on_timer = lava_fountain_timer,

	on_destruct = function(pos)
        local meta = core.get_meta(pos)
		core.delete_particlespawner(meta:get_int('spawner'))
	end,

	on_construct = function(pos)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
            maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
            minvel  = {x=0,y=5,z=0},
            maxvel  = {x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=-1},
            maxacc  = {x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal = false,
            vertical = false,
            texture = 'lava_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

--
-- Whirlpool Machine Nodes
--

if core.get_modpath("quartz") and core.get_modpath("moreores") and core.get_modpath("titanium") then
--
--Whirlpool Machine:    used to create turbulent water, allowing all other nodes to be crafted
--                      and runs on Quartz Crystals

local function active_formspec(spin_percent)
	local formspec =
		'size[8,9]'..
        default.gui_bg..
        default.gui_bg_img..
        default.gui_slots..
        'image_button[3.5,1;1.5,2;lever_flip.png;lever;]'..
        'list[current_name;src;2.25,0.5;1,1;]'..
        'image[2.25,0.5;1,1;bucket_water_transparent.png]'..
        'image[2.25,1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc^[lowpart:'..
            math.max(10,100-spin_percent)..':whirlpool_machine_side_overlay.png]'..
        'list[current_name;fuel;2.25,2.5;1,1;]'..
        'image[2.25,2.5;1,1;quartz_crystal_transparent.png]'..
        'list[current_name;dst;5.25,1.5;1,1;]'..
        'list[current_player;main;0,4.25;8,1;]'..
        'list[current_player;main;0,5.5;8,3;8]'..		
        'listring[current_name;dst]'..
        'listring[current_player;main]'..
        'listring[current_name;src]'..
        'listring[current_player;main]'..
        'listring[current_name;fuel]'..
        'listring[current_player;main]'
	return formspec
end

local inactive_formspec =
	'size[8,9]'..
	default.gui_bg..
	default.gui_bg_img..
	default.gui_slots..
	'label[3.75,0.6;Initiate]'..
	'image_button[3.5,1;1.5,2;lever.png;lever;]'..
	'list[current_name;src;2.25,0.5;1,1;]'..
	'image[2.25,0.5;1,1;bucket_water_transparent.png]'..
	'image[2.25,1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc]'..
	'list[current_name;fuel;2.25,2.5;1,1;]'..
	'image[2.25,2.5;1,1;quartz_crystal_transparent.png]'..
	'list[current_name;dst;5.25,1.5;1,1;]'..
	'list[current_player;main;0,4.25;8,1;]'..
	'list[current_player;main;0,5.5;8,3;8]'..		
	'listring[current_name;dst]'..
	'listring[current_player;main]'..
	'listring[current_name;src]'..
	'listring[current_player;main]'..
	'listring[current_name;fuel]'..
	'listring[current_player;main]'


-- Node callback functions are the same for active and inactive whirlpool machines
-- Code originally modified from furnace.lua in default


local function can_dig(pos, player)
	local meta = core.get_meta(pos);
	local inv  = meta:get_inventory()
	return inv:is_empty('fuel') and inv:is_empty('dst') and inv:is_empty('src')
end

local function allow_metadata_inventory_put(pos, listname, index, stack, player)
	if core.is_protected(pos, player:get_player_name()) then
		return 0
	end
	local meta = core.get_meta(pos)
	local inv  = meta:get_inventory()
	if listname == 'fuel' then
		if (stack:get_name() == 'quartz:quartz_crystal') and inv:is_empty('fuel') then
			return 1
		else
			return 0
		end
	elseif listname == 'src' then
		if(stack:get_name() == 'bucket:bucket_water') and inv:is_empty('src') then
			return 1
		elseif (stack:get_name() == 'bucket:bucket_lava') and inv:is_empty('src') then
			return 1
        else
			return 0
		end
	elseif listname == 'dst' then
		return 0
	end
end

local function allow_metadata_inventory_move(pos, from_list, from_index, to_list, to_index, count, player)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local stack = inv:get_stack(from_list, from_index)
	return allow_metadata_inventory_put(pos, to_list, to_index, stack, player)
end

local function allow_metadata_inventory_take(pos, listname, index, stack, player)
	if core.is_protected(pos, player:get_player_name()) then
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


--This function is called with On_timer for Whirlpool_machine_active node
local function whirlpool_cycle_timer(pos)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local count = meta:get_int('countdown')
	if(count > 0) then
		meta:set_string('formspec', active_formspec(count / 10 * 100))
		meta:set_int('countdown', count - 1)
		return true
	else
		meta:set_string('formspec', inactive_formspec)
		swap_node(pos, 'falls:whirlpool_machine')
        local set = meta:get_string("whirl_set")
        if set == "water" then
            inv:set_stack('dst', 1, 'falls:bucket_turbulent')
        else
            inv:set_stack('dst', 1, 'falls:lava_turbulent')
        end
		return false
	end	
end

--
-- Node definitions
--

-- Inactive Whirpool Machine
core.register_node('falls:whirlpool_machine', {
	description = S('Whirlpool Machine'),
	tiles = {
        'whirlpool_machine_top.png',
        'whirlpool_machine_top.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_back.png',
        'whirlpool_machine_front.png',
    },
    use_texture_alpha = true,
	paramtype2        = 'facedir',
	is_ground_content = false,
	groups            = {cracky=2},
	drop              = 'falls:whirlpool_machine',
	sounds            = default.node_sound_stone_defaults(),

	can_dig = can_dig,

    on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('formspec', inactive_formspec)
		local inv = meta:get_inventory()
		inv:set_size('src' , 1)
		inv:set_size('fuel', 1)
		inv:set_size('dst' , 1)
	end,
	
	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		local inv  = meta:get_inventory()
        if(fields.lever) then 
			if(inv:contains_item('src', 'bucket:bucket_water') and inv:contains_item('fuel', 'quartz:quartz_crystal')) and inv:is_empty('dst') then
			    meta:set_int('countdown', 10) --for the node timer countdown
			    core.get_node_timer(pos):start(1.0)
			    inv:set_stack('src' , 1, '')
			    inv:set_stack('fuel', 1, '')
			    swap_node(pos, 'falls:whirlpool_machine_active')
			    meta:set_string('formspec', active_formspec(100))
                meta:set_string("whirl_set", "water")
				return 
			elseif(inv:contains_item('src', 'bucket:bucket_lava') and inv:contains_item('fuel', 'quartz:quartz_crystal')) and inv:is_empty('dst') then
			    meta:set_int('countdown', 10) --for the node timer countdown
			    core.get_node_timer(pos):start(1.0)
			    inv:set_stack('src' , 1, '')
			    inv:set_stack('fuel', 1, '')
			    swap_node(pos, 'falls:whirlpool_machine_active')
			    meta:set_string('formspec', active_formspec(100))
                meta:set_string("whirl_set", "lava")
				return 
            end
		end    
    end,
    
    allow_metadata_inventory_put = allow_metadata_inventory_put,
	allow_metadata_inventory_move = allow_metadata_inventory_move,
	allow_metadata_inventory_take = allow_metadata_inventory_take,
})

core.register_node('falls:whirlpool_machine_active', {
	description = S('Whirlpool Machine Active'),
	
	tiles = {
        'whirlpool_machine_top.png',
        'whirlpool_machine_top.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_side.png',
        {   image = 'whirlpool_machine_back_activated_animated.png',
            animation = {
                type     = 'vertical_frames',
                aspect_w = 16,
                aspect_h = 16,
                length   = 1.5
            }
        },
        {   image = 'whirlpool_machine_front_activated_animated.png',
            animation = {
                type     = 'vertical_frames',
                aspect_w = 16,
                aspect_h = 16,
                length   = 1.5
            }
        },
    },
    use_texture_alpha = true,
	paramtype2        = 'facedir',
	light_source      = 8,
	groups            = {not_in_creative_inventory=1},
	is_ground_content = false,
	drop              = 'falls:whirlpool_machine',
	sounds            = default.node_sound_stone_defaults(),
	on_timer          = whirlpool_cycle_timer,	
	
	--overwrite these functions while active
	allow_metadata_inventory_put = function()	return 0  end,
	allow_metadata_inventory_move = function()	return 0  end,
	allow_metadata_inventory_take = function()	return 0  end,
})

else
core.log("Whirlpool Default Loaded")
--
--Whirlpool Machine:    used to create turbulent water, allowing all other nodes to be crafted
--                      and runs on Mese Fragments

local function active_formspec(spin_percent)
	local formspec =
		'size[8,9]'..
        default.gui_bg..
        default.gui_bg_img..
        default.gui_slots..
        'image_button[3.5,1;1.5,2;lever_flip.png;lever;]'..
        'list[current_name;src;2.25,0.5;1,1;]'..
        'image[2.25,0.5;1,1;bucket_water_transparent.png]'..
        'image[2.25,1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc^[lowpart:'..
            math.max(10,100-spin_percent)..':whirlpool_machine_side_overlay.png]'..
        'list[current_name;fuel;2.25,2.5;1,1;]'..
        'image[2.25,2.5;1,1;mese_fragment_transparent.png]'..
        'list[current_name;dst;5.25,1.5;1,1;]'..
        'list[current_player;main;0,4.25;8,1;]'..
        'list[current_player;main;0,5.5;8,3;8]'..		
        'listring[current_name;dst]'..
        'listring[current_player;main]'..
        'listring[current_name;src]'..
        'listring[current_player;main]'..
        'listring[current_name;fuel]'..
        'listring[current_player;main]'
	return formspec
end

local inactive_formspec =
	'size[8,9]'..
	default.gui_bg..
	default.gui_bg_img..
	default.gui_slots..
	'label[3.75,0.6;Initiate]'..
	'image_button[3.5,1;1.5,2;lever.png;lever;]'..
	'list[current_name;src;2.25,0.5;1,1;]'..
	'image[2.25,0.5;1,1;bucket_water_transparent.png]'..
	'image[2.25,1.5;1,1;whirlpool_machine_side.png^[multiply:#cccccc]'..
	'list[current_name;fuel;2.25,2.5;1,1;]'..
	'image[2.25,2.5;1,1;mese_fragment_transparent.png]'..
	'list[current_name;dst;5.25,1.5;1,1;]'..
	'list[current_player;main;0,4.25;8,1;]'..
	'list[current_player;main;0,5.5;8,3;8]'..		
	'listring[current_name;dst]'..
	'listring[current_player;main]'..
	'listring[current_name;src]'..
	'listring[current_player;main]'..
	'listring[current_name;fuel]'..
	'listring[current_player;main]'


-- Node callback functions are the same for active and inactive whirlpool machines
-- Code originally modified from furnace.lua in default


local function can_dig(pos, player)
	local meta = core.get_meta(pos);
	local inv  = meta:get_inventory()
	return inv:is_empty('fuel') and inv:is_empty('dst') and inv:is_empty('src')
end

local function allow_metadata_inventory_put(pos, listname, index, stack, player)
	if core.is_protected(pos, player:get_player_name()) then
		return 0
	end
	local meta = core.get_meta(pos)
	local inv  = meta:get_inventory()
	if listname == 'fuel' then
		if (stack:get_name() == 'default:mese_crystal_fragment') and inv:is_empty('fuel') then
			return 1
		else
			return 0
		end
	elseif listname == 'src' then
		if(stack:get_name() == 'bucket:bucket_water') and inv:is_empty('src') then
			return 1
		elseif (stack:get_name() == 'bucket:bucket_lava') and inv:is_empty('src') then
			return 1
        else
			return 0
		end
	elseif listname == 'dst' then
		return 0
	end
end

local function allow_metadata_inventory_move(pos, from_list, from_index, to_list, to_index, count, player)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local stack = inv:get_stack(from_list, from_index)
	return allow_metadata_inventory_put(pos, to_list, to_index, stack, player)
end

local function allow_metadata_inventory_take(pos, listname, index, stack, player)
	if core.is_protected(pos, player:get_player_name()) then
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


--This function is called with On_timer for Whirlpool_machine_active node
local function whirlpool_cycle_timer(pos)
	local meta  = core.get_meta(pos)
	local inv   = meta:get_inventory()
	local count = meta:get_int('countdown')
	if(count > 0) then
		meta:set_string('formspec', active_formspec(count / 10 * 100))
		meta:set_int('countdown', count - 1)
		return true
	else
		meta:set_string('formspec', inactive_formspec)
		swap_node(pos, 'falls:whirlpool_machine')
        local set = meta:get_string("whirl_set")
        if set == "water" then
            inv:set_stack('dst', 1, 'falls:bucket_turbulent')
        else
            inv:set_stack('dst', 1, 'falls:lava_turbulent')
        end
		return false
	end	
end

--
-- Node definitions
--

-- Inactive Whirpool Machine
core.register_node('falls:whirlpool_machine', {
	description = S('Whirlpool Machine'),
	tiles = {
        'whirlpool_machine_top.png',
        'whirlpool_machine_top.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_back.png',
        'whirlpool_machine_front.png',
    },
    use_texture_alpha = true,
	paramtype2        = 'facedir',
	is_ground_content = false,
	groups            = {cracky=2},
	drop              = 'falls:whirlpool_machine',
	sounds            = default.node_sound_stone_defaults(),

	can_dig = can_dig,

    on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:set_string('formspec', inactive_formspec)
		local inv = meta:get_inventory()
		inv:set_size('src' , 1)
		inv:set_size('fuel', 1)
		inv:set_size('dst' , 1)
	end,
	
	on_receive_fields = function(pos, formname, fields, player)
		if core.is_protected(pos, player:get_player_name()) then
			return 0
		end
		local meta = core.get_meta(pos)
		local inv  = meta:get_inventory()
        if(fields.lever) then 
			if(inv:contains_item('src', 'bucket:bucket_water') and inv:contains_item('fuel', 'default:mese_crystal_fragment')) and inv:is_empty('dst') then
			    meta:set_int('countdown', 10) --for the node timer countdown
			    core.get_node_timer(pos):start(1.0)
			    inv:set_stack('src' , 1, '')
			    inv:set_stack('fuel', 1, '')
			    swap_node(pos, 'falls:whirlpool_machine_active')
			    meta:set_string('formspec', active_formspec(100))
                meta:set_string("whirl_set", "water")
				return 
			elseif(inv:contains_item('src', 'bucket:bucket_lava') and inv:contains_item('fuel', 'default:mese_crystal_fragment')) and inv:is_empty('dst') then
			    meta:set_int('countdown', 10) --for the node timer countdown
			    core.get_node_timer(pos):start(1.0)
			    inv:set_stack('src' , 1, '')
			    inv:set_stack('fuel', 1, '')
			    swap_node(pos, 'falls:whirlpool_machine_active')
			    meta:set_string('formspec', active_formspec(100))
                meta:set_string("whirl_set", "lava")
				return 
            end
		end    
    end,
    
    allow_metadata_inventory_put = allow_metadata_inventory_put,
	allow_metadata_inventory_move = allow_metadata_inventory_move,
	allow_metadata_inventory_take = allow_metadata_inventory_take,
})

core.register_node('falls:whirlpool_machine_active', {
	description = S('Whirlpool Machine Active'),
	
	tiles = {
        'whirlpool_machine_top.png',
        'whirlpool_machine_top.png',
        'whirlpool_machine_side.png',
        'whirlpool_machine_side.png',
        {   image = 'whirlpool_machine_back_activated_animated.png',
            animation = {
                type     = 'vertical_frames',
                aspect_w = 16,
                aspect_h = 16,
                length   = 1.5
            }
        },
        {   image = 'whirlpool_machine_front_activated_animated.png',
            animation = {
                type     = 'vertical_frames',
                aspect_w = 16,
                aspect_h = 16,
                length   = 1.5
            }
        },
    },
    use_texture_alpha = true,
	paramtype2        = 'facedir',
	light_source      = 8,
	groups            = {not_in_creative_inventory=1},
	is_ground_content = false,
	drop              = 'falls:whirlpool_machine',
	sounds            = default.node_sound_stone_defaults(),
	on_timer          = whirlpool_cycle_timer,	
	
	--overwrite these functions while active
	allow_metadata_inventory_put = function()	return 0  end,
	allow_metadata_inventory_move = function()	return 0  end,
	allow_metadata_inventory_take = function()	return 0  end,
})

end

--
-- LBMs
--

core.register_lbm({
	name 	  = 'falls:trigger_waterfalls',
	nodenames = {'falls:waterfall_block'},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos = core.deserialize(meta:get_string('minpos')),
			maxpos = core.deserialize(meta:get_string('maxpos')),
			minvel = core.deserialize(meta:get_string('minvel')),
			maxvel = core.deserialize(meta:get_string('maxvel')),
			minacc = core.deserialize(meta:get_string('minacc')),
			maxacc = core.deserialize(meta:get_string('maxacc')),
			minexptime = 3,
			maxexptime = 3,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture = 'water_white.png',
		})
		meta:set_int('spawner', id) --ID to remove spawner on node destruct
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_lbm({
	name      = 'falls:trigger_basins',
	nodenames = {'falls:basin'},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = core.deserialize(meta:get_string('minpos')),
            maxpos  = core.deserialize(meta:get_string('maxpos')),
            minvel  = core.deserialize(meta:get_string('minvel')),
            maxvel  = core.deserialize(meta:get_string('maxvel')),
            minacc  = core.deserialize(meta:get_string('minacc')),
            maxacc  = core.deserialize(meta:get_string('maxacc')),
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'water_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_lbm({
	name      = 'falls:trigger_fountains',
	nodenames = {'falls:fountain'},
	run_at_every_load = true,
	action = function(pos, node)
        local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
            maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
            minvel  = {x=0,y=5,z=0},
            maxvel  = {x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=-1},
            maxacc  = {x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'water_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_lbm({
	name 	  = 'falls:trigger_lavafalls',
	nodenames = {'falls:lavafall_block'},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
			amount = 325,
			time   = 10,
			minpos = core.deserialize(meta:get_string('minpos')),
			maxpos = core.deserialize(meta:get_string('maxpos')),
			minvel = core.deserialize(meta:get_string('minvel')),
			maxvel = core.deserialize(meta:get_string('maxvel')),
			minacc = core.deserialize(meta:get_string('minacc')),
			maxacc = core.deserialize(meta:get_string('maxacc')),
			minexptime = 3,
			maxexptime = 3,
			minsize = 0.5,
			maxsize = 1,
			collisiondetection = false,
			collision_removal  = false,
			vertical = false,
			texture = 'lava_white.png',
		})
		meta:set_int('spawner', id) --ID to remove spawner on node destruct
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_lbm({
	name      = 'falls:trigger_lava_basins',
	nodenames = {'falls:lava_basin'},
	run_at_every_load = true,
	action = function(pos, node)
		local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = core.deserialize(meta:get_string('minpos')),
            maxpos  = core.deserialize(meta:get_string('maxpos')),
            minvel  = core.deserialize(meta:get_string('minvel')),
            maxvel  = core.deserialize(meta:get_string('maxvel')),
            minacc  = core.deserialize(meta:get_string('minacc')),
            maxacc  = core.deserialize(meta:get_string('maxacc')),
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'lava_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

core.register_lbm({
	name      = 'falls:trigger_lava_fountains',
	nodenames = {'falls:lava_fountain'},
	run_at_every_load = true,
	action = function(pos, node)
        local meta = core.get_meta(pos)
        local id = core.add_particlespawner({
            amount  = 400,
            time    = 10,
            minpos  = {x=pos.x-.1,y=pos.y+0.5,z=pos.z-.1},
            maxpos  = {x=pos.x+.1,y=pos.y+0.5,z=pos.z+.1},
            minvel  = {x=0,y=5,z=0},
            maxvel  = {x=0,y=6,z=0},
            minacc  = {x=-1,y=-7,z=-1},
            maxacc  = {x=1,y=-7,z=1},
            minexptime = 1,
            maxexptime = 2,
            minsize = 0.5,
            maxsize = 1,
            collisiondetection = false,
            collision_removal  = false,
            vertical = false,
            texture  = 'lava_blue.png',
        })
		meta:set_int('spawner', id)
		core.get_node_timer(pos):start(10.0)
	end,
})

--
-- Crafting Recipes
--

core.register_craft({
	type   = 'shapeless',
	output = 'bucket:bucket_water 1',
	recipe = {'falls:bucket_turbulent'},
})

core.register_craft({
	type   = 'shapeless',
	output = 'bucket:bucket_lava 1',
	recipe = {'falls:lava_turbulent'},
})

core.register_craft({
	output = 'falls:waterfall_block 1',
	recipe = {
		{'default:mese_crystal_fragment'},
		{'falls:basin'},
	},
})

core.register_craft({
	output = 'falls:waterfall_block_inv 1',
	recipe = {
		{'default:glass'},
		{'falls:waterfall_block'},
	},
})

core.register_craft({
	output = 'falls:basin 1',
	recipe = {
		{'','falls:bucket_turbulent',''},
		{'default:sand','default:sand','default:sand'}
	},
	replacements = {{ 'falls:bucket_turbulent', 'bucket:bucket_empty'}}
})

core.register_craft({
	output = 'falls:basin_inv 1',
	recipe = {
		{'falls:basin'},
		{'default:glass'},
	},
})

core.register_craft({
	output = 'falls:fountain 1',
	recipe = {
		{'default:tin_ingot','default:steel_ingot','default:tin_ingot'},
		{'','falls:bucket_turbulent',''},
		{'default:tin_ingot','default:diamond','default:tin_ingot'}
	},
	replacements = {{ 'falls:bucket_turbulent', 'bucket:bucket_empty'}}
})

core.register_craft({
	output = 'falls:lavafall_block 1',
	recipe = {
		{'default:mese_crystal_fragment'},
		{'falls:lava_basin'},
	},
})

core.register_craft({
	output = 'falls:lavafall_block_inv 1',
	recipe = {
		{'default:glass'},
		{'falls:lavafall_block'},
	},
})

core.register_craft({
	output = 'falls:lava_basin 1',
	recipe = {
		{'','falls:lava_turbulent',''},
		{'default:sand','default:sand','default:sand'}
	},
	replacements = {{ 'falls:lava_turbulent', 'bucket:bucket_empty'}}
})

core.register_craft({
	output = 'falls:lava_basin_inv 1',
	recipe = {
		{'default:glass'},
		{'falls:lava_basin'},
	},
})

core.register_craft({
	output = 'falls:lava_fountain 1',
	recipe = {
		{'default:tin_ingot','default:steel_ingot','default:tin_ingot'},
		{'','falls:lava_turbulent',''},
		{'default:tin_ingot','default:diamond','default:tin_ingot'}
	},
	replacements = {{ 'falls:lava_turbulent', 'bucket:bucket_empty'}}
})

if core.get_modpath("quartz") and core.get_modpath("moreores") and core.get_modpath("titanium") then
core.register_craft({
	output = 'falls:whirlpool_machine',
	recipe = {
		{'default:steel_ingot', 'default:steel_ingot', 'default:steel_ingot'},
		{'moreores:mithril_ingot', 'default:glass', 'moreores:mithril_ingot'},
		{'default:diamond', 'titanium:titanium', 'default:diamond'}
	}
})
else
core.register_craft({
	output = 'falls:whirlpool_machine',
	recipe = {
		{'default:steel_ingot', 'default:steel_ingot', 'default:steel_ingot'},
		{'default:tin_ingot', 'default:glass', 'default:tin_ingot'},
		{'default:tin_ingot', 'default:diamond', 'default:tin_ingot'}
	}
})
end

if core.get_modpath("unified_inventory") then
    unified_inventory.register_craft_type('whirlpool_mach', {
        description = 'Whirlpool Machine',
        icon   = 'whirlpool_machine_front.png',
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
        output = 'falls:bucket_turbulent',
        type   = 'whirlpool_mach',
        items  = { 'bucket:bucket_water' },
        width  = 3,
    })

    unified_inventory.register_craft({
        output = 'falls:lava_turbulent',
        type   = 'whirlpool_mach',
        items  = { 'bucket:bucket_lava' },
        width  = 3,
    })
end