-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/cl_catalogue.lua


















local P = MRP_Peche
local SET = "mrp_peche.catalogue"

local function S(v) return MRP.S(v) end

 
 
 

local function recevoir(cat)
	if not (istable(cat) and istable(cat.ordre)) then return end
	P.CatalogueClient = cat
	P.AppliquerFiches(cat)
end

MRP.Sync.OnChange(SET, "mrp_peche", recevoir)
if MRP.Sync.Has(SET) then recevoir(MRP.Sync.Get(SET)) end

 
 
 

local attente, numero = {}, 0

local function demander(action, ecrire, rappel)
	numero = (numero % 65535) + 1
	local req = numero
	if rappel then
		attente[req] = rappel
		timer.Simple(6, function()
			local cb = attente[req]
			if cb then attente[req] = nil cb(false, "timeout") end
		end)
	end
	net.Start("mrp_peche.Catalogue")
		net.WriteUInt(req, 16)
		net.WriteUInt(action, 3)
		ecrire()
	net.SendToServer()
end

net.Receive("mrp_peche.CatalogueAck", function()
	local req = net.ReadUInt(16)
	local ok = net.ReadBool()
	local why = MRP.Net.ReadString(120)
	local t = MRP.Net.ReadTable(4096)
	local cb = attente[req]
	attente[req] = nil
	if cb then cb(ok, why ~= "" and why or nil, istable(t) and t.v or nil) end
end)

local function champ(id, cle, v, rappel)
	demander(1, function()
		MRP.Net.WriteString(id, 32)
		MRP.Net.WriteString(cle, 32)
		MRP.Net.WriteTable({ v = v })
	end, rappel)
end

local function refus(ok, why)
	if not ok then MRP.Notify(why == "timeout" and "Le serveur n'a pas répondu." or (why or "Refusé."), "warning") end
end

 
 
 

local MOTS = { "fish", "poisson", "peche", "shark", "requin", "sea", "marine", "ocean", "aqua", "tuna", "thon", "bass", "trout", "carp" }

local function candidats()
	if P.ModelesCandidats then return P.ModelesCandidats end
	local out, vu = {}, {}
	local function ajouter(p) if not vu[p] then vu[p] = true out[#out + 1] = p end end

	local function parcourir(dir, prof, garde)
		local fichiers, dossiers = file.Find(dir .. "*", "GAME")
		if garde then
			for _, f in ipairs(fichiers or {}) do
				local low = string.lower(f)
				if string.EndsWith(low, ".mdl") and not string.find(low, "canne", 1, true)
					and not string.find(low, "bouchon", 1, true) and not string.find(low, "glaciere", 1, true) then
					ajouter(dir .. f)
				end
			end
		end
		if prof <= 0 then return end
		for _, d in ipairs(dossiers or {}) do
			local low = string.lower(d)
			local g = garde
			if not g then
				for _, mot in ipairs(MOTS) do if string.find(low, mot, 1, true) then g = true break end end
			end
			parcourir(dir .. d .. "/", prof - 1, g)
		end
	end
	parcourir("models/", 4, false)
	 
	for _, e in ipairs(P.Especes) do if e.modele ~= "" then ajouter(e.modele) end end
	table.sort(out)
	P.ModelesCandidats = out
	return out
end

local function choisirModele(id)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Choisir un modèle")
	if f.SetSubtitle then f:SetSubtitle("Les modèles de poissons installés sur le serveur") end
	f:SetSize(S(760), S(720))
	f:Center()
	if f.Open then f:Open() else f:MakePopup() end
	local body = f.Body or f

	local recherche = vgui.Create("MRPTextEntry", body)
	recherche:Dock(TOP)
	recherche:DockMargin(0, 0, 0, S(10))
	if recherche.SetPlaceholder then recherche:SetPlaceholder("Rechercher (requin, shark, tuna...) ou coller un chemin .mdl") end

	local liste = vgui.Create("MRPScrollPanel", body)
	liste:Dock(FILL)

	local function remplir()
		liste:Clear()
		local q = string.Trim(string.lower(recherche:GetValue() or ""))
		local n = 0
		 
		if string.EndsWith(q, ".mdl") and util.IsValidModel(q) then
			local row = liste:Add("MRPListItem")
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(4))
			row:SetTall(S(40))
			row:SetLabel(q)
			row:SetMeta("chemin collé")
			row.DoClick = function() champ(id, "modele", q, refus) f:Close() end
		end
		for _, p in ipairs(candidats()) do
			if q == "" or string.find(string.lower(p), q, 1, true) then
				n = n + 1
				if n > 250 then break end
				local row = liste:Add("MRPListItem")
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, S(4))
				row:SetTall(S(40))
				row:SetLabel(p)
				row.DoClick = function()
					champ(id, "modele", p, refus)
					f:Close()
				end
			end
		end
	end
	recherche.OnValueChange = remplir
	recherche.OnChange = remplir
	remplir()
