-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_menus.lua


























MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI
local M = {}
MRP_GROWOP.Menus = M

 
 
 





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local function rangee(parent, icone, titre, texte, fn, desactive)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:Dock(TOP)
	b:SetTall(MRP.S(72))
	b:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	b:SetEnabled(not desactive)

	b.Paint = function(s, w, h)
		local r = MRP.S(MRP.Radius.LG)
		local survol = MRP.Motion(s, "survol", (s:IsHovered() and s:IsEnabled()) and 1 or 0, MRP.Speed.Fast)
		 
		local card = vif("CardBegin", s, w, h, { muted = not s:IsEnabled() })
		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, survol))
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		end

		local pad = MRP.S(MRP.Space.MD)
		local box = MRP.S(40)
		MRP.Draw.RoundedBox(pad, (h - box) / 2, box, box, MRP.S(MRP.Radius.MD), MRP.Color.PrimarySoft)
		local ic = MRP.S(20)
		MRP.Icon(icone, pad + (box - ic) / 2, (h - ic) / 2, ic, s:IsEnabled() and MRP.Color.Primary or MRP.Color.TextDisabled)

		local tx = pad + box + MRP.S(MRP.Space.SM)
		local tw = w - tx - pad - MRP.S(20)
		U.Texte(titre, "BodyStrong", tx, h / 2 - MRP.S(12), s:IsEnabled() and MRP.Color.Text or MRP.Color.TextDisabled, tw, nil, TEXT_ALIGN_CENTER)
		U.Texte(texte, "Small", tx, h / 2 + MRP.S(12), MRP.Color.TextMuted, tw, nil, TEXT_ALIGN_CENTER)
		MRP.Icon("chevronright", w - pad - MRP.S(16) + survol * MRP.S(4), (h - MRP.S(16)) / 2, MRP.S(16), MRP.Color.TextMuted)
		vif("CardEnd", s, card)
	end

	b.DoClick = function() MRP.Play("Click") if fn then fn() end end
	return b
end
M.Rangee = rangee

 
local function retour(body, fn)
	local barre = vgui.Create("Panel", body)
	barre:Dock(BOTTOM)
	barre:SetTall(MRP.S(42))
	barre:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	local b = U.Bouton(barre, U.L("Back", "Retour"), "ghost", "chevronleft", fn)
	b:SetButtonSize("sm")
	b:Dock(LEFT)
	b:SizeToLabel(MRP.Space.SM)
	return barre
end

 
 
 

 
 
 
function M.OuvrirPNJ(NPC)
	if not IsValid(NPC) then return end
	local ply = LocalPlayer()

	local rangs = {}
	local function ajouter(...) rangs[#rangs + 1] = { ... } end

	ajouter("bag", "Boutique", "Les bongs du revendeur.", function() zgo2.NPC.Bongs(NPC) end)

	if zgo2.NPC.IsCustomer(ply) then
		ajouter("money", U.L("Quick Sell", "Vente rapide"), U.L("Quick Sell Tooltip"), function() zgo2.NPC.QuickSell(NPC) end)
	end

	 
	local meth = zmlab2 and zmlab2.Player and zmlab2.Player.IsMethSeller and zmlab2.Player.IsMethSeller(ply)
	if meth or zgo2.Player.IsWeedGrower(ply) then
		ajouter("pin", "Vendre votre drogue", "Herbe ou meth : il vous indique un point de dépôt et paie à la livraison.", function()
			net.Start("mrp_growop.Meth.Livraison")
			net.WriteEntity(NPC)
			net.SendToServer()
			if IsValid(M.FenetrePNJ) then M.FenetrePNJ:Close() end
		end)
	end

	ajouter("box", U.L("Cargo Info"), U.L("Cargo Info Tooltip"), function() zgo2.NPC.CargoInfo(NPC) end)

	 
	ajouter("layers", U.L("Marketplace"), U.L("Marketplace Tooltip"), function() zgo2.Marketplace.OpenMap(nil, NPC) end)

	local f, body = U.Fenetre({
		title = (IsValid(NPC) and NPC.MRPTitre) or U.L("Weed Dealer", "Revendeur"),
		subtitle = "Ce qu'il vend, ce qu'il rachète, ce qui part à l'étranger.",
		w = 560, h = 180 + #rangs * 80,
	})
	M.FenetrePNJ = f

	for _, r in ipairs(rangs) do rangee(body, r[1], r[2], r[3], r[4]) end

	return f
end

function M.Bongs(NPC)
	local f, body = U.Fenetre({ title = "Boutique", subtitle = "Les bongs : choisissez, il vous le tend.", w = 900, h = 600 })

	retour(body, function() zgo2.NPC.Open(NPC) end)

	local fiche = U.Carte(body)
	fiche:Dock(RIGHT)
	fiche:SetWide(MRP.S(300))
	fiche:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)

	local liste = U.Liste(body)
	local grille = vgui.Create("MRPGrid")
	grille:SetMinColumn(170)
	grille:SetGap(MRP.Space.SM)
	liste:Add(grille)

	local choisi = 1

	local function remplir()
		fiche:Clear()
		local data = zgo2.config.Bongs[choisi]
		if not data then return end

		local pad = MRP.S(MRP.Space.MD)
		fiche:DockPadding(pad, pad, pad, pad)

		local permis = zgo2.NPC.CanBuyBong(LocalPlayer(), choisi) == true
		local b = U.Bouton(fiche, U.L("Purchase", "Acheter"), "primary", "check", function()
			if not zgo2.NPC.CanBuyBong(LocalPlayer(), choisi) then return end
			net.Start("zgo2.NPC.PurchaseBong")
			net.WriteUInt(choisi, 32)
			net.SendToServer()
		end)
		b:Dock(BOTTOM)
		b:SetEnabled(permis)

		local infos = vgui.Create("DPanel", fiche)
		infos:Dock(FILL)
		infos.Paint = function(s, w, h)
			U.Texte(data.name or "Bong", "Title", 0, 0, MRP.Color.Text, w)
			MRP.Draw.Text(U.Argent(data.price or 0), MRP.Font.Money, 0, MRP.S(30), MRP.Color.Text)
			U.Ligne(U.L("Capacity"), U.Grammes(data.capacity or 0), 0, MRP.S(80), w)
			if not permis then
				MRP.Icon("lock", 0, MRP.S(118), MRP.S(18), MRP.Color.Warning)
				U.Texte("Réservé à un autre métier.", "Small", MRP.S(26), MRP.S(118), MRP.Color.Warning, w - MRP.S(26))
			end
		end
	end

	for id, data in pairs(zgo2.config.Bongs or {}) do
		local type_ = zgo2.Bong.Types and zgo2.Bong.Types[data.type]
		local c = vgui.Create("DButton", grille)
		c:SetText("")
		c:SetTall(MRP.S(200))

		local apercu = U.Apercu(c, type_ and { class = "zgo2_bong", model = type_.wm, BongID = data.uniqueid } or nil)
		apercu:SetMouseInputEnabled(false)
		c.PerformLayout = function(s, w, h)
			local pad = MRP.S(MRP.Space.SM)
			apercu:SetPos(pad, pad)
			apercu:SetSize(w - pad * 2, h - pad * 2 - MRP.S(50))
		end
		c.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(choisi == id and MRP.Stroke.Thin or MRP.Stroke.Hair),
				choisi == id and MRP.Color.Primary or MRP.Color.Border)
			local pad = MRP.S(MRP.Space.SM)
			U.Texte(data.name or "Bong", "BodyStrong", pad, h - pad - MRP.S(44), MRP.Color.Text, w - pad * 2)
			U.Texte(U.Argent(data.price or 0), "SmallStrong", pad, h - pad - MRP.S(20), MRP.Color.TextSoft, w - pad * 2)
		end
		c.DoClick = function() MRP.Play("Click") choisi = id remplir() end
	end

	remplir()
	return f
