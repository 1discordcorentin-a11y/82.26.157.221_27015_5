-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/cl_placer.lua



















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local panel       
local mode        
local ghost       

 
 
 

local NET = H.PlacerNet
local OP = H.PlacerOp

H.PlacerCounts = H.PlacerCounts or {}

net.Receive(NET, function()
	local op = net.ReadUInt(3)
	if op ~= OP.STATE then return end

	local id = net.ReadString()
	local counts = {}

	for _ = 1, net.ReadUInt(6) do
		local kind = net.ReadString()
		counts[kind] = net.ReadUInt(8)
	end

	H.PlacerCounts[id] = counts

	if H.OnPlacerState then H.OnPlacerState(id, counts) end
end)

function H.PlacerRequest(id)
	net.Start(NET)
		net.WriteUInt(OP.STATE, 3)
		net.WriteString(id)
	net.SendToServer()
end

function H.PlacerPlace(id, kind, turn)
	net.Start(NET)
		net.WriteUInt(OP.PLACE, 3)
		net.WriteString(id)
		net.WriteString(kind)
		net.WriteInt(math.Clamp(math.Round(turn or 0), -360, 360), 10)
	net.SendToServer()
end

function H.PlacerRemove(id)
	net.Start(NET)
		net.WriteUInt(OP.REMOVE, 3)
		net.WriteString(id)
	net.SendToServer()
end

 
 
 

 
 
local function closeWindows()
	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(p) and p:GetName() == "MRPFrame" then p:Remove() end
	end
end

local startMode

local function row(list, def, kind, count)
	local k = def.kinds[kind]
	local max = k.max or 1
	local missing = count == 0 and table.HasValue(def.required or {}, kind)

	local line = list:Add("Panel")
	line:SetTall(MRP.S(48))
	line:Dock(TOP)
	line.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Surface)
	end

	local name = vgui.Create("MRPLabel", line)
	name:SetRole("BodyStrong")
	name:SetText(k.label)

	local info = vgui.Create("MRPLabel", line)
	info:SetRole("Caption")
	info:SetColor(missing and MRP.Color.Danger or MRP.Color.TextMuted)
	info:SetText(("%d / %d%s%s"):format(count, max,
		k.ceiling and ", au plafond" or k.wall and ", au mur" or ", au sol",
		missing and ", requis" or ""))

	local btn = vgui.Create("MRPButton", line)
	btn:SetButtonSize("sm")
	btn:SetIcon("plus")
	btn:SetLabel(max == 1 and count == 1 and "Replacer" or "Poser")
	btn:SizeToLabel()
	btn:SetEnabled(H.PlacerRoom(def, kind, count))
	btn.DoClick = function() startMode(def.id, kind) end

	line.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)

		btn:SetPos(w - btn:GetWide() - pad, (h - btn:GetTall()) / 2)

		name:SetPos(pad, MRP.S(6))
		name:SetSize(w - btn:GetWide() - pad * 3, h / 2)
		info:SetPos(pad, h / 2)
		info:SetSize(w - btn:GetWide() - pad * 3, h / 2 - MRP.S(4))
	end
end

local function fill(def)
	if not IsValid(panel) then return end

	local list = panel.List
	list:GetCanvas():Clear()

	local counts = H.PlacerCounts[def.id] or {}

	for _, kind in ipairs(def.order) do row(list, def, kind, counts[kind] or 0) end
end

 
 
function H.OpenPlacer(id)
	local def = H.Placers[id]
	if not def then return end

	closeWindows()

	panel = vgui.Create("MRPFrame")
	panel:SetTitle("Poser : " .. def.title)
	panel:SetSubtitle("Chaque point est enregistré pour cette carte")
	panel:SetResponsiveSize(0.3, 0.7, 460, 520, 620, 860)

	local foot = vgui.Create("MRPRow", panel.Body)
	foot:Dock(BOTTOM)
	foot:SetTall(MRP.S(44))
	foot:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	local rm = foot:Add("MRPButton")
	rm:SetVariant("secondary")
	rm:SetIcon("trash")
	rm:SetLabel("Retirer des points")
	rm:SizeToLabel()
	rm.DoClick = function() startMode(id, nil) end

	panel.List = vgui.Create("MRPScrollPanel", panel.Body)
	panel.List:Dock(FILL)
	panel.List:SetItemSpacing(MRP.Space.XS)

	panel:Open()

	fill(def)
	H.PlacerRequest(id)
end

H.OnPlacerState = function(id)
	local def = H.Placers[id]
	if def and IsValid(panel) then fill(def) end

	 
	if mode and mode.id == id and mode.kind then
		local counts = H.PlacerCounts[id] or {}

		if def and not H.PlacerRoom(def, mode.kind, counts[mode.kind] or 0) then
			startMode(nil)
			H.OpenPlacer(id)
		end
	end
end

 
 
 

local function removeGhost()
	if IsValid(ghost) then ghost:Remove() end
	ghost = nil
end

function startMode(id, kind)
	removeGhost()

	if not id then
		mode = nil
		return
	end

	closeWindows()

	mode = { id = id, kind = kind, turn = 0 }

	local def = H.Placers[id]

	if kind and def and def.models[kind] then
		ghost = ClientsideModel(def.models[kind], RENDERGROUP_TRANSLUCENT)

		if IsValid(ghost) then ghost:SetNoDraw(true) end
	end
