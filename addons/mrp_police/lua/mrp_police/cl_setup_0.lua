-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_setup.lua
















local P = MRP_Police
local CFG = P.Config
local K = P.Setup

local REACH = 300
local CELL_MODEL = "models/player/group01/male_02.mdl"

local KINDS = {
	[K.POSTE] = { label = "Postes informatiques", icon = "keyboard", model = CFG.PosteModel,
		help = "Sur une table ; l'écran se tourne vers vous." },
	[K.CELLULE] = { label = "Cellules", icon = "lock", model = CELL_MODEL,
		help = "Au sol : le détenu apparaît ici, tourné vers vous." },
	[K.ACCUEIL] = { label = "Accueil (greffe, plaintes, caution)", icon = "user", model = "models/player/police.mdl",
		help = "Au sol, derrière le comptoir ; le PNJ se tourne vers vous." },
}

local etat = { postes = {}, cellules = {}, portes = {}, accueils = {} }
local panel, mode, ghost

local function S(n) return MRP.S(n) end

local function request()
	net.Start("mrp_police.Setup")
		net.WriteUInt(K.ETAT, 4)
	net.SendToServer()
end

 
 
 

local function closeWindows()
	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(p) and p:GetName() == "MRPFrame" then p:Remove() end
	end
end

local startMode

