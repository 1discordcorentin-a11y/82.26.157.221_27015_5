-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_points.lua





































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
T.PointRadius = { wheel = 15, impact = 16, default = 13 }

 
 
 
T.PointApproach = 0.3














local ALL_WHEELS = { { "wheel", 1 }, { "wheel", 2 }, { "wheel", 3 }, { "wheel", 4 } }

local CORNERS = {
	{ "under", 1, 0.7 }, { "under", 1, -0.7 },
	{ "under", -1, 0.7 }, { "under", -1, -0.7 },
}

T.PointPlan = {
	 
	intake   = { { "hood", 0.55, 0.35 } },
	turbo    = { { "hood", 0.35, -0.4 }, { "hood", 0.6, -0.2 } },
	camshaft = { { "hood", 0.2, 0.25 }, { "hood", 0.2, -0.25 } },
	ecu      = { { "hood", 0.15, 0.7 } },
	cooling  = { { "grille", 0.45, 0.35 }, { "grille", -0.45, 0.35 } },
	exhaust  = { { "under", 0.6, 0 }, { "under", 0, 0 }, { "under", -0.7, 0 } },
	muffler  = { { "tip" } },

	 
	clutch       = { { "under", 0.55, 0.15 } },
	differential = { { "under", -1, 0 } },
	drivetrain   = { { "under", 1, 0 }, { "under", 0, 0 }, { "under", -1, 0 } },

	 
	dampers     = CORNERS,
	springs     = CORNERS,
	ride        = CORNERS,
	lightweight = { { "side", 1, 0, 0.55 }, { "side", -1, 0, 0.55 }, { "rear", 0, 0.6 } },
	steering    = { { "under", 1, 0 }, { "wheel", 1 }, { "wheel", 2 } },

	 
	tyres  = ALL_WHEELS,
	wheels = ALL_WHEELS,
	rims   = ALL_WHEELS,
	brakes = ALL_WHEELS,

	 
	paint = {
		{ "hood", 0.5, 0 }, { "roof" }, { "side", 1, 0, 0.5 },
		{ "side", -1, 0, 0.5 }, { "rear", 0, 0.55 }, { "grille", 0, 0.55 },
	},

	 
	lock  = { { "side", 1, 0.15, 0.55 } },
	alarm = { { "hood", 0.2, -0.6 }, { "side", 1, 0.15, 0.55 } },
	armor = { { "grille", 0, 0.5 }, { "side", 1, 0, 0.5 }, { "side", -1, 0, 0.5 }, { "rear", 0, 0.5 } },
}

 
T.PointPlan.gradient = T.PointPlan.paint
T.PointPlan.gradient_custom = T.PointPlan.paint
T.PointPlan.finish = T.PointPlan.paint







local BODYKIT_POINTS = {
	kit_front = { { "grille", 0, 0.45 }, { "hood", 0.85, 0 } },
	rear      = { { "rear", 0, 0.5 } },
	kit_side  = { { "side", 1, 0, 0.35 }, { "side", -1, 0, 0.35 } },
	kit_top   = { { "roof" } },
}

function T.PointPlanOf(slotID, class)
	local plan = T.PointPlan[slotID]
	if plan then return plan end

	if T.PaintLayerBySlot and T.PaintLayerBySlot[slotID] then return T.PointPlan.paint end

	local slot = T.SlotByID and T.SlotByID[slotID]

	if slot and slot.bodykitIndex then
		local g = class and T.BodyKitGroup and T.BodyKitGroup(class, slot.bodykitIndex)

		return BODYKIT_POINTS[g and g.view or ""] or T.PointPlan.paint
	end

	return nil
end

 
function T.PointIsUnder(kind) return kind == "under" end

 
 
 






function T.EncodePoints(points)
	local out = {}

	for i, p in ipairs(points) do
		out[i] = ("%.1f|%.1f|%.1f|%.2f|%.2f|%.2f|%s|%s"):format(
			p.pos.x, p.pos.y, p.pos.z, p.normal.x, p.normal.y, p.normal.z, p.kind, p.name)
	end

	return table.concat(out, ";")
end

function T.DecodePoints(raw)
	local out = {}

	if not isstring(raw) or raw == "" then return out end

	for _, seg in ipairs(string.Explode(";", raw)) do
		local f = string.Explode("|", seg)

		if #f >= 8 then
			out[#out + 1] = {
				pos = Vector(tonumber(f[1]) or 0, tonumber(f[2]) or 0, tonumber(f[3]) or 0),
				normal = Vector(tonumber(f[4]) or 0, tonumber(f[5]) or 0, tonumber(f[6]) or 1),
				kind = f[7],
				name = f[8],
			}
		end
	end

	return out
end










local POINTS_PER_CHUNK = 4
local MAX_CHUNKS = 8

function T.PublishPoints(ent, points)
	local key = T.NW.Points

	for c = 1, MAX_CHUNKS do
		local slice = {}

		for i = (c - 1) * POINTS_PER_CHUNK + 1, math.min(c * POINTS_PER_CHUNK, #points) do
			slice[#slice + 1] = points[i]
		end

		ent:SetNW2String(key .. c, #slice > 0 and T.EncodePoints(slice) or "")
	end
end

 
function T.PublishedPointsRaw(ent)
	local key = T.NW.Points
	local parts = {}

	for c = 1, MAX_CHUNKS do
		local raw = ent:GetNW2String(key .. c, "")
		if raw == "" then break end

		parts[#parts + 1] = raw
	end

	return table.concat(parts, ";")
end

 
function T.EncodeProgress(points)
	local out = {}

	for i, p in ipairs(points) do out[i] = ("%.2f"):format(math.Clamp(p.done / p.need, 0, 1)) end

	return table.concat(out, ",")
end

function T.DecodeProgress(raw)
	local out = {}

	if not isstring(raw) or raw == "" then return out end

	for i, v in ipairs(string.Explode(",", raw)) do out[i] = tonumber(v) or 0 end

	return out
end

 
 
 
 
 
 
function T.PointAt(car, points, hitPos, aimDir)
	local lhit = car:WorldToLocal(hitPos)
	local laim = car:WorldToLocalAngles(aimDir:Angle()):Forward()

	local best, bestIdx, bestD, wrongSide

	for i, p in ipairs(points) do
		if p.done < p.need then
			local radius = T.PointRadius[p.kind] or T.PointRadius.default
			local d = lhit:Distance(p.pos)

			if d <= radius then
				 
				if -laim:Dot(p.normal) >= T.PointApproach then
					if not bestD or d < bestD then best, bestIdx, bestD = p, i, d end
				else
					wrongSide = p
				end
			end
		end
	end

	if best then return best, bestIdx end

	if wrongSide then
		if T.PointIsUnder(wrongSide.kind) or wrongSide.normal.z < -0.5 then
			return nil, nil, "Ce point se serre par-dessous : montez la voiture sur le pont"
		end

		return nil, nil, "Placez-vous face au point : " .. wrongSide.name
	end

	local left = 0
	for _, p in ipairs(points) do if p.done < p.need then left = left + 1 end end

	return nil, nil, ("Visez un point de serrage (%d restant%s)"):format(left, left > 1 and "s" or "")
end