end

 
 
function M.ValeurVenteRapide(NPC)
	local cfg = zgo2.config.NPC.QuickSell
	local ply = LocalPlayer()
	local ajoute, vendu = 0, {}
	 
	local function facteur(id, thc)
		return MRP_GROWOP.FacteurTHC and MRP_GROWOP.FacteurTHC(id, thc) or 1
	end

	for _, v in ipairs(ents.FindInSphere(NPC:GetPos(), 200)) do
		if ajoute >= cfg.Amount then break end
		if not IsValid(v) or (v:GetClass() ~= "zgo2_jar" and v:GetClass() ~= "zgo2_baggy") then continue end
		if zclib.Player.GetOwnerID(v) ~= ply:SteamID() then continue end
		local id = v:GetWeedID()
		if not id or id <= 0 then continue end
		local part = math.min(v:GetWeedAmount(), cfg.Amount - ajoute)
		if part <= 0 then continue end
		ajoute = ajoute + part
		vendu[id] = (vendu[id] or 0) + part * facteur(id, v:GetWeedTHC())
	end

	local sac = ply.zgo2_backpack
	if istable(sac) and ply:HasWeapon("zgo2_backpack") then
		for _, d in pairs(sac) do
			if ajoute >= cfg.Amount then break end
			if not istable(d) or (d.Class ~= "zgo2_jar" and d.Class ~= "zgo2_baggy") then continue end
			local dt = istable(d.DT) and d.DT or {}
			local id = tonumber(d.weed_id or dt.WeedID) or 0
			local am = math.floor(tonumber(d.weed_amount or dt.WeedAmount) or 0)
			if id <= 0 or am <= 0 or ajoute + am > cfg.Amount then continue end
			ajoute = ajoute + am
			vendu[id] = (vendu[id] or 0) + am * facteur(id, d.weed_thc or dt.WeedTHC)
		end
	end

	local valeur = 0
	local nuit = MRP_Nuit and MRP_Nuit.Taux and MRP_Nuit.Taux("herbe") or 1
	for id, am in pairs(vendu) do
		if zgo2.Plant.GetData(id) then
			valeur = valeur + ((zgo2.Plant.GetSellValue(id) * am) / 100) * cfg.Rate * nuit
		end
	end

	return valeur, ajoute
end

