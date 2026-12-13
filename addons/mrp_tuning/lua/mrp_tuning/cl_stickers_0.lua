-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_stickers.lua





























































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local DEBUG = CreateClientConVar("mrp_tuning_stickers_debug", "0", false, false,
	"Stickers : dessine le repere de chaque emplacement sur la voiture visée", 0, 1)

 
local DRAW_DIST = { 1200, 2200, 3500 }

local OFFSET = 0.1              
local BUILD_BUDGET = 0.003      
local MAX_TRIS = 20000          
local GRID = 32                 
local VIS_TOL = 1.5             
local GEOM_VERSION = 2           

 
 
local function maxScale()
	local m = 1

	for _, s in ipairs(T.StickerSizes or {}) do m = math.max(m, s.scale) end

	return m
end

local function quality()
	local cv = GetConVar("mrp_tuning_paint_quality")

	return math.Clamp(cv and cv:GetInt() or 1, 0, 2)
end

 
 
 
















T.StickerPlaces = {
	hood = { surface = "body", n = Vector(0, 0, 1), right = Vector(0, 1, 0),
		at = { x = 0.79, y = 0.5 }, frame = { { "dy", 0.5 }, { "dx", 0.2 } } },
	door_l = { surface = "body", n = Vector(0, 1, 0), right = Vector(-1, 0, 0),
		at = { x = 0.52, z = 0.40 }, frame = { { "dx", 0.26 }, { "dz", 0.30 } } },
	door_r = { surface = "body", n = Vector(0, -1, 0), right = Vector(1, 0, 0),
		at = { x = 0.52, z = 0.40 }, frame = { { "dx", 0.26 }, { "dz", 0.30 } } },
	fender_l = { surface = "body", n = Vector(0, 1, 0), right = Vector(-1, 0, 0),
		at = { x = 0.72, z = 0.50 }, frame = { { "dx", 0.12 }, { "dz", 0.26 } } },
	fender_r = { surface = "body", n = Vector(0, -1, 0), right = Vector(1, 0, 0),
		at = { x = 0.72, z = 0.50 }, frame = { { "dx", 0.12 }, { "dz", 0.26 } } },
	rear_window = { surface = "glass", n = Vector(-1, 0, 0), right = Vector(0, -1, 0),
		frame = { 0.8, 0.7 } },
	windshield_band = { surface = "glass", n = Vector(1, 0, 0), right = Vector(0, 1, 0),
		frame = { 0.9, 0.2 }, band = true },
}

 
 
 

 
local function boneMatrices(rel, bind)
	local out = {}

	for b, r in pairs(rel) do
		if bind[b] then out[b] = (r * bind[b].matrix):ToTable() end
	end

	return out
end









local function frameYaw(ent)
	local y = ent.mrpFrameYaw
	if y == nil then y = ent.TDM and tonumber(ent.TDM.deltaYaw) or 0 end

	return y
end

local yawFix = Matrix()

local function frameMatrix(ent)
	local m = ent:GetWorldTransformMatrix()
	local y = frameYaw(ent)

	if y ~= 0 then
		yawFix:SetAngles(Angle(0, -y, 0))
		m = m * yawFix
	end

	return m
end

T.StickerFrame = frameMatrix

local function relBones(ent)
	ent:SetupBones()

	local inv = frameMatrix(ent):GetInverse()
	local rel = {}

	for b = 0, ent:GetBoneCount() - 1 do
		local m = ent:GetBoneMatrix(b)
		if m then rel[b] = inv * m end
	end

	return rel
end









local function newSurface() return { P = {}, Nn = {}, B = {}, n = 0 } end

local function addTriangle(surf, tri)
	local P, Nn, B, k = surf.P, surf.Nn, surf.B, surf.n * 9

	for i = 1, 9 do P[k + i] = tri[i] Nn[k + i] = tri[9 + i] end

	local j = surf.n * 6
	B[j + 1], B[j + 2] = math.min(tri[1], tri[4], tri[7]), math.max(tri[1], tri[4], tri[7])
	B[j + 3], B[j + 4] = math.min(tri[2], tri[5], tri[8]), math.max(tri[2], tri[5], tri[8])
	B[j + 5], B[j + 6] = math.min(tri[3], tri[6], tri[9]), math.max(tri[3], tri[6], tri[9])

	surf.n = surf.n + 1
