-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/sh_project.lua






























MRP_Tat = MRP_Tat or {}

local T = MRP_Tat

local CYLINDRIC = { UpperArm = true, Forearm = true, Thigh = true, Calf = true }

 
local NEXT = {
	Pelvis = "Spine", Spine = "Spine1", Spine1 = "Spine2", Spine2 = "Spine4", Spine4 = "Neck1",
	Neck1 = "Head1",
	L_Clavicle = "L_UpperArm", L_UpperArm = "L_Forearm", L_Forearm = "L_Hand", L_Hand = "L_Finger2",
	R_Clavicle = "R_UpperArm", R_UpperArm = "R_Forearm", R_Forearm = "R_Hand", R_Hand = "R_Finger2",
	L_Thigh = "L_Calf", L_Calf = "L_Foot", R_Thigh = "R_Calf", R_Calf = "R_Foot",
}

 
local SIDE_BONES = { "Thigh", "Calf", "Foot", "Toe0", "Clavicle", "UpperArm", "Forearm", "Hand",
	"Ulna", "Wrist", "Elbow", "Finger0", "Finger01", "Finger02", "Finger1", "Finger11", "Finger12",
	"Finger2", "Finger21", "Finger22", "Finger3", "Finger31", "Finger32", "Finger4", "Finger41", "Finger42" }

T.Bones = { "Head1", "Neck1", "Spine4", "Spine2", "Spine1", "Spine", "R_Clavicle", "L_Clavicle",
	"R_UpperArm", "L_UpperArm", "R_Forearm", "L_Forearm", "R_Hand", "L_Hand",
	"R_Thigh", "L_Thigh", "R_Calf", "L_Calf" }

 
 
 

