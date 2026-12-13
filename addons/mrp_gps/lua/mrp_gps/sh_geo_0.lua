-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_geo.lua



















local Geo = {}

MRP_GPS.Geo = Geo

 
 
 

 
function Geo.PointInPoly(px, py, pts)
	local inside = false
	local n = #pts
	local j = n

	for i = 1, n do
		local a, b = pts[i], pts[j]

		if (a[2] > py) ~= (b[2] > py)
			and px < (b[1] - a[1]) * (py - a[2]) / (b[2] - a[2]) + a[1] then
			inside = not inside
		end

		j = i
	end

	return inside
end

 
function Geo.DistSegSqr(px, py, ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	local len = dx * dx + dy * dy
	local t = 0

	if len > 0 then
		t = math.Clamp(((px - ax) * dx + (py - ay) * dy) / len, 0, 1)
	end

	local cx, cy = ax + t * dx - px, ay + t * dy - py

	return cx * cx + cy * cy
end

 
function Geo.DistLineSqr(px, py, pts)
	local best = math.huge

	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local d = Geo.DistSegSqr(px, py, a[1], a[2], b[1], b[2])

		if d < best then best = d end
	end

	return best
end

 
function Geo.Area(pts)
	local s = 0
	local n = #pts

	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]

		s = s + a[1] * b[2] - b[1] * a[2]
	end

	return math.abs(s) / 2
end

 
function Geo.Length(pts)
	local s = 0

	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]

		s = s + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
	end

	return s
end

 
function Geo.BBox(pts, pad)
	pad = pad or 0

	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge

	for _, p in ipairs(pts) do
		if p[1] < x0 then x0 = p[1] end
		if p[2] < y0 then y0 = p[2] end
		if p[1] > x1 then x1 = p[1] end
		if p[2] > y1 then y1 = p[2] end
	end

	return x0 - pad, y0 - pad, x1 + pad, y1 + pad
end

local function orient(ax, ay, bx, by, cx, cy)
	local v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)

	return v > 0 and 1 or (v < 0 and -1 or 0)
end

 
local function crosses(a, b, c, d)
	local o1 = orient(a[1], a[2], b[1], b[2], c[1], c[2])
	local o2 = orient(a[1], a[2], b[1], b[2], d[1], d[2])
	local o3 = orient(c[1], c[2], d[1], d[2], a[1], a[2])
	local o4 = orient(c[1], c[2], d[1], d[2], b[1], b[2])

	return o1 ~= 0 and o2 ~= 0 and o3 ~= 0 and o4 ~= 0 and o1 ~= o2 and o3 ~= o4
end

 
 
 
function Geo.SelfIntersects(pts)
	local n = #pts

	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]

		for j = i + 2, n do
			 
			if not (i == 1 and j == n) then
				local c, d = pts[j], pts[j % n + 1]

				if crosses(a, b, c, d) then return true end
			end
		end
	end

	return false
end

 
 
 
 
 
function Geo.Triangulate(pts)
	local n = #pts
	if n < 3 then return {} end

	 
	local signed = 0

	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]
		signed = signed + a[1] * b[2] - b[1] * a[2]
	end

	local idx = {}

	for i = 1, n do idx[i] = signed >= 0 and i or (n - i + 1) end

	local function cross(o, a, b)
		return (a[1] - o[1]) * (b[2] - o[2]) - (a[2] - o[2]) * (b[1] - o[1])
	end

	local function inside(p, a, b, c)
		return cross(a, b, p) >= 0 and cross(b, c, p) >= 0 and cross(c, a, p) >= 0
	end

	local tris = {}
	local guard = 0

	while #idx > 3 and guard < n * n do
		guard = guard + 1

		local m = #idx
		local cut = false

		for i = 1, m do
			local ia, ib, ic = idx[(i - 2) % m + 1], idx[i], idx[i % m + 1]
			local a, b, c = pts[ia], pts[ib], pts[ic]

			 
			if cross(a, b, c) > 0 then
				local ear = true

				for _, j in ipairs(idx) do
					if j ~= ia and j ~= ib and j ~= ic and inside(pts[j], a, b, c) then
						ear = false
						break
					end
				end

				if ear then
					tris[#tris + 1] = { ia, ib, ic }
					table.remove(idx, i)
					cut = true
					break
				end
			end
		end

		 
		if not cut then break end
	end

	if #idx == 3 then tris[#tris + 1] = { idx[1], idx[2], idx[3] } end

	return tris
end

 
function Geo.Centroid(pts)
	local x, y = 0, 0

	for _, p in ipairs(pts) do x, y = x + p[1], y + p[2] end

	local n = math.max(#pts, 1)

	return x / n, y / n
end

 
 
 

 
 
 
 
 
function Geo.Index(shapes)
	local idx = { zones = {}, streets = {}, byId = {} }

	for _, s in ipairs(shapes or {}) do
		local pts = s.pts

		if istable(pts) then
			local e = { shape = s }

			if s.kind == "zone" and #pts >= 3 then
				e.x0, e.y0, e.x1, e.y1 = Geo.BBox(pts)
				e.area = Geo.Area(pts)
				idx.zones[#idx.zones + 1] = e
			elseif s.kind == "street" and #pts >= 2 then
				local half = (tonumber(s.width) or 0) / 2

				e.half2 = half * half
				e.x0, e.y0, e.x1, e.y1 = Geo.BBox(pts, half)
				idx.streets[#idx.streets + 1] = e
			end

			if s.id then idx.byId[s.id] = s end
		end
	end

	return idx
end

local function inBand(s, z)
	if s.zmin and z < s.zmin then return false end
	if s.zmax and z > s.zmax then return false end

	return true
end

 
 
 
 
 
function Geo.Locate(idx, pos)
	if not idx then return nil, nil end

	local px, py, pz = pos.x, pos.y, pos.z

	 
	 
	local zone, zPrio, zArea

	for _, e in ipairs(idx.zones) do
		if px >= e.x0 and px <= e.x1 and py >= e.y0 and py <= e.y1 then
			local s = e.shape
			local prio = s.prio or 0

			if (not zone or prio > zPrio or (prio == zPrio and e.area < zArea))
				and inBand(s, pz) and Geo.PointInPoly(px, py, s.pts) then
				zone, zPrio, zArea = s, prio, e.area
			end
		end
	end

	 
	local street, sPrio, sDist

	for _, e in ipairs(idx.streets) do
		if px >= e.x0 and px <= e.x1 and py >= e.y0 and py <= e.y1 then
			local s = e.shape

			if inBand(s, pz) then
				local d = Geo.DistLineSqr(px, py, s.pts)
				local prio = s.prio or 0

				if d <= e.half2 and (not street or prio > sPrio
					or (prio == sPrio and d < sDist)) then
					street, sPrio, sDist = s, prio, d
				end
			end
		end
	end

	return street, zone
end

