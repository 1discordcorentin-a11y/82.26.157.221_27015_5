-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_atelierzone.lua








MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local NET = "mrp_tuning.AtelierZone"
local PICK = 1500
local H_MIN, H_MAX, H_STEP = 64, 1024, 16

T.ZoneToolData = T.ZoneToolData or { boxes = {}, corners = {} }
T.ZoneHeight = T.ZoneHeight or 200

local function vec(t)
	return istable(t) and Vector(tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0) or nil
end

net.Receive(NET, function()
	local data = MRP.Net.ReadTable(60000)
	if not istable(data) then return end

	local out = { boxes = {}, corners = {} }

	for _, b in ipairs(istable(data.boxes) and data.boxes or {}) do
		local mins, maxs = vec(b.a), vec(b.b)
		if mins and maxs then out.boxes[#out.boxes + 1] = { id = b.id, mins = mins, maxs = maxs, npc = tostring(b.npc or "") } end
	end

	for _, c in ipairs(istable(data.corners) and data.corners or {}) do
		local v = vec(c)
		if v then out.corners[#out.corners + 1] = v end
	end

	T.ZoneToolData = out
end)

 
function T.TakeZoneTool()
	 
	 
	if MRP.ConfigWindow and IsValid(MRP.ConfigWindow.frame) then MRP.ConfigWindow.frame:Close() end

	net.Start(NET)
		net.WriteUInt(0, 2)
	net.SendToServer()
end

local function holdingTool()
	local wep = LocalPlayer():GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == "mrp_tuning_zone_tool"
end

 
local function draftBox()
	local corners = T.ZoneToolData.corners
	local a, b = corners[1], corners[2]

	if not a then return nil end

	if not b then
		local tr = LocalPlayer():GetEyeTrace()
		if not tr.Hit or tr.HitPos:DistToSqr(EyePos()) > PICK * PICK then return nil end

		b = tr.HitPos
	end

	local mins = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))

	return { mins = mins, maxs = Vector(math.max(a.x, b.x), math.max(a.y, b.y), mins.z + T.ZoneHeight) }
end

 
function T.ZoneToolConfirm()
	if #T.ZoneToolData.corners < 2 then return end

	net.Start(NET)
		net.WriteUInt(1, 2)
		net.WriteUInt(math.Clamp(math.floor(T.ZoneHeight), H_MIN, H_MAX), 11)
	net.SendToServer()
end

 
hook.Add("PlayerBindPress", "mrp_tuning.AtelierZone", function(_, bind, pressed)
	if not pressed or not holdingTool() then return end
	if #T.ZoneToolData.corners == 0 then return end

	local dir = string.find(bind, "invprev", 1, true) and 1 or string.find(bind, "invnext", 1, true) and -1
	if not dir then return end

	T.ZoneHeight = math.Clamp(T.ZoneHeight + dir * H_STEP, H_MIN, H_MAX)

	return true
end)

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.AtelierZone", function(depth, sky)
	if depth or sky then return end
	if not holdingTool() then return end

	for _, z in ipairs(T.ZoneToolData.boxes) do
		render.DrawWireframeBox(vector_origin, angle_zero, z.mins, z.maxs, MRP.Brand.Peach, true)
	end

	local box = draftBox()
	if box then render.DrawWireframeBox(vector_origin, angle_zero, box.mins, box.maxs, MRP.Color.Info, false) end
end)

 
hook.Add("HUDPaint", "mrp_tuning.AtelierZone", function()
	if not holdingTool() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local eye = EyePos()

	for _, z in ipairs(T.ZoneToolData.boxes) do
		local top = Vector((z.mins.x + z.maxs.x) / 2, (z.mins.y + z.maxs.y) / 2, z.maxs.z)

		if top:DistToSqr(eye) < 2500 * 2500 then
			local s = top:ToScreen()

			if s.visible then
				MRP.Draw.TextShadow(z.npc, MRP.Font.HudStrong, s.x, s.y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
			end
		end
	end
end)

local plate = { icon = "tool", title = "Zone de l'atelier" }

function T.DrawZoneToolHUD()
	local n = #T.ZoneToolData.boxes
	local corners = #T.ZoneToolData.corners
	local help

	if corners == 0 then
		help = "Clic gauche : premier coin. Clic droit : retirer la boîte visée."
	elseif corners == 1 then
		help = ("Clic gauche : second coin, molette : hauteur (%d), %s + clic gauche : annuler."):format(T.ZoneHeight, MRP.Keys.Bind("+use"))
	else
		help = ("Molette : hauteur (%d), clic gauche : valider la boîte, %s + clic gauche : annuler."):format(T.ZoneHeight, MRP.Keys.Bind("+use"))
	end

	plate.subtitle = ("%d boîte%s sur la carte. %s Chaque boîte sert l'atelier le plus proche.")
		:format(n, n > 1 and "s" or "", help)
	plate.tone = "info"
	plate.maxWidth = 563

	local w = MRP.World.PlateWidth(plate)

	MRP.World.DrawPlate(ScrW() / 2 - w / 2, ScrH() - MRP.SH(126), plate, 255)
end

