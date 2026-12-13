-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_looks.lua

















local C = MRP_Cooking
local G = C.Game

 
 
 
 
 
local MAT = CreateMaterial("mrp_cooking_look_v3", "VertexLitGeneric", {
	["$basetexture"] = "color/white",
	["$model"] = 1,
	["$nocull"] = 1,
})
 
 
local function texMat(name, tex)
	return CreateMaterial(name, "VertexLitGeneric", {
		["$basetexture"] = tex,
		["$model"] = 1,
		["$nocull"] = 1,
	})
end
local SAUCE_MAT = texMat("mrp_cooking_sauce_v2", "modernlyrp/cooking/v3/sauce_nappe")

local WHITE = Vector(1, 1, 1)
local TAU = math.pi * 2

 
 
 

C.MeshCache = C.MeshCache or {}
C.SlotMeshes = C.SlotMeshes or {}

 
 
local function buildMesh(build)
	local verts = {}
	build(function(p, n, col, u, v)
		verts[#verts + 1] = { pos = p, normal = n, color = col, u = u or 0, v = v or 0 }
	end)

	if #verts == 0 then return nil end

	local m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, #verts / 3)
	for _, v in ipairs(verts) do
		mesh.Position(v.pos)
		mesh.Normal(v.normal)
		mesh.Color(v.color.r, v.color.g, v.color.b, v.color.a or 255)
		mesh.TexCoord(0, v.u, v.v)
		mesh.AdvanceVertex()
	end
	mesh.End()
	return m
end

 
local function cached(key, build)
	local m = C.MeshCache[key]
	if m then return m end

	m = buildMesh(build)
	if not m then return nil end
	C.MeshCache[key] = m

	 
	C.MeshCount = (C.MeshCount or 0) + 1
	if C.MeshCount > 400 then
		for k, old in pairs(C.MeshCache) do
			if old ~= m and old.Destroy then old:Destroy() end
			C.MeshCache[k] = nil
		end
		C.MeshCache[key] = m
		C.MeshCount = 1
	end

	return m
end

 
 
 
 
local function slotted(slot, key, build)
	if not slot then return cached(key, build) end

	local s = C.SlotMeshes[slot]
	if s and s.key == key then return s.m end
	if s and s.m and s.m.Destroy then s.m:Destroy() end

	local m = buildMesh(build)
	C.SlotMeshes[slot] = { key = key, m = m }
	return m
end

 
function C.FreeLookMeshes(ent)
	local prefix = tostring(ent:EntIndex()) .. ":"
	for slot, s in pairs(C.SlotMeshes) do
		if isstring(slot) and slot:sub(1, #prefix) == prefix then
			if s.m and s.m.Destroy then s.m:Destroy() end
			C.SlotMeshes[slot] = nil
		end
	end
	 
	local key = "hublot" .. ent:EntIndex()
	if C.PizzaOwners and C.PizzaOwners[key] then
		C.FreeParts(C.PizzaOwners[key])
		C.PizzaOwners[key] = nil
	end
end

local function drawMesh(m, pos, ang, col, scale, material)
	if not m then return end
	material = material or MAT
	material:SetVector("$color2", col and Vector(col.r / 255, col.g / 255, col.b / 255) or WHITE)
	local mat = Matrix()
	mat:Translate(pos)
	mat:Rotate(ang)
	if isvector(scale) then mat:Scale(scale)
	elseif scale and scale ~= 1 then mat:Scale(Vector(scale, scale, scale)) end

	 
	 
	local own = not C.LookLight
	if own then
		local l = render.GetLightColor(pos)
		local a = math.Clamp((l.x + l.y + l.z) / 3, 0.18, 1.4)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(a * 0.75, a * 0.75, a * 0.75)
		render.SetModelLighting(BOX_TOP, a * 1.25, a * 1.25, a * 1.2)
		render.SetModelLighting(BOX_FRONT, a, a, a)
	end

	render.SetMaterial(material)
	cam.PushModelMatrix(mat)
		m:Draw()
	cam.PopModelMatrix()

	if own then render.SuppressEngineLighting(false) end
end

local function quad(emit, a, b, c, d, col)
	local n = (b - a):Cross(c - a)
	n:Normalize()
	emit(a, n, col) emit(b, n, col) emit(c, n, col)
	emit(a, n, col) emit(c, n, col) emit(d, n, col)
end

 
 
local function quadUp(emit, a, b, c, d, col)
	local n = (b - a):Cross(c - a)
	n:Normalize()
	if n.z < 0 then n = -n end
	emit(a, n, col) emit(b, n, col) emit(c, n, col)
	emit(a, n, col) emit(c, n, col) emit(d, n, col)
end

local function shade(col, k)
	return Color(math.Clamp(col.r * k, 0, 255), math.Clamp(col.g * k, 0, 255), math.Clamp(col.b * k, 0, 255), col.a or 255)
end

 
local function ellipsoid(emit, cx, cy, r, sz, col, seg)
	seg = seg or 12
	local rings = math.max(4, math.floor(seg / 2))
	local function p(i, j)
		local th, ph = i / seg * TAU, j / rings * math.pi
		local x, y, z = math.sin(ph) * math.cos(th), math.sin(ph) * math.sin(th), math.cos(ph)
		return Vector(cx + x * r, cy + y * r, r * sz + z * r * sz), Vector(x, y, z)
	end
	for j = 0, rings - 1 do
		for i = 0, seg - 1 do
			local a, na = p(i, j)
			local b, nb = p(i + 1, j)
			local c, nc = p(i + 1, j + 1)
			local d, nd = p(i, j + 1)
			local k = 0.8 + 0.2 * (1 - j / rings)
			emit(a, na, shade(col, k)) emit(d, nd, shade(col, k)) emit(c, nc, shade(col, k))
			emit(a, na, shade(col, k)) emit(c, nc, shade(col, k)) emit(b, nb, shade(col, k))
		end
	end
end

local function box(emit, lo, hi, col)
	local x0, y0, z0, x1, y1, z1 = lo.x, lo.y, lo.z, hi.x, hi.y, hi.z
	local V = Vector
	quad(emit, V(x0, y0, z1), V(x1, y0, z1), V(x1, y1, z1), V(x0, y1, z1), col)                   
	quad(emit, V(x0, y1, z0), V(x1, y1, z0), V(x1, y0, z0), V(x0, y0, z0), shade(col, 0.7))      
	quad(emit, V(x1, y0, z0), V(x1, y1, z0), V(x1, y1, z1), V(x1, y0, z1), shade(col, 0.9))
	quad(emit, V(x0, y1, z0), V(x0, y0, z0), V(x0, y0, z1), V(x0, y1, z1), shade(col, 0.9))
	quad(emit, V(x0, y0, z0), V(x1, y0, z0), V(x1, y0, z1), V(x0, y0, z1), shade(col, 0.85))
	quad(emit, V(x1, y1, z0), V(x0, y1, z0), V(x0, y1, z1), V(x1, y1, z1), shade(col, 0.85))
end

 
local function cylinderX(emit, x0, x1, cy, cz, r, col, seg)
	seg = seg or 12
	for i = 0, seg - 1 do
		local a0, a1 = i / seg * TAU, (i + 1) / seg * TAU
		local y0, z0, y1, z1 = math.cos(a0) * r, math.sin(a0) * r, math.cos(a1) * r, math.sin(a1) * r
		local n = Vector(0, math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2))
		local k = 0.75 + 0.25 * math.max(0, n.z)
		local c = shade(col, k)
		emit(Vector(x0, cy + y0, cz + z0), n, c) emit(Vector(x1, cy + y0, cz + z0), n, c) emit(Vector(x1, cy + y1, cz + z1), n, c)
		emit(Vector(x0, cy + y0, cz + z0), n, c) emit(Vector(x1, cy + y1, cz + z1), n, c) emit(Vector(x0, cy + y1, cz + z1), n, c)
	end
end

local function hash(i, j)
	local x = math.sin(i * 12.9898 + j * 78.233) * 43758.5453
	return x - math.floor(x)
end

 
 
 

local BUILD = {
	ball = function(emit, l) ellipsoid(emit, 0, 0, l.r, 0.85, l.color, 14) end,
	block = function(emit, l) box(emit, Vector(-l.size.x / 2, -l.size.y / 2, 0), Vector(l.size.x / 2, l.size.y / 2, l.size.z), l.color) end,
	cubes = function(emit, l)
		for k = 1, l.n do
			local x, y = (hash(k, 1) - 0.5) * l.spread * 2, (hash(1, k) - 0.5) * l.spread * 2
			local z = hash(k, k) * l.size * 0.6
			local s = l.size * (0.8 + hash(k, 3) * 0.4)
			box(emit, Vector(x - s / 2, y - s / 2, z), Vector(x + s / 2, y + s / 2, z + s), shade(l.color, 0.92 + hash(k, 5) * 0.08))
		end
	end,
	sticks = function(emit, l)
		for k = 1, l.n do
			local a = k / l.n * TAU
			local y, z = math.cos(a) * l.r * hash(k, 2), l.r + math.sin(a) * l.r * hash(k, 2)
			cylinderX(emit, -l.length / 2, l.length / 2, y, z, 0.12, l.color, 5)
		end
	end,
	nest = function(emit, l)
		for k = 1, 22 do
			local a = hash(k, 4) * TAU
			local rr = l.r * (0.3 + hash(k, 6) * 0.7)
			local z = hash(k, 8) * l.h
			 
			for s = 0, 5 do
				local b0, b1 = a + s * 0.35, a + (s + 1) * 0.35
				local q0 = Vector(math.cos(b0) * rr, math.sin(b0) * rr, z)
				local q1 = Vector(math.cos(b1) * rr, math.sin(b1) * rr, z)
				local up = Vector(0, 0, 0.18)
				quad(emit, q0, q1, q1 + up, q0 + up, shade(l.color, 0.85 + hash(k, s) * 0.15))
				quad(emit, q1, q0, q0 + up, q1 + up, shade(l.color, 0.8))
			end
		end
	end,
	mince = function(emit, l)
		for k = 1, 9 do
			local x, y = (hash(k, 1) - 0.5) * l.r * 1.3, (hash(1, k) - 0.5) * l.r * 1.3
			ellipsoid(emit, x, y, l.r * (0.35 + hash(k, 7) * 0.2), 0.7, shade(l.color, 0.85 + hash(k, 2) * 0.2), 8)
		end
	end,
	dome = function(emit, l) ellipsoid(emit, 0, 0, l.r, l.h / l.r / 2, l.color, 14) end,
}

 
local function cookedColor(col, skin)
	if skin == 1 then return shade(col, 0.72) end
	if skin == 2 then return Color(52, 40, 34) end
	return col
end

 
 
 
function C.DrawLook(look, pos, ang, skin)
	local build = BUILD[look.kind]
	if not build then return end

	local col = cookedColor(look.color, skin or 0)
	local key = ("look:%s:%s"):format(look.kind, tostring(look))
	local m = cached(key, function(emit)
		local l = table.Copy(look)
		l.color = Color(255, 255, 255)
		build(emit, l)
	end)

	drawMesh(m, pos, ang, col)
end

 
 
 
function C.DrawFoodAt(owner, key, foodId, formId, portion, pos, ang, skin)
	local model, look = C.FoodModel(foodId, formId, portion)
	if look then return C.DrawLook(look, pos, ang, skin) end
	C.DrawPart(owner, key, model, pos, ang, skin)
end

 
 
 

local P = C.PizzaLook

local SEG = 36








C.PizzaModel = C.FoodMdl("pizza")
C.PizzaSkins = { pate = 0, sauce = 1, mozza = 2, garnie = 3, cuite = 4, brulee = 5 }

local SECTORS = 48
local SAUCE_Z, SAUCE_MAX = 0.45, 0.8
local UV = 1 / 7       

local function smooth(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end









local SAUCE_RINGS = { 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.68, 0.75, 0.81, SAUCE_MAX }

local function sauceField(cells, x, y)
	local g = C.SauceGrid
	 
	local fx, fy = (x + 1) * g / 2 + 0.5, (y + 1) * g / 2 + 0.5
	local i0, j0 = math.floor(fx), math.floor(fy)
	local tx, ty = fx - i0, fy - j0
	local function at(i, j)
		if i < 1 or j < 1 or i > g or j > g then return 0 end
		return cells[(j - 1) * g + i] and 1 or 0
	end
	local v = Lerp(ty, Lerp(tx, at(i0, j0), at(i0 + 1, j0)), Lerp(tx, at(i0, j0 + 1), at(i0 + 1, j0 + 1)))
	return v + (hash(x * 7.1, y * 5.3) - 0.5) * 0.22
end

 
 
local function clipEmit(emit, P, V, col, n)
	local out = {}
	for k = 1, 3 do
		local a, b = k, k % 3 + 1
		local va, vb = V[a] - 0.5, V[b] - 0.5
		if va >= 0 then out[#out + 1] = P[a] end
		if (va >= 0) ~= (vb >= 0) then
			out[#out + 1] = LerpVector(va / (va - vb), P[a], P[b])
		end
	end
	for k = 2, #out - 1 do
		local p0, p1, p2 = out[1], out[k], out[k + 1]
		emit(p0, n, col, p0.x * UV, p0.y * UV)
		emit(p1, n, col, p1.x * UV, p1.y * UV)
		emit(p2, n, col, p2.x * UV, p2.y * UV)
	end
end

local function sauceMesh(sauce, shape, slot)
	local enc = G.RollEncode(shape)
	return slotted(slot and (slot .. ":sauce"), "sauce:" .. sauce .. ":" .. enc, function(emit)
		local cells = G.SauceDecode(sauce)
		local R = C.PizzaRadius
		local up = Vector(0, 0, 1)
		local white = Color(255, 255, 255)

		 
		local grid = {}
		for k, f in ipairs(SAUCE_RINGS) do
			grid[k] = {}
			for i = 0, SECTORS - 1 do
				local a = i / SECTORS * TAU
				local r = G.RollRadius(shape, a) * f
				local x, y = math.cos(a) * r, math.sin(a) * r
				grid[k][i] = { Vector(x * R, y * R, SAUCE_Z), sauceField(cells, x, y) }
			end
		end

		for k = 1, #SAUCE_RINGS - 1 do
			for i = 0, SECTORS - 1 do
				local j = (i + 1) % SECTORS
				local A, B, Cc, D = grid[k][i], grid[k][j], grid[k + 1][i], grid[k + 1][j]
				clipEmit(emit, { A[1], D[1], B[1] }, { A[2], D[2], B[2] }, white, up)
				clipEmit(emit, { A[1], Cc[1], D[1] }, { A[2], Cc[2], D[2] }, white, up)
			end
		end
	end)
end

 
local function peelMesh()
	return cached("peel", function(emit)
		local col = P.peel
		local r, t = 6.9, 0.4
		local up = Vector(0, 0, 1)
		for i = 0, SEG - 1 do
			local a0, a1 = i / SEG * TAU, (i + 1) / SEG * TAU
			local p0, p1 = Vector(math.cos(a0) * r, math.sin(a0) * r, t), Vector(math.cos(a1) * r, math.sin(a1) * r, t)
			emit(Vector(0, 0, t), up, col) emit(p0, up, col) emit(p1, up, col)
			quad(emit, p0 - Vector(0, 0, t), p1 - Vector(0, 0, t), p1, p0, shade(col, 0.8))
		end
		box(emit, Vector(6.5, -0.8, 0), Vector(13, 0.8, t), shade(col, 0.95))
	end)
end

 
 
 
 
function C.PizzaSkin(layers, sauce, bake)
	local S = C.PizzaSkins
	bake = bake or 0
	if bake >= C.Burn then return S.brulee end
	if bake >= 0.6 then return S.cuite end

	local hasSauce, mozza, tomato = sauce and sauce ~= "", false, false
	for _, l in ipairs(layers or {}) do
		if l.food == "sauce_tomate" then hasSauce = true
		elseif l.food == "mozzarella" then mozza = true
		elseif l.food == "tomate" then tomato = true end
	end
	if tomato then return S.garnie end
	if mozza then return S.mozza end
	if hasSauce then return S.sauce end
	return S.pate
end

C.PizzaOwners = C.PizzaOwners or {}

 
 
 
 
function C.DrawPizza(data, pos, ang)
	if data.peel then drawMesh(peelMesh(), pos, ang, P.peel) end

	 
	 
	local top = pos + ang:Up() * (data.peel and 0.4 or (data.base or 0))

	local owner = data.slot
	if not IsEntity(owner) then
		local key = tostring(owner or "pizza")
		C.PizzaOwners[key] = C.PizzaOwners[key] or {}
		owner = C.PizzaOwners[key]
	end

	 
	 
	local shape, sum = data.shape or {}, 0
	for _, v in ipairs(shape) do sum = sum + v end
	local k = #shape > 0 and sum / #shape or 1

	local p = C.Part(owner, "pizza", C.PizzaModel)
	if not p then return top end
	if p.mrpScale ~= k then
		local m = Matrix()
		m:Scale(Vector(k, k, 1))
		p:EnableMatrix("RenderMultiply", m)
		p.mrpScale = k
	end
	C.DrawPart(owner, "pizza", C.PizzaModel, top, ang, data.skin or 0)

	if data.preview and data.preview ~= "" then
		local slot = IsEntity(data.slot) and IsValid(data.slot) and tostring(data.slot:EntIndex()) or nil
		drawMesh(sauceMesh(data.preview, shape, slot), top, ang, nil, nil, SAUCE_MAT)
	end

	return top
end

 
 
 
 
 
local DOUGH_MAT = Material("modernlyrp/cooking/v3/pate_etalee")
local DOUGH_RINGS = { 0, 0.4, 0.75, 0.88, 0.95, 1 }
local function doughZ(f)
	if f <= 0.75 then return 0.4 end
	if f <= 0.9 then return 0.4 + 0.35 * smooth((f - 0.75) / 0.15) end
	return 0.75 - 0.45 * smooth((f - 0.9) / 0.1)
end

function C.DrawDoughShape(shape, pos, ang)
	local m = slotted("roll:dough", "rolldough:" .. G.RollEncode(shape), function(emit)
		local R = C.PizzaRadius
		local white = Color(255, 255, 255)
		local function pt(f, a)
			local r = G.RollRadius(shape, a) * R
			local c, sn = math.cos(a), math.sin(a)
			local df = 0.02
			local dz = (doughZ(math.min(f + df, 1)) - doughZ(math.max(f - df, 0))) / (2 * df * r)
			local n = Vector(-dz * c, -dz * sn, 1)
			n:Normalize()
			return Vector(c * r * f, sn * r * f, doughZ(f)), n, 0.5 + f * c / 2, 0.5 - f * sn / 2
		end
		for i = 0, SECTORS - 1 do
			local a0, a1 = i / SECTORS * TAU, (i + 1) / SECTORS * TAU
			for k = 1, #DOUGH_RINGS - 1 do
				local P = { { pt(DOUGH_RINGS[k], a0) }, { pt(DOUGH_RINGS[k + 1], a1) }, { pt(DOUGH_RINGS[k], a1) },
					{ pt(DOUGH_RINGS[k + 1], a0) } }
				 
				 
				 
				for _, idx in ipairs({ 1, 3, 2, 1, 2, 4 }) do
					local q = P[idx]
					emit(q[1], q[2], white, q[3], q[4])
				end
			end
		end
	end)
	drawMesh(m, pos, ang, nil, nil, DOUGH_MAT)
end

 
function C.DrawPizzaToppings() end

 
 
 

 
 
 
local TOOLS = {}

 
 
 
local delivered = {}

local function kit(name)
	local m = delivered[name]
	if m then return m end

	m = C.Kit(name)
	if not file.Exists(m, "GAME") then return nil end

	delivered[name] = m
	return m
end

 
function C.DrawRollingPin(pos, ang)
	local model = kit("rouleau")
	if model then return C.DrawPart(TOOLS, "pin", model, pos, ang) end

	local m = cached("pin", function(emit)
		cylinderX(emit, -5.5, 5.5, 0, 0, 0.75, Color(214, 176, 124), 14)
		cylinderX(emit, -8.2, -5.5, 0, 0, 0.38, Color(170, 124, 80), 10)
		cylinderX(emit, 5.5, 8.2, 0, 0, 0.38, Color(170, 124, 80), 10)
	end)
	local a = Angle(ang.p, ang.y, ang.r)
	a:RotateAroundAxis(a:Up(), 90)
	drawMesh(m, pos, a, Color(214, 176, 124))
end

 
function C.DrawSpoon(pos, ang)
	 
	 
	local model = kit("cuillere")
	if model then
		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(ang:Up(), 180)
		return C.DrawPart(TOOLS, "spoon", model, pos + ang:Forward() * 5.5, a)
	end

	local m = cached("spoon", function(emit)
		cylinderX(emit, 0.6, 10, 0, 0.1, 0.22, Color(196, 150, 96), 8)
		ellipsoid(emit, 0, 0, 0.9, 0.35, Color(186, 140, 88), 10)
	end)
	drawMesh(m, pos, ang, Color(196, 150, 96))
end

 
function C.DrawPot(owner, pos, ang, water, boil, key)
	local model = kit("casserole")
	local m = not model and cached("pot", function(emit)
		local r, hgt, col = 3.6, 3.4, Color(200, 204, 210)
		for i = 0, SEG - 1 do
			local a0, a1 = i / SEG * TAU, (i + 1) / SEG * TAU
			local o0 = Vector(math.cos(a0) * r, math.sin(a0) * r, 0)
			local o1 = Vector(math.cos(a1) * r, math.sin(a1) * r, 0)
			local up = Vector(0, 0, hgt)
			quad(emit, o0, o1, o1 + up, o0 + up, shade(col, 0.85))
			quad(emit, o1 * 0.96 + up, o0 * 0.96 + up, o0 * 0.96, o1 * 0.96, shade(col, 0.55))
			emit(Vector(0, 0, 0.05), Vector(0, 0, 1), shade(col, 0.5)) emit(o1 * 0.96 + Vector(0, 0, 0.05), Vector(0, 0, 1), shade(col, 0.5)) emit(o0 * 0.96 + Vector(0, 0, 0.05), Vector(0, 0, 1), shade(col, 0.5))
		end
		box(emit, Vector(3.5, -0.35, 2.6), Vector(9, 0.35, 3.1), Color(40, 40, 44))
	end)
	if model then C.DrawPart(owner, key or "pot", model, pos, ang) else drawMesh(m, pos, ang, Color(200, 204, 210)) end

	 
	local level = 2.4
	local wm = cached("water", function(emit)
		local r = 3.45
		local col = Color(170, 205, 230, 255)
		for i = 0, SEG - 1 do
			local a0, a1 = i / SEG * TAU, (i + 1) / SEG * TAU
			emit(Vector(0, 0, 0), Vector(0, 0, 1), col)
			emit(Vector(math.cos(a1) * r, math.sin(a1) * r, 0), Vector(0, 0, 1), col)
			emit(Vector(math.cos(a0) * r, math.sin(a0) * r, 0), Vector(0, 0, 1), col)
		end
	end)
	local wobble = boil and math.sin(CurTime() * 25) * 0.05 or 0
	drawMesh(wm, pos + ang:Up() * (level + wobble), ang, Color(150, 190, 220))
end

 
local BUBBLE = Material("sprites/light_glow02_add")
function C.DrawBubbles(pos, ang, water)
	if water < 0.6 then return end
	render.SetMaterial(BUBBLE)
	local n = water >= 1 and 14 or 4
	local t = CurTime()
	for k = 1, n do
		local ph = (t * (0.8 + hash(k, 1)) + hash(k, 2)) % 1
		local a = hash(k, 3) * TAU + t * 0.3
		local rr = hash(k, 4) * 3
		local p = pos + ang:Forward() * math.cos(a) * rr + ang:Right() * math.sin(a) * rr + ang:Up() * (2.45 + ph * 0.3)
		render.DrawSprite(p, 0.5 + ph * 0.6, 0.5 + ph * 0.6, Color(255, 255, 255, 140 * (1 - ph)))
	end
end

 
function C.DrawOvenDoor(pos, ang, owner, key)
	local model = kit("porte_four")
	if model then return C.DrawPart(owner or TOOLS, key or "door", model, pos, ang) end

	local m = cached("ovendoor", function(emit)
		local D = C.OvenDoor
		local w, h, t = D.width / 2, D.height, D.depth
		box(emit, Vector(0, -w, 0), Vector(t, w, h), Color(196, 200, 206))
		box(emit, Vector(t, -w + 2.5, 1.8), Vector(t + 0.05, w - 2.5, 7.4), Color(34, 30, 30))
		box(emit, Vector(t + 0.5, -w + 2, h - 2.4), Vector(t + 0.9, w - 2, h - 1.9), Color(70, 72, 78))
	end)
	drawMesh(m, pos, ang, Color(196, 200, 206))
end

 
 
 









C.Sections = {
	tomate = { mat = "tomate_coupe", rows = { { 0.013, 0.013, 1.116, 1.116 }, { -0.598, 0.61, 0.513, 1.683 }, { -0.805, 0.838, 0.346, 1.861 }, { -0.954, 0.988, 0.219, 1.974 }, { -1.072, 1.097, 0.146, 2.039 }, { -1.168, 1.181, 0.093, 2.088 }, { -1.234, 1.232, 0.066, 2.099 }, { -1.281, 1.274, 0.041, 2.121 }, { -1.316, 1.307, 0.016, 2.146 }, { -1.329, 1.325, 0.003, 2.165 }, { -1.336, 1.336, 0, 2.166 }, { -1.32, 1.32, 0.006, 2.11 }, { -1.296, 1.294, 0.022, 2.158 }, { -1.257, 1.253, 0.05, 2.162 }, { -1.209, 1.2, 0.08, 2.149 }, { -1.157, 1.139, 0.115, 2.123 }, { -1.072, 1.052, 0.185, 2.055 }, { -0.963, 0.934, 0.259, 1.983 }, { -0.812, 0.784, 0.398, 1.838 }, { -0.572, 0.579, 0.577, 1.627 }, { 0.013, 0.013, 1.117, 1.117 } } },
	oignon = { mat = "oignon_coupe", rows = { { -0.188, -0.188, 1.103, 1.103 }, { -0.543, 0.405, 0.655, 1.664 }, { -0.77, 0.687, 0.471, 1.872 }, { -0.936, 0.899, 0.34, 2.007 }, { -1.044, 1.011, 0.236, 2.104 }, { -1.131, 1.1, 0.175, 2.185 }, { -1.179, 1.154, 0.135, 2.252 }, { -1.214, 1.199, 0.108, 2.318 }, { -1.239, 1.23, 0.081, 2.382 }, { -1.252, 1.247, 0.068, 2.428 }, { -1.262, 1.262, 0.063, 2.44 }, { -1.252, 1.246, 0.065, 2.431 }, { -1.242, 1.23, 0.075, 2.405 }, { -1.2, 1.183, 0.088, 2.332 }, { -1.151, 1.118, 0.111, 2.258 }, { -1.083, 1.043, 0.146, 2.185 }, { -0.997, 0.953, 0.214, 2.114 }, { -0.895, 0.847, 0.295, 2.005 }, { -0.781, 0.722, 0.429, 1.885 }, { -0.607, 0.51, 0.632, 1.681 }, { -0.185, -0.185, 1.18, 1.18 } } },
	laitue = { mat = "laitue_coupe", rows = { { -0.161, -0.161, 1.987, 1.987 }, { -0.161, -0.161, 1.987, 1.987 }, { -0.161, -0.161, 1.987, 1.987 }, { -0.161, -0.161, 1.987, 1.987 }, { -0.161, -0.161, 1.987, 1.987 }, { -0.901, 0.718, 1.538, 3.093 }, { -1.197, 0.979, 0.976, 2.915 }, { -1.644, 1.184, 0.788, 2.972 }, { -1.826, 1.436, 0.707, 2.988 }, { -2.057, 1.584, 0, 3.099 }, { -1.962, 1.532, 0, 3.221 }, { -1.761, 1.492, 0, 3.142 }, { -1.763, 1.548, 0.692, 3.012 }, { -1.635, 1.362, 0.833, 3.044 }, { -1.484, 1.07, 1.201, 3.009 }, { -1.126, 0.657, 1.545, 3.125 }, { 0.546, 0.579, 2.31, 2.315 }, { 0.578, 0.578, 2.311, 2.311 }, { 0.578, 0.578, 2.311, 2.311 }, { 0.578, 0.578, 2.311, 2.311 }, { 0.578, 0.578, 2.311, 2.311 } } },
	mozzarella = { mat = "mozza_coupe", rows = { { -0.116, 0.115, 0.594, 0.596 }, { -0.658, 0.656, 0.336, 1.165 }, { -0.876, 0.873, 0.178, 1.333 }, { -1.028, 1.027, 0.12, 1.429 }, { -1.142, 1.141, 0.061, 1.504 }, { -1.222, 1.22, 0.023, 1.572 }, { -1.292, 1.29, 0.016, 1.627 }, { -1.331, 1.332, 0.009, 1.682 }, { -1.367, 1.37, 0.005, 1.735 }, { -1.378, 1.38, 0.002, 1.786 }, { -1.389, 1.389, 0, 1.803 }, { -1.379, 1.381, 0.002, 1.772 }, { -1.368, 1.373, 0.002, 1.721 }, { -1.33, 1.335, 0.004, 1.676 }, { -1.291, 1.296, 0.013, 1.624 }, { -1.219, 1.223, 0.02, 1.564 }, { -1.136, 1.138, 0.062, 1.492 }, { -1.022, 1.019, 0.121, 1.417 }, { -0.862, 0.857, 0.18, 1.312 }, { -0.636, 0.63, 0.345, 1.149 }, { -0.117, 0.116, 0.592, 0.594 } } },
}

local SECTION_MATS = {}

local function sectionMat(name)
	local m = SECTION_MATS[name]
	if not m then
		m = texMat("mrp_cooking_cut_" .. name .. "_v1", "modernlyrp/cooking/v3/" .. name)
		SECTION_MATS[name] = m
	end
	return m
end

 
 
local function sectionAt(rows, t)
	local f = math.Clamp(t, 0, 1) * (#rows - 1)
	local i = math.min(math.floor(f), #rows - 2)
	local a, b, k = rows[i + 1], rows[i + 2], f - i
	local x0, x1 = Lerp(k, a[1], b[1]), Lerp(k, a[2], b[2])
	local z0, z1 = Lerp(k, a[3], b[3]), Lerp(k, a[4], b[4])
	if x1 - x0 < 0.08 or z1 - z0 < 0.08 then return nil end
	return x0, x1, z0, z1
end

 
local function sectionMesh(sign)
	return cached("section" .. sign, function(emit)
		local n, white, seg = Vector(0, sign, 0), Color(255, 255, 255), 28
		local function e(p) emit(p, n, white, 0.5 + p.x * 0.49, 0.5 - p.z * 0.49) end
		for i = 0, seg - 1 do
			local a0, a1 = i / seg * TAU, (i + 1) / seg * TAU
			local p0 = Vector(math.cos(a0), 0, math.sin(a0))
			local p1 = Vector(math.cos(a1), 0, math.sin(a1))
			e(Vector()) e(p0) e(p1)
		end
	end)
end

 
 
 
function C.DrawSection(foodId, t, pos, ang, y, sign)
	local s = C.Sections[foodId]
	if not s then return end
	local x0, x1, z0, z1 = sectionAt(s.rows, t)
	if not x0 then return end

	local center = LocalToWorld(Vector((x0 + x1) / 2, y, (z0 + z1) / 2), Angle(), pos, ang)
	drawMesh(sectionMesh(sign), center, ang, nil, Vector((x1 - x0) / 2, 1, (z1 - z0) / 2), sectionMat(s.mat))
end

 
for _, m in pairs(C.MeshCache) do if m.Destroy then m:Destroy() end end
C.MeshCache = {}
C.MeshCount = 0