function M.QuickSell(NPC)
	local f, body = U.Fenetre({ title = U.L("Quick Sell", "Vente rapide"),
		subtitle = "Posez vos bocaux près de lui, ou gardez-les dans votre sac.", w = 560, h = 420 })

	retour(body, function() zgo2.NPC.Open(NPC) end)

	local cfg = zgo2.config.NPC.QuickSell

	local bouton = U.Bouton(body, U.L("Sell", "Vendre"), "primary", "money", function()
		if (NPC.NextQuickSell or 0) > CurTime() then
			return MRP.Notify(U.L("Quick Sell Cooldown"), "warning")
		end
		net.Start("zgo2.NPC.QuickSell")
		net.WriteEntity(NPC)
		net.SendToServer()
		f:Close()
	end)
	bouton:Dock(BOTTOM)

	local carte = U.Carte(body, function(s, w, h)
		if not IsValid(NPC) then return end
		local valeur, quantite = M.ValeurVenteRapide(NPC)
		local pad = MRP.S(MRP.Space.LG)

		U.Texte("Il vous en donnerait", "Small", pad, pad, MRP.Color.TextMuted, w - pad * 2)
		MRP.Draw.Text(U.Argent(valeur), MRP.Font.MoneyLarge, pad, pad + MRP.S(24), MRP.Color.Text)
		U.Texte(U.Grammes(quantite) .. " - " .. cfg.Rate .. MRP_GROWOP.NB .. "% du cours", "Body", pad, pad + MRP.S(80), MRP.Color.TextSoft, w - pad * 2)

		local reste = (NPC.NextQuickSell or 0) - CurTime()
		if reste > 0 then
			local y = h - pad - MRP.S(40)
			U.Texte("Il rachètera dans " .. U.Chrono(reste), "SmallStrong", pad, y, MRP.Color.Warning, w - pad * 2)
			U.Jauge(pad, y + MRP.S(26), w - pad * 2, MRP.S(6), 1 - reste / math.max(1, cfg.Cooldown), MRP.Color.Warning)
			if bouton:IsEnabled() then bouton:SetEnabled(false) end
		elseif not bouton:IsEnabled() then
			bouton:SetEnabled(true)
		end
	end)
	carte:Dock(FILL)
	carte:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))

	 
	 
	local function marquer()
		local sid = LocalPlayer():SteamID()
		local St = MRP.Sticker
		for _, v in ipairs(ents.FindInSphere(NPC:GetPos(), 200)) do
			if IsValid(v) and v:GetClass() == "zgo2_jar" and v:GetWeedID() > 0 and zclib.Player.GetOwnerID(v) == sid then
				local pos = v:GetPos() + Vector(0, 0, 14)
				local p = pos:ToScreen()
				 
				if p.visible and (not (MRP.World and MRP.World.Visible) or MRP.World.Visible(pos, v, v)) then
					local s = MRP.SH(26)
					if St then
						St.Icon("money", p.x, p.y, s, MRP.Color.Success)
					else
						MRP.Draw.Circle(p.x, p.y, s / 2, MRP.Color.OverlayBg)
						MRP.Icon("money", p.x - s * 0.3, p.y - s * 0.3, s * 0.6, MRP.Color.Success)
					end
				end
			end
		end
	end

	hook.Add("HUDPaint", "MRP_GROWOP.VenteRapide", function()
		if not IsValid(f) or not IsValid(NPC) then hook.Remove("HUDPaint", "MRP_GROWOP.VenteRapide") return end
		if MRP.Sticker and MRP.Draw.Screen then MRP.Draw.Screen(marquer) else marquer() end
	end)

	return f
end

function M.CargoInfo(NPC)
	local f, body = U.Fenetre({ title = U.L("Cargo Info"), subtitle = U.L("Cargo Info Tooltip"), w = 600, h = 560 })
	retour(body, function() zgo2.NPC.Open(NPC) end)

	local liste = U.Liste(body)
	local cargaisons = zgo2.Cargo.GetAllowed(LocalPlayer()) or {}

	if table.Count(cargaisons) == 0 then
		U.Vide(liste, "box", U.L("NoCargoToSell"), "Rien de ce que vous produisez ne part d'ici.")
		return f
	end

	for _, data in pairs(cargaisons) do
		local cfg = zgo2.Cargo.Get(data[1])
		if not cfg then continue end
		local ligne = U.Carte(liste)
		ligne:SetTall(MRP.S(64))
		liste:Add(ligne)

		local apercu = U.Apercu(ligne, cfg.GetThumbnailData and cfg.GetThumbnailData(data) or nil)
		apercu:Dock(LEFT)
		apercu:SetWide(MRP.S(56))
		apercu:DockMargin(MRP.S(4), MRP.S(4), MRP.S(MRP.Space.SM), MRP.S(4))

		local nom = cfg.GetName and cfg.GetName(data) or tostring(data[1])
		local texte = vgui.Create("DPanel", ligne)
		texte:Dock(FILL)
		texte.Paint = function(s, w, h) U.Texte(nom, "BodyStrong", 0, h / 2, MRP.Color.Text, w, nil, TEXT_ALIGN_CENTER) end
	end

	return f
end

 
local depot








local BALISE = "mrp_growop.depot"

local function poserBalise(d)
	if not (MRP_GPS and MRP_GPS.SetBalise) or not d then return end

	local z, e = d.zone, d.entry
	local base = e and e.BaseHeight or 0
	local centre = z.pos + Vector(z.size.x / 2, z.size.y / 2, base)
	local rayon = math.max(math.abs(z.size.x), math.abs(z.size.y)) / 2 + 48

	MRP_GPS.SetBalise(centre, d.meth and "Point de vente de drogue" or "Point d'enlèvement", BALISE,
		{ radius = rayon, life = math.max(10, d.fin - CurTime()) })
end

local function oterBalise()
	if MRP_GPS and MRP_GPS.ClearBalise then MRP_GPS.ClearBalise(BALISE) end
end

local function recevoirDepot()
	local NPC = net.ReadEntity()
	if not IsValid(NPC) then return end
	local ZoneID = net.ReadUInt(32) or 0
	local duree = net.ReadUInt(32)

	local entry = zclib.Zone.GetEntry("zgo2_drop_zone")
	if not entry then return end
	local zones = entry.GetData()
	local zone = zones and zones[ZoneID]
	if not zone then return end

	LocalPlayer():EmitSound("ambient/alarms/warningbell1.wav")
	depot = { zone = zone, entry = entry, fin = CurTime() + (duree or 0), total = zgo2.config.NPC.Export.Time or 120 }
	poserBalise(depot)

	if IsValid(M.FenetrePNJ) then M.FenetrePNJ:Close() end
	U.Fermer()
