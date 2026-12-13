-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/sh_data.lua








AptInst.Cache = AptInst.Cache or {}
local Cache = AptInst.Cache

AptInst.STRIDE = 17  

 
 
 
AptInst.PreferData = AptInst.PreferData or {}

local function open(name, mode)
	if AptInst.PreferData[name] then
		local f = file.Open("aptinst/" .. name, mode or "rb", "DATA")
		if f then return f end
	end
	local f = file.Open("data_static/aptinst/" .. name, mode or "rb", "GAME")
	if not f then f = file.Open("aptinst/" .. name, mode or "rb", "DATA") end
	return f
end

 
function AptInst.DataFiles(style)
	local out = {}
	if AptInst.Procedural[style] then return out end
	for _, name in ipairs({ style .. ".json", style .. ".dat", style .. "_phys.json" }) do
		if file.Exists("data_static/aptinst/" .. name, "GAME") then out[#out + 1] = name end
	end
	return out
end

 
function AptInst.ForgetData(style)
	Cache[style] = nil
	if AptInst.Render and AptInst.Render.data then AptInst.Render.data[style] = nil end
end

local function readAll(name)
	local f = open(name)
	if not f then return nil end
	local s = f:Read(f:Size())
	f:Close()
	return s
end

function AptInst.IsStyle(style)
	if AptInst.Procedural[style] then return true end
	for _, s in ipairs(AptInst.Config.Styles) do
		if s.id == style then return true end
	end
	return false
end

 















AptInst.Procedural = AptInst.Procedural or {}

function AptInst.RegisterProcedural(id, def)
	AptInst.Procedural[id] = def
	Cache[id] = nil
	if AptInst.Render and AptInst.Render.data then AptInst.Render.data[id] = nil end
end

 
function AptInst.FloatReader(t)
	local i, n = 0, #t
	return {
		ReadFloat = function() i = i + 1 return t[i] end,
		Skip = function(_, bytes) i = i + bytes / 4 end,
		Tell = function() return i * 4 end,
		Size = function() return n * 4 end,
	}
end

 









function AptInst.FixFor(style)
	local fix = AptInst.Fixes and AptInst.Fixes[style]
	if not fix then return nil end
	local c = Cache[style] or {}
	Cache[style] = c
	if c.fixOk == nil then
		local f = open(style .. ".dat")
		 
		if not f then return nil end
		c.fixOk = f:Size() == fix.datSize
		f:Close()
		if not c.fixOk then
			MsgN("[AptInst] corrections de " .. style .. " ignorées : données différentes de celles prévues")
		end
	end
	return c.fixOk and fix or nil
end

local function near2(a, x, y)
	return math.abs(a[1] - x) < 2 and math.abs(a[2] - y) < 2
end

local function applyPropFixes(style, meta)
	local fix = AptInst.FixFor(style)
	if not fix then return end
	local out = {}
	for _, p in ipairs(meta.props) do
		local drop = false
		for _, r in ipairs(fix.remove or {}) do
			if string.find(p.model, r.model, 1, true) and near2(p.pos, r.pos[1], r.pos[2]) then drop = true end
		end
		for _, m in ipairs(fix.move or {}) do
			if string.find(p.model, m.model, 1, true) and near2(p.pos, m.pos[1], m.pos[2]) then
				p.pos = table.Copy(m.to)
				p.ang = table.Copy(m.ang)
				p.light = { m.to[1], m.to[2], m.to[3] + 8 }
				if m.scale then p.scale = table.Copy(m.scale) end
			end
		end
		if not drop then out[#out + 1] = p end
	end
	for _, p in ipairs(fix.props or {}) do out[#out + 1] = table.Copy(p) end
	meta.props = out
end

 
function AptInst.FixCuts(style)
	local fix = AptInst.FixFor(style)
	return fix and fix.cut or nil
end












local function slimForServer(meta)
	if not SERVER or not istable(meta) then return end

	meta.light_grid, meta.lights, meta.matinfo = nil, nil, nil

	for _, p in ipairs(meta.props or {}) do
		p.cube, p.lights, p.light, p.tint = nil, nil, nil, nil
	end
end

function AptInst.GetMeta(style)
	local c = Cache[style] or {}
	Cache[style] = c
	local proc = AptInst.Procedural[style]
	if proc then
		if c.meta == nil then c.meta = proc.Meta() or false end
		return c.meta or nil
	end
	if c.meta == nil then
		local s = readAll(style .. ".json")
		local meta = s and util.JSONToTable(s) or nil
		 
		 
		if not meta then
			 
			if CLIENT and AptInst.DataPending and AptInst.DataPending(style) then return nil end
			 
			 
			if (c.missingMsg or 0) < RealTime() then
				c.missingMsg = RealTime() + 30
				ErrorNoHalt("[AptInst] données introuvables pour " .. style .. "\n")
			end
			return nil
		end
		applyPropFixes(style, meta)
		slimForServer(meta)
		c.meta = meta
	end
	return c.meta or nil
end

 
 
if SERVER then
	for style, c in pairs(Cache) do
		if not AptInst.Procedural[style] then slimForServer(c.meta) end
	end
end

 
 
local function readGeometry(style, onBatch)
	local proc = AptInst.Procedural[style]
	if proc then return proc.Geometry(onBatch) end
	local f = open(style .. ".dat")
	if not f then return nil end
	if f:Read(4) ~= "APTG" then f:Close() return nil end
	f:ReadULong()  
	local nb = f:ReadULong()
	for _ = 1, nb do
		local mi = f:ReadUShort()
		local kind = f:ReadByte()
		local nv = f:ReadULong()
		if onBatch(mi, kind, nv, f) == false then
			f:Skip(nv * AptInst.STRIDE * 4)
		end
	end
	local convexes = {}
	local nc = f:ReadULong()
	for i = 1, nc do
		local n = f:ReadUShort()
		local c = {}
		for j = 1, n do
			c[j] = Vector(f:ReadFloat(), f:ReadFloat(), f:ReadFloat())
		end
		convexes[i] = c
	end
	f:Close()
	return convexes
end
AptInst.ReadGeometry = readGeometry











local PROP_TINY = 8
local PROP_BOX = 96

local function propBox(hulls, sc)
	local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, hull in ipairs(hulls) do
		for i = 1, #hull, 3 do
			local x, y, z = hull[i] * sc, hull[i + 1] * sc, hull[i + 2] * sc
			if x < x0 then x0 = x end
			if y < y0 then y0 = y end
			if z < z0 then z0 = z end
			if x > x1 then x1 = x end
			if y > y1 then y1 = y end
			if z > z1 then z1 = z end
		end
	end
	return x0, y0, z0, x1, y1, z1
end

 
local function propConvexes(style, meta, out)
	if AptInst.Procedural[style] then return end  
	local s = readAll(style .. "_phys.json")
	local phys = s and util.JSONToTable(s)
	if not phys then return end
	local fix = AptInst.FixFor(style)
	for model, hulls in pairs(fix and fix.phys or {}) do phys[model] = hulls end
	for _, p in ipairs(meta.props) do
		local hulls = p.solid == 6 and phys[p.model]
		local pos, ang, sc, size
		if hulls then
			pos = Vector(p.pos[1], p.pos[2], p.pos[3])
			ang = Angle(p.ang[1], p.ang[2], p.ang[3])
			sc = istable(p.scale) and p.scale[1] or p.scale or 1
			local x0, y0, z0, x1, y1, z1 = propBox(hulls, sc)
			size = math.max(x1 - x0, y1 - y0, z1 - z0)
			if size < PROP_TINY then
				hulls = nil
			elseif size <= PROP_BOX then
				local c = {}
				for _, x in ipairs({ x0, x1 }) do
					for _, y in ipairs({ y0, y1 }) do
						for _, z in ipairs({ z0, z1 }) do
							local v = Vector(x, y, z)
							v:Rotate(ang)
							c[#c + 1] = v + pos
						end
					end
				end
				out[#out + 1] = c
				hulls = nil
			end
		end
		if hulls then
			for _, hull in ipairs(hulls) do
				local c = {}
				for i = 1, #hull, 3 do
					local v = Vector(hull[i], hull[i + 1], hull[i + 2]) * sc
					v:Rotate(ang)
					c[#c + 1] = v + pos
				end
				if #c >= 4 then out[#out + 1] = c end
			end
		end
	end
end

 
function AptInst.GetCollision(style)
	local c = Cache[style] or {}
	Cache[style] = c
	if c.collision == nil then
		local meta = AptInst.GetMeta(style)
		local convexes = meta and readGeometry(style, function() return false end)
		if convexes then
			propConvexes(style, meta, convexes)
			local fix = AptInst.FixFor(style)
			for _, hull in ipairs(fix and fix.collision or {}) do
				local cv = {}
				for i, v in ipairs(hull) do cv[i] = Vector(v[1], v[2], v[3]) end
				convexes[#convexes + 1] = cv
			end
		end
		c.collision = convexes or false
	end
	return c.collision or nil
end

function AptInst.GetBounds(style)
	local meta = AptInst.GetMeta(style)
	if not meta then return Vector(-512, -512, -64), Vector(512, 512, 256) end
	return Vector(meta.mins[1], meta.mins[2], meta.mins[3]), Vector(meta.maxs[1], meta.maxs[2], meta.maxs[3])
end

 
function AptInst.LightAt(style, lp)
	local meta = AptInst.GetMeta(style)
	local g = meta and meta.light_grid
	if not g then return nil end
	local nx, ny, nz = g.size[1], g.size[2], g.size[3]
	local fx = (lp.x - g.origin[1]) / g.step
	local fy = (lp.y - g.origin[2]) / g.step
	local fz = (lp.z - g.origin[3]) / g.step
	local bx, by, bz = math.Round(fx), math.Round(fy), math.Round(fz)
	local best, bestd
	 
	for dz = -1, 1 do
		for dy = -1, 1 do
			for dx = -1, 1 do
				local x, y, z = bx + dx, by + dy, bz + dz
				if x >= 0 and y >= 0 and z >= 0 and x < nx and y < ny and z < nz then
					local cell = g.cells[1 + x + y * nx + z * nx * ny]
					if istable(cell) then
						local d = (x - fx) ^ 2 + (y - fy) ^ 2 + (z - fz) ^ 2
						if not bestd or d < bestd then best, bestd = cell, d end
					end
				end
			end
		end
	end
	return best
end

