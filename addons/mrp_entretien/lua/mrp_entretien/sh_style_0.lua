-- oink.industries
-- lua source: addons/mrp_entretien/lua/mrp_entretien/sh_style.lua


















MRP_Entretien = MRP_Entretien or {}
local G = MRP_Entretien.Geo
local STYLE = "entretien"
MRP_Entretien.Style = STYLE

if not G then
	ErrorNoHalt("[mrp_entretien] sh_geometry.lua doit être inclus avant sh_style.lua\n")
	return
end

 
 
 
do
	local files = {}
	for _, variant in ipairs({ "ldr", "hdr", "hdrf" }) do
		files[#files + 1] = "materials/aptinst/lm/" .. G.lightmap .. "_" .. variant .. ".vtf"
	end
	for _, m in ipairs(G.materials) do
		files[#files + 1] = "materials/" .. m.tex .. ".vtf"
		if m.bump then files[#files + 1] = "materials/" .. m.tex .. "_n.vtf" end
	end
	MRP_Entretien.ResourceFiles = files
end

if not AptInst or not AptInst.RegisterProcedural or not AptInst.Config then return end

local function V(t) return Vector(t[1], t[2], t[3]) end

 
 
 
local PREFIX = "mrp_" .. G.lightmap .. "_"
local matNames = {}
for i, m in ipairs(G.materials) do
	matNames[i] = "!" .. PREFIX .. m.key
	if CLIENT then
		local params = { ["$basetexture"] = m.tex }
		if m.bump then params["$bumpmap"] = m.tex .. "_n" end
		if m.alpha == "test" then
			params["$alphatest"] = "1"
			params["$alphatestreference"] = "0.5"
		elseif m.alpha == "blend" then
			params["$translucent"] = "1"
		elseif m.alpha == "glass" then
			params["$translucent"] = "1"
			params["$alpha"] = "0.28"
		end
		CreateMaterial(PREFIX .. m.key, "LightmappedGeneric", params)
	end
end

 
 
 
local function lightValue(L, p)
	local d = V(L.pos) - p
	local dist = math.max(d:Length(), 1)
	local k = 1 / (dist * dist)
	if L.type == 2 then
		local dot = -(d / dist):Dot(V(L.dir))
		local cin, cout = math.cos(math.rad(L.inner / 2)), math.cos(math.rad(L.outer / 2))
		if dot <= cout then return 0 end
		if dot < cin then k = k * (dot - cout) / math.max(cin - cout, 1e-4) end
	end
	return math.max(L.color[1], L.color[2], L.color[3]) * k
end

 
local function cellAt(p)
	local g = G.grid
	local nx, ny, nz = g.size[1], g.size[2], g.size[3]
	local best, bestd
	for z = 0, nz - 1 do
		for y = 0, ny - 1 do
			for x = 0, nx - 1 do
				local c = g.cells[1 + x + y * nx + z * nx * ny]
				if istable(c) then
					local q = Vector(g.origin[1] + x * g.step, g.origin[2] + y * g.step, g.origin[3] + z * g.step)
					local d = q:DistToSqr(p)
					if not bestd or d < bestd then best, bestd = c, d end
				end
			end
		end
	end
	return best
end

local function propEntry(p)
	local center = V(p.center or { p.pos[1], p.pos[2], p.pos[3] + 16 })
	local c = cellAt(center)
	local cube = {}
	for k = 0, 5 do
		cube[k + 1] = c and { c[k * 3 + 1], c[k * 3 + 2], c[k * 3 + 3] } or { 0.01, 0.01, 0.01 }
	end
	local order = {}
	for i, L in ipairs(G.lights) do
		local v = lightValue(L, center)
		if v > 1e-4 then order[#order + 1] = { i = i, v = v } end
	end
	table.sort(order, function(a, b) return a.v > b.v end)
	local lights = {}
	for n = 1, math.min(4, #order) do lights[n] = order[n].i - 1 end  
	return {
		kind = "static", model = p.model, pos = p.pos, ang = p.ang, skin = p.skin or 0,
		solid = 0, scale = p.scale or { 1, 1, 1 }, cube = cube, lights = lights,
	}
end

local function buildMeta()
	local props = {}
	for i, p in ipairs(G.props) do props[i] = propEntry(p) end
	return {
		name = STYLE,
		origin = { 0, 0, 0 },
		mins = G.bounds[1], maxs = G.bounds[2],
		materials = matNames, matinfo = {}, fullbright = {},
		kinds = { "world" },
		props = props,
		lights = G.lights,
		light_grid = G.grid,
		ents = {
			doors = {}, fires = G.fires, sprites = G.sprites, mirrors = {}, skybuttons = {},
			exits = G.exits,
		},
	}
end

 
 
local function texAxes(n)
	local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
	if az > ax and az > ay then return Vector(1, 0, 0), Vector(0, -1, 0) end
	if ax >= ay then return Vector(0, 1, 0), Vector(0, 0, -1) end
	return Vector(1, 0, 0), Vector(0, 0, -1)
end

local CORNER = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }
local TRIS = { 1, 2, 3, 1, 3, 4 }

local function push(out, pos, n, ts, tt, tu, tv, lu, lv, bo)
	local k = #out
	out[k + 1], out[k + 2], out[k + 3] = pos.x, pos.y, pos.z
	out[k + 4], out[k + 5], out[k + 6] = n.x, n.y, n.z
	out[k + 7], out[k + 8], out[k + 9] = ts.x, ts.y, ts.z
	out[k + 10], out[k + 11], out[k + 12] = tt.x, tt.y, tt.z
	out[k + 13], out[k + 14] = tu, tv
	out[k + 15], out[k + 16] = lu, lv
	out[k + 17] = bo  
end

 
 
local function emitQuad(out, mat, p, u, v, fit, lmOf, bump)
	local n = -u:Cross(v)
	n:Normalize()
	local s, t
	if fit then
		 
		s, t = u:GetNormalized(), v:GetNormalized()
		if fit[3] < fit[1] then s = -s end
		if fit[4] < fit[2] then t = -t end
	else
		s, t = texAxes(n)
	end
	local cs = { p, p + u, p + u + v, p + v }
	for _, ci in ipairs(TRIS) do
		local a, b = CORNER[ci][1], CORNER[ci][2]
		local c = cs[ci]
		local tu, tv
		if fit then
			tu, tv = fit[1] + (fit[3] - fit[1]) * a, fit[2] + (fit[4] - fit[2]) * b
		else
			local size = mat.tile or 128
			tu, tv = c:Dot(s) / size, c:Dot(t) / size
		end
		local lu, lv = lmOf(ci, a, b)
		push(out, c, n, s, t, tu, tv, lu, lv, bump or 0)
	end
end

local batches
local function buildBatches()
	if batches then return batches end
	local AW, AH = G.atlas[1], G.atlas[2]
	local byMat = {}
	local function list(mi)
		byMat[mi] = byMat[mi] or {}
		return byMat[mi]
	end
	for _, q in ipairs(G.quads) do
		local mi, nu, nv, lx, ly = q[1], q[5], q[6], q[7], q[8]
		emitQuad(list(mi), G.materials[mi], V(q[2]), V(q[3]), V(q[4]), q.fit, function(_, a, b)
			return (lx + 0.5 + a * (nu - 1)) / AW, (ly + 0.5 + b * (nv - 1)) / AH
		end, q.bw and q.bw / AW or 0)
	end
	 
	for _, m in ipairs(G.marks) do
		local mi = m.m
		local lm = m[4]
		emitQuad(list(mi), G.materials[mi], V(m[1]), V(m[2]), V(m[3]), m.fit, function(ci)
			return (lm[ci][1] + 0.5) / AW, (lm[ci][2] + 0.5) / AH
		end)
	end
	batches = {}
	for mi = 1, #G.materials do
		if byMat[mi] then batches[#batches + 1] = { mi = mi - 1, verts = byMat[mi] } end
	end
	return batches
end

local function convexes()
	local out = {}
	for _, b in ipairs(G.collisions) do
		local mn, mx = b[1], b[2]
		local c = {}
		for _, x in ipairs({ mn[1], mx[1] }) do
			for _, y in ipairs({ mn[2], mx[2] }) do
				for _, z in ipairs({ mn[3], mx[3] }) do c[#c + 1] = Vector(x, y, z) end
			end
		end
		out[#out + 1] = c
	end
	return out
end

local function geometry(onBatch)
	 
	if CLIENT then
		for _, b in ipairs(buildBatches()) do
			onBatch(b.mi, 0, #b.verts / AptInst.STRIDE, AptInst.FloatReader(b.verts))
		end
	end
	return convexes()
end

 
AptInst.Config.SpawnViews = AptInst.Config.SpawnViews or {}
AptInst.Config.SpawnViews[STYLE] = { pos = V(G.spawn.pos), yaw = G.spawn.yaw }

AptInst.RegisterProcedural(STYLE, {
	name = "Salle d'entretien",
	kind = "Entretien",
	Lightmap = G.lightmap,
	Meta = buildMeta,
	Geometry = geometry,
	LoadHeading = function() return "Entretien" end,
	LoadTitle = function() return "Salle d'entretien du staff" end,
})