end

 
 
 

 
 
 
 
local function mesurer(e)
	local m = e and e.modele
	if not (isstring(m) and m ~= "" and util.IsValidModel(m)) then return nil end
	local ent = ClientsideModel(m, RENDERGROUP_OTHER)
	if not IsValid(ent) then return nil end
	local mins, maxs = ent:GetModelRenderBounds()
	ent:Remove()
	if not mins then return nil end
	return math.Round(maxs.x - mins.x, 1)
end

 
local function parts(e)
	local out = {}
	for _, eau in ipairs(P.Eaux) do
		local bateau = e.bateauSeul
		local w, tot = P.Poids(eau.id, false, bateau, 1, 0, 1)
		local x = w[e.id]
		if x and tot > 0 then out[#out + 1] = { nom = eau.nom, pct = x / tot * 100, bateau = bateau } end
	end
	return out
end

local function pct(v)
	if v >= 10 then return ("%d %%"):format(math.Round(v)) end
	if v >= 1 then return ("%.1f %%"):format(v) end
	return ("%.2f %%"):format(v)
end

 
 
 

local fen

local function etatEspece(e)
	if not util.IsValidModel(e.modele or "") then return "Modèle introuvable", MRP.Color.Danger end
	if not e.actif then return "Coupé", MRP.Color.TextMuted end
	return "Pêchable", MRP.Color.Success
end

function P.OuvrirCatalogue()
	if IsValid(fen) then fen:Remove() end
	if not P.CatalogueClient then
		MRP.Notify("Le catalogue n'est pas encore arrivé du serveur.", "warning")
		return
	end

	local f = vgui.Create("MRPFrame")
	fen = f
	f:SetTitle("Catalogue des poissons")
	if f.SetSubtitle then f:SetSubtitle("Chaque poisson, où il mord, et tout ce qui le règle") end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.82, 0.86, 1100, 700, 1700, 1000) else f:SetSize(1400, 900) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end
	f.OnRemove = function()
		MRP.Sync.StopListening(SET, "mrp_peche.fenetre")
	end

	local body = f.Body or f
	local gap = S(MRP.Space.MD)
	local choisi = P.CatalogueClient.ordre[1]

	 
	local gauche = vgui.Create("Panel", body)
	gauche:Dock(LEFT)
	gauche:DockMargin(0, 0, gap, 0)

	local ajouter = vgui.Create("MRPButton", gauche)
	ajouter:Dock(TOP)
	ajouter:DockMargin(0, 0, 0, S(10))
	ajouter:SetLabel("Ajouter un poisson")
	ajouter:SetIcon("plus")
	ajouter:SetVariant("primary")

	local outils = vgui.Create("Panel", gauche)
	outils:Dock(BOTTOM)
	outils:SetTall(S(42) * 2 + S(8))
	outils:DockMargin(0, S(10), 0, 0)

	local liste = vgui.Create("MRPScrollPanel", gauche)
	liste:Dock(FILL)

	local function bouton(parent, label, icone, variant)
		local b = vgui.Create("MRPButton", parent)
		b:SetButtonSize("sm")
		b:SetLabel(label)
		if icone then b:SetIcon(icone) end
		b:SetVariant(variant or "secondary")
		return b
	end
	local bDup = bouton(outils, "Dupliquer", "layers")
	local bCoupe = bouton(outils, "Couper", "lock")
	local bSuppr = bouton(outils, "Supprimer", "trash", "ghost")
	local bHaut = bouton(outils, "", "arrowup", "ghost")
	local bBas = bouton(outils, "", "arrowdown", "ghost")
	function outils:PerformLayout(w, h)
		local bh = S(42)
		local half = math.floor((w - S(8)) / 2)
		bDup:SetPos(0, 0) bDup:SetSize(half, bh)
		bCoupe:SetPos(half + S(8), 0) bCoupe:SetSize(w - half - S(8), bh)
		local q = math.floor((w - S(16)) / 4)
		bSuppr:SetPos(0, bh + S(8)) bSuppr:SetSize(q * 2, bh)
		bHaut:SetPos(q * 2 + S(8), bh + S(8)) bHaut:SetSize(q, bh)
		bBas:SetPos(q * 3 + S(16), bh + S(8)) bBas:SetSize(w - q * 3 - S(16), bh)
	end

	 
	local droite = vgui.Create("Panel", body)
	droite:Dock(FILL)

	function body:PerformLayout(w)
		gauche:SetWide(math.floor(w * 0.27))
	end

	local poignees = {}
	local construireFiche, construireListe

	 
	function construireListe()
		liste:Clear()
		for _, id in ipairs(P.CatalogueClient.ordre) do
			local e = P.EspeceById[id]
			if e then
				local row = liste:Add("MRPListItem")
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, S(6))
				row:SetLabel(e.nom)
				local txt, couleur = etatEspece(e)
				row:SetMeta(txt .. " - " .. (P.Raretes[e.rarete] or ""))
				row:SetMetaColor(couleur)
				row:SetSelected(id == choisi)
				row.DoClick = function()
					if choisi == id then return end
					choisi = id
					construireListe()
					construireFiche()
				end
			end
		end
		local e = P.EspeceById[choisi]
		bCoupe:SetLabel(e and e.actif and "Couper" or "Rendre pêchable")
		bCoupe:SetIcon(e and e.actif and "lock" or "unlock")
	end

	 
	function construireFiche()
		droite:Clear()
		poignees = {}
		local e = P.EspeceById[choisi]
		if not e then return end

		local defil = vgui.Create("MRPScrollPanel", droite)
		defil:Dock(FILL)

		 
		local haut = defil:Add("Panel")
		haut:Dock(TOP)
		haut:SetTall(S(300))
		haut:DockMargin(0, 0, 0, S(12))

		local vue = vgui.Create("DModelPanel", haut)
		vue:Dock(LEFT)
		vue:SetFOV(30)
		function haut:PerformLayout(w) vue:SetWide(math.floor(w * 0.42)) end
		function vue:Paint(w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)
			if not IsValid(self.Entity) then
				draw.SimpleText("Modèle introuvable", MRP.Font.Small, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return
			end
			DModelPanel.Paint(self, w, h)
		end
		function vue:LayoutEntity(ent)
			local x = P.EspeceById[choisi]
			 
			local a = Angle(0, (RealTime() * 24) % 360, 0)
			a:RotateAroundAxis(a:Forward(), x and x.roulis or 0)
			 
			if P.PoserModele then P.PoserModele(ent, vector_origin, a, 1) else ent:SetAngles(a) end
		end
		if util.IsValidModel(e.modele) then
			vue:SetModel(e.modele)
			local ent = vue.Entity
			if IsValid(ent) then
				if (e.skin or 0) > 0 then ent:SetSkin(e.skin) end
				local mins, maxs = ent:GetModelRenderBounds()
				local r = (maxs - mins):Length()
				vue:SetLookAt(vector_origin)
				vue:SetCamPos(Vector(r * 1.4, r * 0.6, r * 0.35))
			end
		end

		local info = vgui.Create("Panel", haut)
		info:Dock(FILL)
		info:DockMargin(S(14), 0, 0, 0)

		local resume = vgui.Create("Panel", info)
		resume:Dock(FILL)
		function resume:Paint(w, h)
			local x = P.EspeceById[choisi]
			if not x then return end
			local y = 0
			local function ligne(txt, col, font)
				draw.SimpleText(txt, font or MRP.Font.Small, 0, y, col or MRP.Color.Text)
				y = y + S(24)
			end

			local prix = P.PrixEspece(x)
			local petit = math.floor(prix * P.Num("taille_min_pct") / 100)
			local gros = math.floor(prix * P.Num("taille_max_pct") / 100)
			ligne(("%s - %d à %d cm - %s à %s kg"):format(P.Raretes[x.rarete] or "", x.taille[1], x.taille[2],
				string.Comma(x.poids[1]), string.Comma(x.poids[2])), MRP.Color.Text, MRP.Font.BodyStrong or MRP.Font.Small)
			ligne(("Vendu : %s $ le plus petit, %s $ en moyenne, %s $ le plus gros"):format(
				string.Comma(petit), string.Comma(prix), string.Comma(gros)), MRP.Color.TextMuted)
			y = y + S(8)

			if not x.actif then
				ligne("Coupé : il ne mord nulle part.", MRP.Color.Warning)
				return
			end
			local l = parts(x)
			if #l == 0 then
				ligne("Il ne mord dans aucune eau : donnez-lui une fréquence (« Où il mord »).", MRP.Color.Warning)
				return
			end
			ligne(x.bateauSeul and "Sur 100 touches, depuis un bateau (coin ordinaire, maïs, jour) :"
				or "Sur 100 touches (coin ordinaire, maïs, jour) :", MRP.Color.TextMuted)
			for _, p in ipairs(l) do ligne(("%s : %s"):format(p.nom, pct(p.pct))) end
		end

		local actions = vgui.Create("Panel", info)
		actions:Dock(BOTTOM)
		actions:SetTall(S(42))
		local bModele = bouton(actions, "Choisir le modèle", "search", "secondary")
		bModele:Dock(LEFT)
		bModele:SizeToLabel()
		bModele.DoClick = function() choisirModele(choisi) end
		local bMes = bouton(actions, "Mesurer la longueur", "gauge", "secondary")
		bMes:Dock(LEFT)
		bMes:DockMargin(S(8), 0, 0, 0)
		bMes:SizeToLabel()
		bMes.DoClick = function()
			local L = mesurer(P.EspeceById[choisi])
			if not L then return MRP.Notify("Modèle introuvable : rien à mesurer.", "warning") end
			champ(choisi, "longueur", L, refus)
			MRP.Notify(("Longueur du modèle : %s unités."):format(string.Comma(L)), "info")
		end

		 
		for _, sec in ipairs(P.SectionsPoisson) do
			local titre = defil:Add("Panel")
			titre:Dock(TOP)
			titre:SetTall(S(54))
			titre:DockMargin(0, S(12), 0, S(4))
			function titre:Paint(w, h)
				draw.SimpleText(sec.titre, MRP.Font.Title, 0, 0, MRP.Color.Text)
				draw.SimpleText(sec.aide, MRP.Font.Small, 0, S(30), MRP.Color.TextMuted)
			end

			for _, ch in ipairs(P.ChampsPoisson) do
				if ch.section == sec.id then
					local id = choisi
					local h = MRP.ConfigUI.Build(defil, ch, {
						get = function()
							local fi = P.CatalogueClient and P.CatalogueClient.fiches[id]
							return fi and fi[ch.key]
						end,
						push = function(v, onAck)
							champ(id, ch.key, v, function(ok, why, val) onAck(ok, why, val) end)
						end,
					})
					if h then
						if IsValid(h.card) then h.card:Dock(TOP) h.card:DockMargin(0, 0, 0, S(8)) end
						poignees[#poignees + 1] = h
					end
				end
			end
		end
	end

	 
	ajouter.DoClick = function()
		local choix = {}
		for _, t in ipairs(P.TypesPoisson) do choix[#choix + 1] = { label = t.nom, data = t.id } end
		MRP.Choose("Nouveau poisson : son type", choix, function(_, _, typeId)
			MRP.Prompt("Nouveau poisson", "Son nom (ce que lisent les joueurs)", function(nom)
				demander(2, function()
					MRP.Net.WriteString(typeId, 32)
					MRP.Net.WriteString(nom or "", 48)
				end, function(ok, why, id)
					if not ok then return refus(ok, why) end
					choisi = id
					MRP.Notify("Ajouté, coupé tant qu'il n'a pas son modèle.", "info")
				end)
			end, { placeholder = "Requin-marteau, espadon, sandre..." })
		end, { subtitle = "Le type pré-remplit les eaux, la taille, la force et le prix : on ne corrige que ce qui change." })
	end
	bDup.DoClick = function()
		demander(3, function() MRP.Net.WriteString(choisi, 32) end, function(ok, why, id)
			if not ok then return refus(ok, why) end
			choisi = id
		end)
	end
	bCoupe.DoClick = function()
		local e = P.EspeceById[choisi]
		if e then champ(choisi, "actif", not e.actif, refus) end
	end
	bSuppr.DoClick = function()
		local e = P.EspeceById[choisi]
		if not e then return end
		MRP.Confirm("Supprimer " .. e.nom, "Sa fiche part du catalogue : il ne mord plus et sort du carnet. Pour le retirer un temps seulement, préférez « Couper ».",
			function()
				local id = choisi
				demander(4, function() MRP.Net.WriteString(id, 32) end, function(ok, why)
					if not ok then return refus(ok, why) end
					choisi = P.CatalogueClient.ordre[1]
				end)
			end, { confirmLabel = "Supprimer", variant = "danger" })
	end
	bHaut.DoClick = function() demander(5, function() MRP.Net.WriteString(choisi, 32) net.WriteBool(false) end, refus) end
	bBas.DoClick = function() demander(5, function() MRP.Net.WriteString(choisi, 32) net.WriteBool(true) end, refus) end

	 
	 
	 
	local function vu() local e = P.EspeceById[choisi] return e and (e.modele .. "|" .. e.skin) end
	local modeleVu, ficheVue = vu(), choisi
	MRP.Sync.OnChange(SET, "mrp_peche.fenetre", function(cat)
		if not IsValid(f) then return end
		recevoir(cat)
		if not P.EspeceById[choisi] then choisi = P.CatalogueClient.ordre[1] end
		construireListe()
		if choisi ~= ficheVue or vu() ~= modeleVu then
			ficheVue, modeleVu = choisi, vu()
			construireFiche()
		else
			for _, h in ipairs(poignees) do if h.IsValid and h:IsValid() then h:Sync() end end
		end
	end)

	construireListe()
	construireFiche()
end

