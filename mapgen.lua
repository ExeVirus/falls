--
-- Natural Waterfall & Basin Mapgen
--

local MIN_CLIFF_HEIGHT = 14   -- minimum vertical drop above water
local MAX_CLIFF_HEIGHT = 150   -- cap to skip v7 floatlands
local MAX_CLIFF_RUN    = 6    -- max horizontal blocks from top rim to water surface
local MIN_CLIFF_SLOPE  = 2.2  -- min height/run ratio (rejects gentle hills)
local MIN_SEPARATION   = 6   -- min blocks between waterfalls (1 per cliffline)
local MAX_RIVER_LENGTH = 28   -- max inland cut into cliff
local MIN_RIVER_LENGTH = 10   -- min solid depth required behind lip
local POND_MAX_DEPTH   = 9    -- max depth of carved inland pond
local SCAN_STEP        = 3    -- grid step for cliff search

local RAPID_SEPARATION = 20   -- spacing between jumping droplets in valleys rivers

-- Persistent per-world memory (survives restarts/reloads)
local storage = core.get_mod_storage()
local spawned_falls = core.deserialize(storage:get_string("spawned_falls")) or {}

local function is_far_enough(x, z, min_dist)
	local min_sq = min_dist * min_dist
	for i = 1, #spawned_falls do
		local p = spawned_falls[i]
		local dx = x - p.x
		local dz = z - p.z
		if (dx * dx + dz * dz) < min_sq then
			return false
		end
	end
	return true
end

