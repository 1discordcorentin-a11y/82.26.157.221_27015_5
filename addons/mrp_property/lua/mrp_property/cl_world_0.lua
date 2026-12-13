-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_world.lua










local P = MRP_Property

 
 
 

 
local doorPlate = { maxWidth = 340 }

local function drawPlate(opts)
	MRP.World.DrawPlateUnderReticle("mrp_property.door", opts, 255)
end

local function teamsText(ent)
	local group = ent:getKeysDoorGroup()

	if group then return group end

	local names = {}

	for t, on in pairs(ent:getKeysDoorTeams() or {}) do
		if on and RPExtraTeams[t] then names[#names + 1] = RPExtraTeams[t].name end
	end

	return #names > 0 and table.concat(names, ", ") or nil
end

hook.Add("HUDDrawDoorData", "MRP_Property.Door", function(ent)
	if MRP.Overlay and MRP.Overlay.Active() then return true end

	local entry = P.OfDoor(ent)

	if entry then
		doorPlate.title = entry.n
		doorPlate.icon = "home"

		local guard = P.GuardLeftOf(entry)

		if guard > 0 then
			doorPlate.subtitle = ("Propriété privée, en installation : %s"):format(P.FormatCountdown(guard))
			doorPlate.tone = "default"
		elseif entry.o then
			doorPlate.subtitle = "Propriété privée"
			doorPlate.tone = "default"
		else
			doorPlate.subtitle = ("À vendre, %s. Panneau à l'entrée."):format(MRP.Money(entry.p or 0))
			doorPlate.tone = "info"
		end

		drawPlate(doorPlate)

		return true
	end

	 
	local teams = teamsText(ent)

	if teams then
		doorPlate.title = ent:getKeysTitle() or "Accès réservé"
		doorPlate.subtitle = teams
		doorPlate.icon = "lock"
		doorPlate.tone = "default"

		drawPlate(doorPlate)

		return true
	end

	 
	 
	if P.BlockDoors() and not ent:isKeysOwned() then
		local title = ent:getKeysTitle()

		if title then
			doorPlate.title = title
			doorPlate.subtitle = nil
			doorPlate.icon = "info"
			doorPlate.tone = "default"

			drawPlate(doorPlate)
		end

		return true
	end
end)

 
 
 







local function paintAlertSticker(a, x, y, d)
	local St = MRP.Sticker
	local SH = MRP.SH
	local now = RealTime()

	if not a.shownAt then a.shownAt = now end

	local age = now - a.shownAt
	local alpha = math.Clamp(age * 6, 0, 1)
	local ds = SH(28)

	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4), wiggle)

	St.Icon("warning", x, y, ds, MRP.Color.Danger, alpha)

	St.Pop(pushed)

	if a.shownD ~= d then
		a.shownD = d
		a.shownTxt = d .. " m"
	end

	if a.shownName ~= a.name then
		a.shownName = a.name
		a.shownLabel = "Alarme, " .. tostring(a.name or "")
	end

	local font = MRP.Font.HudStrong
	local ph = SH(18)
	local pw = MRP.TextWidth(a.shownTxt, font) + SH(8) * 2
	local py = y + ds / 2 + SH(6)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg, alpha)
	MRP.Draw.Text(a.shownTxt, font, math.Round(x), math.Round(py + ph / 2),
		MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	St.Text(a.shownLabel, MRP.Font.HudText, x, py + ph + SH(3), MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Property.Alert", function()
	local alerts = P.Alerts

	if #alerts == 0 then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local now = CurTime()
	 
	local SH = MRP.SH

	for i = #alerts, 1, -1 do
		local a = alerts[i]

		if a.untilT < now then
			table.remove(alerts, i)
		else
			local s = a.pos:ToScreen()

			if s.visible then
				local d = math.floor(LocalPlayer():GetPos():Distance(a.pos) * 0.0254)

				 
				if MRP.Sticker and MRP.Draw.Screen then
					MRP.Draw.Screen(paintAlertSticker, a, s.x, s.y, d)
				else
					local pulse = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 3))

					MRP.Draw.Circle(s.x, s.y, SH(9) * pulse, MRP.Alpha(MRP.Color.Danger, 200))
					MRP.Icon("warning", s.x - SH(7.5), s.y - SH(7.5), SH(15), MRP.Color.OverlayText)
					MRP.Draw.TextShadow(("Alarme, %s, %d m"):format(a.name, d), MRP.Font.HudStrong,
						s.x, s.y + SH(16), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end)

 
 
 

