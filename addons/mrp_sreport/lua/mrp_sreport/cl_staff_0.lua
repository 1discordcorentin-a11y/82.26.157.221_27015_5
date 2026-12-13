-- oink.industries
-- lua source: addons/mrp_sreport/lua/mrp_sreport/cl_staff.lua



























local T = MRP_SReport

local function S(n) return MRP.S(n) end
local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

local function nomMotif(i)
	local r = sReport.config.reasons or {}
	return r[i] or r[#r] or "Autre"
end

 
local function mod()
	local M = MRP_Admin and MRP_Admin.Mod
	return M and M.Run and M or nil
end

local function envoyer(...)
	net.Start("sReport:Networking")
	for _, v in ipairs({ ... }) do
		if v[1] == "uint" then net.WriteUInt(v[2], v[3])
		elseif v[1] == "bit" then net.WriteBit(v[2])
		elseif v[1] == "bool" then net.WriteBool(v[2])
		elseif v[1] == "ent" then net.WriteEntity(v[2])
		elseif v[1] == "str" then net.WriteString(v[2]) end
	end
	net.SendToServer()
end

local function survole(pnl)
	if not vgui.CursorVisible() or not IsValid(pnl) then return false end
	local x, y = pnl:LocalToScreen(0, 0)
	local mx, my = gui.MousePos()
	return mx >= x and my >= y and mx <= x + pnl:GetWide() and my <= y + pnl:GetTall()
end

 
 
 

local origine = {}

 
local function minutes(texte)
	local A = MRP_Admin
	if A and A.ParsePenalty then
		local p = A.ParsePenalty(texte)
		if p and p.kind == "ban" then return p.minutes end
		return nil
	end
	local n = tonumber(texte)
	return n and n >= 0 and math.floor(n) or nil
end

 
local function dialogue(titre, sousTitre, champs, action, variante, valider)
	local f = vgui.Create("MRPFrame")
	f:SetTitle(titre)
	f:SetSubtitle(sousTitre)
	f:SetDraggable(false)
	f:SetSize(S(440), S(196 + #champs * 92))
	f:Center()

	local pied = vgui.Create("Panel", f.Body)
	pied:Dock(BOTTOM)
	pied:SetTall(S(44))
	pied:DockMargin(0, S(MRP.Space.MD), 0, 0)
	pied.Paint = function() end

	local entrees = {}

	for _, c in ipairs(champs) do
		local l = vgui.Create("MRPLabel", f.Body)
		l:Dock(TOP)
		l:SetRole("Small")
		l:SetColor(MRP.Color.TextMuted)
		l:SetText(c.label)
		l:SizeToContentsY()
		l:DockMargin(0, 0, 0, S(MRP.Space.XS))

		local e = vgui.Create("MRPTextEntry", f.Body)
		e:Dock(TOP)
		e:SetTall(S(44))
		e:DockMargin(0, 0, 0, S(MRP.Space.SM))
		e:SetPlaceholder(c.placeholder or "")
		if c.valeur then e:SetValue(c.valeur) end
		entrees[#entrees + 1] = e
	end

	local ok = vgui.Create("MRPButton", pied)
	ok:Dock(RIGHT)
	ok:SetVariant(variante or "primary")
	ok:SetLabel(action)
	ok:SizeToLabel(MRP.Space.MD)
	ok.DoClick = function()
		local vals = {}
		for i, e in ipairs(entrees) do vals[i] = string.Trim(e:GetValue() or "") end
		if valider(unpack(vals)) ~= false then f:Close() end
	end

	local non = vgui.Create("MRPButton", pied)
	non:Dock(RIGHT)
	non:DockMargin(0, 0, S(MRP.Space.SM), 0)
	non:SetVariant("ghost")
	non:SetLabel("Annuler")
	non:SizeToLabel(MRP.Space.MD)
	non.DoClick = function() f:Close() end

	if entrees[1] then entrees[1]:RequestFocus() end
	f:Open()

	return f
end

function T.Bannir(cible)
	local ply = IsValid(cible) and cible or (slib.sid64ToPly and slib.sid64ToPly[cible])
	local sid64 = IsValid(ply) and ply:SteamID64() or (isstring(cible) and cible or nil)
	local nom = IsValid(ply) and MRP_SReport.Nom(ply) or tostring(sid64 or "?")

	dialogue("Bannir " .. nom, "Commande ULX, à ton nom", {
		{ label = "Motif", placeholder = "Ce que le joueur a fait" },
		{ label = "Durée : « 30 min », « 6 h », « 1 j », « 2 sem » ou « définitif »", placeholder = "1 j" },
	}, "Bannir", "danger", function(motif, duree)
		if motif == "" then MRP.Notify("Il faut un motif.", "warning") return false end
		local m = minutes(duree ~= "" and duree or "1 j")
		if not m then MRP.Notify("Durée illisible.", "warning") return false end

		local M = mod()
		if M and IsValid(ply) then
			M.Run("ban", ply, false, m, motif)
		elseif M and sid64 then
			M.Run("banid", nil, false, util.SteamIDFrom64(sid64), m, motif)
		elseif origine.ban then
			return origine.ban(cible)
		end
	end)
end

function T.Exclure(ply)
	if not IsValid(ply) then return end

	dialogue("Exclure " .. MRP_SReport.Nom(ply), "Commande ULX, à ton nom", {
		{ label = "Motif", placeholder = "Ce que le joueur a fait" },
	}, "Exclure", "danger", function(motif)
		if motif == "" then MRP.Notify("Il faut un motif.", "warning") return false end
		if not IsValid(ply) then return end

		local M = mod()
		if M then M.Run("kick", ply, false, motif) elseif origine.kick then origine.kick(ply) end
	end)
end

local function geste(nom)
	return function(ply)
		if not IsValid(ply) then return end
		local M = mod()
		if M then return M.Run(nom, ply) end
		if origine[nom] then origine[nom](ply) end
	end
end

local function gele(ply)
	local M = mod()
	if M and M.IsFrozen and IsValid(ply) and (M.IsFrozen(ply) or ply:IsFlagSet(FL_FROZEN)) then return true end
	return IsValid(ply) and ply:IsFlagSet(FL_FROZEN)
end

function T.Geler(ply)
	if not IsValid(ply) then return end
	local M = mod()
	if M then return M.Run("freeze", ply, gele(ply)) end
	if origine.toggleFreeze then origine.toggleFreeze(ply) end
end

 
 
 
 
 
 
 

local LARGEUR = 340

local function etat(id)
	local r = sReport.reports and sReport.reports[id]
	if not r then return nil end
	local par = r.claimed
	return r, IsValid(par) and par or nil, IsValid(par) and par == LocalPlayer()
end

 
local function pastille(parent, texte, icone, action, ton)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.texte, b.icone, b.ton = texte, icone, ton
	b.DoClick = action
	b.Largeur = function(s)
		surface.SetFont(MRP.Font.HudMicro)
		local tw = surface.GetTextSize(isfunction(s.texte) and s.texte() or s.texte)
		return tw + SH(18) + (s.icone and SH(16) or 0)
	end
	b.Paint = function(s, w, h)
		local over = s:IsHovered()
		local fond = over and (s.ton == "danger" and MRP.Color.Danger or MRP.Color.Primary) or MRP.Color.OverlayRaise
		MRP.Draw.RoundedBox(0, 0, w, h, h / 2, fond)
		local x = SH(9)
		local encre = over and MRP.Color.Base or MRP.Color.OverlayText
		if s.icone then
			MRP.Icon(s.icone, x, (h - SH(12)) / 2, SH(12), encre)
			x = x + SH(16)
		end
		MRP.Draw.Text(isfunction(s.texte) and s.texte() or s.texte, MRP.Font.HudMicro, x, h / 2, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return true
	end
	return b
end

local function creerListe()
	if IsValid(sReport.reports_list) then sReport.reports_list:Remove() end

	local droite = sReport.config.move_popups_to_right
	local liste = vgui.Create("EditablePanel")
	liste:SetSize(S(LARGEUR), ScrH() * 0.7)
	 
	liste:SetPos(droite and (ScrW() - S(LARGEUR) - S(24)) or S(24), S(124))
	liste:SetMouseInputEnabled(true)
	liste:SetKeyboardInputEnabled(false)
	liste.ticketsOpen, liste.ticketsClaimed = 0, 0

	 
	 
	liste.Think = function(s)
		local total = s.ticketsOpen + s.ticketsClaimed
		local h = total == 0 and 1 or math.min(SH(38) + s.scrollpanel:GetCanvas():GetTall(), ScrH() * 0.7)
		if s:GetTall() ~= h then s:SetTall(h) end

		 
		 
		 
		if (s.prochainEssai or 0) <= RealTime() then
			s.prochainEssai = RealTime() + 0.5
			T.CartesManquantes()
		end
	end

	liste.updateStatus = function()
		liste.ticketsOpen, liste.ticketsClaimed = 0, 0
		 
		 
		 
		 
		 
		for id, v in pairs(sReport.reports or {}) do
			if istable(v) and IsValid(sReport.report_panels and sReport.report_panels[id]) then
				local par = v.claimed
				if IsValid(par) then
					if par == LocalPlayer() then liste.ticketsClaimed = liste.ticketsClaimed + 1 end
				else
					liste.ticketsOpen = liste.ticketsOpen + 1
				end
			end
		end
		liste:InvalidateLayout()
	end

	 
	local tete = vgui.Create("Panel", liste)
	tete:Dock(TOP)
	tete:SetTall(SH(30))
	tete:DockMargin(0, 0, 0, SH(8))
	tete.Paint = function(_, w, h)
		local total = liste.ticketsOpen + liste.ticketsClaimed
		if total == 0 then return end
		local txt = liste.ticketsOpen > 0
			and (liste.ticketsOpen .. (liste.ticketsOpen > 1 and " signalements en attente" or " signalement en attente"))
			or "Tous les signalements sont pris en charge"
		if liste.ticketsClaimed > 0 and liste.ticketsOpen > 0 then txt = txt .. ", " .. liste.ticketsClaimed .. " en cours" end
		surface.SetFont(MRP.Font.HudStrong)
		local tw = surface.GetTextSize(txt)
		local pw = math.min(w, tw + SH(40))
		local x = droite and (w - pw) or 0
		MRP.Draw.RoundedBox(x, 0, pw, h, h / 2, MRP.Color.OverlayBg)
		MRP.Draw.Circle(x + SH(15), h / 2, SH(4), liste.ticketsOpen > 0 and MRP.Color.Warning or MRP.Color.Success)
		MRP.Draw.Text(txt, MRP.Font.HudStrong, x + SH(26), h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	liste.scrollpanel = vgui.Create("DScrollPanel", liste)
	liste.scrollpanel:Dock(FILL)
	local barre = liste.scrollpanel:GetVBar()
	barre:SetWide(SH(4))
	barre:SetHideButtons(true)
	barre.Paint = function() end
	barre.btnGrip.Paint = function(_, w, h)
		if vgui.CursorVisible() then MRP.Draw.RoundedBox(0, 0, w, h, w / 2, MRP.Color.OverlayMuted) end
	end
	 
	liste.scrollpanel.Resize = function() end

	sReport.reports_list = liste
	return liste
end

 
local function resoudre(v)
	if IsValid(v) then return v end
	if not isstring(v) or v == "" then return v end

	local p = (slib and slib.sid64ToPly and slib.sid64ToPly[v]) or player.GetBySteamID64(v)

	return IsValid(p) and p or v
end

 
function T.CartesManquantes()
	local A = MRP_Admin
	if A and A.SReportGate and not A.SReportGate(LocalPlayer(), "sReport_Popup") then return end

	local change = false

	for id, r in pairs(sReport.reports or {}) do
		if isnumber(id) and istable(r) and not IsValid(sReport.report_panels[id]) then
			r.reporter = resoudre(r.reporter)
			r.offender = resoudre(r.offender)

			if IsValid(r.reporter) and IsValid(T.AjouterSignalement(id)) then change = true end
		end
	end

	if change and IsValid(sReport.reports_list) and sReport.reports_list.updateStatus then
		sReport.reports_list.updateStatus()
	end
end

 
 
 
 
function T.TicketsOuverts(ouverts)
	local manquants, change = {}, false

	for id in pairs(sReport.reports or {}) do
		if isnumber(id) and ouverts[id] == nil then
			sReport.reports[id] = nil
			if IsValid(sReport.report_panels[id]) then sReport.report_panels[id]:Remove() end
			sReport.report_panels[id] = nil
			change = true
		end
	end

	for id, par in pairs(ouverts) do
		local r = sReport.reports[id]

		if not istable(r) or not IsValid(sReport.report_panels[id]) then
			if #manquants < 64 then manquants[#manquants + 1] = id end
		else
			local p = resoudre(par)
			p = IsValid(p) and p or nil

			if r.claimed ~= p then
				r.claimed = p
				change = true
			end
		end
	end

	if #manquants > 0 then
		net.Start("mrp_sreport.Manquants")
			net.WriteUInt(#manquants, 7)
			for _, id in ipairs(manquants) do net.WriteUInt(id, 16) end
		net.SendToServer()
	end

	if change then hook.Run("sR:ReportNetworked") end
end

net.Receive("mrp_sreport.Ouverts", function()
	local n = net.ReadUInt(7)
	local ouverts = {}

	for _ = 1, n do
		local id = net.ReadUInt(16)
		ouverts[id] = net.ReadString()
	end

	T.TicketsOuverts(ouverts)
end)

function T.AjouterSignalement(id)
	 
	 
	 
	local A = MRP_Admin
	if A and A.SReportGate and not A.SReportGate(LocalPlayer(), "sReport_Popup") then return end

	local liste = sReport.reports_list
	if not IsValid(liste) or not liste.scrollpanel then liste = creerListe() end

	local r = sReport.reports[id]
	if not r or not IsValid(r.reporter) then return end
	if IsValid(sReport.report_panels[id]) then sReport.report_panels[id]:Remove() end

	liste:MoveToFront()

	local reporter = r.reporter
	local auteurNom = MRP_SReport.Nom(reporter)
	local motif = nomMotif(r.reason)
	local commentaire = isstring(r.comment) and r.comment or ""

	local carte = vgui.Create("EditablePanel")
	liste.scrollpanel:AddItem(carte)
	carte:Dock(TOP)
	carte:DockMargin(0, 0, SH(6), SH(10))
	carte.topbar_h = SH(46)
	carte.collapsed_h, carte.uncollapsed_h = SH(170), SH(170)
	 
	carte.SizeTo = function() end

	local avatar = vgui.Create("AvatarImage", carte)
	avatar:SetSize(SH(36), SH(36))
	if IsValid(r.offender) then avatar:SetPlayer(r.offender, 64) else avatar:SetPlayer(reporter, 64) end
	carte.avatar = avatar

	 
	local prendre = vgui.Create("DButton", carte)
	prendre:SetText("")
	prendre:SetSize(SH(30), SH(30))
	prendre.DoClick = function() envoyer({ "uint", 1, 3 }, { "uint", id, 16 }) end
	prendre.Paint = function(s, w, h)
		local _, _, moi = etat(id)
		local over = s:IsHovered()
		MRP.Draw.RoundedBox(0, 0, w, h, h / 2, over and MRP.Color.Primary or MRP.Color.OverlayRaise)
		MRP.Icon(moi and "check" or "flag", (w - SH(14)) / 2, (h - SH(14)) / 2, SH(14), over and MRP.Color.Base or MRP.Color.OverlayText)
		return true
	end
	prendre:SetTooltip("Prendre en charge")
	carte.claimbutton = prendre

	 
	local gestes = vgui.Create("Panel", carte)
	gestes.Paint = function() end
	gestes.boutons = {}

	local cibleOuAuteur = function() return IsValid(r.offender) and r.offender or reporter end
	local function ajouter(texte, icone, action, ton)
		gestes.boutons[#gestes.boutons + 1] = pastille(gestes, texte, icone, action, ton)
	end

	ajouter(function() return sReport.IsSitActive and "Finir l'entretien" or "Entretien" end, "users", function()
		envoyer({ "uint", 2, 3 }, { "uint", 0, 2 }, { "uint", id, 16 })
	end)
	if IsValid(r.offender) then
		ajouter(function() return gele(r.offender) and "Dégeler" or "Geler" end, "lock", function() T.Geler(r.offender) end)
		ajouter("Bannir", nil, function() sReport.ban(r.offender) end, "danger")
		ajouter("Exclure", nil, function() sReport.kick(r.offender) end, "danger")
	end
	ajouter("Amener", nil, function() sReport.bring(cibleOuAuteur()) end)
	ajouter("Aller", nil, function() sReport["goto"](cibleOuAuteur()) end)

	local PAD = SH(12)

	carte.PerformLayout = function(s, w)
		local _, par, moi = etat(id)
		local replie = par and not moi
		local y = s.topbar_h

		prendre:SetPos(w - PAD - prendre:GetWide(), (s.topbar_h - prendre:GetTall()) / 2 + SH(2))
		prendre:SetVisible(not replie)
		avatar:SetVisible(not replie)
		gestes:SetVisible(not replie)

		 
		 
		 
		 
		 
		if s.cachee ~= replie then
			s.cachee = replie
			if replie then s:DockMargin(0, 0, 0, 0) else s:DockMargin(0, 0, SH(6), SH(10)) end
		end

		if replie then
			if s:GetTall() ~= 0 then s:SetTall(0) end
			return
		end

		avatar:SetPos(PAD, y + SH(2))

		 
		local tw = w - PAD * 3 - avatar:GetWide()
		s.lignes = MRP.WrapText and MRP.WrapText(commentaire, MRP.Font.HudMicro, tw) or { commentaire }
		while #s.lignes > 3 do table.remove(s.lignes) end
		local texteH = SH(20) + #s.lignes * SH(15)
		y = y + math.max(avatar:GetTall(), texteH) + SH(10)

		 
		local x, ly, bh = 0, 0, SH(24)
		for _, b in ipairs(gestes.boutons) do
			local bw = b:Largeur()
			if x > 0 and x + bw > w - PAD * 2 then x, ly = 0, ly + bh + SH(6) end
			b:SetPos(x, ly)
			b:SetSize(bw, bh)
			x = x + bw + SH(6)
		end
		gestes:SetPos(PAD, y)
		gestes:SetSize(w - PAD * 2, ly + bh)

		s:SetTall(y + ly + bh + PAD)
	end

	carte.Think = function(s)
		local _, par, moi = etat(id)
		local cle = (par and 1 or 0) + (moi and 2 or 0)
		if cle ~= s.cle then
			s.cle = cle
			s:InvalidateLayout()
			 
			prendre:SetTooltip(moi and "Traité : fermer le ticket" or "Prendre en charge")
			if IsValid(sReport.reports_list) and sReport.reports_list.updateStatus then sReport.reports_list.updateStatus() end
		end
	end

	carte.Paint = function(s, w, h)
		local _, par, moi = etat(id)
		if par and not moi then return end
		local plein = survole(s)
		local r0 = SH(MRP.Radius.LG)

		MRP.Draw.RoundedBox(0, 0, w, h, r0, ColorAlpha(MRP.Color.OverlayBg, plein and 250 or 225))
		MRP.Draw.Outline(0, 0, w, h, r0, SH(MRP.Stroke.Hair), moi and MRP.Color.Primary or MRP.Color.OverlayBorder)

		 
		local cy = s.topbar_h / 2 + SH(2)
		MRP.Draw.Circle(PAD + SH(5), cy, SH(5), par and MRP.Color.Success or MRP.Color.Warning)

		local tx = PAD + SH(18)
		local tw = w - tx - PAD - SH(38)
		MRP.Draw.Text(MRP.Truncate(motif, MRP.Font.HudStrong, tw), MRP.Font.HudStrong, tx, cy - SH(1), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate("Signalé par " .. auteurNom, MRP.Font.HudMicro, tw), MRP.Font.HudMicro, tx, cy + SH(1), MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)


		local ax = PAD + avatar:GetWide() + SH(10)
		local ay = s.topbar_h + SH(2)
		local vise = IsValid(r.offender) and MRP_SReport.Nom(r.offender) or "Pas de joueur visé"
		MRP.Draw.Text(MRP.Truncate(vise, MRP.Font.HudStrong, w - ax - PAD), MRP.Font.HudStrong, ax, ay, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		for i, l in ipairs(s.lignes or {}) do
			MRP.Draw.Text(l, MRP.Font.HudMicro, ax, ay + SH(20) + (i - 1) * SH(15), MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	sReport.report_panels[id] = carte
	liste.scrollpanel.HasTickets = true
	liste.updateStatus()
	surface.PlaySound("ui/hint.wav")

	return carte
end

 
 
 

 
local ROLES = { "shield", "warning", "user" }

local function statut(ply)
	if not IsValid(ply) then return MRP.Color.Danger, "Déconnecté" end
	if sReport.GetNetVar(ply, "isAway") == 1 then return MRP.Color.Warning, "Absent" end
	return MRP.Color.Success, "Présent"
end

local function peutGerer()
	return sReport.hasSitPerms(LocalPlayer(), sReport.IsSitActive)
end

function T.CreerEntretien()
	if IsValid(sReport.sit_menu) then sReport.sit_menu:Remove() end

	local w = S(420)
	local p = vgui.Create("EditablePanel")
	p:SetSize(w, SH(120))
	p:SetPos((ScrW() - w) / 2, S(24))
	p.TETE = SH(48)

	p.Paint = function(s, pw, ph)
		local r0 = SH(MRP.Radius.LG)
		MRP.Draw.RoundedBox(0, 0, pw, ph, r0, ColorAlpha(MRP.Color.OverlayBg, survole(s) and 250 or 230))
		MRP.Draw.Outline(0, 0, pw, ph, r0, SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
		local box = SH(30)
		MRP.Draw.RoundedBox(SH(12), (s.TETE - box) / 2, box, box, SH(MRP.Radius.MD), MRP.Color.OverlayRaise)
		MRP.Icon("users", SH(12) + (box - SH(16)) / 2, (s.TETE - SH(16)) / 2, SH(16), MRP.Color.OverlayText)
		MRP.Draw.Text("Entretien en cours", MRP.Font.HudStrong, SH(52), s.TETE / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local fin = vgui.Create("DButton", p)
	fin:SetText("")
	fin:SetSize(SH(30), SH(30))
	fin:SetPos(w - SH(42), (p.TETE - SH(30)) / 2)
	fin:SetTooltip("Finir l'entretien")
	fin.Paint = function(s, bw, bh)
		if not sReport.HasPermission(LocalPlayer(), "sReport_Sit") then return true end
		local over = s:IsHovered()
		MRP.Draw.RoundedBox(0, 0, bw, bh, bh / 2, over and MRP.Color.Danger or MRP.Color.OverlayRaise)
		MRP.Icon("close", (bw - SH(12)) / 2, (bh - SH(12)) / 2, SH(12), over and MRP.Color.Base or MRP.Color.OverlayText)
		return true
	end
	fin.DoClick = function()
		if not sReport.HasPermission(LocalPlayer(), "sReport_Sit") then return end
		MRP.Confirm("Finir l'entretien ?", "Chacun retrouve sa place.", function()
			envoyer({ "uint", 2, 3 }, { "uint", 0, 2 })
		end, { confirmLabel = "Finir" })
	end

	p.frame = vgui.Create("Panel", p)
	p.frame:SetPos(0, p.TETE)
	p.frame:SetWide(w)
	p.frame.Paint = function() end

	 
	local ajout = vgui.Create("DButton", p)
	ajout:SetText("")
	ajout:SetTall(SH(32))
	ajout.Paint = function(s, bw, bh)
		local over = s:IsHovered()
		MRP.Draw.RoundedBox(SH(12), 0, bw - SH(24), bh, SH(MRP.Radius.MD), over and MRP.Color.Primary or MRP.Color.OverlayRaise)
		local encre = over and MRP.Color.Base or MRP.Color.OverlayText
		MRP.Icon("plus", SH(24), (bh - SH(12)) / 2, SH(12), encre)
		MRP.Draw.Text("Ajouter un joueur", MRP.Font.HudMicro, SH(42), bh / 2, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return true
	end
	ajout.DoClick = function()
		local choix = {}
		local monSit = sReport.GetNetVar(LocalPlayer(), "sit")
		for _, ply in ipairs(player.GetAll()) do
			if ply ~= LocalPlayer() and sReport.GetNetVar(ply, "sit") ~= monSit then
				choix[#choix + 1] = { label = MRP_SReport.Nom(ply), data = ply, icon = "user" }
			end
		end
		if #choix == 0 then return MRP.Notify("Personne d'autre à ajouter.", "info") end
		table.sort(choix, function(a, b) return string.lower(a.label) < string.lower(b.label) end)
		p.dropdownOpen = true
		MRP.Choose("Ajouter à l'entretien", choix, function(_, _, ply)
			p.dropdownOpen = nil
			if IsValid(ply) then envoyer({ "uint", 2, 3 }, { "uint", 1, 2 }, { "ent", ply }) end
		end, { subtitle = "Joueur" })
	end

	p.Resize = function()
		local n = 0
		for _, v in ipairs(p.frame:GetChildren()) do
			if IsValid(v) and v.isply then n = n + 1 end
		end
		local lignes = n * SH(40)
		p.frame:SetTall(lignes)
		local gerer = peutGerer()
		ajout:SetVisible(gerer)
		ajout:SetMouseInputEnabled(gerer)
		ajout:SetPos(0, p.TETE + lignes + SH(4))
		ajout:SetWide(w)
		p:SetTall(p.TETE + lignes + (gerer and (SH(32) + SH(16)) or SH(10)))
	end

	sReport.sit_menu = p
	p.Resize()

	return p
end

 
local function menuParticipant(data, ligne)
	local ply = ligne.ply
	local items = {}

	if data.sid64 then
		items[#items + 1] = { label = "Profil Steam", icon = "external", onClick = function()
			if IsValid(ply) then ply:ShowProfile() else gui.OpenURL("https://steamcommunity.com/profiles/" .. data.sid64) end
		end }
	end
	items[#items + 1] = { label = "Copier le nom", icon = "edit", onClick = function()
		SetClipboardText(IsValid(ply) and MRP_SReport.Nom(ply) or (ligne.nick or ""))
	end }
	if data.sid64 then
		items[#items + 1] = { label = "Copier le SteamID", icon = "edit", onClick = function() SetClipboardText(util.SteamIDFrom64(data.sid64)) end }
		items[#items + 1] = { label = "Copier le SteamID64", icon = "edit", onClick = function() SetClipboardText(data.sid64) end }
	end

	if peutGerer() then
		if data.sid64 and IsValid(ply) then
			items[#items + 1] = { label = "Amis Steam présents", icon = "users", onClick = function()
				sReport.lastRequestedRequest = { ply, MRP_SReport.Nom(ply) }
				envoyer({ "uint", 5, 3 }, { "bit", 0 }, { "ent", ply })
			end }
		end
		if IsValid(ply) and ply ~= LocalPlayer() then
			items[#items + 1] = { label = gele(ply) and "Dégeler" or "Geler", icon = "lock", onClick = function() T.Geler(ply) end }
			items[#items + 1] = { label = "Exclure", icon = "logout", variant = "danger", onClick = function() sReport.kick(ply) end }
		end
		items[#items + 1] = { label = "Bannir", icon = "error", variant = "danger", onClick = function() sReport.ban(IsValid(ply) and ply or data.sid64) end }
	end

	if IsValid(sReport.sit_menu) then sReport.sit_menu.dropdownOpen = true end
	MRP.Menu(items)
	timer.Simple(0.2, function() if IsValid(sReport.sit_menu) then sReport.sit_menu.dropdownOpen = nil end end)
end

function T.AjouterParticipant(data)
	local p = sReport.sit_menu
	if not IsValid(p) then return end

	local ligne = vgui.Create("DButton", p.frame)
	ligne:SetText("")
	ligne:Dock(TOP)
	ligne:SetTall(SH(40))
	ligne.isply = true
	ligne.identifier = data.sid64 or tostring(data.entIndex)
	ligne.ply = (slib.sid64ToPly and slib.sid64ToPly[data.sid64]) or (data.entIndex and Entity(data.entIndex)) or NULL
	ligne.nick = data.nick
	ligne.role = data.icons and ROLES[data.icons[1]] or nil

	local av = vgui.Create("AvatarImage", ligne)
	av:SetSize(SH(26), SH(26))
	av:SetPos(SH(12), SH(7))
	av:SetMouseInputEnabled(false)
	if IsValid(ligne.ply) then av:SetPlayer(ligne.ply, 32) elseif data.sid64 then av:SetSteamID(data.sid64, 32) end

	 
	local function bouton(icone, aide, actif, action)
		local b = vgui.Create("DButton", ligne)
		b:SetText("")
		b:SetSize(SH(28), SH(28))
		b:Dock(RIGHT)
		b:DockMargin(0, SH(6), SH(6), SH(6))
		b:SetTooltip(aide)
		b.Paint = function(s, bw, bh)
			if not (peutGerer() and IsValid(ligne.ply) and ligne.ply ~= LocalPlayer()) then return true end
			local on = actif and actif()
			local over = s:IsHovered()
			MRP.Draw.RoundedBox(0, 0, bw, bh, bh / 2, on and MRP.Color.Danger or (over and MRP.Color.Primary or MRP.Color.OverlayRaise))
			MRP.Icon(icone, (bw - SH(12)) / 2, (bh - SH(12)) / 2, SH(12), (on or over) and MRP.Color.Base or MRP.Color.OverlayText)
			return true
		end
		b.DoClick = function()
			if not (peutGerer() and IsValid(ligne.ply) and ligne.ply ~= LocalPlayer()) then return end
			action()
		end
	end

	bouton("logout", "Retirer de l'entretien", nil, function()
		envoyer({ "uint", 2, 3 }, { "uint", 2, 2 }, { "str", data.sid64 or tostring(data.entIndex) })
	end)
	bouton("mic", "Couper ou rendre le micro", function() return sReport.GetNetVar(ligne.ply, "isGagged") == 1 end, function()
		envoyer({ "uint", 3, 3 }, { "uint", 1, 2 }, { "ent", ligne.ply }, { "bit", sReport.GetNetVar(ligne.ply, "isGagged") == 1 and 0 or 1 })
	end)

	ligne.DoClick = function() menuParticipant(data, ligne) end
	ligne.DoRightClick = ligne.DoClick

	ligne.Paint = function(s, w, h)
		if not IsValid(s.ply) then
			s.ply = (slib.sid64ToPly and slib.sid64ToPly[data.sid64]) or (data.entIndex and Entity(data.entIndex)) or NULL
			if IsValid(s.ply) then av:SetPlayer(s.ply, 32) end
		end
		local nom = IsValid(s.ply) and MRP_SReport.Nom(s.ply) or s.nick or (data.sid64 and slib.findName and slib.findName(data.sid64)) or "?"

		if s:IsHovered() then MRP.Draw.RoundedBox(SH(6), SH(2), w - SH(12), h - SH(4), SH(MRP.Radius.MD), MRP.Color.OverlayRaise) end

		local x = SH(48)
		local col, txt = statut(s.ply)
		MRP.Draw.Text(MRP.Truncate(nom, MRP.Font.HudStrong, w - x - SH(110)), MRP.Font.HudStrong, x, h / 2 - SH(1), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Circle(x + SH(4), h / 2 + SH(8), SH(3), col)
		local sous = txt .. (s.role == "shield" and ", staff" or s.role == "warning" and ", signalé" or "")
		MRP.Draw.Text(sous, MRP.Font.HudMicro, x + SH(12), h / 2 + SH(8), MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if s.role then MRP.Icon(s.role, SH(30), h - SH(16), SH(12), s.role == "warning" and MRP.Color.Warning or MRP.Color.OverlayText) end
		return true
	end

	p.Resize()
end

 
function T.Amis(relations)
	if not istable(relations) or table.IsEmpty(relations) then
		return MRP.Notify("Aucun ami Steam de ce joueur sur le serveur.", "info")
	end

	local parIndex = {}
	for _, v in ipairs(relations) do
		if v[1] and v[2] then parIndex[v[1]] = sReport.RelationsUnderstanding[v[2]] end
	end

	local NOMS = { friend = { "Ami", "success" }, requested = { "Demande envoyée", "warning" }, blocked = { "Bloqué", "danger" } }
	local qui = sReport.lastRequestedRequest and sReport.lastRequestedRequest[2] or "ce joueur"

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Amis Steam de " .. qui)
	f:SetSubtitle("Joueurs présents liés à lui sur Steam")
	f:SetResponsiveSize(0.32, 0.55, 480, 380, 600, 640)

	local liste = vgui.Create("MRPScrollPanel", f.Body)
	liste:Dock(FILL)
	liste:SetItemSpacing(MRP.Space.XS)

	local n = 0
	for _, ply in ipairs(player.GetAll()) do
		local rel = parIndex[ply:EntIndex()]
		if rel and NOMS[rel] and sReport.lastRequestedRequest and ply ~= sReport.lastRequestedRequest[1] then
			n = n + 1
			local item = liste:Add("MRPListItem")
			item:SetLabel(MRP_SReport.Nom(ply))
			item:SetIcon("user")
			item:SetMeta(NOMS[rel][1])
			item:SetMetaColor(MRP.Color[NOMS[rel][2] == "success" and "Success" or NOMS[rel][2] == "warning" and "Warning" or "Danger"])
			if not ply:IsBot() then
				item:SetTooltip("Clic : profil Steam")
				item.DoClick = function() ply:ShowProfile() end
			end
		end
	end

	if n == 0 then
		local vide = liste:Add("MRPPlaceholder")
		vide:SetIcon("users")
		vide:SetTitle("Aucun lien")
		vide:SetText("Personne sur le serveur n'est lié à lui sur Steam")
	end

	f:Open()
end

 
 
 

function T.PoserStaff()
	origine.ban = origine.ban or sReport.ban
	origine.kick = origine.kick or sReport.kick
	origine.bring = origine.bring or sReport.bring
	origine["goto"] = origine["goto"] or sReport["goto"]
	origine.toggleFreeze = origine.toggleFreeze or sReport.toggleFreeze

	sReport.ban = T.Bannir
	sReport.kick = T.Exclure
	sReport.bring = geste("bring")
	sReport["goto"] = geste("goto")
	sReport.toggleFreeze = T.Geler

	sReport.AddTicket = T.AjouterSignalement

	sReport.sits = sReport.sits or {}
	sReport.sits.CreateSitPanel = T.CreerEntretien
	sReport.sits.AddPlayer = T.AjouterParticipant
	sReport.sits.OpenFriendRequest = T.Amis

	











	local sync = sReport.sits.syncSit

	










	function T.CollisionsEntretien()
		local t = hook.GetTable().ShouldCollide
		if not (t and t["sR:PreventHittingPlayersNotInSit"]) or t["sR:PreventHittingPlayersNotInSit"] == T.Collision then return end

		hook.Add("ShouldCollide", "sR:PreventHittingPlayersNotInSit", T.Collision)
	end

	T.Collision = T.Collision or function(a, b)
		if not (IsValid(a) and IsValid(b) and a:IsPlayer() and b:IsPlayer()) then return end

		local sa, sb = sReport.GetNetVar(a, "sit"), sReport.GetNetVar(b, "sit")
		if (sa or sb) and sa ~= sb then return false end
	end

	if isfunction(sync) and sync ~= T.SyncSit then
		T.SyncSitOrigine = sync

		T.SyncSit = function(plys)
			T.SyncSitOrigine(plys)

			if sReport.oldTraceLine then util.TraceLine = sReport.oldTraceLine end
			T.CollisionsEntretien()
		end

		sReport.sits.syncSit = T.SyncSit
	end

	 
	if sReport.oldTraceLine then util.TraceLine = sReport.oldTraceLine end
	T.CollisionsEntretien()

	 
	 
	hook.Remove("Think", "sR:InitReportsList")
	if not (IsValid(sReport.reports_list) and sReport.reports_list.scrollpanel and sReport.reports_list.scrollpanel.Resize and sReport.reports_list.updateStatus and sReport.reports_list.T) then
		creerListe().T = true
		sReport.report_panels = sReport.report_panels or {}
		for id, r in pairs(sReport.reports or {}) do
			if istable(r) and IsValid(r.reporter) then T.AjouterSignalement(id) end
		end
	end

	 
	if IsValid(sReport.sit_menu) and not sReport.sit_menu.TETE then
		local visible = sReport.sit_menu:IsVisible()
		sReport.sit_menu:Remove()
		local actif = sReport.IsSitActive and sReport.sits[sReport.IsSitActive]
		if actif then
			T.CreerEntretien():SetVisible(visible)
			for _, v in ipairs(actif) do T.AjouterParticipant(v) end
		end
	end
end