end

 
local function recevoirLivraison()
	local ZoneID = net.ReadUInt(16)
	local duree = net.ReadUInt(16)

	if ZoneID == 0 then
		if depot and depot.meth then depot = nil oterBalise() end
		return
	end

	local entry = zclib.Zone.GetEntry("zgo2_drop_zone")
	local zones = entry and entry.GetData()
	local zone = zones and zones[ZoneID]
	if not zone then return end

	LocalPlayer():EmitSound("ambient/alarms/warningbell1.wav")
	depot = { zone = zone, entry = entry, fin = CurTime() + duree, total = math.max(1, duree), meth = true }
	poserBalise(depot)
	if IsValid(M.FenetrePNJ) then M.FenetrePNJ:Close() end
end

 
 
 
local function carte(id, opts)
	local St = MRP.Sticker
	if St and St.Card then
		local w = MRP.SH(300)
		local x = math.floor((ScrW() - w) / 2)
		local y = math.floor(opts.y or (ScrH() * 0.80))
		if not opts.icon then opts.icon = "info" end
		if opts.frac and not opts.fracCol then opts.fracCol = opts.tone or MRP.Color.Primary end
		return St.Card(id, x, y, w, opts)
	end
	return U.CarteHUD(opts)
end

hook.Add("HUDPaint", "MRP_GROWOP.PointDeDepot", function()
	if not depot or not MRP or not MRP.Draw then return end
	local reste = depot.fin - CurTime()
	if reste <= 0 then depot = nil oterBalise() return end

	local z, e = depot.zone, depot.entry
	local base = e.BaseHeight or 200
	cam.Start3D()
		render.DrawWireframeBox(z.pos + Vector(0, 0, base), angle_zero, vector_origin,
			Vector(z.size.x, z.size.y, base + (e.ExtraHeight or 200)), MRP.Color.Primary, false)
	cam.End3D()

	if MRP.Overlay and MRP.Overlay.Active() then return end

	local centre = z.pos + z.size / 2
	local dist = math.Round(LocalPlayer():GetPos():Distance(centre) * 0.019)

	carte("mrp_growop.depot", {
		icon = "pin", tone = MRP.Color.Primary,
		title = (depot.meth and "Vente de drogue - " or "Enlèvement - ") .. U.Chrono(reste),
		sub = "À " .. MRP.Number(dist) .. MRP_GROWOP.NB .. "m. "
			.. (depot.meth and "Déposez-y votre herbe ou votre meth." or "Déposez-y la marchandise à exporter."),
		frac = reste / math.max(1, depot.total or 120),
		y = ScrH() * 0.06,
	})
end)

 
 
 

function M.Sachet(Jar)
	if not IsValid(Jar) then return end
	local max = math.max(0, math.min(Jar:GetWeedAmount(), zgo2.config.Baggy.Capacity))

	local f, body = U.Fenetre({ title = "Remplir un sachet",
		subtitle = zgo2.Plant.GetName(Jar:GetWeedID()) .. " - " .. U.Grammes(Jar:GetWeedAmount()) .. " dans le bocal",
		w = 520, h = 300 })

	if max < 1 then
		U.Vide(body, "box", "Bocal vide", "Il n'y a rien à mettre en sachet.")
		return f
	end

	local suite = U.Bouton(body, U.L("Chooseposition", "Choisir l'emplacement"), "primary", "pin", nil)
	suite:Dock(BOTTOM)

	local slider = vgui.Create("MRPSlider", body)
	slider:Dock(TOP)
	slider:SetTall(MRP.S(64))
	slider:SetLabel(U.L("Amount", "Quantité"))
	slider:SetMin(1)
	slider:SetMax(max)
	slider:SetDecimals(0)
	slider:SetSuffix(MRP_GROWOP.NB .. (zgo2.config.UoM or "g"))
	slider:SetValue(max)

	suite.DoClick = function()
		local quantite = math.Round(slider:GetValue() or 0)
		if quantite < 1 then return end
		f:Close()

		zgo2.Jar.ChooseSpawnPos(Jar, function(pos)
			zclib.PointerSystem.Stop()
			net.Start("zgo2.Jar.Split")
			net.WriteEntity(Jar)
			net.WriteUInt(quantite, 32)
			net.WriteVector(pos)
			net.SendToServer()
		end, function()
			zgo2.Jar.Split(Jar)
		end)
	end

	return f
end

 
function M.PosSachet(Jar, OnSelect, OnCancel)
	local ply = LocalPlayer()

	zclib.PointerSystem.Start(Jar, function()
		local D = zclib.PointerSystem.Data
		D.MainColor = zclib.colors["green01"]
		D.ActionName = "Poser le sachet"
		D.CancelName = U.L("Cancel", "Annuler")
		D.MRPTitre = "Où poser le sachet ?"
	end, function()
		local pos = zclib.PointerSystem.Data.Pos
		if not pos or not zclib.util.InDistance(pos, ply:GetPos(), 300) then return end
		pcall(OnSelect, pos)
	end, function()
		local D = zclib.PointerSystem.Data
		local ok = D.Pos and zclib.util.InDistance(D.Pos, ply:GetPos(), 300)
		D.MRPValide = ok and true or false
		D.MRPDetail = ok and nil or "Trop loin de vous"
		D.MainColor = ok and zclib.colors["green01"] or zclib.colors["red01"]
		if IsValid(D.PreviewModel) then
			D.PreviewModel:SetNoDraw(true)
			D.PreviewModel:SetColor(D.MainColor)
		end
	end, nil, function() pcall(OnCancel) end)
