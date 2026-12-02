--
-- Natural Waterfall & Basin Mapgen
--

local compat = falls.compat

local MIN_CLIFF_HEIGHT = 14   -- minimum vertical drop above water
local MAX_CLIFF_HEIGHT = 150  -- cap to skip v7 floatlands
local MAX_CLIFF_RUN    = 24   -- max horizontal blocks from top rim to bottom landing
local MIN_CLIFF_SLOPE  = 1.8  -- min height/run ratio (rejects gentle hills)
local MIN_SEPARATION   = 20   -- min blocks between waterfalls (1 per cliffline)
local MAX_RIVER_LENGTH = 24   -- max inland cut into cliff
local MIN_RIVER_LENGTH = 5    -- min solid depth required behind lip
local POND_MAX_DEPTH   = 9    -- max depth of carved inland pond
local SCAN_STEP        = 3    -- grid step for cliff search

local ALLOW_DRY_PLUNGE_POOLS = true -- set false to only spawn waterfalls into existing water
local MIN_DRY_CLIFF_HEIGHT   = 50   -- min drop height for dry-landing plunge pools
local DRY_POOL_CHANCE        = 0.50 -- 50% of eligible dry cliffs
local DRY_POOL_SEPARATION    = 100  -- min spacing around dry plunge pools

local MAX_CROSS_CANDIDATES = 4 -- max cross-chunk cliff candidates to try per high chunk

-- Persistent per-world memory (survives restarts/reloads)
local storage = core.get_mod_storage()
local spawned_falls = core.deserialize(storage:get_string("spawned_falls")) or {}
local pending_falls = {}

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
	for i = 1, #pending_falls do
		local p = pending_falls[i]
		local dx = x - p.x
		local dz = z - p.z
		if (dx * dx + dz * dz) < min_sq then
			return false
		end
	end
	return true
end

local function is_dry_pool_allowed(cx, cz, drop_h)
	if not ALLOW_DRY_PLUNGE_POOLS or drop_h < MIN_DRY_CLIFF_HEIGHT then
		return false
	end
	if not is_far_enough(cx, cz, DRY_POOL_SEPARATION) then
		return false
	end
	local bx = math.floor(cx / 32)
	local bz = math.floor(cz / 32)
	local h = (math.abs(bx * 374761393 + bz * 668265263) % 1000003) % 1000
	return (h / 1000) < DRY_POOL_CHANCE
end

