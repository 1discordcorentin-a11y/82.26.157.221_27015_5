-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_power.lua














local M = MRP_Miner

local MAT = CreateMaterial("mrp_miner_cable", "UnlitGeneric", {
	["$basetexture"] = "vgui/white",
	["$vertexcolor"] = "1",
	["$nocull"] = "1",
	["$model"] = "1",
})

local CHUNK = 8000            
local chunks = {}
local centre, radius = Vector(), 0

local function clear()
	for _, c in ipairs(chunks) do
		if c and c.Destroy then c:Destroy() end
	end
	chunks = {}
end

 
local function hang(a, b, segs, sagRate, sagMax)
	local len = a:Distance(b)
	local sag = math.min(len * sagRate, sagMax)
	local pts = {}
	for k = 0, segs do
		local t = k / segs
		local p = LerpVector(t, a, b)
		p.z = p.z - sag * 4 * t * (1 - t)
		pts[#pts + 1] = p
	end
	return pts
end

 
local function ribbon(tris, pts, w, col)
	for k = 1, #pts - 1 do
		local p0, p1 = pts[k], pts[k + 1]
		local d = (p1 - p0)
		d:Normalize()
		local u = d:Cross(vector_up)
		if u:LengthSqr() < 0.01 then u = d:Cross(Vector(1, 0, 0)) end
		u:Normalize()
		local v = d:Cross(u)
		for _, side in ipairs({ u * w, v * w }) do
			local a, b, c, e = p0 - side, p0 + side, p1 + side, p1 - side
			tris[#tris + 1] = { a, b, c, col }
			tris[#tris + 1] = { a, c, e, col }
		end
	end
end

local function build(lines, drops)
	clear()
	local tris = {}
	local dark, grey = Color(26, 26, 28), Color(40, 40, 44)

	for _, l in ipairs(lines) do
		for k = 1, 5, 2 do
			ribbon(tris, hang(l[k], l[k + 1], 8, 0.045, 26), 0.32, dark)
		end
	end
	for _, d in ipairs(drops) do
		ribbon(tris, hang(d[1], d[2], 6, 0.07, 16), 0.26, grey)
	end
	if #tris == 0 then radius = 0 return end

	 
	local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	for _, t in ipairs(tris) do
		for i = 1, 3 do
			local p = t[i]
			mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
			mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
		end
	end
	centre = (mn + mx) / 2
	radius = (mx - mn):Length() / 2

	for from = 1, #tris, CHUNK do
		local to = math.min(from + CHUNK - 1, #tris)
		local obj = Mesh(MAT)
		mesh.Begin(obj, MATERIAL_TRIANGLES, to - from + 1)
		for i = from, to do
			local t = tris[i]
			for k = 1, 3 do
				mesh.Position(t[k])
				mesh.Color(t[4].r, t[4].g, t[4].b, 255)
				mesh.TexCoord(0, 0, 0)
				mesh.AdvanceVertex()
			end
		end
		mesh.End()
		chunks[#chunks + 1] = obj
	end
end

local function readPoint()
	return Vector(net.ReadInt(16), net.ReadInt(16), net.ReadInt(16))
end

net.Receive("mrp_miner.Grid", function()
	local lines, drops = {}, {}
	for i = 1, net.ReadUInt(16) do
		local l = {}
		for k = 1, 6 do l[k] = readPoint() end
		lines[i] = l
	end
	for i = 1, net.ReadUInt(16) do
		drops[i] = { readPoint(), readPoint() }
	end
	M.GridLines, M.GridDrops = lines, drops
	build(lines, drops)
end)

hook.Add("PostDrawOpaqueRenderables", "MRP_Miner.Cables", function(_, sky)
	if sky or #chunks == 0 then return end
	local eye = EyePos()
	if eye:DistToSqr(centre) > (radius + 5000) ^ 2 then return end
	render.SetMaterial(MAT)
	for _, c in ipairs(chunks) do c:Draw() end
end)

 
if M.GridLines then build(M.GridLines, M.GridDrops or {}) end

