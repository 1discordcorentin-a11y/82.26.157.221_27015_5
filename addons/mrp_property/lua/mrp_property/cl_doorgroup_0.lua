-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_doorgroup.lua
















local P = MRP_Property
local L = P.Limits
local WEAPON = "mrp_doorgroup_tool"

local OP_SAVE, OP_REMOVE, OP_LIST = 1, 2, 3

local G = P.DoorGroupDraft or { corners = {}, h = L.ZoneHeight }
G.zones = G.zones or {}
P.DoorGroupDraft = G

net.Receive(P.DoorGroupNet or "mrp_property.DoorGroup", function()
	if net.ReadUInt(4) ~= OP_LIST then return end

	local zones = {}

	for i = 1, net.ReadUInt(12) do
		zones[i] = {
			id = net.ReadUInt(32), mins = net.ReadVector(), maxs = net.ReadVector(),
			group = net.ReadString(), locked = net.ReadBool(),
		}
	end

	G.zones = zones
end)

local function send(op, write)
	net.Start(P.DoorGroupNet or "mrp_property.DoorGroup")
	net.WriteUInt(op, 4)
	if write then write() end
	net.SendToServer()
end

local function holding()
	local wep = LocalPlayer():GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == WEAPON
end

local function aimPoint()
	local tr = LocalPlayer():GetEyeTrace()

	if not tr.Hit or tr.HitPos:DistToSqr(EyePos()) > L.ZonePick ^ 2 then return nil end

	return tr.HitPos
end

 
local function box()
	local a, b = G.corners[1], G.corners[2] or aimPoint()
	if not a or not b then return nil end

	local mins = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))

	 
	 
	return mins, Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(mins.z + G.h, a.z, b.z))
end

local function groupOf(door)
	return door.getKeysDoorGroup and door:getKeysDoorGroup() or nil
end

local function choose()
	local mins, maxs = box()
	if not mins then return end

	local doors = P.DoorsInBox(mins, maxs)
	local names = table.GetKeys(RPExtraTeamDoors or {})

	if #names == 0 then return MRP.Notify("Aucun groupe de portes déclaré.", "warning") end

	table.sort(names)

	local choices = {}
	for _, name in ipairs(names) do choices[#choices + 1] = { label = name, data = name, icon = "key" } end

	MRP.Choose(("Groupe de %d porte%s"):format(#doors, #doors > 1 and "s" or ""), choices, function(_, _, group)
		MRP.Choose("Les portes de la zone", {
			{ label = "Verrouillées", data = true, icon = "lock" },
			{ label = "Ouvertes", data = false, icon = "unlock" },
		}, function(_, _, locked)
			send(OP_SAVE, function()
				net.WriteVector(mins)
				net.WriteVector(maxs)
				net.WriteString(group)
				net.WriteBool(locked ~= false)
			end)

			G.corners = {}
		end)
	end)
end

 
local function aimedZone()
	local at = aimPoint() or LocalPlayer():GetPos()
	local m = Vector(L.ZoneMargin, L.ZoneMargin, L.ZoneMargin)

	for i = #G.zones, 1, -1 do
		local z = G.zones[i]

		if at:WithinAABox(z.mins - m, z.maxs + m) then return z end
	end
end

 
function P.DoorGroupRemove()
	if #G.corners > 0 then return end

	local zone = aimedZone()

	if not zone then return MRP.Notify("Visez une zone de portes posée.", "info") end

	MRP.Confirm("Retirer la zone", ("Les portes de cette zone « %s » redeviennent ordinaires et ouvertes."):format(zone.group),
		function() send(OP_REMOVE, function() net.WriteUInt(zone.id, 32) end) end,
		{ confirmLabel = "Retirer", variant = "danger" })
end

 
function P.DoorGroupClick()
	if #G.corners == 2 then return choose() end

	local pos = aimPoint()
	if not pos then return MRP.Notify("Trop loin : visez un point plus proche.", "info") end

	G.corners[#G.corners + 1] = pos

	 
	 
	 
	if #G.corners == 2 then choose() end
end

function P.DoorGroupCancel()
	G.corners = {}
end

hook.Add("PlayerBindPress", "MRP_Property.DoorGroup", function(_, bind, pressed)
	if not pressed or not holding() or #G.corners == 0 then return end

	local dir = string.find(bind, "invprev", 1, true) and 1 or string.find(bind, "invnext", 1, true) and -1
	if not dir then return end

	 
	local step = math.max(L.ZoneStep, math.floor(G.h / 8 / L.ZoneStep) * L.ZoneStep)

	G.h = math.Clamp(G.h + dir * step, L.ZoneHMin, 32768)

	return true
end)

hook.Add("PostDrawTranslucentRenderables", "MRP_Property.DoorGroup", function(depth, sky)
	if depth or sky or not holding() then return end

	for _, z in ipairs(G.zones) do
		render.DrawWireframeBox(vector_origin, angle_zero, z.mins, z.maxs, MRP.Brand.Coral, false)
	end

	local mins, maxs = box()
	if mins then render.DrawWireframeBox(vector_origin, angle_zero, mins, maxs, MRP.Color.Info, false) end
end)

 
local wasHolding = false

hook.Add("Think", "MRP_Property.DoorGroupList", function()
	local now = holding()

	if now and not wasHolding then send(OP_LIST) end

	wasHolding = now
end)

hook.Add("PreDrawHalos", "MRP_Property.DoorGroup", function()
	if not holding() then return end

	local mins, maxs = box()
	if not mins then return end

	local doors = P.DoorsInBox(mins, maxs)
	if #doors > 0 then halo.Add(doors, MRP.Brand.Peach, 3, 3, 2, true, true) end
end)

 
hook.Add("HUDPaint", "MRP_Property.DoorGroup", function()
	if not holding() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	for _, z in ipairs(G.zones) do
		local c = ((z.mins + z.maxs) / 2)
		c.z = z.maxs.z
		local s = c:ToScreen()

		if s.visible and c:DistToSqr(EyePos()) < L.ZonePick ^ 2 then
			local text = ("%s, %s"):format(z.group, z.locked and "verrouillée" or "ouverte")

			if MRP.Sticker then
				MRP.Sticker.Text(text, MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
			else
				MRP.Draw.TextShadow(text, MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
			end
		end
	end

	local mins, maxs = box()
	if not mins then return end

	for _, door in ipairs(P.DoorsInBox(mins, maxs)) do
		local s = (door:WorldSpaceCenter() + Vector(0, 0, 40)):ToScreen()

		if s.visible then
			local group = groupOf(door)

			 
			if MRP.Sticker then
				MRP.Sticker.Text(group or "aucun groupe", MRP.Font.HudStrong, s.x, s.y,
					group and MRP.Color.OverlayText or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
			else
				MRP.Draw.TextShadow(group or "aucun groupe", MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
			end
		end
	end
end)

local plate = { icon = "key", title = "Groupe de portes" }

function P.DrawDoorGroupHUD()
	local n = #G.corners

	if n == 0 then
		plate.subtitle = "Clic gauche : premier coin de la zone, rechargement : retirer la zone visée."
	elseif n == 1 then
		plate.subtitle = ("Clic gauche : second coin (le choix du groupe s'ouvre), molette : hauteur (%d), clic droit : annuler."):format(G.h)
	else
		plate.subtitle = ("Clic gauche : choisir le groupe et enregistrer, molette : hauteur (%d), clic droit : effacer la zone."):format(G.h)
	end

	plate.tone = "info"
	plate.maxWidth = 563

	 
	 
	MRP.World.DrawPlateUnderReticle("mrp_property.doorgroup", plate, 255, 90)
end