local function add_pending_fall(x, z)
	local entry = { x = x, z = z }
	pending_falls[#pending_falls + 1] = entry
	return entry
end

local function remove_pending_fall(entry)
	for i = 1, #pending_falls do
		if pending_falls[i] == entry then
			table.remove(pending_falls, i)
			return
		end
	end
end

local function release_all_pending(candidates, start_idx)
	for i = start_idx, #candidates do
		if candidates[i].pending_entry then
			remove_pending_fall(candidates[i].pending_entry)
			candidates[i].pending_entry = nil
		end
	end
end

local function record_fall(x, z)
	spawned_falls[#spawned_falls + 1] = { x = x, z = z }
	storage:set_string("spawned_falls", core.serialize(spawned_falls))
end

-- Content ID lookup tables
local c_air, c_ignore
local c_water, c_river_water
local c_lip_water, c_river_lip_water
local c_gravel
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
	c_lip_water = core.get_content_id("falls:lip_water_natural")
	c_river_lip_water = core.get_content_id("falls:river_lip_water_natural")

	local water_src = compat.first_node({
		"default:water_source",
		"mcl_core:water_source",
		"nc_terrain:water_source",
	})
	if water_src then
		c_water = core.get_content_id(water_src)
		is_water[c_water] = true
		is_any_water[c_water] = true
	end

	local water_flow = compat.first_node({
		"default:water_flowing",
		"mcl_core:water_flowing",
		"nc_terrain:water_flowing",
	})
	if water_flow then
		local cf = core.get_content_id(water_flow)
		is_water[cf] = true
		is_any_water[cf] = true
	end

	local rwater_src = compat.first_node({
		"default:river_water_source",
		"mclx_core:river_water_source",
	})
	if rwater_src then
		c_river_water = core.get_content_id(rwater_src)
		is_river_water[c_river_water] = true
		is_any_water[c_river_water] = true
	end

	local rwater_flow = compat.first_node({
		"default:river_water_flowing",
		"mclx_core:river_water_flowing",
	})
	if rwater_flow then
		local crf = core.get_content_id(rwater_flow)
		is_river_water[crf] = true
		is_any_water[crf] = true
	end

	local gravel_name = compat.first_node({
		"default:gravel",
		"mcl_core:gravel",
		"nc_terrain:gravel",
	})
	if gravel_name then
		c_gravel = core.get_content_id(gravel_name)
	end

	is_water[c_lip_water] = true
	is_any_water[c_lip_water] = true
	is_river_water[c_river_lip_water] = true
	is_any_water[c_river_lip_water] = true

	for name, def in pairs(core.registered_nodes) do
		local g = def.groups or {}
		local cid = core.get_content_id(name)
		if g.water and (def.liquidtype == "source" or def.liquidtype == "flowing") and not name:match("^falls:") then
			is_any_water[cid] = true
			if g.river_water or name:find("river") then
				is_river_water[cid] = true
				if not c_river_water and def.liquidtype == "source" then
					c_river_water = cid
				end
			else
				is_water[cid] = true
				if not c_water and def.liquidtype == "source" then
					c_water = cid
				end
			end
		elseif def.walkable ~= false
			and def.drawtype == "normal"
			and not g.tree
			and not g.log
			and not g.leaves
			and not g.leaf_decay
			and not g.wood
			and not g.flora
			and not g.plant
			and not g.flower
		then
			is_solid_terrain[cid] = true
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

local function is_solid_or_water_range(data, area, x, z, y_bot, y_top)
	for y = y_bot, y_top do
		local cid = data[area:index(x, y, z)]
		if not is_solid_terrain[cid] and not is_any_water[cid] then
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

	local lip_wf_positions = {}
	local lip_first_basins = {}

	for idx, lip in ipairs(wf_data.lips) do
		local wf_pos = { x = lip.x + dir.dx, y = water_y - 1, z = lip.z + dir.dz }
		lip_wf_positions[idx] = wf_pos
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
		compat.start_node_timer(wf_pos, 8.0)
	end

	for _, binfo in ipairs(wf_data.basins) do
		local bpos = { x = binfo.x, y = binfo.y, z = binfo.z }
		local existing = core.get_node(bpos).name
		local existing_cid = core.registered_nodes[existing] and core.get_content_id(existing)
		if existing_cid and is_any_water[existing_cid] and not existing:match("^falls:") then
			local wf_pos = lip_wf_positions[binfo.lip_idx]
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
			if wf_pos then
				b_meta:set_string("linked_wf", core.serialize(wf_pos))
				if not lip_first_basins[binfo.lip_idx] then
					lip_first_basins[binfo.lip_idx] = bpos
					core.get_meta(wf_pos):set_string("linked_basin", core.serialize(bpos))
				end
			end
			falls.start_spawner_from_meta(bpos, "water_white.png", 600, 1.0, 1.7, 1.0, 2.1)
			compat.start_node_timer(bpos, 8.0)
		end
	end
end

local function validate_drop_arc(data, area, bounds_min, scan_top, lx, ly, lz, dir, hit_k, bottom_y)
	local drop_h = ly - bottom_y
	if drop_h < MIN_CLIFF_HEIGHT or drop_h > MAX_CLIFF_HEIGHT then
		return false
	end
	if (drop_h / hit_k) < MIN_CLIFF_SLOPE then
		return false
	end

	local total_d = math.max(1.0, hit_k)
	for k = 1, hit_k - 1 do
		local fx = lx + dir.dx * k
		local fz = lz + dir.dz * k
		local fy = scan_column(data, area, fx, fz, bounds_min.y, scan_top)
		if fy then
			local frac = k / total_d
			local arc_y = ly - drop_h * (frac * frac)
			if k == 1 then
				if fy > ly - 2 then
					return false
				end
			elseif fy > arc_y + 1 then
				return false
			end
		end
	end
	return true
end

-- Check if column (lx, lz) at height ly drops cleanly down to water (or a tall dry landing) within MAX_CLIFF_RUN
local function check_rim_drop(data, area, bounds_min, bounds_max, lx, ly, lz, dir)
	local hit_k, bottom_y, wkind
	local land_k, land_y
	local scan_top = math.min(bounds_max.y - 1, ly + 3)

	for k = 1, MAX_CLIFF_RUN do
		local fx = lx + dir.dx * k
		local fz = lz + dir.dz * k
		if fx < bounds_min.x + 1 or fx > bounds_max.x - 1 or fz < bounds_min.z + 1 or fz > bounds_max.z - 1 then
			break
		end
		local fy, fkind = scan_column(data, area, fx, fz, bounds_min.y, scan_top)
		if fkind == "water" or fkind == "river_water" then
			hit_k = k
			bottom_y = fy
			wkind = fkind
			break
		elseif not fy then
			if land_k then
				break
			end
		elseif fy > ly - 2 then
			if land_k then
				break
			end
			return nil
		else
			local d_here = ly - fy
			if ALLOW_DRY_PLUNGE_POOLS and not land_k and fkind == "solid"
				and d_here >= MIN_DRY_CLIFF_HEIGHT and d_here <= MAX_CLIFF_HEIGHT
				and (d_here / k) >= MIN_CLIFF_SLOPE and fy >= water_level
			then
				land_k = k
				land_y = fy
			end
		end
	end

	if hit_k and validate_drop_arc(data, area, bounds_min, scan_top, lx, ly, lz, dir, hit_k, bottom_y) then
		return hit_k, bottom_y, wkind
	end

	if land_k and validate_drop_arc(data, area, bounds_min, scan_top, lx, ly, lz, dir, land_k, land_y) then
		return land_k, land_y, "solid"
	end

	return nil
end

-- Validate and build a contained plunge pool for cliffs landing on solid terrain
local function build_plunge_pool(data, area, bounds_min, bounds_max, cx, cz, px, pz, dir, lip_half_w, edge_s, hit_ks, pool_y)
	if pool_y - 2 < bounds_min.y then
		return nil
	end

	local pool_map = {}
	local pool_cells = {}
	local scan_hi = math.min(bounds_max.y - 1, pool_y + 5)

	local function add_cell(x, z)
		if x < bounds_min.x + 2 or x > bounds_max.x - 2 or z < bounds_min.z + 2 or z > bounds_max.z - 2 then
			return false
		end
		local key = x .. "," .. z
		if not pool_map[key] then
			local top_y, top_kind = scan_column(data, area, x, z, pool_y - 2, scan_hi)
			if top_kind ~= "solid" or not top_y or top_y < pool_y or top_y > pool_y + 2 then
				return false
			end
			if not is_solid_column_range(data, area, x, z, pool_y - 2, pool_y) then
				return false
			end
			local cell = { x = x, z = z, pool_y = pool_y, carve_top = top_y }
			pool_map[key] = cell
			pool_cells[#pool_cells + 1] = cell
		end
		return true
	end

	for w = -lip_half_w, lip_half_w do
		local lx = cx + px * w + dir.dx * edge_s[w]
		local lz = cz + pz * w + dir.dz * edge_s[w]
		local hk = hit_ks[w]
		if not add_cell(lx + dir.dx * hk, lz + dir.dz * hk) then
			return nil
		end
		if not add_cell(lx + dir.dx * (hk + 1), lz + dir.dz * (hk + 1)) then
			return nil
		end
	end

	-- Ensure every perimeter neighbor is solid or water from pool_y - 2 to pool_y so water never spills
	local dirs4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
	for _, cell in ipairs(pool_cells) do
		for _, d in ipairs(dirs4) do
			local nx = cell.x + d[1]
			local nz = cell.z + d[2]
			local key = nx .. "," .. nz
			if not pool_map[key] then
				if nx < bounds_min.x + 1 or nx > bounds_max.x - 1 or nz < bounds_min.z + 1 or nz > bounds_max.z - 1 then
					return nil
				end
				if not is_solid_or_water_range(data, area, nx, nz, pool_y - 2, pool_y) then
					return nil
				end
			end
		end
	end

	return pool_cells
end

-- Plan lip + carved river channel at a specific water_y (min_lip_y - notch)
local function plan_with_water_y(data, area, bounds_min, bounds_max, cx, cz, dir, px, pz, bottom_y, wkind, lip_half_w, edge_s, hit_ks, water_y)
	local is_dry = (wkind == "solid")
	local drop_h = water_y - bottom_y
	if drop_h < MIN_CLIFF_HEIGHT or drop_h > MAX_CLIFF_HEIGHT then
		return nil
	end
	if is_dry and drop_h < MIN_DRY_CLIFF_HEIGHT then
		return nil
	end

	-- Verify every lip column has open air at (lip + dir, water_y - 1) and solid rock right at water_y - 1 under the lip
	local front_scan_top = math.min(bounds_max.y - 1, water_y + 3)
	for w = -lip_half_w, lip_half_w do
		local lx = cx + px * w + dir.dx * edge_s[w]
		local lz = cz + pz * w + dir.dz * edge_s[w]
		local fx = lx + dir.dx
		local fz = lz + dir.dz
		local fy = scan_column(data, area, fx, fz, bounds_min.y, front_scan_top)
		if fy and fy > water_y - 2 then
			return nil
		end
		if water_y - 1 < bounds_min.y or not is_solid_terrain[data[area:index(lx, water_y - 1, lz)]] then
			return nil
		end
	end

	-- Validate curved lip zone from anchor_s (= min_edge_s) forward to each edge_s[w]
	local anchor_s = 99
	for w = -lip_half_w, lip_half_w do
		if edge_s[w] < anchor_s then
			anchor_s = edge_s[w]
		end
	end

	local lip_cells = {}
	for w = -lip_half_w, lip_half_w do
		for s = anchor_s, edge_s[w] do
			local col_x = cx + px * w + dir.dx * s
			local col_z = cz + pz * w + dir.dz * s
			if col_x < bounds_min.x + 2 or col_x > bounds_max.x - 2 or col_z < bounds_min.z + 2 or col_z > bounds_max.z - 2 then
				return nil
			end
			local water_bot = nil
			for d = 2, 1, -1 do
				local wb = water_y - d + 1
				local fl = wb - 1
				if fl >= bounds_min.y and is_solid_terrain[data[area:index(col_x, fl, col_z)]]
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
	for _, side_info in ipairs({
		{ side_w = -(lip_half_w + 1), max_check_s = edge_s[-lip_half_w] },
		{ side_w =  (lip_half_w + 1), max_check_s = edge_s[ lip_half_w] },
	}) do
		for s = anchor_s, side_info.max_check_s do
			local sx = cx + px * side_info.side_w + dir.dx * s
			local sz = cz + pz * side_info.side_w + dir.dz * s
			if sx < bounds_min.x + 1 or sx > bounds_max.x - 1 or sz < bounds_min.z + 1 or sz > bounds_max.z - 1 then
				return nil
			end
			if not is_solid_column_range(data, area, sx, sz, math.max(bounds_min.y, water_y - 2), water_y) then
				return nil
			end
		end
	end

	-- March inland from anchor_s (s_in = 1 .. MAX_RIVER_LENGTH) with full 3D containment check
	local slices = {}
	local valid_len = 0
	local prev_slice = nil

	for s_in = 1, MAX_RIVER_LENGTH do
		local progress = s_in / MAX_RIVER_LENGTH
		local desired_hw = (s_in <= 2) and lip_half_w or math.floor(lip_half_w + math.sin(progress * math.pi) * 2.0 + 0.5)
		local desired_depth = (s_in <= 2) and 2 or math.floor(2 + math.sin(progress * math.pi) * (POND_MAX_DEPTH - 2) + 0.5)
		local cur_s = anchor_s - s_in

		local fitted = nil
		for hw = desired_hw, lip_half_w, -1 do
			for depth = desired_depth, 1, -1 do
				local water_bot = math.max(bounds_min.y + 2, water_y - depth + 1)
				local floor_y = water_bot - 1
				local ok = true

				-- Bank walls
				for _, bank_w in ipairs({ -(hw + 1), (hw + 1) }) do
					local bx = cx + px * bank_w + dir.dx * cur_s
					local bz = cz + pz * bank_w + dir.dz * cur_s
					if bx < bounds_min.x + 1 or bx > bounds_max.x - 1 or bz < bounds_min.z + 1 or bz > bounds_max.z - 1 then
						ok = false
						break
					end
					if not is_solid_column_range(data, area, bx, bz, floor_y, water_y) then
						ok = false
						break
					end
				end

				-- Channel floor & inland terrain
				if ok then
					for w = -hw, hw do
						local col_x = cx + px * w + dir.dx * cur_s
						local col_z = cz + pz * w + dir.dz * cur_s
						if col_x < bounds_min.x + 1 or col_x > bounds_max.x - 1 or col_z < bounds_min.z + 1 or col_z > bounds_max.z - 1 then
							ok = false
							break
						end
						if not is_solid_column_range(data, area, col_x, col_z, floor_y, water_y) then
							ok = false
							break
						end
					end
				end

				-- 3D seal when width changes between adjacent slices
				if ok and prev_slice then
					if hw > prev_slice.hw then
						for _, sign in ipairs({ -1, 1 }) do
							for w = prev_slice.hw + 1, hw do
								local fx = cx + px * (sign * w) + dir.dx * prev_slice.cur_s
								local fz = cz + pz * (sign * w) + dir.dz * prev_slice.cur_s
								if not is_solid_column_range(data, area, fx, fz, floor_y, water_y) then
									ok = false
									break
								end
							end
							if not ok then break end
						end
					elseif hw < prev_slice.hw then
						for _, sign in ipairs({ -1, 1 }) do
							for w = hw + 1, prev_slice.hw do
								local bx = cx + px * (sign * w) + dir.dx * cur_s
								local bz = cz + pz * (sign * w) + dir.dz * cur_s
								if not is_solid_column_range(data, area, bx, bz, prev_slice.floor_y, water_y) then
									ok = false
									break
								end
							end
							if not ok then break end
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
		prev_slice = fitted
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
			if bx < bounds_min.x + 1 or bx > bounds_max.x - 1 or bz < bounds_min.z + 1 or bz > bounds_max.z - 1 then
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

	local plunge_pool = nil
	if is_dry then
		plunge_pool = build_plunge_pool(data, area, bounds_min, bounds_max, cx, cz, px, pz, dir, lip_half_w, edge_s, hit_ks, bottom_y)
		if not plunge_pool then
			return nil
		end
	end

	return {
		cx = cx,
		cz = cz,
		dir = dir,
		px = px,
		pz = pz,
		water_y = water_y,
		bottom_y = bottom_y,
		drop_h = drop_h,
		lip_half_w = lip_half_w,
		edge_s = edge_s,
		hit_ks = hit_ks,
		c_hit_k = hit_ks[0],
		lip_cells = lip_cells,
		slices = slices,
		plunge_pool = plunge_pool,
		is_river = (wkind == "river_water"),
	}
end

-- Try planning a 3-wide (lip_half_w=1) or 5-wide (lip_half_w=2) waterfall & pond
local function try_width_plan(data, area, bounds_min, bounds_max, cx, surf_y, cz, dir, px, pz, bottom_y, wkind, lip_half_w)
	local edge_s = {}
	local hit_ks = {}
	local min_lip_y = surf_y
	local scan_lo = math.max(bounds_min.y + 4, surf_y - 10)
	local scan_hi = math.min(bounds_max.y - 2, surf_y + 6)
	local is_dry = (wkind == "solid")
	local min_bottom_y = bottom_y

	if is_dry and not is_dry_pool_allowed(cx, cz, surf_y - bottom_y) then
		return nil
	end

	for w = -lip_half_w, lip_half_w do
		local found_w = false
		for s = -4, 4 do
			local lx = cx + px * w + dir.dx * s
			local lz = cz + pz * w + dir.dz * s
			if lx < bounds_min.x + 3 or lx > bounds_max.x - 3 or lz < bounds_min.z + 3 or lz > bounds_max.z - 3 then
				return nil
			end

			local ly, lkind = scan_column(data, area, lx, lz, scan_lo, scan_hi)
			if lkind == "solid" and ly >= bottom_y + MIN_CLIFF_HEIGHT and math.abs(ly - surf_y) <= 4 then
				local hk, by, wk = check_rim_drop(data, area, bounds_min, bounds_max, lx, ly, lz, dir)
				local landing_ok = false
				if hk and wk == wkind then
					if is_dry then
						landing_ok = math.abs(by - bottom_y) <= 2
					else
						landing_ok = (by == bottom_y)
					end
				end
				if landing_ok then
					edge_s[w] = s
					hit_ks[w] = hk
					if ly < min_lip_y then min_lip_y = ly end
					if by < min_bottom_y then min_bottom_y = by end
					found_w = true
					break
				end
			end
		end
		if not found_w then
			return nil
		end
	end

	bottom_y = min_bottom_y

	-- Try surface flush with min_lip_y first, then notch 1-2 blocks down to nest into rounded ridges
	for notch = 0, 2 do
		local plan = plan_with_water_y(
			data, area, bounds_min, bounds_max,
			cx, cz, dir, px, pz, bottom_y, wkind, lip_half_w,
			edge_s, hit_ks, min_lip_y - notch
		)
		if plan then
			return plan
		end
	end

	return nil
end

-- Snap (cx, cz) onto the actual cliff/overhang rim, then plan the tallest valid waterfall
local function plan_cliff_waterfall(data, area, bounds_min, bounds_max, cx, surf_y, cz, dir)
	local px = -dir.dz
	local pz = dir.dx

	local rim_x, rim_y, rim_z = nil, nil, nil
	local c_hit_k, bottom_y, wkind = nil, nil, nil
	local scan_lo = math.max(bounds_min.y + 4, surf_y - 10)
	local scan_hi = math.min(bounds_max.y - 2, surf_y + 6)

	for step = 0, 3 do
		local tx = cx + dir.dx * step
		local tz = cz + dir.dz * step
		if tx < bounds_min.x + 3 or tx > bounds_max.x - 3 or tz < bounds_min.z + 3 or tz > bounds_max.z - 3 then
			break
		end
		local ty, tkind = scan_column(data, area, tx, tz, scan_lo, scan_hi)
		if tkind == "solid" and ty >= water_level + MIN_CLIFF_HEIGHT and math.abs(ty - surf_y) <= 3 then
			local hk, by, wk = check_rim_drop(data, area, bounds_min, bounds_max, tx, ty, tz, dir)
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

	-- Reject mid-cliff shelves AND terrain that continues solidly up to bounds_max.y
	for s_back = 1, 3 do
		local bx = rim_x - dir.dx * s_back
		local bz = rim_z - dir.dz * s_back
		if bx < bounds_min.x + 2 or bx > bounds_max.x - 2 or bz < bounds_min.z + 2 or bz > bounds_max.z - 2 then
			return nil
		end
		local by, bkind = scan_column(data, area, bx, bz, bounds_min.y, bounds_max.y)
		if bkind ~= "solid" or not by or by >= rim_y + 6 or by >= bounds_max.y - 1 then
			return nil
		end
	end

	local drop_h = rim_y - bottom_y
	if drop_h >= 22 then
		local plan5 = try_width_plan(data, area, bounds_min, bounds_max, rim_x, rim_y, rim_z, dir, px, pz, bottom_y, wkind, 2)
		if plan5 then
			return plan5
		end
	end

	return try_width_plan(data, area, bounds_min, bounds_max, rim_x, rim_y, rim_z, dir, px, pz, bottom_y, wkind, 1)
end

-- Fast pre-filter in a high chunk (minp.y > water_level) for cliffs dropping below minp.y
local function find_cross_chunk_candidate(data, area, minp, maxp, cx, surf_y, cz, dir)
	local px = -dir.dz
	local pz = dir.dx
	local floor_scan = math.max(area.MinEdge.y, math.min(minp.y, surf_y - 6))
	local scan_lo = math.max(floor_scan + 1, surf_y - 10)
	local scan_hi = math.min(maxp.y - 1, surf_y + 6)

	local rim_x, rim_y, rim_z = nil, nil, nil
	for step = 0, 3 do
		local tx = cx + dir.dx * step
		local tz = cz + dir.dz * step
		if not area:contains(tx, floor_scan, tz) then
			break
		end
		local ty, tkind = scan_column(data, area, tx, tz, scan_lo, scan_hi)
		if tkind == "solid" and ty >= water_level + MIN_CLIFF_HEIGHT and (ty - water_level) <= MAX_CLIFF_HEIGHT and math.abs(ty - surf_y) <= 3 then
			local max_drop = ty - water_level
			local drop_possible = false
			local scan_top = math.min(maxp.y - 1, ty + 3)

			for k = 1, MAX_CLIFF_RUN do
				local fx = tx + dir.dx * k
				local fz = tz + dir.dz * k
				if not area:contains(fx, floor_scan, fz) then
					break
				end
				local fy, fkind = scan_column(data, area, fx, fz, floor_scan, scan_top)
				if fkind == "water" or fkind == "river_water" then
					break
				elseif not fy then
					drop_possible = true
					break
				elseif fy > ty - 2 then
					break
				else
					local frac = k / MAX_CLIFF_RUN
					local arc_y = ty - max_drop * (frac * frac)
					if k > 1 and fy > arc_y + 1 then
						break
					end
				end
			end

			if drop_possible then
				rim_x, rim_y, rim_z = tx, ty, tz
				break
			end
		elseif tkind == "water" or tkind == "river_water" then
			break
		end
	end

	if not rim_x then
		return nil
	end

	-- Reject mid-cliff shelves behind rim
	for s_back = 1, 3 do
		local bx = rim_x - dir.dx * s_back
		local bz = rim_z - dir.dz * s_back
		if not area:contains(bx, floor_scan, bz) then
			return nil
		end
		local by, bkind = scan_column(data, area, bx, bz, floor_scan, maxp.y)
		if bkind ~= "solid" or not by or by >= rim_y + 6 or by >= maxp.y - 1 then
			return nil
		end
	end

	-- Verify open air in front of lip and solid block under lip
	if rim_y - 1 >= area.MinEdge.y then
		local fx = rim_x + dir.dx
		local fz = rim_z + dir.dz
		if not area:contains(fx, rim_y - 1, fz) then
			return nil
		end
		if is_solid_terrain[data[area:index(fx, rim_y - 1, fz)]] then
			return nil
		end
		if not is_solid_terrain[data[area:index(rim_x, rim_y - 1, rim_z)]] then
			return nil
		end
	end

	-- Quick 3-wide inland plateau check (allows up to notch=2)
	local check_y = math.max(area.MinEdge.y, rim_y - 5)
	for s_in = 3, MIN_RIVER_LENGTH do
		for w = -1, 1 do
			local ix = rim_x + px * w - dir.dx * s_in
			local iz = rim_z + pz * w - dir.dz * s_in
			if not area:contains(ix, check_y, iz) then
				return nil
			end
			if not is_solid_terrain[data[area:index(ix, check_y, iz)]] then
				return nil
			end
		end
	end

	return {
		rim_x = rim_x,
		rim_y = rim_y,
		rim_z = rim_z,
		dir = dir,
		chunk_max_y = maxp.y,
		score = (rim_y - water_level),
	}
end

local function execute_carve(data, area, bounds_max, plan)
	local fill_cid = (plan.is_river and c_river_water) or c_water
	local lip_cid = (plan.is_river and c_river_lip_water) or c_lip_water
	local dir = plan.dir
	local px, pz = plan.px, plan.pz
	local water_y = plan.water_y
	local top_y = bounds_max.y

	-- 1. Carve curved lip zone (non-flowing lip water prevents hillside flooding)
	for _, cell in ipairs(plan.lip_cells) do
		for y = water_y + 1, top_y do
			local idx = area:index(cell.x, y, cell.z)
			if data[idx] ~= c_ignore then
				data[idx] = c_air
			end
		end
		for y = cell.water_bot, water_y do
			data[area:index(cell.x, y, cell.z)] = lip_cid
		end
	end

	-- 2. Carve inland river & deep pond (slice 1 also uses lip_cid as a front seal)
	for _, sl in ipairs(plan.slices) do
		local slice_cid = (sl.s_in == 1) and lip_cid or fill_cid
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
				data[area:index(col_x, y, col_z)] = slice_cid
			end
			if c_gravel and sl.depth >= 4 and (sl.s_in + w) % 3 == 0 then
				data[area:index(col_x, sl.floor_y, col_z)] = c_gravel
			end
		end
	end

	-- 3. Carve enclosed plunge pool if landing was on dry ground
	if plan.plunge_pool then
		for _, pc in ipairs(plan.plunge_pool) do
			for y = pc.pool_y + 1, pc.carve_top do
				local idx = area:index(pc.x, y, pc.z)
				if data[idx] ~= c_ignore then
					data[idx] = c_air
				end
			end
			for y = pc.pool_y - 1, pc.pool_y do
				data[area:index(pc.x, y, pc.z)] = fill_cid
			end
			if c_gravel and (pc.x + pc.z) % 3 == 0 then
				data[area:index(pc.x, pc.pool_y - 2, pc.z)] = c_gravel
			end
		end
	end

	local lips = {}
	local basins = {}
	for w = -plan.lip_half_w, plan.lip_half_w do
		local lx = plan.cx + px * w + dir.dx * plan.edge_s[w]
		local lz = plan.cz + pz * w + dir.dz * plan.edge_s[w]
		local hk = plan.hit_ks[w]
		local lip_idx = #lips + 1
		lips[lip_idx] = { x = lx, y = water_y, z = lz, hit_k = hk }

		basins[#basins + 1] = {
			x = lx + dir.dx * hk,
			y = plan.bottom_y,
			z = lz + dir.dz * hk,
			lip_idx = lip_idx,
		}
		basins[#basins + 1] = {
			x = lx + dir.dx * (hk + 1),
			y = plan.bottom_y,
			z = lz + dir.dz * (hk + 1),
			lip_idx = lip_idx,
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

local function process_candidate_queue(candidates, idx)
	local cand = candidates[idx]
	if not cand then
		return
	end

	local dir = cand.dir
	local px = -dir.dz
	local pz = dir.dx

	local ext_fwd  = MAX_CLIFF_RUN + 8
	local ext_back = MAX_RIVER_LENGTH + 10
	local ext_side = 10

	local min_dx = math.min(dir.dx * ext_fwd, -dir.dx * ext_back) - math.abs(px) * ext_side
	local max_dx = math.max(dir.dx * ext_fwd, -dir.dx * ext_back) + math.abs(px) * ext_side
	local min_dz = math.min(dir.dz * ext_fwd, -dir.dz * ext_back) - math.abs(pz) * ext_side
	local max_dz = math.max(dir.dz * ext_fwd, -dir.dz * ext_back) + math.abs(pz) * ext_side

	local p_min = {
		x = cand.rim_x + min_dx,
		y = water_level - 8,
		z = cand.rim_z + min_dz,
	}
	local p_max = {
		x = cand.rim_x + max_dx,
		y = math.max(cand.chunk_max_y, cand.rim_y + 16),
		z = cand.rim_z + max_dz,
	}

	core.emerge_area(p_min, p_max, function(blockpos, action, calls_remaining)
		if calls_remaining > 0 then
			return
		end

		if cand.pending_entry then
			remove_pending_fall(cand.pending_entry)
			cand.pending_entry = nil
		end

		if is_far_enough(cand.rim_x, cand.rim_z, MIN_SEPARATION) then
			local vm = core.get_voxel_manip()
			local emin, emax = vm:read_from_map(p_min, p_max)
			local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
			local data = vm:get_data()

			if area:contains(cand.rim_x, cand.rim_y, cand.rim_z)
				and area:contains(cand.rim_x + dir.dx, water_level, cand.rim_z + dir.dz)
			then
				local idx_rim = area:index(cand.rim_x, cand.rim_y, cand.rim_z)
				local idx_bot = area:index(cand.rim_x + dir.dx, water_level, cand.rim_z + dir.dz)
				if data[idx_rim] ~= c_ignore and data[idx_bot] ~= c_ignore then
					local plan = plan_cliff_waterfall(data, area, p_min, p_max, cand.rim_x, cand.rim_y, cand.rim_z, dir)
					if plan then
						release_all_pending(candidates, idx + 1)
						core.log("action", string.format(
							"[falls] Spawned %d-wide cross-chunk waterfall at (%d, %d, %d) height=%d%s",
							plan.lip_half_w * 2 + 1, plan.cx, plan.water_y, plan.cz, plan.drop_h,
							plan.plunge_pool and " (plunge pool)" or ""
						))
						local wf_init_data = execute_carve(data, area, p_max, plan)
						record_fall(plan.cx, plan.cz)
						vm:set_data(data)
						vm:write_to_map(true)
						vm:update_liquids()
						if vm.close then
							vm:close()
						end
						init_natural_waterfall(wf_init_data)
						return
					end
				end
			end
			if vm.close then
				vm:close()
			end
		end

		process_candidate_queue(candidates, idx + 1)
	end)
end

core.register_on_generated(function(minp, maxp, blockseed)
	if not c_water or mg_name == "singlenode" then
		return
	end
	if maxp.y < water_level then
		return
	end
	if minp.y > water_level + MAX_CLIFF_HEIGHT then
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
	local check_cross_chunk = (minp.y > water_level)
	local cross_candidates = {}

	--
	-- 1. Scan entire chunk for within-chunk waterfalls and cross-chunk cliff candidates
	--
	local margin = 5
	for z = minp.z + margin, maxp.z - margin, SCAN_STEP do
		for x = minp.x + margin, maxp.x - margin, SCAN_STEP do
			if is_far_enough(x, z, MIN_SEPARATION) then
				local scan_bot = minp.y
				if check_cross_chunk and area:contains(x, minp.y - 3, z)
					and vm_data[area:index(x, minp.y - 1, z)] ~= c_ignore
				then
					scan_bot = minp.y - 3
				end
				local surf_y, kind = scan_column(vm_data, area, x, z, scan_bot, maxp.y)
				if kind == "solid" and surf_y < maxp.y and surf_y >= water_level + MIN_CLIFF_HEIGHT then
					for _, dir in ipairs(CARDINALS) do
						local plan = nil
						if surf_y <= maxp.y - 2 and surf_y >= minp.y + 4 then
							plan = plan_cliff_waterfall(vm_data, area, minp, maxp, x, surf_y, z, dir)
						end
						if plan then
							local score = plan.drop_h * 10 + #plan.slices + plan.lip_half_w * 5
							if not plan.plunge_pool then
								score = score + 2000
							end
							if score > best_score then
								best_score = score
								best_plan = plan
							end
						elseif check_cross_chunk and (surf_y - water_level) <= MAX_CLIFF_HEIGHT then
							local cand = find_cross_chunk_candidate(vm_data, area, minp, maxp, x, surf_y, z, dir)
							if cand then
								cross_candidates[#cross_candidates + 1] = cand
							end
						end
					end
				end
			end
		end
	end

	local wf_init_data = nil
	if best_plan then
		core.log("action", string.format("[falls] Spawned %d-wide waterfall at (%d, %d, %d) height=%d%s",
			best_plan.lip_half_w * 2 + 1, best_plan.cx, best_plan.water_y, best_plan.cz, best_plan.drop_h,
			best_plan.plunge_pool and " (plunge pool)" or ""))
		wf_init_data = execute_carve(vm_data, area, maxp, best_plan)
		record_fall(best_plan.cx, best_plan.cz)
		modified = true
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

	--
	-- 2. Queue cross-chunk emerge for tallest high-cliff candidates if no within-chunk fall spawned
	--
	if not best_plan and #cross_candidates > 0 then
		table.sort(cross_candidates, function(a, b)
			return a.score > b.score
		end)

		local selected = {}
		local cluster_min_sq = math.max(MIN_SEPARATION, 16)
		cluster_min_sq = cluster_min_sq * cluster_min_sq

		for i = 1, #cross_candidates do
			local c = cross_candidates[i]
			if is_far_enough(c.rim_x, c.rim_z, MIN_SEPARATION) then
				local spaced = true
				for j = 1, #selected do
					local dx = c.rim_x - selected[j].rim_x
					local dz = c.rim_z - selected[j].rim_z
					if (dx * dx + dz * dz) < cluster_min_sq then
						spaced = false
						break
					end
				end
				if spaced then
					c.pending_entry = add_pending_fall(c.rim_x, c.rim_z)
					selected[#selected + 1] = c
					if #selected >= MAX_CROSS_CANDIDATES then
						break
					end
				end
			end
		end

		if #selected > 0 then
			process_candidate_queue(selected, 1)
		end
	end
end)