local function record_fall(x, z)
	spawned_falls[#spawned_falls + 1] = { x = x, z = z }
	storage:set_string("spawned_falls", core.serialize(spawned_falls))
end

-- Content ID lookup tables
local c_air, c_ignore
local c_water, c_river_water
local c_gravel
local is_air = {}
local is_water = {}
local is_river_water = {}
local is_any_water = {}
local is_solid_terrain = {}

local mg_name = "v7"
local water_level = 1

core.register_on_mods_loaded(function()
	mg_name = core.get_mapgen_setting("mg_name") or "v7"
	water_level = tonumber(core.get_mapgen_setting("water_level")) or 1

	c_air = core.get_content_id("air")
	c_ignore = core.get_content_id("ignore")
	c_water = core.get_content_id("default:water_source")
	c_gravel = core.get_content_id("default:gravel")

	is_air[c_air] = true
	is_water[c_water] = true
	is_any_water[c_water] = true

	if core.registered_nodes["default:water_flowing"] then
		local cf = core.get_content_id("default:water_flowing")
		is_water[cf] = true
		is_any_water[cf] = true
	end
	if core.registered_nodes["default:river_water_source"] then
		c_river_water = core.get_content_id("default:river_water_source")
		is_river_water[c_river_water] = true
		is_any_water[c_river_water] = true
	end
	if core.registered_nodes["default:river_water_flowing"] then
		local crf = core.get_content_id("default:river_water_flowing")
		is_river_water[crf] = true
		is_any_water[crf] = true
	end

	for name, def in pairs(core.registered_nodes) do
		local g = def.groups or {}
		if def.walkable ~= false
			and def.drawtype == "normal"
			and not g.tree
			and not g.leaves
			and not g.wood
			and not g.flora
		then
			is_solid_terrain[core.get_content_id(name)] = true
		end
	end
end)

local function scan_column(data, area, x, z, min_y, max_y)
	for y = max_y, min_y, -1 do
		local cid = data[area:index(x, y, z)]
		if cid ~= c_ignore then
			if is_any_water[cid] then
				return y, (is_river_water[cid] and "river_water" or "water")
			elseif is_solid_terrain[cid] then
				return y, "solid"
			end
		end
	end
	return nil, nil
end

local function is_solid_column_range(data, area, x, z, y_bot, y_top)
	for y = y_bot, y_top do
		if not is_solid_terrain[data[area:index(x, y, z)]] then
			return false
		end
	end
	return true
end

local CARDINALS = {
	{ dx =  1, dz =  0, angle = 0   },
	{ dx =  0, dz =  1, angle = 90  },
	{ dx = -1, dz =  0, angle = 180 },
	{ dx =  0, dz = -1, angle = 270 },
}

local vm_data = {}

-- Place waterfall nodes across the 3-5 node lip and basin nodes at the bottom
local function init_natural_waterfall(wf_data)
	local dir = wf_data.dir
	local water_y = wf_data.water_y
	local bottom_y = wf_data.bottom_y
	local drop_h = water_y - bottom_y
	local splash_dist = wf_data.splash_dist
	local basin_name = wf_data.is_river and "falls:river_basin_natural" or "falls:basin_natural"

	for _, lip in ipairs(wf_data.lips) do
		local wf_pos = { x = lip.x + dir.dx, y = water_y - 1, z = lip.z + dir.dz }
		core.set_node(wf_pos, { name = "falls:waterfall_natural" })

		local arc_dist = math.max(1.0, (lip.hit_k or splash_dist) - 0.5)
		local kin = falls.compute_waterfall_kinematics(
			wf_pos,
			dir.angle,
			drop_h,
			arc_dist,
			1.0,
			0.55
		)
		local wf_meta = core.get_meta(wf_pos)
		wf_meta:set_string("minpos", core.serialize(kin.minpos))
		wf_meta:set_string("maxpos", core.serialize(kin.maxpos))
		wf_meta:set_string("minvel", core.serialize(kin.minvel))
		wf_meta:set_string("maxvel", core.serialize(kin.maxvel))
		wf_meta:set_string("minacc", core.serialize(kin.minacc))
		wf_meta:set_string("maxacc", core.serialize(kin.maxacc))
		wf_meta:set_float("minexptime", kin.minexptime)
		wf_meta:set_float("maxexptime", kin.maxexptime)
		wf_meta:set_float("minsize", 1.3)
		wf_meta:set_float("maxsize", 2.5)
		wf_meta:set_int("glow", 2)
		wf_meta:set_int("amount", kin.amount)
		wf_meta:set_string("texture", "water_white.png")
		falls.start_spawner_from_meta(wf_pos, "water_white.png", kin.amount, kin.minexptime, kin.maxexptime, 1.3, 2.5)
		core.get_node_timer(wf_pos):start(10.0)
	end

	for _, bpos in ipairs(wf_data.basins) do
		local existing = core.get_node(bpos).name
		if existing == "default:water_source" or existing == "default:river_water_source"
			or existing == "default:water_flowing" or existing == "default:river_water_flowing"
		then
			core.set_node(bpos, { name = basin_name })
			local b_meta = core.get_meta(bpos)
			b_meta:set_string("minpos", core.serialize({ x = bpos.x - 0.55, y = bpos.y + 0.5, z = bpos.z - 0.55 }))
			b_meta:set_string("maxpos", core.serialize({ x = bpos.x + 0.55, y = bpos.y + 0.5, z = bpos.z + 0.55 }))
			b_meta:set_string("minvel", core.serialize({ x = -0.6, y = 4.5, z = -0.6 }))
			b_meta:set_string("maxvel", core.serialize({ x =  0.6, y = 6.8, z =  0.6 }))
			b_meta:set_string("minacc", core.serialize({ x = -1.2, y = -7.5, z = -1.2 }))
			b_meta:set_string("maxacc", core.serialize({ x =  1.2, y = -7.5, z =  1.2 }))
			b_meta:set_float("minexptime", 1.0)
			b_meta:set_float("maxexptime", 1.7)
			b_meta:set_float("minsize", 1.0)
			b_meta:set_float("maxsize", 2.1)
			b_meta:set_int("glow", 2)
			b_meta:set_int("amount", 600)
			b_meta:set_string("texture", "water_white.png")
			falls.start_spawner_from_meta(bpos, "water_white.png", 600, 1.0, 1.7, 1.0, 2.1)
			core.get_node_timer(bpos):start(10.0)
		end
	end
end

local function init_river_rapid_basin(pos)
	core.set_node(pos, { name = "falls:river_basin_natural" })
	local meta = core.get_meta(pos)
	meta:set_string("minpos", core.serialize({ x = pos.x - 0.35, y = pos.y + 0.45, z = pos.z - 0.35 }))
	meta:set_string("maxpos", core.serialize({ x = pos.x + 0.35, y = pos.y + 0.45, z = pos.z + 0.35 }))
	meta:set_string("minvel", core.serialize({ x = -0.4, y = 2.2, z = -0.4 }))
	meta:set_string("maxvel", core.serialize({ x =  0.4, y = 3.6, z =  0.4 }))
	meta:set_string("minacc", core.serialize({ x = -0.5, y = -7.0, z = -0.5 }))
	meta:set_string("maxacc", core.serialize({ x =  0.5, y = -7.0, z =  0.5 }))
	meta:set_float("minexptime", 0.6)
	meta:set_float("maxexptime", 1.1)
	meta:set_float("minsize", 0.7)
	meta:set_float("maxsize", 1.4)
	meta:set_int("glow", 1)
	meta:set_int("amount", 260)
	meta:set_string("texture", "water_white.png")
	falls.start_spawner_from_meta(pos, "water_white.png", 260, 0.6, 1.1, 0.7, 1.4)
	core.get_node_timer(pos):start(10.0)
end

-- Check if column (lx, lz) at height ly drops cleanly down to water within MAX_CLIFF_RUN
-- (works for sheer cliffs, stepped cliffs, and overhangs!)
local function check_rim_drop(data, area, minp, maxp, lx, ly, lz, dir)
	local hit_k, bottom_y, wkind
	for k = 1, MAX_CLIFF_RUN do
		local fx = lx + dir.dx * k
		local fz = lz + dir.dz * k
		if fx < minp.x + 1 or fx > maxp.x - 1 or fz < minp.z + 1 or fz > maxp.z - 1 then
			return nil
		end
		local fy, fkind = scan_column(data, area, fx, fz, minp.y, maxp.y - 1)
		if fkind == "water" or fkind == "river_water" then
			hit_k = k
			bottom_y = fy
			wkind = fkind
			break
		elseif not fy or fy > ly - 2 then
			return nil
		end
	end

	if not hit_k then
		return nil
	end

	local drop_h = ly - bottom_y
	if drop_h < MIN_CLIFF_HEIGHT or drop_h > MAX_CLIFF_HEIGHT then
		return nil
	end
	if (drop_h / hit_k) < MIN_CLIFF_SLOPE then
		return nil
	end

	local total_d = math.max(1.0, hit_k)
	for k = 1, hit_k - 1 do
		local fx = lx + dir.dx * k
		local fz = lz + dir.dz * k
		local fy = scan_column(data, area, fx, fz, minp.y, maxp.y - 1)
		if fy then
			local frac = (k - 0.3) / total_d
			local arc_y = ly - drop_h * (frac * frac)
			if k == 1 and fy > ly - 2 then
				return nil
			end
			if fy > arc_y - 1 then
				return nil
			end
		end
	end

	return hit_k, bottom_y, wkind
end

-- Try planning a 3-wide (lip_half_w=1) or 5-wide (lip_half_w=2) waterfall & pond
local function try_width_plan(data, area, minp, maxp, cx, surf_y, cz, dir, px, pz, bottom_y, wkind, lip_half_w)
	local edge_s = {}
	local hit_ks = {}
	local min_lip_y = surf_y
	local min_edge_s = 99

	for w = -lip_half_w, lip_half_w do
		local found_w = false
		for s = -3, 3 do
			local lx = cx + px * w + dir.dx * s
			local lz = cz + pz * w + dir.dz * s
			if lx < minp.x + 3 or lx > maxp.x - 3 or lz < minp.z + 3 or lz > maxp.z - 3 then
				return nil
			end

			local ly, lkind = scan_column(data, area, lx, lz, minp.y + 4, maxp.y - 2)
			if lkind == "solid" and ly >= bottom_y + MIN_CLIFF_HEIGHT and math.abs(ly - surf_y) <= 3 then
				local hk, by, wk = check_rim_drop(data, area, minp, maxp, lx, ly, lz, dir)
				if hk and by == bottom_y and wk == wkind then
					edge_s[w] = s
					hit_ks[w] = hk
					if ly < min_lip_y then min_lip_y = ly end
					if s < min_edge_s then min_edge_s = s end
					found_w = true
					break
				end
			end
		end
		if not found_w then
			return nil
		end
	end

	local water_y = min_lip_y
	if (water_y - bottom_y) < MIN_CLIFF_HEIGHT then
		return nil
	end

	-- Verify every lip column has open air at (lip + dir, water_y - 1) and solid rock right at water_y - 1 under the lip
	for w = -lip_half_w, lip_half_w do
		local lx = cx + px * w + dir.dx * edge_s[w]
		local lz = cz + pz * w + dir.dz * edge_s[w]
		local fx = lx + dir.dx
		local fz = lz + dir.dz
		local fy = scan_column(data, area, fx, fz, minp.y, maxp.y - 1)
		if fy and fy > water_y - 2 then
			return nil
		end
		-- Need at least 1 solid rock block under the lip water (water_y - 1)
		if not is_solid_terrain[data[area:index(lx, water_y - 1, lz)]] then
			return nil
		end
	end

	-- Validate curved lip zone from anchor_s (= min_edge_s) forward to each edge_s[w]
	local anchor_s = min_edge_s
	local lip_cells = {}

	for w = -lip_half_w, lip_half_w do
		for s = anchor_s, edge_s[w] do
			local col_x = cx + px * w + dir.dx * s
			local col_z = cz + pz * w + dir.dz * s
			if col_x < minp.x + 2 or col_x > maxp.x - 2 or col_z < minp.z + 2 or col_z > maxp.z - 2 then
				return nil
			end
			-- Allow depth 2 or 1 (for thin overhangs) in the lip zone
			local water_bot = nil
			for d = 2, 1, -1 do
				local wb = water_y - d + 1
				local fl = wb - 1
				if fl >= minp.y and is_solid_terrain[data[area:index(col_x, fl, col_z)]]
					and is_solid_column_range(data, area, col_x, col_z, fl, water_y)
				then
					water_bot = wb
					break
				end
			end
			if not water_bot then
				return nil
			end
			lip_cells[#lip_cells + 1] = { x = col_x, z = col_z, water_bot = water_bot }
		end
	end

	-- Verify solid flanking walls at w = -(lip_half_w+1) and +(lip_half_w+1) starting from anchor_s
	-- (and also at edge_s of the outermost lip columns if they extend past anchor_s)
	for _, side_info in ipairs({
		{ side_w = -(lip_half_w + 1), max_check_s = edge_s[-lip_half_w] },
		{ side_w =  (lip_half_w + 1), max_check_s = edge_s[ lip_half_w] },
	}) do
		for s = anchor_s, side_info.max_check_s do
			local sx = cx + px * side_info.side_w + dir.dx * s
			local sz = cz + pz * side_info.side_w + dir.dz * s
			if sx < minp.x + 1 or sx > maxp.x - 1 or sz < minp.z + 1 or sz > maxp.z - 1 then
				return nil
			end
			if not is_solid_column_range(data, area, sx, sz, math.max(minp.y, water_y - 2), water_y) then
				return nil
			end
		end
	end

	-- March inland from anchor_s (s_in = 1 .. MAX_RIVER_LENGTH) with full 3-sided containment check
	local slices = {}
	local valid_len = 0

	for s_in = 1, MAX_RIVER_LENGTH do
		local progress = s_in / MAX_RIVER_LENGTH
		local desired_hw = (s_in <= 3) and lip_half_w or math.floor(lip_half_w + math.sin(progress * math.pi) * 2.0 + 0.5)
		local desired_depth = (s_in <= 2) and 2 or math.floor(2 + math.sin(progress * math.pi) * (POND_MAX_DEPTH - 2) + 0.5)
		local cur_s = anchor_s - s_in

		local fitted = nil
		for hw = desired_hw, lip_half_w, -1 do
			for depth = desired_depth, 1, -1 do
				local water_bot = math.max(minp.y + 2, water_y - depth + 1)
				local floor_y = water_bot - 1
				local ok = true

				-- Check left & right bank walls (must be naturally solid from floor_y to water_y)
				for _, bank_w in ipairs({ -(hw + 1), (hw + 1) }) do
					local bx = cx + px * bank_w + dir.dx * cur_s
					local bz = cz + pz * bank_w + dir.dz * cur_s
					if bx < minp.x + 1 or bx > maxp.x - 1 or bz < minp.z + 1 or bz > maxp.z - 1 then
						ok = false
						break
					end
					if not is_solid_column_range(data, area, bx, bz, floor_y, water_y) then
						ok = false
						break
					end
				end

				-- Check floor and inland cliff solidity across channel width
				if ok then
					for w = -hw, hw do
						local col_x = cx + px * w + dir.dx * cur_s
						local col_z = cz + pz * w + dir.dz * cur_s
						if col_x < minp.x + 1 or col_x > maxp.x - 1 or col_z < minp.z + 1 or col_z > maxp.z - 1 then
							ok = false
							break
						end
						if not is_solid_column_range(data, area, col_x, col_z, floor_y, water_y) then
							ok = false
							break
						end
					end
				end

				if ok then
					fitted = { s_in = s_in, cur_s = cur_s, hw = hw, depth = depth, water_bot = water_bot, floor_y = floor_y }
					break
				end
			end
			if fitted then break end
		end

		if not fitted then
			break
		end

		slices[#slices + 1] = fitted
		valid_len = s_in
	end

	if valid_len < MIN_RIVER_LENGTH then
		return nil
	end

	-- Verify solid back wall behind final slice so pond never overflows out the back
	while #slices >= MIN_RIVER_LENGTH do
		local last = slices[#slices]
		local back_s = last.cur_s - 1
		local back_ok = true
		for w = -(last.hw + 1), (last.hw + 1) do
			local bx = cx + px * w + dir.dx * back_s
			local bz = cz + pz * w + dir.dz * back_s
			if bx < minp.x + 1 or bx > maxp.x - 1 or bz < minp.z + 1 or bz > maxp.z - 1 then
				back_ok = false
				break
			end
			if not is_solid_column_range(data, area, bx, bz, last.floor_y, water_y) then
				back_ok = false
				break
			end
		end
		if back_ok then
			break
		end
		slices[#slices] = nil
	end

	if #slices < MIN_RIVER_LENGTH then
		return nil
	end

	return {
		cx = cx,
		cz = cz,
		dir = dir,
		px = px,
		pz = pz,
		water_y = water_y,
		bottom_y = bottom_y,
		drop_h = water_y - bottom_y,
		lip_half_w = lip_half_w,
		edge_s = edge_s,
		hit_ks = hit_ks,
		c_hit_k = hit_ks[0],
		lip_cells = lip_cells,
		slices = slices,
		is_river = (wkind == "river_water"),
	}
end

-- Snap (cx, cz) onto the actual cliff/overhang rim, then plan the tallest valid waterfall
local function plan_cliff_waterfall(data, area, minp, maxp, cx, surf_y, cz, dir)
	local px = -dir.dz
	local pz = dir.dx

	-- Snap forward 0..3 blocks along dir to catch the exact cliff/overhang rim even with SCAN_STEP > 1
	local rim_x, rim_y, rim_z = nil, nil, nil
	local c_hit_k, bottom_y, wkind = nil, nil, nil

	for step = 0, 3 do
		local tx = cx + dir.dx * step
		local tz = cz + dir.dz * step
		if tx < minp.x + 3 or tx > maxp.x - 3 or tz < minp.z + 3 or tz > maxp.z - 3 then
			break
		end
		local ty, tkind = scan_column(data, area, tx, tz, minp.y + 4, maxp.y - 2)
		if tkind == "solid" and ty >= water_level + MIN_CLIFF_HEIGHT and math.abs(ty - surf_y) <= 3 then
			local hk, by, wk = check_rim_drop(data, area, minp, maxp, tx, ty, tz, dir)
			if hk then
				rim_x, rim_y, rim_z = tx, ty, tz
				c_hit_k, bottom_y, wkind = hk, by, wk
				break
			end
		elseif tkind == "water" or tkind == "river_water" then
			break
		end
	end

	if not rim_x then
		return nil
	end

	-- Reject mid-cliff shelves: if terrain 1..3 blocks inland rises steeply (>= rim_y + 5), skip!
	for s_back = 1, 3 do
		local bx = rim_x - dir.dx * s_back
		local bz = rim_z - dir.dz * s_back
		if bx < minp.x + 2 or bx > maxp.x - 2 or bz < minp.z + 2 or bz > maxp.z - 2 then
			return nil
		end
		local by, bkind = scan_column(data, area, bx, bz, minp.y, maxp.y - 1)
		if bkind ~= "solid" or not by or by >= rim_y + 5 then
			return nil
		end
	end

	local drop_h = rim_y - bottom_y
	-- Try 5-wide first on tall cliffs (>= 22), falling back to 3-wide if headland is narrow/curved
	if drop_h >= 22 then
		local plan5 = try_width_plan(data, area, minp, maxp, rim_x, rim_y, rim_z, dir, px, pz, bottom_y, wkind, 2)
		if plan5 then
			return plan5
		end
	end

	return try_width_plan(data, area, minp, maxp, rim_x, rim_y, rim_z, dir, px, pz, bottom_y, wkind, 1)
end

local function execute_carve(data, area, maxp, plan)
	local fill_cid = (plan.is_river and c_river_water) or c_water
	local dir = plan.dir
	local px, pz = plan.px, plan.pz
	local water_y = plan.water_y
	local top_y = maxp.y

	-- 1. Carve curved lip zone
	for _, cell in ipairs(plan.lip_cells) do
		for y = water_y + 1, top_y do
			local idx = area:index(cell.x, y, cell.z)
			if data[idx] ~= c_ignore then
				data[idx] = c_air
			end
		end
		for y = cell.water_bot, water_y do
			data[area:index(cell.x, y, cell.z)] = fill_cid
		end
	end

	-- 2. Carve inland river & deep pond
	for _, sl in ipairs(plan.slices) do
		for w = -sl.hw, sl.hw do
			local col_x = plan.cx + px * w + dir.dx * sl.cur_s
			local col_z = plan.cz + pz * w + dir.dz * sl.cur_s

			for y = water_y + 1, top_y do
				local idx = area:index(col_x, y, col_z)
				if data[idx] ~= c_ignore then
					data[idx] = c_air
				end
			end
			for y = sl.water_bot, water_y do
				data[area:index(col_x, y, col_z)] = fill_cid
			end
			if sl.depth >= 4 and (sl.s_in + w) % 3 == 0 then
				data[area:index(col_x, sl.floor_y, col_z)] = c_gravel
			end
		end
	end

	local lips = {}
	local basins = {}
	for w = -plan.lip_half_w, plan.lip_half_w do
		local lx = plan.cx + px * w + dir.dx * plan.edge_s[w]
		local lz = plan.cz + pz * w + dir.dz * plan.edge_s[w]
		local hk = plan.hit_ks[w]
		lips[#lips + 1] = { x = lx, y = water_y, z = lz, hit_k = hk }

		basins[#basins + 1] = {
			x = lx + dir.dx * hk,
			y = plan.bottom_y,
			z = lz + dir.dz * hk,
		}
		basins[#basins + 1] = {
			x = lx + dir.dx * (hk + 1),
			y = plan.bottom_y,
			z = lz + dir.dz * (hk + 1),
		}
	end

	return {
		dir = dir,
		water_y = water_y,
		bottom_y = plan.bottom_y,
		splash_dist = plan.c_hit_k,
		is_river = plan.is_river,
		lips = lips,
		basins = basins,
	}
end

core.register_on_generated(function(minp, maxp, blockseed)
	if mg_name == "singlenode" then
		return
	end
	if maxp.y < water_level then
		return
	end
	if mg_name ~= "valleys" and minp.y > water_level + 120 then
		return
	end

	local vm, emin, emax = core.get_mapgen_object("voxelmanip")
	if not vm then
		return
	end
	local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
	vm:get_data(vm_data)

	local modified = false
	local best_plan = nil
	local best_score = -1

	--
	-- 1. Scan entire chunk and pick the TALLEST / BEST valid top-rim cliff waterfall
	--
	local margin = 5
	for z = minp.z + margin, maxp.z - margin, SCAN_STEP do
		for x = minp.x + margin, maxp.x - margin, SCAN_STEP do
			if is_far_enough(x, z, MIN_SEPARATION) then
				local surf_y, kind = scan_column(vm_data, area, x, z, minp.y + 4, maxp.y - 2)
				if kind == "solid" and surf_y >= water_level + MIN_CLIFF_HEIGHT then
					for _, dir in ipairs(CARDINALS) do
						local plan = plan_cliff_waterfall(vm_data, area, minp, maxp, x, surf_y, z, dir)
						if plan then
							local score = plan.drop_h * 10 + #plan.slices + plan.lip_half_w * 5
							if score > best_score then
								best_score = score
								best_plan = plan
							end
						end
					end
				end
			end
		end
	end

	local wf_init_data = nil
	if best_plan then
        core.log("action", string.format("[falls] Spawned %d-wide waterfall at (%d, %d, %d) height=%d",
    best_plan.lip_half_w * 2 + 1, best_plan.cx, best_plan.water_y, best_plan.cz, best_plan.drop_h))
		wf_init_data = execute_carve(vm_data, area, maxp, best_plan)
		record_fall(best_plan.cx, best_plan.cz)
		modified = true
	end

	--
	-- 2. Valleys River Rapids (Jumping droplets along river slopes)
	--
	local pending_rapids = {}
	if mg_name == "valleys" and c_river_water then
		local chunk_rapids = {}
		local r_min_sq = RAPID_SEPARATION * RAPID_SEPARATION

		for z = minp.z + 3, maxp.z - 3, 4 do
			for x = minp.x + 3, maxp.x - 3, 4 do
				local ry, rkind = scan_column(vm_data, area, x, z, minp.y + 1, maxp.y - 1)
				if rkind == "river_water" and is_air[vm_data[area:index(x, ry + 1, z)]] then
					local is_cascade = false
					for _, dir in ipairs(CARDINALS) do
						local nx = x + dir.dx * 2
						local nz = z + dir.dz * 2
						local ny, nkind = scan_column(vm_data, area, nx, nz, minp.y, ry)
						if nkind == "river_water" and ny <= ry - 1 then
							is_cascade = true
							break
						end
					end

					if is_cascade then
						local spaced = true
						for i = 1, #chunk_rapids do
							local rp = chunk_rapids[i]
							local dx = x - rp.x
							local dz = z - rp.z
							if (dx * dx + dz * dz) < r_min_sq then
								spaced = false
								break
							end
						end
						if spaced then
							chunk_rapids[#chunk_rapids + 1] = { x = x, z = z }
							pending_rapids[#pending_rapids + 1] = { x = x, y = ry, z = z }
						end
					end
				end
			end
		end
	end

	if modified then
		vm:set_data(vm_data)
		vm:calc_lighting()
		vm:update_liquids()
		vm:write_to_map()
	end

	if wf_init_data then
		init_natural_waterfall(wf_init_data)
	end

	for _, rp in ipairs(pending_rapids) do
		init_river_rapid_basin(rp)
	end
end)