local function holdingTool()
	local wep = LocalPlayer():GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == "mrp_property_tool"
end

 
 
 
 
 
local function addDoor(list, ent)
	list[#list + 1] = ent

	for _, child in ipairs(ent:GetChildren()) do
		if IsValid(child) and child:GetModel() and not string.StartWith(child:GetModel(), "*") then
			list[#list + 1] = child
		end
	end
end

hook.Add("PreDrawHalos", "MRP_Property.Tool", function()
	if not holdingTool() then return end

	local draft = P.ToolDraft
	local selected, others = {}, {}
	local mine = {}

	for _, idx in ipairs(draft.doors or {}) do
		local ent = Entity(idx)

		if IsValid(ent) then
			addDoor(selected, ent)
			mine[idx] = true
		end
	end

	 
	for idx, entry in pairs(P.ByDoor) do
		if not mine[idx] and entry.id ~= draft.editing then
			local ent = Entity(idx)

			if IsValid(ent) then addDoor(others, ent) end
		end
	end

	 
	local box = P.ZoneBox and P.ZoneBox()

	if box then
		local preview = {}

		for _, ent in ipairs(P.DoorsInBox(box.mins, box.maxs)) do
			if not mine[ent:EntIndex()] then addDoor(preview, ent) end
		end

		if #preview > 0 then halo.Add(preview, MRP.Color.Info, 2, 2, 1, true, true) end
	end

	if #others > 0 then halo.Add(others, MRP.Color.Warning, 2, 2, 1, true, false) end
	 
	 
	if #selected > 0 then halo.Add(selected, MRP.Brand.Peach, 3, 3, 2, true, true) end
end)

 
 
 

P.ZoneHeight = P.ZoneHeight or P.Limits.ZoneHeight

 
function P.DoorsInBox(mins, maxs)
	local L = P.Limits
	local m = Vector(L.ZoneMargin, L.ZoneMargin, L.ZoneMargin)
	local lo, hi = mins - m, maxs + m
	local found, seen = {}, {}

	for _, ent in ipairs(ents.FindInBox(lo, hi)) do
		if IsValid(ent) and not P.IsDoor(ent) and P.IsDoor(ent:GetParent()) then ent = ent:GetParent() end

		if not seen[ent] and P.IsDoor(ent) and ent:WorldSpaceCenter():WithinAABox(lo, hi) then
			seen[ent] = true
			found[#found + 1] = ent
		end
	end

	return found
end

 
function P.ZoneBox()
	local draft = P.ToolDraft

	if not draft.zone or not holdingTool() then return nil end

	local a, b = draft.corners[1], draft.corners[2]

	if not a then return nil end

	if not b then
		local tr = LocalPlayer():GetEyeTrace()

		if not tr.Hit or tr.HitPos:DistToSqr(EyePos()) > P.Limits.ZonePick ^ 2 then return nil end

		b = tr.HitPos
	end

	local mins = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))

	return { mins = mins, maxs = Vector(math.max(a.x, b.x), math.max(a.y, b.y), mins.z + P.ZoneHeight) }
end

 
function P.ToolZoneConfirm()
	local draft = P.ToolDraft

	if draft.zone and #draft.corners == 2 then P.AdminSend("zone_box", { h = P.ZoneHeight }) end
end

 
hook.Add("PlayerBindPress", "MRP_Property.Zone", function(_, bind, pressed)
	if not pressed or not holdingTool() then return end

	local draft = P.ToolDraft

	if not draft.zone or #draft.corners == 0 then return end

	local dir = string.find(bind, "invprev", 1, true) and 1 or string.find(bind, "invnext", 1, true) and -1

	if not dir then return end

	local L = P.Limits

	P.ZoneHeight = math.Clamp(P.ZoneHeight + dir * L.ZoneStep, L.ZoneHMin, L.ZoneHMax)

	return true
end)

local PREVIEW = { n = "Aperçu du panneau", c = "maison", p = 0 }

 
 
 
local ZONE_SEEN = 3000    
local ZONE_LABEL = 1800   

local holding = false

hook.Add("Think", "MRP_Property.ToolZones", function()
	local now = holdingTool()

	if now and not holding then P.AdminSend("catalog") end

	holding = now
end)

 
local function shownZones()
	local data = P.CatalogData
	local editing = P.ToolDraft.editing or 0
	local eye = EyePos()
	local list = {}

	for _, item in ipairs(data and data.list or {}) do
		if item.id ~= editing then
			for i, b in ipairs(item.boxes or {}) do
				local mins, maxs = Vector(b[1], b[2], b[3]), Vector(b[4], b[5], b[6])
				local d = eye:Distance((mins + maxs) / 2)

				if d < ZONE_SEEN then list[#list + 1] = { item = item, first = i == 1, mins = mins, maxs = maxs, d = d } end
			end
		end
	end

	return list
end

hook.Add("HUDPaint", "MRP_Property.ToolZones", function()
	if not holdingTool() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	for _, z in ipairs(shownZones()) do
		if z.first and z.d < ZONE_LABEL then
			local top = Vector((z.mins.x + z.maxs.x) / 2, (z.mins.y + z.maxs.y) / 2, z.maxs.z)
			local s = top:ToScreen()

			if s.visible then
				if MRP.Sticker then
					MRP.Sticker.Text(z.item.name, MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
				else
					MRP.Draw.TextShadow(z.item.name, MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end)

hook.Add("PostDrawTranslucentRenderables", "MRP_Property.Tool", function(depth, sky)
	if depth or sky then return end
	if not holdingTool() then return end

	local draft = P.ToolDraft

	 
	for _, z in ipairs(shownZones()) do
		render.DrawWireframeBox(vector_origin, angle_zero, z.mins, z.maxs, MRP.Color.Warning, true)
	end

	 
	for _, box in ipairs(draft.boxes or {}) do
		render.DrawWireframeBox(vector_origin, angle_zero, box.mins, box.maxs, MRP.Brand.Peach, true)
	end

	local box = P.ZoneBox()

	if box then render.DrawWireframeBox(vector_origin, angle_zero, box.mins, box.maxs, MRP.Color.Info, false) end

	if draft.pos then
		P.DrawSignAt(draft.pos, draft.ang, PREVIEW, 0.85, false)
		return
	end

	if draft.zone then return end

	 
	local tr = LocalPlayer():GetEyeTrace()

	if not tr.Hit or math.abs(tr.HitNormal.z) > 0.7 then return end
	if tr.HitPos:DistToSqr(EyePos()) > 300 * 300 then return end

	local ang = P.SignAngle(tr.HitNormal)

	if ang then P.DrawSignAt(tr.HitPos + tr.HitNormal * 0.8, ang, PREVIEW, 0.45, false) end
end)

local toolPlate = { icon = "tool" }

function P.DrawToolHUD()
	local draft = P.ToolDraft
	local editing = draft.editing and draft.editing > 0 and P.Public[draft.editing]
	local n = #(draft.doors or {})

	toolPlate.title = editing and ("Modifier : " .. editing.n) or "Nouvelle propriété"
	local zones = #(draft.boxes or {})
	local ready = n > 0 and zones > 0 and draft.pos and not editing

	local state = ("%d zone%s, %d porte%s, panneau %s."):format(zones, zones > 1 and "s" or "", n, n > 1 and "s" or "",
		draft.pos and "posé" or "à poser")
	local corners = #(draft.corners or {})
	local help
	local use = MRP.Keys.Bind("+use")

	if not draft.zone then
		help = ("Mode porte. Clic gauche : porte, clic droit : panneau, %s + clic droit : mode zone"):format(use)
	elseif corners == 0 then
		help = ("Mode zone. Clic gauche : premier coin, %s + clic gauche : retirer la dernière boîte, %s + clic droit : mode porte"):format(use, use)
	elseif corners == 1 then
		help = ("Mode zone. Clic gauche : second coin, molette : hauteur (%d), %s + clic gauche : annuler"):format(P.ZoneHeight, use)
	else
		help = ("Mode zone. Molette : hauteur (%d), clic gauche : valider la boîte, %s + clic gauche : annuler"):format(P.ZoneHeight, use)
	end

	toolPlate.subtitle = ("%s %s, %s : %s."):format(state, help, MRP.Keys.Bind("+reload"), ready and "créer" or "éditeur")
	toolPlate.tone = (n > 0 and zones > 0 and draft.pos) and "success" or "info"
	toolPlate.maxWidth = 563

	 
	 
	MRP.World.DrawPlateUnderReticle("mrp_property.tool", toolPlate, 255, 90)
end

 
 
 
function P.ToolReload()
	local draft = P.ToolDraft
	local editing = draft.editing and draft.editing > 0

	if not editing and #(draft.doors or {}) > 0 and #(draft.boxes or {}) > 0 and draft.pos and P.OpenCreate then
		return P.OpenCreate()
	end

	P.OpenEditor()
end

