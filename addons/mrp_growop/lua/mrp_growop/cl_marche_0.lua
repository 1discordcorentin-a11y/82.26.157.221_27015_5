-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_marche.lua

































MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI
local Menus = MRP_GROWOP.Menus

local etat = { marche = nil, selection = {}, pnj = nil, fenetre = nil, onglet = "carte", drogue = nil }
MRP_GROWOP.Marche = etat

 
 
 

local Co = MRP_GROWOP.Cours

 
local function valeurSelection(depart, id)
	local stock = zgo2.Marketplace.List[depart].Cargo or {}
	local total = 0
	for cargo_id, qte in pairs(etat.selection) do
		local data = stock[cargo_id]
		if data then total = total + Co.Valeur(id, data, qte) end
	end
	return total
end

 
local function valeurStock(id)
	local total = 0
	for _, data in pairs(zgo2.Marketplace.List[id].Cargo or {}) do
		total = total + Co.Valeur(id, data)
	end
	return total
end

local function contrats(id)
	return zgo2.Contracts.GetAll(LocalPlayer(), id) or {}
end

 
local NET_JOURNAL, NET_JOURNAL_DEMANDE = "mrp_growop.Journal", "mrp_growop.Journal.Demande"
local journal = MRP_GROWOP.JournalClient or { liste = {}, recu = false }
MRP_GROWOP.JournalClient = journal

local function demanderJournal()
	net.Start(NET_JOURNAL_DEMANDE)
	net.SendToServer()
end