end

local function leave()
	local id = mode and mode.id

	startMode(nil)

	if id then H.OpenPlacer(id) end
end

 
local function preview()
	local def = mode and H.Placers[mode.id]
	if not (def and mode.kind and IsValid(ghost)) then return nil end

	local me = LocalPlayer()
	local tr = me:GetEyeTrace()

	if tr.HitPos:DistToSqr(me:EyePos()) > H.PlacerReach * H.PlacerReach then
		return nil, "Trop loin"
	end

	return H.PlacementFor(def, mode.kind, tr, me, ghost:OBBMins(), mode.turn)
end

 
hook.Add("PlayerBindPress", "MRP_Heist.Placer", function(_, bind, pressed)
	if not mode or not pressed then return end

	if bind:find("+attack2", 1, true) then
		leave()
		return true
	end

	if bind:find("+attack", 1, true) then
		if mode.kind then
			H.PlacerPlace(mode.id, mode.kind, mode.turn)
			LocalPlayer():EmitSound("MRPHeist.HackOk")
		else
			H.PlacerRemove(mode.id)
		end

		return true
	end

	if mode.kind and (bind:find("invnext", 1, true) or bind:find("invprev", 1, true)) then
		mode.turn = (mode.turn + (bind:find("invnext", 1, true) and 15 or -15)) % 360
		return true
	end
end)

 
hook.Add("PostDrawTranslucentRenderables", "MRP_Heist.Placer", function(_, sky)
	if sky or not mode or not IsValid(ghost) then return end

	local pos, ang = preview()
	local col = pos and MRP.Color.Primary or MRP.Color.Danger

	if not pos then
		local tr = LocalPlayer():GetEyeTrace()
		pos, ang = tr.HitPos, Angle(0, LocalPlayer():EyeAngles().y + 180, 0)
	end

	ghost:SetPos(pos)
	ghost:SetAngles(ang)
	ghost:SetupBones()

	render.SetBlend(0.55)
	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	ghost:DrawModel()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end)

 
hook.Add("PreDrawHalos", "MRP_Heist.Placer", function()
	if not mode or mode.kind then return end

	local def = H.Placers[mode.id]
	local ent = LocalPlayer():GetEyeTrace().Entity

	if def and IsValid(ent) and def.classes[ent:GetClass()] then
		halo.Add({ ent }, MRP.Color.Danger, 3, 3, 2, true, true)
	end
end)

 
local placerCard = {}

 
hook.Add("HUDPaint", "MRP_Heist.Placer", function()
	if not mode or not MRP.Draw then return end

	local def = H.Placers[mode.id]
	if not def then return end

	local title, hint, tone

	if mode.kind then
		local k = def.kinds[mode.kind]
		local counts = H.PlacerCounts[mode.id] or {}
		local _, why = preview()

		title = ("%s : %d / %d"):format(k.label, counts[mode.kind] or 0, k.max or 1)
		hint = why or "Clic gauche : poser. Molette : tourner. Clic droit : terminer."
		tone = why and MRP.Color.Danger or MRP.Color.OverlayText
	else
		title = "Retirer des points : " .. def.title
		hint = "Visez un point, clic gauche pour le retirer. Clic droit : terminer."
		tone = MRP.Color.OverlayText
	end

	 
	local SH = MRP.SH
	local w = math.max(MRP.TextWidth(title, MRP.Font.HudTitle), MRP.TextWidth(hint, MRP.Font.HudText)) + SH(MRP.Space.MD) * 2
	local h = SH(47)
	local x, y = (ScrW() - w) / 2, ScrH() - h - SH(104)
	local r = SH(MRP.Radius.LG)

	 
	 
	if MRP.Sticker and MRP.Sticker.Card then
		local d = placerCard
		local refused = tone == MRP.Color.Danger
		local cw = w + SH(44)

		d.icon = mode.kind and (refused and "warning" or "pin") or "trash"
		d.tone = refused and MRP.Color.Danger or (mode.kind and MRP.Color.Primary or MRP.Color.Danger)
		d.title = title
		d.sub = hint

		MRP.Sticker.Card("mrp_heist.placer", (ScrW() - cw) / 2, y, cw, d)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(MRP.Color.OverlayBg, 230))
	MRP.Draw.Outline(x, y, w, h, r, SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(title, MRP.Font.HudTitle, ScrW() / 2, y + SH(15), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(hint, MRP.Font.HudText, ScrW() / 2, y + SH(33), tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

 
hook.Add("ShutDown", "MRP_Heist.Placer", removeGhost)

 
 
 
 
 
 
 

concommand.Add("mrp_heist_placer", function(_, _, args)
	local id = string.lower(args[1] or "bank")

	if not H.Placers[id] then
		local ids = table.GetKeys(H.Placers)

		table.sort(ids)

		return MRP.Notify("Braquage inconnu. Au choix : " .. table.concat(ids, ", "), "warning")
	end

	H.OpenPlacer(id)
end, function(cmd)
	local out = {}

	for id in SortedPairs(H.Placers) do out[#out + 1] = cmd .. " " .. id end

	return out
end, "Ouvre l'ancien outil de pose d'un braquage (bank, jewelry, casino). D'ordinaire : l'éditeur de pose (F7 par défaut).")