end

 
local function readMeshes(model, rel, bodyNames, glassNames)
	 
	 
	local meshes, bind

	if T.PaintFxReadMeshes then
		meshes, bind = T.PaintFxReadMeshes(model, 0)
	else
		meshes, bind = util.GetModelMeshes(model, 0, 0)
		coroutine.yield()
	end

	if not meshes or not bind then return nil end

	local M = boneMatrices(rel, bind)
	local body, glass = newSurface(), newSurface()
	local xmin, xmax, ymin, ymax, zmin, zmax = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local spent = SysTime()
	local tri = {}

	for _, m in ipairs(meshes) do
		local name = string.lower(m.material or "")
		local surf = bodyNames[name] and body or (glassNames[name] and glass) or nil

		if surf then
			local list = m.triangles

			for i = 1, #list - 2, 3 do
				local ok = true

				for k = 0, 2 do
					local v = list[i + k]
					local b = v.weights and v.weights[1] and v.weights[1].bone or 0
					local mb = M[b]

					if not mb or not v.pos then ok = false break end

					 
					local x, y, z = v.pos:Unpack()
					local ax, ay, az = (v.normal or vector_up):Unpack()
					local px = mb[1][1] * x + mb[1][2] * y + mb[1][3] * z + mb[1][4]
					local py = mb[2][1] * x + mb[2][2] * y + mb[2][3] * z + mb[2][4]
					local pz = mb[3][1] * x + mb[3][2] * y + mb[3][3] * z + mb[3][4]
					local nx = mb[1][1] * ax + mb[1][2] * ay + mb[1][3] * az
					local ny = mb[2][1] * ax + mb[2][2] * ay + mb[2][3] * az
					local nz = mb[3][1] * ax + mb[3][2] * ay + mb[3][3] * az
					local l = math.sqrt(nx * nx + ny * ny + nz * nz)
					if l < 1e-6 then l = 1 end

					tri[k * 3 + 1], tri[k * 3 + 2], tri[k * 3 + 3] = px, py, pz
					tri[9 + k * 3 + 1], tri[9 + k * 3 + 2], tri[9 + k * 3 + 3] = nx / l, ny / l, nz / l

					if surf == body then
						xmin, xmax = math.min(xmin, px), math.max(xmax, px)
						ymin, ymax = math.min(ymin, py), math.max(ymax, py)
						zmin, zmax = math.min(zmin, pz), math.max(zmax, pz)
					end
				end

				if ok then addTriangle(surf, tri) end

				if SysTime() - spent > BUILD_BUDGET then
					coroutine.yield()
					spent = SysTime()
				end
			end
		end
	end

	if body.n == 0 or xmax <= xmin or ymax <= ymin or zmax <= zmin then return nil end

	return body, glass, { xmin, xmax, ymin, ymax, zmin, zmax }
end

 
 
 

 
local function rayTri(ox, oy, oz, dx, dy, dz, P, k)
	local ax, ay, az = P[k + 1], P[k + 2], P[k + 3]
	local e1x, e1y, e1z = P[k + 4] - ax, P[k + 5] - ay, P[k + 6] - az
	local e2x, e2y, e2z = P[k + 7] - ax, P[k + 8] - ay, P[k + 9] - az
	local px, py, pz = dy * e2z - dz * e2y, dz * e2x - dx * e2z, dx * e2y - dy * e2x
	local det = e1x * px + e1y * py + e1z * pz

	if det > -1e-9 and det < 1e-9 then return nil end

	local inv = 1 / det
	local tx, ty, tz = ox - ax, oy - ay, oz - az
	local u = (tx * px + ty * py + tz * pz) * inv
	if u < 0 or u > 1 then return nil end

	local qx, qy, qz = ty * e1z - tz * e1y, tz * e1x - tx * e1z, tx * e1y - ty * e1x
	local v = (dx * qx + dy * qy + dz * qz) * inv
	if v < 0 or u + v > 1 then return nil end

	local t = (e2x * qx + e2y * qy + e2z * qz) * inv
	if t <= 0 then return nil end

	return t, u, v
end

 
local function triNormal(Nn, k)
	local x = Nn[k + 1] + Nn[k + 4] + Nn[k + 7]
	local y = Nn[k + 2] + Nn[k + 5] + Nn[k + 8]
	local z = Nn[k + 3] + Nn[k + 6] + Nn[k + 9]
	local l = math.sqrt(x * x + y * y + z * z)

	if l < 1e-6 then return 0, 0, 0 end

	return x / l, y / l, z / l
end

 
 
 
 
 
local function cast(surf, O, D, n, minDot, keep)
	local P, Nn, B = surf.P, surf.Nn, surf.B
	local best, bu, bv, bk
	local ox, oy, oz, dx, dy, dz = O.x, O.y, O.z, D.x, D.y, D.z

	 
	 
	local axis = (math.abs(dz) > 0.999 and 3) or (math.abs(dy) > 0.999 and 2) or (math.abs(dx) > 0.999 and 1) or 0

	local function try(i)
		local j = (i - 1) * 6

		if axis == 3 then
			if ox < B[j + 1] or ox > B[j + 2] or oy < B[j + 3] or oy > B[j + 4] then return end
		elseif axis == 2 then
			if ox < B[j + 1] or ox > B[j + 2] or oz < B[j + 5] or oz > B[j + 6] then return end
		elseif axis == 1 then
			if oy < B[j + 3] or oy > B[j + 4] or oz < B[j + 5] or oz > B[j + 6] then return end
		end

		local k = (i - 1) * 9
		local t, u, v = rayTri(ox, oy, oz, dx, dy, dz, P, k)

		if t and (not best or t < best) then
			local nx, ny, nz = triNormal(Nn, k)

			if nx * n.x + ny * n.y + nz * n.z > minDot then best, bu, bv, bk = t, u, v, k end
		end
	end

	if keep then
		for _, i in ipairs(keep) do try(i) end
	else
		for i = 1, surf.n do
			try(i)
			if i % 20000 == 0 then coroutine.yield() end
		end
	end

	if not best then return nil end

	local w = 1 - bu - bv
	local nx = Nn[bk + 1] * w + Nn[bk + 4] * bu + Nn[bk + 7] * bv
	local ny = Nn[bk + 2] * w + Nn[bk + 5] * bu + Nn[bk + 8] * bv
	local nz = Nn[bk + 3] * w + Nn[bk + 6] * bu + Nn[bk + 9] * bv

	local N = Vector(nx, ny, nz)
	N:Normalize()

	return O + D * best, N, bk / 9 + 1
