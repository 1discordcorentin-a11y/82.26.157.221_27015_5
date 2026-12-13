-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_zone.lua













AptInst.Zone = AptInst.Zone or {}
local Zone = AptInst.Zone

local SEGMENTS = 64
local DRAW_DIST = 700   
local FADE_DIST = 250   
local LIFT = 0.6        

local cosT, sinT = {}, {}
for i = 0, SEGMENTS do
	local a = i / SEGMENTS * math.pi * 2
	cosT[i], sinT[i] = math.cos(a), math.sin(a)
end

 
 
local function ring(radius, width, alpha, spin)
	local inner = radius - width
	local col = MRP.Brand.Peach
	for i = 0, SEGMENTS - 1 do
		local t = (i / SEGMENTS + spin) % 1
		surface.SetDrawColor(col.r, col.g, col.b, alpha * (0.45 + 0.55 * (1 - math.abs(t * 2 - 1))))
		local c1, s1, c2, s2 = cosT[i], sinT[i], cosT[i + 1], sinT[i + 1]
		surface.DrawPoly({
			{ x = c1 * inner, y = s1 * inner },
			{ x = c1 * radius, y = s1 * radius },
			{ x = c2 * radius, y = s2 * radius },
			{ x = c2 * inner, y = s2 * inner },
		})
	end
end

local function disc(radius, col, alpha)
	surface.SetDrawColor(col.r, col.g, col.b, alpha)
	local poly = {}
	for i = SEGMENTS - 1, 0, -1 do
		poly[#poly + 1] = { x = cosT[i] * radius, y = sinT[i] * radius }
	end
	surface.DrawPoly(poly)
end

 
local FACES = { Angle(0, 0, 0), Angle(0, 0, 180) }

 
 
 
function Zone.Draw(center, radius, lift)
	if not center or center:IsZero() then return end

	local lp = LocalPlayer()
	local d = lp:GetPos():Distance(center)
	if d > DRAW_DIST then return end

	local fade = math.Clamp((DRAW_DIST - d) / FADE_DIST, 0, 1)
	local now = CurTime()

	local dx, dy = lp:GetPos().x - center.x, lp:GetPos().y - center.y
	local inside = dx * dx + dy * dy <= radius * radius and math.abs(lp:GetPos().z - center.z) < 36
	local pulse = 0.5 + 0.5 * math.sin(now * 2.4)

	local fillCol = MRP.Brand.Coral
	local fill = (inside and 42 or 18 + 10 * pulse) * fade
	local edge = (inside and 255 or 190 + 50 * pulse) * fade
	local spin = now * 0.08

	for _, ang in ipairs(FACES) do
		cam.Start3D2D(center + Vector(0, 0, lift or LIFT), ang, 1)
			draw.NoTexture()
			disc(radius, fillCol, fill)
			ring(radius, 1.6, edge, spin)
			 
			ring(radius * (0.62 + 0.06 * pulse), 0.7, edge * 0.45, -spin)
		cam.End3D2D()
	end
end

 









local ROOM_LIFT = 3.5
local anchors = {}
local nextScan = 0










local PLATE_DIST = 400
local SEE_MASK = bit.bor(CONTENTS_SOLID, CONTENTS_MONSTER)
local SEE_HEIGHT = 50           

local function onlyShell(e) return e:GetClass() == "aptinst_shell" end

 
function AptInst.SeenPoint(eye, target)
	local tr = util.TraceLine({ start = eye, endpos = target, mask = SEE_MASK, filter = onlyShell, ignoreworld = true })
	return not tr.Hit or tr.Fraction > 0.98
end

 
function AptInst.ZoneSeen(e, eye)
	return AptInst.SeenPoint(eye, e:GetNW2Vector("AptZone") + Vector(0, 0, SEE_HEIGHT))
end

hook.Add("Think", "AptInst.ZonesSight", function()
	if #anchors == 0 then return end
	local eye = EyePos()
	for _, e in ipairs(anchors) do
		local plate = IsValid(e) and MRP.World.Get(e)
		if plate then
			plate.maxDist = AptInst.ZoneSeen(e, eye) and PLATE_DIST or 0.01
		end
	end
end)

hook.Add("Think", "AptInst.Zones", function()
	if RealTime() < nextScan then return end
	nextScan = RealTime() + 1
	anchors = {}
	if LocalPlayer():GetNW2Int("AptInstID", 0) == 0 then return end
	for _, e in ipairs(ents.FindByClass("prop_dynamic")) do
		local kind = e:GetNW2String("AptZoneKind", "")
		if kind ~= "" then
			anchors[#anchors + 1] = e
			if not MRP.World.Get(e) then
				MRP.World.Attach(e, {
					icon = e:GetNW2String("AptZoneIcon", "home"), offset = 4, maxDist = PLATE_DIST,
					title = e:GetNW2String("AptZoneTitle", ""), subtitle = "Entrez dans le cercle",
				})
			end
		end
	end
end)








hook.Remove("PostDrawTranslucentRenderables", "AptInst.Zones")
hook.Add("AptInst.DrawTranslucent", "AptInst.Zones", function()
	if #anchors == 0 or AptInst.InMirror then return end
	local radius = AptInst.Cfg.ZoneRadius()
	for _, e in ipairs(anchors) do
		if IsValid(e) then Zone.Draw(e:GetNW2Vector("AptZone"), radius, ROOM_LIFT) end
	end
end)

hook.Add("EntityRemoved", "AptInst.Zones", function(e)
	if MRP.World.Get(e) and e:GetClass() == "prop_dynamic" then MRP.World.Detach(e) end
end)

 
hook.Remove("Think", "AptInst.ArmoryPlate")
hook.Remove("PostDrawTranslucentRenderables", "AptInst.ArmoryZone")
hook.Remove("EntityRemoved", "AptInst.ArmoryPlate")