local function row(list, title, info, buttons)
	local line = list:Add("Panel")
	line:SetTall(S(56))
	line:Dock(TOP)
	line.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)
	end

	local name = vgui.Create("MRPLabel", line)
	name:SetRole("BodyStrong")
	name:SetText(title)

	local sub = vgui.Create("MRPLabel", line)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetText(info)

	local btns = {}
	for _, b in ipairs(buttons) do
		local btn = vgui.Create("MRPButton", line)
		btn:SetButtonSize("sm")
		btn:SetIcon(b.icon)
		btn:SetLabel(b.label)
		if b.secondary then btn:SetVariant("secondary") end
		btn:SizeToLabel()
		btn:SetEnabled(b.enabled ~= false)
		btn.DoClick = b.click
		btns[#btns + 1] = btn
	end

	line.PerformLayout = function(_, w, h)
		local pad = S(MRP.Space.MD)
		local x = w - pad

		for i = #btns, 1, -1 do
			local btn = btns[i]
			x = x - btn:GetWide()
			btn:SetPos(x, (h - btn:GetTall()) / 2)
			x = x - S(MRP.Space.XS)
		end

		name:SetPos(pad, S(8))
		name:SetSize(x - pad * 2, h / 2)
		sub:SetPos(pad, h / 2)
		sub:SetSize(x - pad * 2, h / 2 - S(6))
	end
end

local function fill()
	if not IsValid(panel) then return end

	local list = panel.List
	list:GetCanvas():Clear()

	local counts = { [K.POSTE] = #etat.postes, [K.CELLULE] = #etat.cellules, [K.ACCUEIL] = #etat.accueils }

	for _, kind in ipairs({ K.ACCUEIL, K.POSTE, K.CELLULE }) do
		local k = KINDS[kind]
		local n = counts[kind]
		local off = kind == K.ACCUEIL and not etat.vendeur

		row(list, k.label, off and "mrp_vendor n'est pas installé" or (("%d posé%s - %s"):format(n, n > 1 and "s" or "", k.help)), {
			{ label = "Poser", icon = "plus", enabled = not off, click = function() startMode("pose", kind) end },
			{ label = "Retirer", icon = "trash", secondary = true, enabled = n > 0, click = function() startMode("retrait", kind) end },
		})
	end

	local n = #etat.portes
	row(list, "Portes de prison", ("%d déclarée%s : seuls les métiers de la police en ont la clé, elles se reverrouillent seules"):format(n, n > 1 and "s" or ""), {
		{ label = "Déclarer / retirer", icon = "lock", click = function() startMode("porte") end },
	})
end

function P.OuvrirSetup()
	closeWindows()

	panel = vgui.Create("MRPFrame")
	panel:SetTitle("Mise en place du commissariat")
	panel:SetSubtitle("Chaque élément est enregistré pour cette carte")
	panel:SetResponsiveSize(0.34, 0.6, 520, 440, 720, 760)

	panel.List = vgui.Create("MRPScrollPanel", panel.Body)
	panel.List:Dock(FILL)
	panel.List:SetItemSpacing(MRP.Space.XS)

	panel:Open()

	fill()
	request()
end

net.Receive("mrp_police.SetupEtat", function()
	local d = MRP.Net.ReadTable(32000)
	if not istable(d) then return end

	etat = {
		postes = istable(d.postes) and d.postes or {},
		cellules = istable(d.cellules) and d.cellules or {},
		portes = istable(d.portes) and d.portes or {},
		accueils = istable(d.accueils) and d.accueils or {},
		vendeur = d.vendeur == true,
	}

	fill()
end)

 
 
 

local function removeGhost()
	if IsValid(ghost) then ghost:Remove() end
	ghost = nil
end

function startMode(kind, sorte)
	removeGhost()

	if not kind then
		mode = nil
		return
	end

	closeWindows()

	mode = { kind = kind, sorte = sorte, turn = 0 }

	if kind == "pose" and KINDS[sorte] then
		ghost = ClientsideModel(KINDS[sorte].model, RENDERGROUP_TRANSLUCENT)
		if IsValid(ghost) then ghost:SetNoDraw(true) end
	end

	request()
end

local function leave()
	startMode(nil)
	P.OuvrirSetup()
end

local function trace()
	local me = LocalPlayer()
	return util.TraceLine({ start = me:EyePos(), endpos = me:EyePos() + me:GetAimVector() * REACH, filter = me })
end

 
local function preview()
	local tr = trace()
	local yaw = LocalPlayer():EyeAngles().y + 180 + mode.turn

	if not tr.Hit then return nil, yaw, "Trop loin" end
	if tr.HitNormal.z < 0.7 then return nil, yaw, mode.sorte == K.POSTE and "Visez le dessus d'une table" or "Visez le sol" end

	local pos = tr.HitPos
	if IsValid(ghost) and mode.sorte == K.POSTE then pos = pos - Vector(0, 0, ghost:OBBMins().z) end

	return pos, yaw, nil, tr.HitPos
end

local function contains(list, v)
	for _, x in ipairs(list) do if x == v then return true end end
	return false
end

local function accueilVise()
	local ent = trace().Entity
	if not IsValid(ent) then return nil end

	for _, a in ipairs(etat.accueils) do
		if a.ent == ent:EntIndex() then return a, ent end
	end
end

local function celluleVisee()
	local hit = trace().HitPos
	local best, bestD

	for _, c in ipairs(etat.cellules) do
		local d = c.pos:DistToSqr(hit)
		if d < 48 * 48 and (not best or d < bestD) then best, bestD = c, d end
	end

	return best
end

local function send(op, a, b, c)
	net.Start("mrp_police.Setup")
		net.WriteUInt(op, 4)
		if op == K.POSER then
			net.WriteUInt(a, 4) net.WriteVector(b) net.WriteFloat(c)
		elseif op == K.RETIRER then
			net.WriteUInt(a, 4) net.WriteUInt(b, 32)
		elseif op == K.PORTE then
			net.WriteUInt(a, 16)
		end
	net.SendToServer()
end

local function act()
	if mode.kind == "pose" then
		local pos, yaw, why, hit = preview()
		if not pos then return MRP.Notify(why, "warning") end

		send(K.POSER, mode.sorte, hit, yaw)
	elseif mode.kind == "retrait" then
		if mode.sorte == K.POSTE then
			local ent = trace().Entity
			if IsValid(ent) and ent:GetClass() == CFG.PosteClass then send(K.RETIRER, K.POSTE, ent:EntIndex()) end
		elseif mode.sorte == K.CELLULE then
			local c = celluleVisee()
			if c then send(K.RETIRER, K.CELLULE, c.id) end
		elseif mode.sorte == K.ACCUEIL then
			local a = accueilVise()
			if a then send(K.RETIRER, K.ACCUEIL, a.id) end
		end
	elseif mode.kind == "porte" then
		local ent = trace().Entity
		if IsValid(ent) and ent.isDoor and ent:isDoor() then
			send(K.PORTE, ent:EntIndex())
		else
			MRP.Notify("Visez une porte.", "warning")
		end
	end
end

 
hook.Add("PlayerBindPress", "MRP_Police.Setup", function(_, bind, pressed)
	if not mode or not pressed then return end

	if bind:find("+attack2", 1, true) then leave() return true end
	if bind:find("+attack", 1, true) then act() return true end

	if mode.kind == "pose" and (bind:find("invnext", 1, true) or bind:find("invprev", 1, true)) then
		mode.turn = (mode.turn + (bind:find("invnext", 1, true) and 15 or -15)) % 360
		return true
	end
end)

local function drawGhost(model, pos, yaw, col)
	if not IsValid(ghost) then
		ghost = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
		if not IsValid(ghost) then return end
		ghost:SetNoDraw(true)
	end

	if ghost:GetModel() ~= model then ghost:SetModel(model) end

	ghost:SetPos(pos)
	ghost:SetAngles(Angle(0, yaw, 0))
	ghost:SetupBones()

	render.SetBlend(0.5)
	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	ghost:DrawModel()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Police.Setup", function(_, sky)
	if sky or not mode then return end

	if mode.kind == "pose" then
		local pos, yaw, why, hit = preview()
		drawGhost(KINDS[mode.sorte].model, pos or trace().HitPos, yaw, why and MRP.Color.Danger or MRP.Color.Primary)
	elseif mode.sorte == K.CELLULE then
		 
		local vise = celluleVisee()
		for _, c in ipairs(etat.cellules) do
			drawGhost(CELL_MODEL, c.pos, 0, c == vise and MRP.Color.Danger or MRP.Color.Primary)
		end
	end
end)

hook.Add("PreDrawHalos", "MRP_Police.Setup", function()
	if not mode then return end

	if mode.kind == "porte" then
		local doors = {}
		for _, idx in ipairs(etat.portes) do
			local e = Entity(idx)
			if IsValid(e) then doors[#doors + 1] = e end
		end
		if #doors > 0 then halo.Add(doors, MRP.Color.Primary, 2, 2, 1, true, true) end

		local ent = trace().Entity
		if IsValid(ent) and ent.isDoor and ent:isDoor() then
			halo.Add({ ent }, contains(etat.portes, ent:EntIndex()) and MRP.Color.Danger or MRP.Color.Success, 3, 3, 2, true, true)
		end
	elseif mode.kind == "retrait" then
		local ent = trace().Entity
		if mode.sorte == K.POSTE and IsValid(ent) and ent:GetClass() == CFG.PosteClass then
			halo.Add({ ent }, MRP.Color.Danger, 3, 3, 2, true, true)
		elseif mode.sorte == K.ACCUEIL then
			local _, e = accueilVise()
			if e then halo.Add({ e }, MRP.Color.Danger, 3, 3, 2, true, true) end
		end
	end
end)

 
 
local setupCard = {}

hook.Add("HUDPaint", "MRP_Police.Setup", function()
	if not mode or not MRP.Draw then return end

	local title, hint, tone = "", "", MRP.Color.OverlayText

	if mode.kind == "pose" then
		local _, _, why = preview()
		title = "Poser : " .. KINDS[mode.sorte].label
		hint = why or "Clic gauche : poser. Molette : tourner. Clic droit : terminer."
		tone = why and MRP.Color.Danger or tone
	elseif mode.kind == "retrait" then
		title = "Retirer : " .. KINDS[mode.sorte].label
		hint = "Visez-en un, clic gauche pour le retirer. Clic droit : terminer."
	else
		local ent = trace().Entity
		local isPrison = IsValid(ent) and contains(etat.portes, ent:EntIndex())
		title = ("Portes de prison : %d"):format(#etat.portes)
		hint = isPrison and "Clic gauche : rendre cette porte ordinaire. Clic droit : terminer."
			or "Visez une porte, clic gauche pour en faire une porte de prison. Clic droit : terminer."
	end

	local SH = MRP.SH
	local w = math.max(MRP.TextWidth(title, MRP.Font.HudTitle), MRP.TextWidth(hint, MRP.Font.HudText)) + SH(MRP.Space.MD) * 2
	local h = SH(47)
	local x, y = (ScrW() - w) / 2, ScrH() - h - SH(104)
	local r = SH(MRP.Radius.LG)

	 
	 
	if MRP.Sticker and MRP.Sticker.Card then
		local d = setupCard
		local refused = tone == MRP.Color.Danger
		local cw = w + SH(44)

		d.icon = refused and "warning" or (mode.kind == "pose" and "pin" or (mode.kind == "retrait" and "trash" or "lock"))
		d.tone = (refused or mode.kind == "retrait") and MRP.Color.Danger or MRP.Color.Primary
		d.title = title
		d.sub = hint

		MRP.Sticker.Card("mrp_police.setup", (ScrW() - cw) / 2, y, cw, d)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(MRP.Color.OverlayBg, 230))
	MRP.Draw.Outline(x, y, w, h, r, SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(title, MRP.Font.HudTitle, ScrW() / 2, y + SH(15), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(hint, MRP.Font.HudText, ScrW() / 2, y + SH(33), tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("ShutDown", "MRP_Police.Setup", removeGhost)