local function mesTransferts()
	local sid, out = LocalPlayer():SteamID64(), {}
	for tid, t in pairs(zgo2.Marketplace.Transfers or {}) do
		if t.Player64 == sid and (t.ArivalTime or 0) > CurTime() then out[#out + 1] = t end
	end
	return out
end

local function envoyer(nom, depart, arrivee, passeur)
	net.Start(nom)
	net.WriteUInt(depart, 10)
	if arrivee then net.WriteUInt(arrivee, 10) end
	net.WriteUInt(table.Count(etat.selection), 10)
	for k, v in pairs(etat.selection) do
		net.WriteUInt(k, 10)
		net.WriteUInt(v, 32)
	end
	if passeur then net.WriteUInt(passeur, 32) end
	net.SendToServer()
end

 
 
 

local function choisirDestination(depart, passeur)
	 
	 
	local choix = {}
	for id, m in pairs(zgo2.Marketplace.List) do
		if id ~= depart then
			local km = math.Round(zgo2.Marketplace.GetRealTravelDistance(depart, id) or 0)
			local vaut = valeurSelection(depart, id)
			choix[#choix + 1] = { label = (m.name or "?") .. " - " .. U.Argent(vaut) .. " - " .. MRP.Number(km) .. MRP_GROWOP.NB .. "km", data = id, icon = "pin", vaut = vaut }
		end
	end
	table.sort(choix, function(a, b) return a.vaut > b.vaut end)

	MRP.Choose(U.L("Select Destination", "Choisir la destination"), choix, function(_, _, arrivee)
		if arrivee == depart then return MRP.Notify(U.L("invalid_cargo_destination"), "warning") end
		envoyer("zgo2.Marketplace.SendCargo", depart, arrivee, passeur)
		etat.selection = {}
	end, { subtitle = "La marchandise part du marché " .. (zgo2.Marketplace.List[depart].name or "") .. "." })
end

local function expedier(id)
	if zgo2.Marketplace.GetFlightCount(LocalPlayer()) >= zgo2.Marketplace.GetTransferLimit(LocalPlayer()) then
		return MRP.Notify(U.L("transfer_limit"), "warning")
	end
	if table.Count(etat.selection) == 0 then return MRP.Notify(U.L("no_selection"), "warning") end

	if zgo2.config.Marketplace.DisableMules then return choisirDestination(id, 6666) end

	local poids = zgo2.Marketplace.GetShippingCost(zgo2.Marketplace.List[id].Cargo, etat.selection)
	local choix = {}
	for mid, mule in pairs(zgo2.config.Mules or {}) do
		if zgo2.Mule.CanUse(mid, LocalPlayer()) then
			choix[#choix + 1] = {
				label = (mule.name or "Passeur") .. " - " .. U.Argent((mule.cost or 0) * poids)
					.. " - " .. U.L("Speed") .. " " .. tostring(mule.speed or "?")
					.. " - " .. U.L("Spillage") .. " " .. tostring(mule.spillage or 0) .. MRP_GROWOP.NB .. "%",
				data = mid, icon = "user",
			}
		end
	end

	if #choix == 0 then return MRP.Notify("Aucun passeur ne travaille pour vous.", "warning") end

	MRP.Choose(U.L("Choose Mule", "Choisir un passeur"), choix, function(_, _, mid)
		if not zclib.Money.Has(LocalPlayer(), poids * zgo2.Mule.GetCost(mid)) then
			return MRP.Notify(U.L("NotEnoughMoney"), "danger")
		end
		choisirDestination(id, mid)
	end, { subtitle = "Plus il est rapide, plus il coûte." })
end

local function vendre(id)
	if table.Count(etat.selection) == 0 then return MRP.Notify(U.L("no_selection"), "warning") end
	envoyer("zgo2.Marketplace.SellCargo", id)
	etat.selection = {}
end

 
 
 

local ouvrir

local function section(parent, titre)
	local p = vgui.Create("DPanel")
	p:SetTall(MRP.S(34))
	p.Paint = function(s, w, h) U.Texte(titre, "Label", 0, h - MRP.S(6), MRP.Color.TextMuted, w, nil, TEXT_ALIGN_BOTTOM) end
	parent:Add(p)
	return p
end

local function detail(droite, id)
	droite:Clear()
	local m = zgo2.Marketplace.List[id]
	if not m then return end

	local bas = vgui.Create("Panel", droite)
	bas:Dock(BOTTOM)
	bas:SetTall(MRP.S(54))
	bas:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local stock = m.Cargo or {}
	if table.Count(stock) > 0 then
		if zgo2.config.Marketplace.Sell.Enabled then
			local v = U.Bouton(bas, "Vendre la sélection", "primary", "money", function() vendre(id) end)
			v:Dock(RIGHT) v:SizeToLabel(MRP.Space.MD)
			v:MRPTooltip(U.L("cargo_sell_tooltip"))
		end
		local e = U.Bouton(bas, U.L("Export", "Expédier"), "secondary", "arrowright", function() expedier(id) end)
		e:Dock(RIGHT) e:SizeToLabel(MRP.Space.MD) e:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
		e:MRPTooltip(U.L("cargo_export_tooltip"))
	end

	local liste = U.Liste(droite)

	 
	local ouverts = contrats(id)
	if table.Count(ouverts) > 0 then
		section(liste, "Contrats")
		local sid = LocalPlayer():SteamID64()
		for cid, c in pairs(ouverts) do
			local cfg = zgo2.Cargo.Get(c.cargo[1])
			if not cfg then continue end
			local gain = zgo2.Contracts.GetEarnings(cid, LocalPlayer())
			local frais = (gain / 100) * zgo2.config.Marketplace.Contracts.SigningFee

			local l = vgui.Create("DButton")
			l:SetText("")
			l:SetTall(MRP.S(76))
			l.Paint = function(s, w, h)
				local signe = c.Players and c.Players[sid]
				local r = MRP.S(MRP.Radius.LG)
				MRP.Draw.RoundedBox(0, 0, w, h, r, (not signe and s:IsHovered()) and MRP.Color.SurfaceHover or MRP.Color.Surface)
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), signe and MRP.Color.Primary or MRP.Color.Border)
				local pad = MRP.S(MRP.Space.SM)
				local reste = math.max(0, (c.time or 0) - (CurTime() - (c.start or 0)))
				U.Texte(cfg.GetFullName(c.cargo), "BodyStrong", pad, pad, MRP.Color.Text, w * 0.55)
				U.Texte(cfg.DisplayAmount(cfg.GetAmount(c.cargo)) .. ", livrer avant " .. U.Chrono(reste), "Small", pad, pad + MRP.S(26), MRP.Color.TextMuted, w * 0.6)
				U.Texte("+" .. U.Argent(gain), "BodyStrong", w - pad, pad, MRP.Color.Success, w * 0.4, TEXT_ALIGN_RIGHT)
				U.Texte(signe and "Signé" or (U.L("Fee", "Engagement") .. " " .. U.Argent(frais)), "Small", w - pad, pad + MRP.S(26),
					signe and MRP.Color.Primary or MRP.Color.TextMuted, w * 0.4, TEXT_ALIGN_RIGHT)
				U.Jauge(pad, h - pad - MRP.S(4), w - pad * 2, MRP.S(4), reste / math.max(1, c.time or 1), MRP.Color.TextMuted)
			end
			l.DoClick = function()
				if c.Players and c.Players[sid] then return end
				MRP.Confirm("Signer le contrat", ("Livrer %s ici avant la fin du délai. L'engagement de %s est retenu tout de suite."):format(
					cfg.DisplayAmount(cfg.GetAmount(c.cargo)), U.Argent(frais)), function()
					MRP.Play("Success")
					zgo2.Contracts.Request(cid)
				end, { confirmLabel = "Signer" })
			end
			liste:Add(l)
		end
	end

	 
	section(liste, "Votre marchandise ici")

	 
	if table.Count(stock) == 0 then
		local slot = liste:Add("MRPPlaceholder")
		slot:SetIcon("box")
		slot:SetTitle("Aucune marchandise")
		slot:SetText("Ce que vous livrez à ce marché se range ici")
	end

	for cargo_id, data in pairs(stock) do
		local cfg = zgo2.Cargo.Get(data[1])
		if not cfg then continue end

		local l = vgui.Create("DButton")
		l:SetText("")
		l:SetTall(MRP.S(72))

		local apercu = U.Apercu(l, cfg.GetThumbnailData and cfg.GetThumbnailData(data) or nil)
		apercu:SetMouseInputEnabled(false)
		l.PerformLayout = function(s, w, h)
			local pad = MRP.S(MRP.Space.XS)
			apercu:SetPos(pad, pad)
			apercu:SetSize(h - pad * 2, h - pad * 2)
		end

		l.Paint = function(s, w, h)
			local choisi = etat.selection[cargo_id]
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(choisi and MRP.Stroke.Thin or MRP.Stroke.Hair), choisi and MRP.Color.Primary or MRP.Color.Border)

			local x = h + MRP.S(MRP.Space.XS)
			local pad = MRP.S(MRP.Space.SM)
			local qte = cfg.GetAmount(data)
			U.Texte(cfg.GetFullName(data), "BodyStrong", x, pad, MRP.Color.Text, w * 0.5)
			U.Texte(cfg.DisplayAmount(qte), "Small", x, pad + MRP.S(26), MRP.Color.TextMuted, w * 0.4)
			U.Texte(U.Argent(Co.Valeur(id, data, qte)), "BodyStrong", w - pad, pad, MRP.Color.Text, w * 0.35, TEXT_ALIGN_RIGHT)
			if choisi then
				U.Texte("Sélection" .. MRP_GROWOP.NB .. ": " .. cfg.DisplayAmount(choisi), "SmallStrong", w - pad, pad + MRP.S(26), MRP.Color.Primary, w * 0.45, TEXT_ALIGN_RIGHT)
			end
		end

		l.DoClick = function()
			MRP.Play("Click")
			if etat.selection[cargo_id] then
				etat.selection[cargo_id] = nil
				return
			end
			local max = cfg.GetAmount(data)
			MRP.Prompt(U.L("Select Amount", "Choisir la quantité"), ("Entre 1 et %s."):format(MRP.Number(max)), function(v)
				v = math.floor(tonumber(v) or 0)
				if v >= 1 and v <= max then etat.selection[cargo_id] = v end
			end, { numeric = true, min = 1, max = max, default = max })
		end

		liste:Add(l)
	end

	 
	local route = mesTransferts()
	if #route > 0 then
		section(liste, "En route")
		for _, t in ipairs(route) do
			local l = vgui.Create("DPanel")
			l:SetTall(MRP.S(48))
			l.Paint = function(s, w, h)
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Sunken)
				local pad = MRP.S(MRP.Space.SM)
				local a, b = zgo2.Marketplace.List[t.StartID], zgo2.Marketplace.List[t.DestinationID]
				U.Texte(((a and a.name) or "?") .. "  vers  " .. ((b and b.name) or "?"), "Body", pad, h / 2, MRP.Color.Text, w * 0.6, nil, TEXT_ALIGN_CENTER)
				U.Texte("Arrivée dans " .. U.Chrono((t.ArivalTime or 0) - CurTime()), "SmallStrong", w - pad, h / 2, MRP.Color.TextSoft, w * 0.38, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			liste:Add(l)
		end
	end
end

local liste_, journal_

local function construire()
	local f, body = U.Fenetre({ title = "Marchés à l'étranger", subtitle = "Où vendre, stocks, contrats et expéditions.", w = 1180, h = 760 })
	etat.fenetre = f

	if IsValid(etat.pnj) then
		local pnj = etat.pnj
		local barre = vgui.Create("Panel", body)
		barre:Dock(BOTTOM)
		barre:SetTall(MRP.S(42))
		barre:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		local b = U.Bouton(barre, U.L("Back", "Retour"), "ghost", "chevronleft", function() zgo2.NPC.Open(pnj) end)
		b:SetButtonSize("sm") b:Dock(LEFT) b:SizeToLabel(MRP.Space.SM)

		 
		 
		local cargaisons = zgo2.Cargo.GetAllowed(LocalPlayer())
		if cargaisons and table.Count(cargaisons) > 0 then
			local e = U.Bouton(barre, U.L("Request Pickup", "Demander un enlèvement"), "secondary", "pin", function()
				net.Start("zgo2.NPC.RequestDropZone")
				net.WriteEntity(pnj)
				net.SendToServer()
			end)
			e:SetButtonSize("sm") e:Dock(RIGHT) e:SizeToLabel(MRP.Space.SM)
			e:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
			e:MRPTooltip(U.L("Request Pickup Tooltip"))
		end

		local lim = vgui.Create("DPanel", barre)
		lim:Dock(FILL)
		lim.Paint = function(s, w, h)
			local n, max = zgo2.Marketplace.GetFlightCount(LocalPlayer()), zgo2.Marketplace.GetTransferLimit(LocalPlayer())
			U.Texte(("Expéditions en cours" .. MRP_GROWOP.NB .. ": %d sur %d"):format(n, max), "Small", w, h / 2, MRP.Color.TextMuted, w, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local onglets = vgui.Create("MRPTabs", body)
	onglets:Dock(TOP)
	onglets:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	onglets:AddTab("carte", "Carte", "pin")
	onglets:AddTab("liste", "Liste", "layers")
	onglets:AddTab("transactions", "Transactions", "clock")

	local page = vgui.Create("Panel", body)
	page:Dock(FILL)

	local function montrer(id)
		page:Clear()
		etat.onglet = id
		local function ouvrirMarche(marche)
			etat.marche = marche
			etat.selection = {}
			onglets:SetActiveTab("liste")
		end
		if id == "carte" then
			MRP_GROWOP.Carte.Construire(page, etat, ouvrirMarche)
		elseif id == "transactions" then
			journal_(page, ouvrirMarche)
		else
			liste_(page)
		end
	end
	onglets.OnTabChanged = function(_, id) montrer(id) end
	onglets:SetActiveTab(etat.onglet, true)
	montrer(onglets:GetActiveTab())

	return f
end

liste_ = function(body)
	local marcheChoisi = etat.marche
	if not marcheChoisi or not zgo2.Marketplace.List[marcheChoisi] then marcheChoisi = next(zgo2.Marketplace.List) end

	local gauche = vgui.Create("Panel", body)
	gauche:Dock(LEFT)
	gauche:SetWide(MRP.S(360))
	gauche:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local droite = vgui.Create("Panel", body)
	droite:Dock(FILL)

	local liste = U.Liste(gauche)
	for id, m in SortedPairsByMemberValue(zgo2.Marketplace.List, "name") do
		local l = vgui.Create("DButton")
		l:SetText("")
		l:SetTall(MRP.S(64))
		l.Paint = function(s, w, h)
			local choisi = etat.marche == id
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(0, 0, w, h, r, choisi and MRP.Color.PrimarySoft or (s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface))
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), choisi and MRP.Color.PrimaryEdge or MRP.Color.Border)
			local pad = MRP.S(MRP.Space.SM)
			U.Texte(m.name or "?", "BodyStrong", pad, pad, MRP.Color.Text, w * 0.6)
			local n = table.Count(m.Cargo or {})
			local c = table.Count(contrats(id))
			local infos = {}
			if n > 0 then infos[#infos + 1] = n .. MRP_GROWOP.NB .. "en stock" end
			if c > 0 then infos[#infos + 1] = c .. MRP_GROWOP.NB .. (c > 1 and "contrats" or "contrat") end
			U.Texte(#infos > 0 and table.concat(infos, " - ") or "Rien ici", "Small", pad, pad + MRP.S(24), MRP.Color.TextMuted, w * 0.6)
			if n > 0 then
				U.Texte(U.Argent(valeurStock(id)), "BodyStrong", w - pad, h / 2, MRP.Color.Text, w * 0.35, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
		l.DoClick = function()
			MRP.Play("Select")
			etat.marche = id
			etat.selection = {}
			detail(droite, id)
		end
		liste:Add(l)
	end

	if etat.marche ~= marcheChoisi then etat.selection = {} end
	etat.marche = marcheChoisi
	if marcheChoisi then detail(droite, marcheChoisi) end
end

 
local GENRES = {
	enlevement = { icon = "box", titre = function(e, v) return "Enlèvement arrivé à " .. v(e.marche, e.nomMarche) end },
	vente = { icon = "money", titre = function(e, v) return "Vente à " .. v(e.marche, e.nomMarche) end },
	expedition = { icon = "arrowright", titre = function(e, v)
		return "Expédition " .. v(e.marche, e.nomMarche) .. " vers " .. v(e.arrivee, e.nomArrivee) end, ville = "arrivee" },
	contrat_signe = { icon = "briefcase", titre = function(e, v) return "Contrat signé à " .. v(e.marche, e.nomMarche) end },
	contrat_livre = { icon = "check", titre = function(e, v) return "Contrat livré à " .. v(e.marche, e.nomMarche) end },
	contrat_manque = { icon = "warning", titre = function(e, v) return "Contrat manqué à " .. v(e.marche, e.nomMarche) end },
}

local function nomVille(id, repli)
	local m = id and zgo2.Marketplace.List[id]
	return (m and m.name) or repli or "?"
end

local function ilYa(quand)
	local d = os.time() - (quand or 0)
	if d < 60 then return "à l'instant" end
	if d < 3600 then return "il y a " .. math.floor(d / 60) .. MRP_GROWOP.NB .. "min" end
	if d < 86400 then return "il y a " .. math.floor(d / 3600) .. MRP_GROWOP.NB .. "h" end
	return os.date("%d/%m à %H:%M", quand)
end

journal_ = function(body, ouvrirMarche)
	if not journal.recu then demanderJournal() end

	local liste = U.Liste(body)

	if #journal.liste == 0 then
		if journal.recu then
			 
			local slot = liste:Add("MRPPlaceholder")
			slot:SetIcon("clock")
			slot:SetTitle("Aucune transaction")
			slot:SetText("Ventes, expéditions et contrats s'inscriront ici")
			return
		end

		local v = U.Carte(liste, function(s, w, h)
			U.Texte("Chargement…", "Body", w / 2, h / 2,
				MRP.Color.TextMuted, w, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end)
		v:SetTall(MRP.S(80))
		liste:Add(v)
		return
	end

	for _, e in ipairs(journal.liste) do
		local g = GENRES[e.genre]
		if not g then continue end

		local parts = {}
		for _, l in ipairs(e.lignes or {}) do parts[#parts + 1] = (l.nom or "?") .. " " .. (l.texte or "") end
		local contenu = table.concat(parts, " - ")
		if e.note and e.note ~= "" then contenu = contenu ~= "" and (contenu .. " - " .. e.note) or e.note end
		local ville = g.ville == "arrivee" and e.arrivee or e.marche

		local l = vgui.Create("DButton")
		l:SetText("")
		l:SetTall(MRP.S(72))
		l.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			local pad = MRP.S(MRP.Space.SM)
			local ic = MRP.S(24)
			MRP.Icon(g.icon, pad, h / 2 - ic / 2, ic, e.genre == "contrat_manque" and MRP.Color.Warning or MRP.Color.TextSoft)
			local x = pad * 2 + ic
			U.Texte(g.titre(e, nomVille), "BodyStrong", x, pad, MRP.Color.Text, w * 0.6)
			U.Texte(contenu, "Small", x, pad + MRP.S(26), MRP.Color.TextMuted, w * 0.62)
			local m = e.montant or 0
			if m ~= 0 then
				U.Texte((m > 0 and "+" or "-") .. U.Argent(math.abs(m)), "BodyStrong", w - pad, pad, m > 0 and MRP.Color.Success or MRP.Color.TextSoft, w * 0.3, TEXT_ALIGN_RIGHT)
			end
			U.Texte(ilYa(e.quand), "Small", w - pad, pad + MRP.S(26), MRP.Color.TextMuted, w * 0.3, TEXT_ALIGN_RIGHT)
		end
		l.DoClick = function()
			if not zgo2.Marketplace.List[ville] then return end
			MRP.Play("Select")
			ouvrirMarche(ville)
		end
		l:MRPTooltip("Ouvrir " .. nomVille(ville, e.nomMarche))
		liste:Add(l)
	end
end

 
 
ouvrir = function(auto, NPC)
	if NPC ~= nil then etat.pnj = NPC end
	if auto and zgo2.Marketplace.List[auto] then
		etat.marche = auto
		etat.onglet = "liste"
	end
	etat.selection = {}
	return construire()
end

 
local function rafraichir()
	if IsValid(etat.fenetre) then construire() end
end

function MRP_GROWOP.PoserMarche()
	zgo2.Marketplace.OpenMap = ouvrir

	hook.Add("zgo2.Marketplace.OnCargoUpdate", "MRP_GROWOP.Marche", function() rafraichir() end)
	hook.Add("zgo2.Marketplace.OnTransferCreated", "MRP_GROWOP.Marche", function() rafraichir() end)
	hook.Add("zgo2.Contracts.OnAdded", "MRP_GROWOP.Marche", function() rafraichir() end)
	hook.Add("zgo2.Contracts.OnRemoved", "MRP_GROWOP.Marche", function() rafraichir() end)

	net.Receive(NET_JOURNAL, function()
		local n = net.ReadUInt(16)
		local liste = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
		journal.liste, journal.recu = liste, true
		if etat.onglet == "transactions" then rafraichir() end
	end)

	return true
end