end

 
 
local function smoothNormal(surf, p, n, radius, fallback)
	local P, Nn, B = surf.P, surf.Nn, surf.B
	local sx, sy, sz, r2 = 0, 0, 0, radius * radius
	local px, py, pz = p.x, p.y, p.z

	for i = 1, surf.n do
		local j = (i - 1) * 6

		 
		if px + radius >= B[j + 1] and px - radius <= B[j + 2] and py + radius >= B[j + 3] and py - radius <= B[j + 4]
			and pz + radius >= B[j + 5] and pz - radius <= B[j + 6] then
			local k = (i - 1) * 9
			local cx = (P[k + 1] + P[k + 4] + P[k + 7]) / 3 - px
			local cy = (P[k + 2] + P[k + 5] + P[k + 8]) / 3 - py
			local cz = (P[k + 3] + P[k + 6] + P[k + 9]) / 3 - pz

			if cx * cx + cy * cy + cz * cz < r2 then
				local nx, ny, nz = triNormal(Nn, k)

				if nx * n.x + ny * n.y + nz * n.z > 0.3 then sx, sy, sz = sx + nx, sy + ny, sz + nz end
			end
		end

		if i % 20000 == 0 then coroutine.yield() end
	end

	local N = Vector(sx, sy, sz)
	if N:LengthSqr() < 1e-6 then return fallback end

	N:Normalize()

	return N
end

 
 
local function frameAxes(N, right)
	local R = right - N * N:Dot(right)
	if R:LengthSqr() < 1e-4 then return nil end

	R:Normalize()

	return R, N:Cross(R)
end

 
 
 

local function dims(b) return b[2] - b[1], b[4] - b[3], b[6] - b[5] end

local function lerp(t, a, b) return a + (b - a) * t end

 
 
