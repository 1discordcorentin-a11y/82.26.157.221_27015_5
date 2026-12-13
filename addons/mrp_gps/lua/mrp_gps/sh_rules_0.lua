-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_rules.lua











local Rules = {}

MRP_GPS.Rules = Rules

local L = MRP_GPS.Limits
local Geo = MRP_GPS.Geo

 
function Rules.CleanName(name)
	if not isstring(name) then return nil end

	name = name:gsub("[%c]", " "):gsub("%s+", " ")
	name = string.Trim(name)

	local len = utf8.len(name)

	if not len then return nil, "Nom illisible." end
	if len < L.NameMin then return nil, "Nom trop court." end
	if len > L.NameMax then return nil, ("Nom limité à %d caractères."):format(L.NameMax) end

	return name
end

local function finite(v)
	return isnumber(v) and v == v and v > -math.huge and v < math.huge
end

local function cleanPoints(raw, kind)
	local def = MRP_GPS.Kinds[kind]

	if not istable(raw) then return nil, "Aucun point." end
	if #raw > def.maxPts then
		return nil, ("%d points au plus."):format(def.maxPts)
	end

	local out = {}

	for i = 1, #raw do
		local p = raw[i]

		if not istable(p) then return nil, "Point illisible." end

		local x, y, z = p[1], p[2], p[3] or 0

		if not (finite(x) and finite(y) and finite(z)) then
			return nil, "Coordonnée illisible."
		end

		if math.abs(x) > L.Coord or math.abs(y) > L.Coord or math.abs(z) > L.Coord then
			return nil, "Point hors de la carte."
		end

		x, y, z = math.Round(x), math.Round(y), math.Round(z)

		 
		local last = out[#out]

		if not (last and last[1] == x and last[2] == y) then
			out[#out + 1] = { x, y, z }
		end
	end

	 
	if kind == "zone" and #out > 1 then
		local a, b = out[1], out[#out]

		if a[1] == b[1] and a[2] == b[2] then out[#out] = nil end
	end

	if #out < def.minPts then
		return nil, ("%d points au moins."):format(def.minPts)
	end

	if kind == "zone" then
		if Geo.Area(out) < 1024 then return nil, "Quartier trop petit." end
		if Geo.SelfIntersects(out) then return nil, "Le contour se croise lui-même." end
	end

	return out
end

 
 
 
function Rules.Clean(raw)
	if not istable(raw) then return nil, "Trace illisible." end

	local kind = raw.kind

	if not MRP_GPS.Kinds[kind] then return nil, "Type inconnu." end

	local name, err = Rules.CleanName(raw.name)

	if not name then return nil, err or "Nom manquant." end

	local pts
	pts, err = cleanPoints(raw.pts, kind)

	if not pts then return nil, err end

	local accent = MRP_GPS.AccentSet[raw.accent] and raw.accent
		or MRP_GPS.AccentDefault[kind]

	local prio = math.Clamp(math.floor(tonumber(raw.prio) or 0), L.PrioMin, L.PrioMax)

	local out = { kind = kind, name = name, accent = accent, prio = prio, pts = pts }

	 
	if kind == "poi" then
		local t = MRP_GPS.POITypes[raw.ptype] and raw.ptype or "autre"

		out.ptype = t
		out.accent = MRP_GPS.POITypes[t] and MRP_GPS.POITypes[t].accent or out.accent
	end

	if kind == "street" then
		out.width = math.Clamp(math.floor(tonumber(raw.width) or L.WidthDef), L.WidthMin, L.WidthMax)
	end

	 
	local zmin, zmax = tonumber(raw.zmin), tonumber(raw.zmax)

	if zmin and zmax and finite(zmin) and finite(zmax) then
		zmin = math.Clamp(math.Round(zmin), -L.ZSpan, L.ZSpan)
		zmax = math.Clamp(math.Round(zmax), -L.ZSpan, L.ZSpan)

		if zmax <= zmin then return nil, "Hauteur : le plafond doit être au-dessus du plancher." end

		out.zmin, out.zmax = zmin, zmax
	end

	return out
end