end

 
 
 

 
 
 
function M.CouleursLampe()
	local vues, liste = {}, {}
	local function ajouter(c, nom)
		if not c then return end
		local cle = c.r .. "," .. c.g .. "," .. c.b
		if vues[cle] then return end
		vues[cle] = true
		liste[#liste + 1] = { col = Color(c.r, c.g, c.b), nom = nom }
	end

	for _, p in pairs(zgo2.config.Plants or {}) do
		if p.grow and p.grow.pref_lightcolor_req and p.grow.pref_lightcolor_color then
			ajouter(p.grow.pref_lightcolor_color, p.name)
		end
	end

	return liste
end

function M.CouleurLampe(Lamp)
	if not IsValid(Lamp) then return end
	local f, body = U.Fenetre({ title = U.L("Light Color", "Couleur de la lumière"),
		subtitle = "Certaines variétés ne poussent que sous leur couleur.", w = 560, h = 420 })

	local liste = U.Liste(body)
	local grille = vgui.Create("MRPGrid")
	grille:SetMinColumn(150)
	grille:SetGap(MRP.Space.SM)
	liste:Add(grille)

	local couleurs = M.CouleursLampe()
	local actuelle = Lamp:GetLampColor()

	if #couleurs == 0 then
		U.Vide(liste, "palette", "Aucune couleur imposée", "Toutes les variétés poussent sous la lumière actuelle.")
		return f
	end

	for _, c in ipairs(couleurs) do
		local b = vgui.Create("DButton", grille)
		b:SetText("")
		b:SetTall(MRP.S(96))
		b.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			local choisie = actuelle and math.Round(actuelle.x) == c.col.r and math.Round(actuelle.y) == c.col.g and math.Round(actuelle.z) == c.col.b
			 
			local card = vif("CardBegin", s, w, h, { selected = choisie })
			if not card then
				MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(choisie and MRP.Stroke.Thin or MRP.Stroke.Hair), choisie and MRP.Color.Primary or MRP.Color.Border)
			end
			local d = MRP.S(36)
			MRP.Draw.Circle(w / 2, MRP.S(14) + d / 2, d / 2, c.col)
			U.Texte(c.nom or "", "Small", w / 2, h - MRP.S(26), MRP.Color.TextSoft, w - MRP.S(12), TEXT_ALIGN_CENTER)
			vif("CardEnd", s, card)
		end
		b.DoClick = function()
			MRP.Play("Select")
			net.Start("zgo2.Lamp.SelectColor")
			net.WriteEntity(Lamp)
			net.WriteUInt(c.col.r, 8)
			net.WriteUInt(c.col.g, 8)
			net.WriteUInt(c.col.b, 8)
			net.SendToServer()
			actuelle = Vector(c.col.r, c.col.g, c.col.b)
		end
	end

	return f
end

 
 
 