local function glassCandidates(glass, n, b)
	local keep = {}
	local P, Nn = glass.P, glass.Nn
	local _, dy, dz = dims(b)
	local ymid = (b[3] + b[4]) / 2

	for i = 1, glass.n do
		local k = (i - 1) * 9
		local nx, ny, nz = triNormal(Nn, k)
		local cy = (P[k + 2] + P[k + 5] + P[k + 8]) / 3
		local cz = (P[k + 3] + P[k + 6] + P[k + 9]) / 3

		if nx * n.x + ny * n.y + nz * n.z > 0.3 and nz > -0.1
			and cz > b[5] + dz * 0.5 and math.abs(cy - ymid) < dy * 0.36 then
			keep[#keep + 1] = i
		end
	end

	return keep
end

 
local function span(list)
	if #list == 0 then return 0, 0 end

	table.sort(list)

	local lo = list[math.max(1, math.floor(#list * 0.05))]
	local hi = list[math.max(1, math.ceil(#list * 0.95))]

	return lo, hi
end

 
 
 
local function underFrame(surf, C, R, U, N, W, H, keep)
	local P, Nn = surf.P, surf.Nn
	local hw, hh = W / 2 + 1, H / 2 + 1
	local depth = math.max(W, H) * 0.4 + 3
	local cx, cy, cz = C.x, C.y, C.z
	local cand = {}

	local function proj(k, j)
		local x, y, z = P[k + j + 1] - cx, P[k + j + 2] - cy, P[k + j + 3] - cz

		return x * R.x + y * R.y + z * R.z, x * U.x + y * U.y + z * U.z, x * N.x + y * N.y + z * N.z
	end

	local B = surf.B
	local rad2 = hw * hw + hh * hh + depth * depth

	local function consider(i)
		 
		local j = (i - 1) * 6
		local ex = math.max(B[j + 1] - cx, 0, cx - B[j + 2])
		local ey = math.max(B[j + 3] - cy, 0, cy - B[j + 4])
		local ez = math.max(B[j + 5] - cz, 0, cz - B[j + 6])
		if ex * ex + ey * ey + ez * ez > rad2 then return end

		local k = (i - 1) * 9
		local nx, ny, nz = triNormal(Nn, k)

		if nx * N.x + ny * N.y + nz * N.z <= 0.15 then return end

		local a1, b1, c1 = proj(k, 0)
		local a2, b2, c2 = proj(k, 3)
		local a3, b3, c3 = proj(k, 6)

		if math.max(a1, a2, a3) < -hw or math.min(a1, a2, a3) > hw then return end
		if math.max(b1, b2, b3) < -hh or math.min(b1, b2, b3) > hh then return end
		if math.max(c1, c2, c3) < -depth or math.min(c1, c2, c3) > depth then return end

		cand[#cand + 1] = { k = k, a1, b1, c1, a2, b2, c2, a3, b3, c3 }
	end

	if keep then
		for _, i in ipairs(keep) do consider(i) end
	else
		for i = 1, surf.n do
			consider(i)
			if i % 5000 == 0 then coroutine.yield() end
		end
	end

	 
	 
	local top = {}
	local sa, sb = GRID / (2 * hw), GRID / (2 * hh)

	local function cell(a, b)
		local i = math.Clamp(math.floor((a + hw) * sa), 0, GRID - 1)
		local j = math.Clamp(math.floor((b + hh) * sb), 0, GRID - 1)

		return j * GRID + i
	end

	local function mark(id, c)
		if not top[id] or c > top[id] then top[id] = c end
	end

	for _, t in ipairs(cand) do
		local a1, b1, c1, a2, b2, c2, a3, b3, c3 = t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8], t[9]

		mark(cell(a1, b1), c1) mark(cell(a2, b2), c2) mark(cell(a3, b3), c3)

		local i0 = math.Clamp(math.floor((math.min(a1, a2, a3) + hw) * sa), 0, GRID - 1)
		local i1 = math.Clamp(math.floor((math.max(a1, a2, a3) + hw) * sa), 0, GRID - 1)
		local j0 = math.Clamp(math.floor((math.min(b1, b2, b3) + hh) * sb), 0, GRID - 1)
		local j1 = math.Clamp(math.floor((math.max(b1, b2, b3) + hh) * sb), 0, GRID - 1)
		local den = (b2 - b3) * (a1 - a3) + (a3 - a2) * (b1 - b3)

		if math.abs(den) > 1e-9 and (i1 - i0 + 1) * (j1 - j0 + 1) <= GRID * GRID then
			for j = j0, j1 do
				local bb = (j + 0.5) / sb - hh

				for i = i0, i1 do
					local aa = (i + 0.5) / sa - hw
					local l1 = ((b2 - b3) * (aa - a3) + (a3 - a2) * (bb - b3)) / den
					local l2 = ((b3 - b1) * (aa - a3) + (a1 - a3) * (bb - b3)) / den
					local l3 = 1 - l1 - l2

					if l1 >= 0 and l2 >= 0 and l3 >= 0 then mark(j * GRID + i, l1 * c1 + l2 * c2 + l3 * c3) end
				end
			end
		end
	end

	local out = {}

	for _, t in ipairs(cand) do
		local seen = false

		for j = 0, 2 do
			local a, b, c = t[j * 3 + 1], t[j * 3 + 2], t[j * 3 + 3]
			if c >= (top[cell(a, b)] or c) - VIS_TOL then seen = true break end
		end

		if not seen then
			local a = (t[1] + t[4] + t[7]) / 3
			local b = (t[2] + t[5] + t[8]) / 3
			local c = (t[3] + t[6] + t[9]) / 3
			seen = c >= (top[cell(a, b)] or c) - VIS_TOL
		end

		if seen then
			local k = t.k
			local tri = {}

			for j = 0, 2 do
				tri[j + 1] = { t[j * 3 + 1], t[j * 3 + 2],
					P[k + j * 3 + 1], P[k + j * 3 + 2], P[k + j * 3 + 3],
					Nn[k + j * 3 + 1], Nn[k + j * 3 + 2], Nn[k + j * 3 + 3] }
			end

			out[#out + 1] = tri
		end
	end

	return out
end

 
 
local function bodyPlace(spec, body, b)
	local dx, dy, dz = dims(b)
	local n = spec.n
	local W = (spec.frame[1][1] == "dx" and dx or spec.frame[1][1] == "dy" and dy or dz) * spec.frame[1][2]
	local H = (spec.frame[2][1] == "dx" and dx or spec.frame[2][1] == "dy" and dy or dz) * spec.frame[2][2]

	local tries = { { 0, 0 }, { 0.05, 0 }, { -0.05, 0 }, { 0, 0.05 }, { 0, -0.05 },
		{ 0.1, 0 }, { -0.1, 0 }, { 0, 0.1 }, { 0, -0.1 }, { 0.1, 0.1 }, { -0.1, 0.1 } }

	for _, d in ipairs(tries) do
		local O, D

		if math.abs(n.z) > 0.5 then
			O = Vector(lerp(spec.at.x + d[1], b[1], b[2]), lerp((spec.at.y or 0.5) + d[2], b[3], b[4]), b[6] + 20)
			D = Vector(0, 0, -1)
		else
			local side = n.y > 0 and b[4] + 20 or b[3] - 20
			O = Vector(lerp(spec.at.x + d[1], b[1], b[2]), side, lerp(spec.at.z + d[2], b[5], b[6]))
			D = Vector(0, n.y > 0 and -1 or 1, 0)
		end

		local p, N = cast(body, O, D, n, 0.55)

		if p then
			N = smoothNormal(body, p, n, math.min(W, H) * 0.35 + 2, N)

			local R, U = frameAxes(N, spec.right)
			if R then
				local ms = maxScale()

				return { C = p, N = N, R = R, U = U, W = W, H = H, Wmax = W * ms, Hmax = H * ms }
			end
		end
	end

	return nil
end

 
 
local function glassPlace(spec, glass, b)
	if glass.n == 0 then return nil end

	local n = spec.n
	local keep = glassCandidates(glass, n, b)
	if #keep == 0 then return nil end

	local P = glass.P
	local sy, sz, sw = 0, 0, 0

	for _, i in ipairs(keep) do
		local k = (i - 1) * 9
		local e1x, e1y, e1z = P[k + 4] - P[k + 1], P[k + 5] - P[k + 2], P[k + 6] - P[k + 3]
		local e2x, e2y, e2z = P[k + 7] - P[k + 1], P[k + 8] - P[k + 2], P[k + 9] - P[k + 3]
		local cx, cy, cz = e1y * e2z - e1z * e2y, e1z * e2x - e1x * e2z, e1x * e2y - e1y * e2x
		local area = math.sqrt(cx * cx + cy * cy + cz * cz) + 1e-6

		sy = sy + area * (P[k + 2] + P[k + 5] + P[k + 8]) / 3
		sz = sz + area * (P[k + 3] + P[k + 6] + P[k + 9]) / 3
		sw = sw + area
	end

	local ox = n.x < 0 and b[1] - 40 or b[2] + 40
	local O = Vector(ox, sy / sw, sz / sw)
	local D = Vector(n.x < 0 and 1 or -1, 0, 0)

	local p, N = cast(glass, O, D, n, 0.2, keep)

	 
	 
	if not p then
		local best, bd

		for _, i in ipairs(keep) do
			local k = (i - 1) * 9
			local cy = (P[k + 2] + P[k + 5] + P[k + 8]) / 3 - O.y
			local cz = (P[k + 3] + P[k + 6] + P[k + 9]) / 3 - O.z
			local d = cy * cy + cz * cz

			if not bd or d < bd then best, bd = k, d end
		end

		local nx, ny, nz = triNormal(glass.Nn, best)
		p = Vector((P[best + 1] + P[best + 4] + P[best + 7]) / 3, (P[best + 2] + P[best + 5] + P[best + 8]) / 3,
			(P[best + 3] + P[best + 6] + P[best + 9]) / 3)
		N = Vector(nx, ny, nz)
	end

	local R, U = frameAxes(N, spec.right)
	if not R then return nil end

	 
	local as, bs = {}, {}
	local _, _, dz = dims(b)

	for _, i in ipairs(keep) do
		local k = (i - 1) * 9

		for j = 0, 2 do
			local x, y, z = P[k + j * 3 + 1] - p.x, P[k + j * 3 + 2] - p.y, P[k + j * 3 + 3] - p.z

			if math.abs(x * N.x + y * N.y + z * N.z) < dz * 0.25 then
				as[#as + 1] = x * R.x + y * R.y + z * R.z
				bs[#bs + 1] = x * U.x + y * U.y + z * U.z
			end
		end
	end

	local a0, a1 = span(as)
	local b0, b1 = span(bs)
	if a1 - a0 < 4 or b1 - b0 < 2 then return nil end

	local W = (a1 - a0) * spec.frame[1]
	local H = (b1 - b0) * spec.frame[2]
	local am = (a0 + a1) / 2
	local bm = spec.band and (b1 - H / 2 - (b1 - b0) * 0.04) or (b0 + b1) / 2

	 
	local C0 = p + R * am + U * bm
	local q, N2 = cast(glass, C0 + N * 30, -N, n, 0.2, keep)

	if q then
		local R2, U2 = frameAxes(N2, spec.right)
		if R2 then p, N, R, U = q, N2, R2, U2 else p = q end
	else
		p = C0
	end

	 
	 
	local ms = maxScale()
	local Wmax = math.min(W * ms, (a1 - a0) * 0.98)
	local Hmax = spec.band and H or math.min(H * ms, (b1 - b0) * 0.98)

	return { C = p, N = N, R = R, U = U, W = W, H = H, Wmax = math.max(W, Wmax), Hmax = math.max(H, Hmax), keep = keep }
end

 
 
 

T.StickerGeo = T.StickerGeo or {}    

local function destroyGeo(geo)
	for _, byPlace in pairs(geo and geo.meshes or {}) do
		 
		if istable(byPlace) then
			for _, byRatio in pairs(byPlace) do
				for _, m in pairs(istable(byRatio) and byRatio or {}) do
					if m and m.Destroy then m:Destroy() end
				end
			end
		elseif byPlace and byPlace.Destroy then
			byPlace:Destroy()
		end
	end
end

 
if T.StickerGeoVersion ~= GEOM_VERSION then
	for _, geo in pairs(T.StickerGeo) do destroyGeo(geo) end

	T.StickerGeo = {}
	T.StickerGeoVersion = GEOM_VERSION
end







hook.Remove("Think", "mrp_tuning.StickerBuild")

local function enqueue(key, fn, done, urgent)
	if T.PaintFxQueue then return T.PaintFxQueue(key, fn, done, urgent) end
end

local function isBuilding(key)
	return T.PaintFxBuilding ~= nil and T.PaintFxBuilding(key)
end








local GEO_CACHE = 1

local function geoKey(model, bodyNames, glassNames)
	local a, b = {}, {}
	for n in pairs(bodyNames) do a[#a + 1] = n end
	for n in pairs(glassNames) do b[#b + 1] = n end
	table.sort(a) table.sort(b)

	local slots = {}
	for _, s in ipairs(T.StickerSlots or {}) do slots[#slots + 1] = s.id end

	return ("%s|%s|%s|%s|s%d.%d|x%s"):format(model, table.concat(a, ","), table.concat(b, ","), table.concat(slots, ","),
		GEOM_VERSION, GEO_CACHE, tostring(maxScale()))
end

local function saveGeo(key, geo)
	local places = {}

	for id, data in pairs(geo.places) do
		if data then
			local tris = {}

			for _, tri in ipairs(data.tris) do
				local flat = {}

				for _, v in ipairs(tri) do
					for k = 1, 8 do flat[#flat + 1] = math.floor(v[k] * 10000 + 0.5) / 10000 end
				end

				tris[#tris + 1] = flat
			end

			places[#places + 1] = { id = id, C = data.C, N = data.N, R = data.R, U = data.U, W = data.W, H = data.H,
				Wmax = data.Wmax, Hmax = data.Hmax, tris = tris }
		else
			places[#places + 1] = { id = id, none = true }
		end
	end

	if T.PaintFxGeoSave then T.PaintFxGeoSave("st", key, { places = places, bounds = geo.bounds }) end
end

local function loadGeo(t)
	if not istable(t.places) then return nil end

	local places = {}
	local spent = SysTime()

	for _, p in ipairs(t.places) do
		if isstring(p.id) then
			if p.none then
				places[p.id] = false
			elseif isvector(p.C) and isvector(p.N) and isvector(p.R) and isvector(p.U) and istable(p.tris) then
				local tris = {}

				for _, flat in ipairs(p.tris) do
					if #flat == 24 then
						tris[#tris + 1] = {
							{ flat[1], flat[2], flat[3], flat[4], flat[5], flat[6], flat[7], flat[8] },
							{ flat[9], flat[10], flat[11], flat[12], flat[13], flat[14], flat[15], flat[16] },
							{ flat[17], flat[18], flat[19], flat[20], flat[21], flat[22], flat[23], flat[24] },
						}
					end

					if SysTime() - spent > BUILD_BUDGET then
						coroutine.yield()
						spent = SysTime()
					end
				end

				places[p.id] = #tris > 0 and { C = p.C, N = p.N, R = p.R, U = p.U, W = p.W, H = p.H, Wmax = p.Wmax,
					Hmax = p.Hmax, tris = tris } or false
			end
		end
	end

	return { places = places, meshes = {}, bounds = t.bounds }
end

local function buildGeo(model, rel, bodyNames, glassNames, cacheKey)
	local cached = T.PaintFxGeoLoad and T.PaintFxGeoLoad("st", cacheKey)
	local fromDisk = cached and loadGeo(cached)
	if fromDisk then return fromDisk end

	local body, glass, b = readMeshes(model, rel, bodyNames, glassNames)
	if not body then return false end

	local places = {}

	for _, place in ipairs(T.StickerSlots or {}) do
		local spec = T.StickerPlaces[place.id]
		local data

		if spec and spec.surface == "body" then
			data = bodyPlace(spec, body, b)
			if data then data.tris = underFrame(body, data.C, data.R, data.U, data.N, data.Wmax, data.Hmax) end
		elseif spec then
			data = glassPlace(spec, glass, b)
			if data then data.tris = underFrame(glass, data.C, data.R, data.U, data.N, data.Wmax, data.Hmax, data.keep) data.keep = nil end
		end

		places[place.id] = (data and #data.tris > 0) and data or false

		coroutine.yield()
	end

	local geo = { places = places, meshes = {}, bounds = b }

	saveGeo(cacheKey, geo)

	return geo
end

 
 
local function geometryOf(ent)
	local model = ent:GetModel()
	if not model then return nil end

	local geo = T.StickerGeo[model]
	if geo ~= nil then return geo or nil end
	if isBuilding("sticker|" .. model) then return nil end

	 
	if not T.ModelHasZone or not T.ModelHasZone(ent, "primary") then
		 
		if #(ent:GetMaterials() or {}) > 0 then T.StickerGeo[model] = false end

		return nil
	end

	local zones = T.PaintZoneInfo and T.PaintZoneInfo[model]
	if not zones or not zones.primary then return nil end

	local bodyNames = { [zones.primary.name] = true }
	if zones.secondary then bodyNames[zones.secondary.name] = true end

	local rel = relBones(ent)
	local glassNames = zones.glassNames or {}
	local cacheKey = geoKey(model, bodyNames, glassNames)

	enqueue("sticker|" .. model, function() return buildGeo(model, rel, bodyNames, glassNames, cacheKey) end, function(result)
		T.StickerGeo[model] = result or false
	end)

	return nil
end

 
 
 

local fmtMat

local function meshFormat()
	if not fmtMat then
		fmtMat = CreateMaterial("mrp_tuning_stickerfmt", "UnlitGeneric", { ["$basetexture"] = "vgui/white" })
	end

	return fmtMat
end

 
 
local function clip(poly, axis, sign, lim)
	local out = {}
	local n = #poly
	if n == 0 then return out end

	local prev = poly[n]
	local pin = prev[axis] * sign <= lim

	for i = 1, n do
		local cur = poly[i]
		local cin = cur[axis] * sign <= lim

		if cin ~= pin then
			local t = (lim - prev[axis] * sign) / ((cur[axis] - prev[axis]) * sign)
			local v = {}

			for k = 1, 8 do v[k] = prev[k] + (cur[k] - prev[k]) * t end

			out[#out + 1] = v
		end

		if cin then out[#out + 1] = cur end

		prev, pin = cur, cin
	end

	return out
end

 
 
 
local function buildDecal(data, ratio, scale)
	local w = math.min(data.W, data.H * ratio) * (scale or 1)

	w = math.min(w, data.Wmax or data.W, (data.Hmax or data.H) * ratio)

	local h = w / ratio
	local hw, hh = w / 2, h / 2
	local verts = {}
	local spent = SysTime()
	local inQueue = coroutine.running() ~= nil

	for _, tri in ipairs(data.tris) do
		if inQueue and SysTime() - spent > BUILD_BUDGET then
			coroutine.yield()
			spent = SysTime()
		end

		local poly = clip(clip(clip(clip(tri, 1, 1, hw), 1, -1, hw), 2, 1, hh), 2, -1, hh)

		if #poly >= 3 then
			local list = {}

			for _, p in ipairs(poly) do
				local nrm = Vector(p[6], p[7], p[8])
				nrm:Normalize()

				list[#list + 1] = {
					pos = Vector(p[3], p[4], p[5]) + nrm * OFFSET,
					normal = nrm,
					u = p[1] / w + 0.5,
					v = 0.5 - p[2] / h,
				}
			end

			for i = 2, #list - 1 do
				verts[#verts + 1] = list[1]
				verts[#verts + 1] = list[i]
				verts[#verts + 1] = list[i + 1]
			end

			if #verts >= MAX_TRIS * 3 then break end
		end
	end

	if #verts < 3 then return false end

	local m = Mesh(meshFormat())
	m:BuildFromTriangles(verts)

	return m
end

 
local PENDING = {}

local function decalOf(geo, place, ratio, size)
	local data = geo.places[place]
	if not data then return nil, nil end

	local def = T.StickerSizes and T.StickerSizes[size or 0]
	local scale = def and def.scale or 1

	 
	 
	local byPlace = geo.meshes[place]
	if not byPlace then byPlace = {} geo.meshes[place] = byPlace end

	local byRatio = byPlace[ratio]
	if not byRatio then byRatio = {} byPlace[ratio] = byRatio end

	local m = byRatio[scale]

	





	if m == nil then
		byRatio[scale] = PENDING

		local key = ("decal|%s|%s|%s|%s"):format(tostring(geo), place, ratio, scale)

		if T.PaintFxQueue then
			 
			enqueue(key, function() return buildDecal(data, ratio, scale) end, function(result)
				byRatio[scale] = result or false
			end, true)
		else
			byRatio[scale] = buildDecal(data, ratio, scale)
		end

		m = byRatio[scale]
	end

	if m == PENDING then return nil, data end

	return m or nil, data
end

 
 
 

local materials = {}    

local function materialOf(def)
	local mat = materials[def.id]
	if mat then return mat end

	mat = CreateMaterial("mrp_tuning_sticker_" .. def.id, "UnlitGeneric", {
		["$basetexture"] = def.texture,
		["$translucent"] = 1,
		 
		 
		["$nocull"] = 1,
		["$vertexcolor"] = 0,
		["$vertexalpha"] = 0,
		["$color"] = "[1 1 1]",
		["$alpha"] = 1,
	})

	materials[def.id] = mat

	return mat
end

 
 
 

local tintVec = Vector(1, 1, 1)
local WHITE = Vector(1, 1, 1)

 
local function listOf(job)
	if isstring(job) then job = T.ParsePaintJob and T.ParsePaintJob(job) or nil end

	return T.StickerList(job)
end

 
local function worldLight(ent, data)
	local fm = frameMatrix(ent)
	local pos = fm * data.C
	local nrm = Vector(data.N)
	nrm:Rotate(fm:GetAngles())

	local l = render.ComputeLighting(pos, nrm)
	local d = render.ComputeDynamicLighting and render.ComputeDynamicLighting(pos, nrm)
	if d then l = l + d end

	return math.Clamp(l.x * 0.9 + 0.06, 0.04, 1), math.Clamp(l.y * 0.9 + 0.06, 0.04, 1), math.Clamp(l.z * 0.9 + 0.06, 0.04, 1)
end

 
 
 
 
function T.DrawStickers(ent, job, opts)
	if not IsValid(ent) or not T.StickerList then return 0 end

	local list = listOf(job)
	if #list == 0 then return 0 end

	local geo = geometryOf(ent)
	if not geo then return 0 end

	opts = opts or {}

	local alpha = math.Clamp(tonumber(opts.alpha) or 1, 0, 1)
	if alpha <= 0 then return 0 end

	local light = isvector(opts.light) and opts.light or WHITE
	local drawn = 0

	 
	 
	local mr, mg, mb = render.GetColorModulation()
	local blend = render.GetBlend()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)

	cam.PushModelMatrix(frameMatrix(ent))
	if render.DepthRange then render.DepthRange(0, 0.99995) end

	for _, e in ipairs(list) do
		local def = T.StickerByID[e.id]
		







		local m, data

		if def then m, data = decalOf(geo, e.place, def.ratio or 1, e.size) end

		if m then
			local lr, lg, lb = light.x, light.y, light.z
			if opts.world and data then lr, lg, lb = worldLight(ent, data) end

			local c = (def.tint and e.hex) and T.HexRGB(e.hex) or nil
			local r, g, b = c and c[1] / 255 or 1, c and c[2] / 255 or 1, c and c[3] / 255 or 1

			tintVec.x, tintVec.y, tintVec.z = r * lr, g * lg, b * lb

			local mat = materialOf(def)
			mat:SetVector("$color", tintVec)
			mat:SetFloat("$alpha", alpha)

			render.SetMaterial(mat)
			m:Draw()

			drawn = drawn + 1
		end
	end

	if render.DepthRange then render.DepthRange(0, 1) end
	cam.PopModelMatrix()

	render.SetColorModulation(mr, mg, mb)
	render.SetBlend(blend)

	return drawn
end

 
 
 
 
 
function T.StickerAnchor(ent, place)
	if not IsValid(ent) then return nil end

	local geo = geometryOf(ent)
	local data = geo and geo.places[place]
	if not data then return nil end

	return { C = data.C, N = data.N, R = data.R, U = data.U, W = data.W, H = data.H }
end











function T.StickerPick(ent, O, D)
	if not IsValid(ent) or not isvector(O) or not isvector(D) then return nil end

	local geo = geometryOf(ent)
	if not geo then return nil end

	local inv = frameMatrix(ent):GetInverse()
	local o = inv * O
	local d = inv * (O + D) - o
	d:Normalize()

	local best, bestT, near, nearD

	for _, place in ipairs(T.StickerSlots or {}) do
		local data = geo.places[place.id]
		local denom = data and data.N:Dot(d)

		 
		if denom and denom < -0.05 then
			local t = data.N:Dot(data.C - o) / denom

			if t > 0 then
				local p = o + d * t - data.C
				local a, b = p:Dot(data.R), p:Dot(data.U)
				local hw, hh = (data.Wmax or data.W) * 0.55, (data.Hmax or data.H) * 0.55

				if math.abs(a) <= hw and math.abs(b) <= hh and (not bestT or t < bestT) then best, bestT = place.id, t end
			end

			 
			local c = data.C - o
			local along = c:Dot(d)

			if along > 0 then
				local dist = (c - d * along):Length()

				if dist <= math.max(data.W, data.H) and (not nearD or dist < nearD) then near, nearD = place.id, dist end
			end
		end
	end

	return best or near
end

 
 
function T.DrawStickerOutline(ent, place, col, thick)
	if not IsValid(ent) then return end

	local geo = geometryOf(ent)
	local data = geo and geo.places[place]
	if not data then return end

	local fm = frameMatrix(ent)
	local C, R, U, N = data.C, data.R, data.U, data.N
	local hw, hh = data.W / 2, data.H / 2
	local corners = { C - R * hw - U * hh, C + R * hw - U * hh, C + R * hw + U * hh, C - R * hw + U * hh }

	for i = 1, 4 do corners[i] = fm * corners[i] end

	local n = math.max(1, thick or 1)

	 
	 
	for k = 0, n - 1 do
		local off = fm * (data.C + N * (0.3 + k * 0.15)) - fm * data.C

		for i = 1, 4 do
			render.DrawLine(corners[i] + off, corners[i % 4 + 1] + off, col, false)
		end
	end
end

 
function T.StickersReady(ent)
	if not IsValid(ent) then return false end

	geometryOf(ent)

	return T.StickerGeo[ent:GetModel()] ~= nil
end

 
 
 








local cars = {}
local nextScan = 0

local function hasStickers(job)
	if not istable(job) then return false end

	for _, layer in ipairs(T.StickerLayers or {}) do
		if job[layer.id] then return true end
	end

	return false
end

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.Stickers", function(depth, sky)
	if depth or sky then return end

	 
	if T.Bench and T.Bench.skip.wstickers then return end

	local now = RealTime()

	if now >= nextScan then
		nextScan = now + 0.5
		cars = {}

		for _, ent in MRP.EachWith("IsGlideVehicle") do
			if hasStickers(ent.mrpPaintJob) then cars[#cars + 1] = ent end
		end
	end

	if #cars == 0 then return end

	local eye = EyePos()
	local far = DRAW_DIST[quality() + 1]
	local far2 = far * far

	for _, ent in ipairs(cars) do
		if IsValid(ent) and not ent:IsDormant() and not ent:GetNoDraw() then
			local d2 = eye:DistToSqr(ent:GetPos())

			 
			if d2 < far2 and (not T.CarSeen or T.CarSeen(ent)) then
				local d = math.sqrt(d2)
				local alpha = d > far * 0.8 and (far - d) / (far * 0.2) or 1

				T.DrawStickers(ent, ent.mrpPaintJob, { world = true, alpha = alpha })
			end
		end
	end
end)

 
 
 

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.StickersDebug", function(depth, sky)
	if depth or sky or not DEBUG:GetBool() then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local ent = me:GetEyeTrace().Entity
	for _ = 1, 3 do
		if not IsValid(ent) or ent.IsGlideVehicle then break end
		ent = ent:GetParent()
	end

	if not IsValid(ent) or not ent.IsGlideVehicle then return end

	local geo = geometryOf(ent)
	if not geo then return end

	 
	local col = MRP.Color
	local DEBUG_COLORS = { R = col.Danger, U = col.Success, N = col.Info, F = col.Accent }

	for _, place in ipairs(T.StickerSlots or {}) do
		local data = geo.places[place.id]

		if data then
			local fm = frameMatrix(ent)
			local C = fm * data.C
			local function dir(v) return fm * (data.C + v) - C end
			local R, U, N = dir(data.R), dir(data.U), dir(data.N)

			render.DrawLine(C, C + R * 10, DEBUG_COLORS.R, false)
			render.DrawLine(C, C + U * 10, DEBUG_COLORS.U, false)
			render.DrawLine(C, C + N * 10, DEBUG_COLORS.N, false)

			local hw, hh = data.W / 2, data.H / 2
			local a = C + R * -hw + U * -hh
			local b = C + R * hw + U * -hh
			local c = C + R * hw + U * hh
			local d = C + R * -hw + U * hh

			render.DrawLine(a, b, DEBUG_COLORS.F, false)
			render.DrawLine(b, c, DEBUG_COLORS.F, false)
			render.DrawLine(c, d, DEBUG_COLORS.F, false)
			render.DrawLine(d, a, DEBUG_COLORS.F, false)
		end
	end
end)