local bindCache = {}

 
 
 
 
 
function T.Bind(ent, body)
	local model = ent:GetModel()
	local key = model .. "#" .. tostring(body)
	local c = bindCache[key]
	if c then return c end

	local meshes, binds = util.GetModelMeshes(model, 0, body or 0)
	if not meshes or not binds then return nil end

	local bones = {}

	for i, b in pairs(binds) do
		 
		bones[i] = b.matrix:GetInverse()
	end

	c = { model = model, meshes = meshes, bones = bones, idx = {}, mirrored = {} }

	for _, short in ipairs(T.Bones) do
		c.idx[short] = ent:LookupBone("ValveBiped.Bip01_" .. short)
		local nx = NEXT[short]
		if nx then c.idx[nx] = ent:LookupBone("ValveBiped.Bip01_" .. nx) end
	end

	 
	 
	local side = {}

	for _, short in ipairs(SIDE_BONES) do
		for _, s in ipairs({ "L", "R" }) do
			local i = ent:LookupBone("ValveBiped.Bip01_" .. s .. "_" .. short)
			if i then side[i] = s end
		end
	end

	




	for i, m in ipairs(meshes) do
		local right, left = {}, {}

		for _, v in ipairs(m.triangles) do
			local best, bw = nil, 0
			for _, w in ipairs(v.weights or {}) do
				if w.weight > bw then best, bw = w.bone, w.weight end
			end

			local s = best and side[best]

			if s then
				local key = math.Round(v.u * 1024) .. ":" .. math.Round(v.v * 1024)
				if s == "R" then right[key] = true else left[#left + 1] = key end
			end
		end

		 
		if #left > 30 and next(right) then
			local same = 0
			for _, key in ipairs(left) do
				if right[key] then same = same + 1 end
			end

			c.mirrored[i] = same / #left > 0.5
		end
	end

	bindCache[key] = c

	return c
end

 
 
 
function T.BodyMask(ent)
	local body, base = 0, 1

	for g = 0, ent:GetNumBodyGroups() - 1 do
		body = body + ent:GetBodygroup(g) * base
		base = base * math.max(1, ent:GetBodygroupCount(g))
	end

	 
	 
	body = body % 4294967296
	if body > 2147483647 then body = body - 4294967296 end

	return body
end

 
 
 

 
 
 
function T.Frame(bind, zone)
	local bi = bind.idx[zone.bone]
	local bm = bi and bind.bones[bi]
	if not bm then return nil end

	local start = bm:GetTranslation()
	local nx = NEXT[zone.bone]
	local ni = nx and bind.idx[nx]
	local A, len

	if ni and bind.bones[ni] then
		local d = bind.bones[ni]:GetTranslation() - start
		len = d:Length()
		A = d:GetNormalized()
	else
		 
		A, len = Vector(0, 0, 1), 8
	end

	 
	 
	 
	 
	local fwd, left = Vector(0, -1, 0), Vector(1, 0, 0)
	if math.abs(fwd:Dot(A)) > 0.95 then fwd = Vector(0, 0, 1) end

	local R0 = (fwd - A * fwd:Dot(A)):GetNormalized()
	local L0 = left - A * left:Dot(A) - R0 * left:Dot(R0)

	 
	if L0:LengthSqr() < 0.01 then L0 = A:Cross(R0) end
	L0:Normalize()

	local th = math.rad(zone.around or 0)
	local R = R0 * math.cos(th) + L0 * math.sin(th)
	local B = A:Cross(R)    

	local C = start + A * (len * (zone.along or 0.5)) + A * (zone.up or 0) + B * (zone.side or 0)

	 
	local rot = math.rad(zone.rot or 0)
	local Y = A * math.cos(rot) + B * math.sin(rot)
	local X = B * math.cos(rot) - A * math.sin(rot)

	return { C = C, A = A, R = R, B = B, X = X, Y = Y, len = len, cyl = CYLINDRIC[zone.bone:sub(3)] == true }
end

 
 
 

local clipTriangle

local function vpos(v) return v.pos end









local function clipAxis(poly, k, keepAbove, limit)
	local out = {}
	local n = #poly

	for i = 1, n do
		local a, b = poly[i], poly[i % n + 1]
		local ina = keepAbove and a[k] >= limit or (not keepAbove and a[k] <= limit)
		local inb = keepAbove and b[k] >= limit or (not keepAbove and b[k] <= limit)

		if ina then out[#out + 1] = a end

		if ina ~= inb then
			local t = (limit - a[k]) / (b[k] - a[k])

			out[#out + 1] = {
				a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t,
				a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t,
			}
		end
	end

	return out
end

clipTriangle = function(poly, out)
	poly = clipAxis(poly, 3, true, 0)
	if #poly < 3 then return end
	poly = clipAxis(poly, 3, false, 1)
	if #poly < 3 then return end
	poly = clipAxis(poly, 4, true, 0)
	if #poly < 3 then return end
	poly = clipAxis(poly, 4, false, 1)
	if #poly < 3 then return end

	local p1 = poly[1]

	for i = 2, #poly - 1 do
		local p2, p3 = poly[i], poly[i + 1]

		out[#out + 1] = {
			p1[1], p1[2], p1[3], p1[4],
			p2[1], p2[2], p2[3], p2[4],
			p3[1], p3[2], p3[3], p3[4],
		}
	end
end

 
 
 
 
function T.ProjectMesh(m, f, size)
	local out = {}
	local sw, sh = f.sw or 1, f.sh or 1
	local half = size * math.max(sw, sh) / 2
	local reach = half * 1.25
	local C, A, R, B, X, Y = f.C, f.A, f.R, f.B, f.X, f.Y

	 
	local radius

	if f.cyl then
		local sum, n = 0, 0
		for _, v in ipairs(m.triangles) do
			local d = vpos(v) - C
			local a = d:Dot(A)
			if math.abs(a) < half then
				local r = (d - A * a):Length()
				if r < 12 then sum, n = sum + r, n + 1 end
			end
		end
		radius = n > 0 and sum / n or nil
	end

	local tris = m.triangles

	for i = 1, #tris - 2, 3 do
		local v1, v2, v3 = tris[i], tris[i + 1], tris[i + 2]
		local p1, p2, p3 = vpos(v1), vpos(v2), vpos(v3)

		 
		local n = (v1.normal + v2.normal + v3.normal)
		local mid = (p1 + p2 + p3) / 3
		local d = mid - C

		local facing = n:Dot(R) > 0.1 * n:Length() and d:Dot(R) > -1

		if facing and math.abs(d:Dot(A)) < reach + 2 then
			local st = {}
			local inside = false

			for k, p in ipairs({ p1, p2, p3 }) do
				local q = p - C
				local s, t

				if radius then
					 
					local a = q:Dot(A)
					local ang = math.atan2(q:Dot(B), q:Dot(R))
					local x, y = ang * radius, a
					local rot = math.rad(f.rotDeg or 0)
					local xr = x * math.cos(rot) + y * math.sin(rot)
					local yr = y * math.cos(rot) - x * math.sin(rot)
					s, t = 0.5 + xr / (size * sw), 0.5 - yr / (size * sh)
				else
					s, t = 0.5 + q:Dot(X) / (size * sw), 0.5 - q:Dot(Y) / (size * sh)
				end

				 
				if f.flip then s = 1 - s end

				st[k] = { s, t }

				if s > -0.05 and s < 1.05 and t > -0.05 and t < 1.05 then inside = true end
			end

			 
			if not inside then
				local smin = math.min(st[1][1], st[2][1], st[3][1])
				local smax = math.max(st[1][1], st[2][1], st[3][1])
				local tmin = math.min(st[1][2], st[2][2], st[3][2])
				local tmax = math.max(st[1][2], st[2][2], st[3][2])
				inside = smin < 1 and smax > 0 and tmin < 1 and tmax > 0 and (smax - smin) < 3 and (tmax - tmin) < 3
			end

			if inside then
				 
				 
				local cu = math.floor((v1.u + v2.u + v3.u) / 3)
				local cv = math.floor((v1.v + v2.v + v3.v) / 3)

				clipTriangle({
					{ v1.u - cu, v1.v - cv, st[1][1], st[1][2] },
					{ v2.u - cu, v2.v - cv, st[2][1], st[2][2] },
					{ v3.u - cu, v3.v - cv, st[3][1], st[3][2] },
				}, out)
			end
		end
	end

	return out
end

 
 
function T.ProjectZone(bind, zone)
	local f = T.Frame(bind, zone)
	if not f then return {} end

	f.rotDeg = zone.rot or 0
	f.flip = zone.flip
	f.sw, f.sh = zone.sw or 1, zone.sh or 1

	local out = {}

	 
	 
	 
	 
	local oneSide = zone.bone:match("^[LR]_") ~= nil and not zone.bone:find("Hand", 1, true)

	for i, m in ipairs(bind.meshes) do
		if not (oneSide and bind.mirrored[i]) then
			local tris = T.ProjectMesh(m, f, zone.size or 6)
			if #tris > 0 then out[i] = tris end
		end
	end

	return out
end

 
 
 

T.Next = NEXT

 
 
 
 
function T.ChainPoints(chain, pos, up)
	local pts = {}

	for _, short in ipairs(chain) do
		local p = pos(short)
		if not p then return nil end
		pts[#pts + 1] = p
	end

	local last = chain[#chain]
	local nx = NEXT[last]
	local stop = nx and pos(nx)

	pts[#pts + 1] = stop or (pts[#pts] + (up or Vector(0, 0, 1)) * 8)

	local total = 0
	for i = 1, #pts - 1 do total = total + pts[i]:Distance(pts[i + 1]) end

	return pts, total
end

 
 
function T.ChainSpot(chain, pts, total, t)
	local want = math.Clamp(t, 0, 1) * total
	local acc = 0

	for i = 1, #pts - 1 do
		local len = pts[i]:Distance(pts[i + 1])

		if want <= acc + len or i == #pts - 1 then
			return chain[i], len > 0 and math.Clamp((want - acc) / len, 0, 1) or 0
		end

		acc = acc + len
	end
end

 
 
 
function T.ItemZone(bind, it)
	local region = T.RegionById[it.region]
	if not region then return nil end

	local pts, total = T.ChainPoints(region.chain, function(short)
		local i = bind.idx[short]
		return i and bind.bones[i] and bind.bones[i]:GetTranslation()
	end)

	if not pts or total <= 0 then return nil end

	local bone, along = T.ChainSpot(region.chain, pts, total, it.t / 1000)

	return {
		id = it.region, bone = bone, along = along,
		around = it.around, size = it.size / 10, rot = it.rot, flip = it.flip == 1,
		sw = (it.sw or 100) / 100, sh = (it.sh or 100) / 100,
	}, total
end


 
 
 












local function rayBox(o, d, mins, maxs)
	local tmin, tmax = -math.huge, math.huge

	for _, k in ipairs({ "x", "y", "z" }) do
		if math.abs(d[k]) < 1e-8 then
			if o[k] < mins[k] or o[k] > maxs[k] then return nil end
		else
			local t1, t2 = (mins[k] - o[k]) / d[k], (maxs[k] - o[k]) / d[k]
			if t1 > t2 then t1, t2 = t2, t1 end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then return nil end
		end
	end

	if tmax < 0 then return nil end

	return tmin >= 0 and tmin or tmax
end

 
 
local LEG_BONES = { "R_Thigh", "R_Calf", "R_Foot", "R_Toe0", "L_Thigh", "L_Calf", "L_Foot", "L_Toe0" }
local shortCache = {}

local function shortName(ent, bone)
	local model = ent:GetModel() or ""
	local map = shortCache[model]

	if not map then
		map = {}

		for short in pairs(T.BoneRegion) do
			local i = ent:LookupBone("ValveBiped.Bip01_" .. short)
			if i then map[i] = short end
		end

		for _, short in ipairs(LEG_BONES) do
			local i = ent:LookupBone("ValveBiped.Bip01_" .. short)
			if i then map[i] = short end
		end

		shortCache[model] = map
	end

	return map[bone]
end

 
 
 
function T.Pick(ent, origin, dir)
	local set = 0
	local best, bestT

	for i = 0, (ent:GetHitBoxCount(set) or 0) - 1 do
		local bone = ent:GetHitBoxBone(i, set)
		local mins, maxs = ent:GetHitBoxBounds(i, set)
		local m = bone and ent:GetBoneMatrix(bone)

		if m and mins then
			local inv = m:GetInverse()
			local lo = inv * origin
			local ld = (inv * (origin + dir)) - lo

			local t = rayBox(lo, ld, mins, maxs)

			if t and (not bestT or t < bestT) then best, bestT = bone, t end
		end
	end

	if not best then return nil end

	local hit = origin + dir * bestT
	local short = shortName(ent, best)
	local regionId = short and T.BoneRegion[short]

	if not regionId then
		if short and (short:find("Thigh", 1, true) or short:find("Calf", 1, true) or short:find("Foot", 1, true)) then
			return { legs = true, pos = hit }
		end

		return nil
	end

	local region = T.RegionById[regionId]

	 
	local mirror = regionId == "mains" and short == "L_Hand"
	local chain = mirror and { "L_Hand" } or region.chain

	local function pos(s)
		local b = ent:LookupBone("ValveBiped.Bip01_" .. s)
		local mm = b and ent:GetBoneMatrix(b)
		return mm and mm:GetTranslation()
	end

	local pts, total = T.ChainPoints(chain, pos, ent:GetUp())
	if not pts or total <= 0 then return nil end

	 
	local bestD, acc, at, segA, segB, segU = math.huge, 0, 0, nil, nil, 0

	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local ab = b - a
		local len = ab:Length()
		local u = len > 0 and math.Clamp((hit - a):Dot(ab) / (len * len), 0, 1) or 0
		local d = hit:Distance(a + ab * u)

		if d < bestD then
			bestD, at, segA, segB, segU = d, acc + len * u, a, b, u
		end

		acc = acc + len
	end

	local axis = (segB - segA):GetNormalized()
	local fwd, left = ent:GetForward(), -ent:GetRight()
	if math.abs(fwd:Dot(axis)) > 0.95 then fwd = ent:GetUp() end

	local R0 = (fwd - axis * fwd:Dot(axis)):GetNormalized()
	local L0 = left - axis * left:Dot(axis) - R0 * left:Dot(R0)
	if L0:LengthSqr() < 0.01 then L0 = axis:Cross(R0) end
	L0:Normalize()

	local out = hit - (segA + (segB - segA) * segU)
	out = out - axis * out:Dot(axis)

	local around = math.deg(math.atan2(out:Dot(L0), out:Dot(R0)))

	if mirror then around = -around end

	return {
		region = regionId, t = math.Round(at / total * 1000), around = math.Round(around),
		bone = short, pos = hit,
	}
end