function M.Carnet()
	local f, body = U.Fenetre({ title = U.L("Logbook", "Carnet de comptes"), subtitle = "Ce que la culture vous a coûté, et rapporté.", w = 680, h = 720 })

	local barre = vgui.Create("Panel", body)
	barre:Dock(BOTTOM)
	barre:SetTall(MRP.S(42))
	barre:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local partager = U.Bouton(barre, U.L("Share", "Partager"), "secondary", "users", function() zgo2.Logbook.ShareList() end)
	partager:SetButtonSize("sm") partager:Dock(LEFT) partager:SizeToLabel(MRP.Space.SM)

	local effacer = U.Bouton(barre, "Effacer", "danger", "trash", function()
		MRP.Confirm("Effacer le carnet", "Toutes vos recettes et dépenses seront oubliées.", function()
			net.Start("zgo2.Logbook.Reset")
			net.SendToServer()
		end, { confirmLabel = "Effacer", variant = "danger" })
	end)
	effacer:SetButtonSize("sm") effacer:Dock(RIGHT) effacer:SizeToLabel(MRP.Space.SM)

	local recettes, depenses = 0, 0
	for _, d in pairs(zgo2.Logbook.List or {}) do
		if d.expense then depenses = depenses + (d.money or 0) else recettes = recettes + (d.money or 0) end
	end

	local bilan = U.Carte(body, function(s, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local net_ = recettes - depenses
		U.Texte("Bilan", "Small", pad, pad, MRP.Color.TextMuted)
		MRP.Draw.Text((net_ >= 0 and "+" or "-") .. U.Argent(math.abs(net_)), MRP.Font.MoneyMedium, pad, pad + MRP.S(22),
			net_ >= 0 and MRP.Color.Success or MRP.Color.Danger)
		U.Ligne(U.L("Earnings", "Recettes"), "+" .. U.Argent(recettes), w * 0.55, pad + MRP.S(6), w * 0.45 - pad, MRP.Color.Success)
		U.Ligne(U.L("Expenses", "Dépenses"), "-" .. U.Argent(depenses), w * 0.55, pad + MRP.S(36), w * 0.45 - pad, MRP.Color.Danger)
	end)
	bilan:Dock(TOP)
	bilan:SetTall(MRP.S(96))
	bilan:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local liste = U.Liste(body)
	if table.Count(zgo2.Logbook.List or {}) == 0 then
		U.Vide(liste, "calendar", "Rien d'inscrit", "Achats, ventes et exportations s'inscrivent ici.")
		return f
	end

	for _, d in pairs(zgo2.Logbook.List) do
		local cfg = zgo2.Cargo.Get(d.class)
		local qte = "x" .. MRP.Number(d.count or 0)
		if not d.expense and cfg and cfg.DisplayAmount then qte = cfg.DisplayAmount(d.count) end

		local l = vgui.Create("DPanel")
		l:SetTall(MRP.S(44))
		l.Paint = function(s, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Surface)
			local pad = MRP.S(MRP.Space.SM)
			U.Texte(d.name or "", "Body", pad, h / 2, MRP.Color.Text, w * 0.45, nil, TEXT_ALIGN_CENTER)
			U.Texte(qte, "Small", w * 0.62, h / 2, MRP.Color.TextMuted, w * 0.18, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			U.Texte((d.expense and "-" or "+") .. U.Argent(d.money or 0), "BodyStrong", w - pad, h / 2,
				d.expense and MRP.Color.Danger or MRP.Color.Success, w * 0.3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		liste:Add(l)
	end

	return f
end

function M.Partage()
	local f, body = U.Fenetre({ title = U.L("Share", "Partager"), subtitle = "Qui voit vos comptes dans son carnet.", w = 560, h = 620 })
	retour(body, function() zgo2.Logbook.Open() end)

	local liste = U.Liste(body)
	local n = 0

	for _, pl in ipairs(player.GetAll()) do
		if not IsValid(pl) or pl == LocalPlayer() then continue end
		n = n + 1
		local sid = pl:SteamID64()

		local b = vgui.Create("DButton")
		b:SetText("")
		b:SetTall(MRP.S(48))
		b.Paint = function(s, w, h)
			local acces = zgo2.Logbook.Share and zgo2.Logbook.Share[sid] == true
			 
			local card = vif("CardBegin", s, w, h, { radius = MRP.Radius.MD, spark = false })
			if not card then
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			end
			local pad = MRP.S(MRP.Space.SM)
			U.Texte(IsValid(pl) and pl:Nick() or "", "Body", pad, h / 2, MRP.Color.Text, w * 0.6, nil, TEXT_ALIGN_CENTER)
			local badge = acces and "Partagé" or "Non partagé"
			U.Texte(badge, "SmallStrong", w - pad, h / 2, acces and MRP.Color.Success or MRP.Color.TextMuted, w * 0.35, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			vif("CardEnd", s, card)
		end
		b.DoClick = function() MRP.Play("Click") if IsValid(pl) then zgo2.Logbook.RequestShare(pl) end end
		liste:Add(b)
	end

	if n == 0 then U.Vide(liste, "users", "Personne d'autre en ligne", "") end
	return f
end

 
 
 

function M.Hybrideur(Splicer)
	if not IsValid(Splicer) then return end
	local f, body = U.Fenetre({ title = U.L("Splicer", "Hybrideur"),
		subtitle = "Mêlez des branches séchées pour créer votre variété.", w = 980, h = 480 })

	local cout = zgo2.Splicer.GetCost(Splicer)

	local bas = vgui.Create("Panel", body)
	bas:Dock(BOTTOM)
	bas:SetTall(MRP.S(54))
	bas:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	local go = U.Bouton(bas, U.L("Splice", "Hybrider") .. " - " .. U.Argent(cout), "primary", "sparkle", function()
		if not zgo2.Splicer.CanUse(Splicer) then
			return MRP.Notify(U.L("ToomanyPlants") .. " " .. table.Count(zgo2.config.Plants) .. ". " .. U.L("Tryagainlater"), "warning")
		end
		if not zgo2.Splicer.HasEnoughSpliceData(Splicer, LocalPlayer()) then
			return MRP.Notify(U.L("SplicerNotEnoughData"), "warning")
		end
		if not zclib.Money.Has(LocalPlayer(), cout) then
			return MRP.Notify(U.L("NotEnoughMoney"), "danger")
		end

		MRP.Prompt(U.L("EnterPlantName", "Nom de la nouvelle variété"),
			"De 3 à 20 caractères : lettres, chiffres, espaces, tirets, apostrophes.", function(nom)
			nom = string.Trim(tostring(nom or ""))
			local n = utf8.len(nom) or 0
			if n < 3 then return MRP.Notify(U.L("NameToShort"), "warning") end
			if n > 20 then return MRP.Notify(U.L("NameToLong"), "warning") end

			net.Start("zgo2.Splicer.Start")
			net.WriteEntity(Splicer)
			net.WriteString(nom)
			net.SendToServer()
			f:Close()
		end, { placeholder = "Ex. Brume du Nord", confirmLabel = U.L("Splice", "Hybrider") })
	end)
	go:Dock(RIGHT)
	go:SizeToLabel(MRP.Space.MD)

	local grille = vgui.Create("MRPGrid", body)
	grille:Dock(FILL)
	grille:SetColumns(zgo2.Splicer.ItemLimit or 5)
	grille:SetGap(MRP.Space.SM)

	for i = 1, (zgo2.Splicer.ItemLimit or 5) do
		local id = Splicer.DataSets and Splicer.DataSets[i]
		local plante = id and zgo2.Plant.GetData(id)
		local permis, mauvaisMetier, mauvaisRang = zgo2.Splicer.CanSplice(Splicer, LocalPlayer(), i)

		local c = vgui.Create("DButton", grille)
		c:SetText("")
		c:SetTall(MRP.S(300))

		local apercu
		if plante then
			apercu = U.Apercu(c, { class = "zgo2_plant", model = "models/zerochain/props_growop2/zgo2_plant_root.mdl", PlantID = plante.uniqueid })
			apercu:SetMouseInputEnabled(false)
		end

		c.PerformLayout = function(s, w, h)
			if not apercu then return end
			local pad = MRP.S(MRP.Space.SM)
			apercu:SetPos(pad, pad)
			apercu:SetSize(w - pad * 2, h - pad * 2 - MRP.S(60))
		end

		c.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			local survol = plante and s:IsHovered()
			MRP.Draw.RoundedBox(0, 0, w, h, r, plante and (survol and MRP.Color.SurfaceHover or MRP.Color.Surface) or MRP.Color.Sunken)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			local pad = MRP.S(MRP.Space.SM)

			if not plante then
				local ic = MRP.S(28)
				MRP.Icon("plus", (w - ic) / 2, (h - ic) / 2 - MRP.S(10), ic, MRP.Color.TextDisabled)
				U.Texte("Emplacement libre", "Small", w / 2, h / 2 + MRP.S(18), MRP.Color.TextMuted, w - pad * 2, TEXT_ALIGN_CENTER)
				return
			end

			U.Texte(plante.name or "", "BodyStrong", pad, h - pad - MRP.S(48), MRP.Color.Text, w - pad * 2)
			local note = survol and "Retirer" or (not permis and (mauvaisMetier and U.L("WrongJob") or mauvaisRang and U.L("WrongRank")) or "Prête")
			U.Texte(note or "", "Small", pad, h - pad - MRP.S(22), survol and MRP.Color.Danger or (permis and MRP.Color.TextSoft or MRP.Color.Warning), w - pad * 2)
		end

		c.DoClick = function()
			if not plante then return end
			MRP.Play("Click")
			net.Start("zgo2.Splicer.Clear")
			net.WriteEntity(Splicer)
			net.WriteUInt(i, 8)
			net.SendToServer()
			timer.Simple(0.35, function() if IsValid(f) and IsValid(Splicer) then zgo2.Splicer.Open(Splicer) end end)
		end
	end

	return f
end

 
 
 

M.Graines = M.Graines or { liste = {}, biblio = nil }

local function recevoirGrainotheque()
	local G = M.Graines
	G.biblio = net.ReadEntity()
	G.liste = {}
	local n = net.ReadUInt(32)
	for _ = 1, n do
		G.liste[net.ReadUInt(32)] = { id = net.ReadString(), count = net.ReadUInt(32) }
	end
	zgo2.SeedLibary.Open()
end

function M.Grainotheque()
	local G = M.Graines
	local f, body = U.Fenetre({ title = U.L("SeedLibary", "Grainothèque"), subtitle = "Vos graines, rangées pour plus tard.", w = 1000, h = 640 })

	if zgo2.config.SeedLibary and zgo2.config.SeedLibary.InactivityReset then
		local barre = vgui.Create("Panel", body)
		barre:Dock(BOTTOM)
		barre:SetTall(MRP.S(42))
		barre:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		local b = U.Bouton(barre, "Garder mes hybrides en vie", "secondary", "refresh", function()
			net.Start("zgo2.SeedLibary.ResetInactivity")
			net.SendToServer()
		end)
		b:SetButtonSize("sm") b:Dock(RIGHT) b:SizeToLabel(MRP.Space.SM)
		b:MRPTooltip(U.L("seedlibary_reset_tooltip"))
	end

	local liste = U.Liste(body)
	local grille = vgui.Create("MRPGrid")
	grille:SetColumns(5)
	grille:SetGap(MRP.Space.SM)
	liste:Add(grille)

	for i = 1, 10 do
		local slot = G.liste[i]
		local plante = slot and zgo2.Plant.GetData(slot.id)

		local c = vgui.Create("DButton", grille)
		c:SetText("")
		c:SetTall(MRP.S(250))
		c:SetEnabled(plante ~= nil)

		local apercu
		if plante then
			apercu = U.Apercu(c, { class = "zgo2_seed", model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl", PlantID = slot.id })
			apercu:SetMouseInputEnabled(false)
		end
		c.PerformLayout = function(s, w, h)
			if not apercu then return end
			local pad = MRP.S(MRP.Space.SM)
			apercu:SetPos(pad, pad)
			apercu:SetSize(w - pad * 2, h - pad * 2 - MRP.S(74))
		end

		c.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			local pad = MRP.S(MRP.Space.SM)
			if not plante then
				 
				local t = MRP.S(38)
				MRP.Draw.Dashed(0, 0, w, h, r)
				MRP.Draw.IconTile("box", (w - t) / 2, h / 2 - t / 2 - MRP.S(10), t, true)
				U.Texte(MRP.Upper("Libre"), "Micro", w / 2, h / 2 + t / 2, MRP.Color.TextMuted, w - pad * 2, TEXT_ALIGN_CENTER)
				return
			end
			MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			local y = h - pad - MRP.S(70)
			U.Texte(plante.name or "", "BodyStrong", pad, y, MRP.Color.Text, w - pad * 2)
			U.Texte(MRP.Number(slot.count or 0) .. MRP_GROWOP.NB .. "graines", "Small", pad, y + MRP.S(24), MRP.Color.TextSoft, w - pad * 2)
			if plante.SplicedConfig then
				local reste = ((plante.Activity or 0) + zgo2.Plant.GetLifeTime(slot.id)) - os.time()
				U.Texte(plante.creator_name and (U.L("Created by") .. " " .. plante.creator_name) or "", "Small", pad, y + MRP.S(46),
					MRP.Color.TextMuted, w * 0.55)
				U.Texte(U.Duree(reste), "SmallStrong", w - pad, y + MRP.S(46), reste < 3600 and MRP.Color.Warning or MRP.Color.TextSoft, w * 0.4, TEXT_ALIGN_RIGHT)
			end
		end

		c.DoClick = function()
			if not plante then return end
			MRP.Play("Click")
			net.Start("zgo2.SeedLibary.Drop")
			net.WriteEntity(G.biblio)
			net.WriteUInt(i, 32)
			net.SendToServer()
			c:SetEnabled(false)
			timer.Simple(1.5, function() if IsValid(c) then c:SetEnabled(true) end end)
		end
	end

	return f
end

 
 
 

M.Sac = M.Sac or { ent = nil, fenetre = nil }

local function lireSac()
	M.Sac.ent = net.ReadEntity()
	local n = net.ReadUInt(16)
	local brut = util.Decompress(net.ReadData(n) or "")
	LocalPlayer().zgo2_backpack = (brut and util.JSONToTable(brut)) or {}
end

function M.OuvrirSac()
	local f, body = U.Fenetre({ title = U.L("Backpack", "Sac de transport"),
		subtitle = "Cliquez sur un objet pour le reposer devant vous.", w = 860, h = 600 })
	M.Sac.fenetre = f

	local liste = U.Liste(body)
	local grille = vgui.Create("MRPGrid")
	grille:SetMinColumn(120)
	grille:SetGap(MRP.Space.SM)
	liste:Add(grille)

	local contenu = LocalPlayer().zgo2_backpack or {}
	for i = 1, (zgo2.config.Backpack.SlotCount or 24) do
		local d = contenu[i]
		local c = vgui.Create("DButton", grille)
		c:SetText("")
		c:SetTall(MRP.S(140))
		c:SetEnabled(d ~= nil)

		local apercu
		if d then
			apercu = U.Apercu(c, { class = d.Class, model = d.Model, PlantID = d.weed_id, model_skin = d.Skin })
			apercu:SetMouseInputEnabled(false)
		end
		c.PerformLayout = function(s, w, h)
			if not apercu then return end
			local pad = MRP.S(MRP.Space.XS)
			apercu:SetPos(pad, pad)
			apercu:SetSize(w - pad * 2, h - pad * 2 - MRP.S(36))
		end
		c.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(0, 0, w, h, r, d and (s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface) or MRP.Color.Sunken)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			if not d then return end
			local pad = MRP.S(MRP.Space.XS)
			local nom = (d.weed_id and zgo2.Plant.GetName(d.weed_id)) or (scripted_ents.GetStored(d.Class or "") or { t = {} }).t.PrintName or d.Class
			U.Texte(nom, "SmallStrong", pad + MRP.S(4), h - pad - MRP.S(30), MRP.Color.Text, w - pad * 2 - MRP.S(8))
			if d.weed_amount then
				U.Texte(U.Grammes(d.weed_amount), "Small", pad + MRP.S(4), h - pad - MRP.S(12), MRP.Color.TextMuted, w - pad * 2, nil, TEXT_ALIGN_CENTER)
			end
		end
		c.DoClick = function()
			if not d then return end
			MRP.Play("Click")
			net.Start("zgo2.Backpack.Drop")
			net.WriteEntity(M.Sac.ent)
			net.WriteUInt(i, 32)
			net.SendToServer()
			c:SetEnabled(false)
			timer.Simple(1.5, function() if IsValid(c) then c:SetEnabled(true) end end)
		end
	end

	return f
end

 
 
 

local dialogues = {}

function dialogues.ConfirmationWindow(question, OnAccept, OnDecline)
	MRP.Confirm("Confirmer", tostring(question or ""), function() if OnAccept then pcall(OnAccept) end end,
		{ onCancel = function() if OnDecline then pcall(OnDecline) end end, confirmLabel = U.L("Yes", "Oui"), cancelLabel = U.L("No", "Non") })
end

function dialogues.AmountSelector(texte, max, OnConfirm, OnDecline, defaut, vide)
	max = math.floor(tonumber(max) or 0)
	MRP.Prompt(tostring(texte or U.L("Select Amount")), ("Entre %s et %s."):format(vide and 0 or 1, MRP.Number(max)), function(v)
		v = math.floor(tonumber(v) or 0)
		if v > max or (not vide and v <= 0) then return end
		pcall(OnConfirm, v)
	end, { numeric = true, min = vide and 0 or 1, max = max, default = defaut or max,
		onCancel = function() if OnDecline then pcall(OnDecline) end end })
end

function dialogues.TextInput(texte, OnConfirm, OnDecline, defaut)
	MRP.Prompt(tostring(texte or ""), nil, function(v) pcall(OnConfirm, v) end,
		{ default = defaut, onCancel = function() if OnDecline then pcall(OnDecline) end end })
end

function dialogues.Wait(titre, OnComplete)
	MRP.Notify(tostring(titre or U.L("Loading", "Chargement")), "info", 2)
	timer.Simple(1.25, function() pcall(OnComplete) end)
end

 
 
 

function MRP_GROWOP.PoserMenus()
	zgo2.NPC.Open = M.OuvrirPNJ
	zgo2.NPC.Bongs = M.Bongs
	zgo2.NPC.QuickSell = M.QuickSell
	zgo2.NPC.CargoInfo = M.CargoInfo
	zgo2.Jar.Split = M.Sachet
	zgo2.Jar.ChooseSpawnPos = M.PosSachet
	zgo2.Lamp.OpenColorSelector = M.CouleurLampe
	zgo2.Logbook.Open = M.Carnet
	zgo2.Logbook.ShareList = M.Partage
	zgo2.Splicer.Open = M.Hybrideur
	zgo2.SeedLibary.Open = M.Grainotheque
	zgo2.Backpack.Open = M.OuvrirSac

	for nom, fn in pairs(dialogues) do zgo2.vgui[nom] = fn end

	net.Receive("zgo2.NPC.RequestDropZone", recevoirDepot)
	net.Receive("mrp_growop.Meth.Livraison", recevoirLivraison)
	net.Receive("zgo2.SeedLibary.Open", recevoirGrainotheque)
	net.Receive("zgo2.SeedLibary.ResetInactivity", function()
		 
		 
		if U.Courante() then zgo2.SeedLibary.Open() end
	end)
	net.Receive("zgo2.Backpack.Open", function() lireSac() zgo2.Backpack.Open() end)
	net.Receive("zgo2.Backpack.Update", function()
		lireSac()
		if IsValid(M.Sac.fenetre) then zgo2.Backpack.Open() end
	end)
	net.Receive("zgo2.Backpack.ForceClose", function()
		if IsValid(M.Sac.fenetre) then M.Sac.fenetre:Close() end
	end)

	return true
end

 
 
if MRP_GROWOP.Pose and zgo2 and MRP_GROWOP.UI and MRP_GROWOP.UI.Pret and MRP_GROWOP.UI.Pret() then
	MRP_GROWOP.PoserMenus()
end

