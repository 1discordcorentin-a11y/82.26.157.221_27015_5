-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/cl_police.lua














local L = MRP_Legiste

L.AffairesData = L.AffairesData or nil
L.AffairesT = L.AffairesT or 0

local pageAccueil
local vuePoste = { detail = nil, page = 1 }

local function demander()
	if RealTime() - (L.AffairesT or 0) < 8 then return end
	L.AffairesT = RealTime()
	net.Start(L.Net.AffairesAsk)
	net.SendToServer()
end

local function quand(t) return os.date("%d/%m à %H:%M", t or 0) end

 
 
 

local function remplirAccueil(page)
	if not IsValid(page) then return end
	page:Clear()

	local list = L.AffairesData

	if not list then
		local p = page:Add("MRPPlaceholder")
		p:Dock(TOP)
		p:SetIcon("search")
		p:SetTitle("Chargement des affaires")
		p:SetText("Le fichier répond dans un instant")
		return
	end

	if #list == 0 then
		local p = page:Add("MRPPlaceholder")
		p:Dock(TOP)
		p:SetIcon("search")
		p:SetTitle("Aucune affaire")
		p:SetText("Les rapports du médecin légiste arrivent ici")
		return
	end

	for i = 1, math.min(#list, 12) do
		local a = list[i]
		local card = page:Add("MRPCard")
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		card:SetHeading("search", ("Affaire n°%d"):format(a.id or 0), ("%s, le %s"):format(a.lieu, quand(a.t)),
			a.concordance and "Concordance" or nil, a.concordance and "warning" or nil)

		local b = card:Body()
		local function ligne(icon, label, meta, col)
			local it = b:Add("MRPListItem")
			it:Dock(TOP)
			it:SetIcon(icon)
			it:SetLabel(label)
			if meta then it:SetMeta(meta) end
			if col then it:SetMetaColor(col) end
			return it
		end

		ligne("user", a.cause, a.mort and "Décédé" or "Blessé")
		if a.zones ~= "" then ligne("medkit", a.zones, "Zones") end

		for _, r in ipairs(a.resultats or {}) do
			if r.kind == "adn" then
				local it = ligne("search", ("Profil %s, %s"):format(r.code or "?", L.Minuscule(r.origine or "")),
					r.concordance and ("Concordance : " .. r.concordance) or r.traits,
					r.concordance and MRP.Color.Warning or nil)
				if r.concordance then it:SetTooltip(("%s. Au fichier depuis le %s."):format(r.traits or "", r.fiche or "?")) end
			else
				ligne(r.kind == "arme" and "ammo" or "box", r.texte or "?", r.kind == "arme" and "Arme" or "Objet")
			end
		end

		if (a.legiste or "") ~= "" then ligne("edit", "Rapport du docteur " .. a.legiste, nil) end
	end
end

 
 
 

local function posteListe(x, y, w, h)
	local S = MRP.Screen
	local Col = S.Col
	local list = L.AffairesData

	if not list then
		S.Text("CHARGEMENT DES AFFAIRES…", MRP.Font.MonoSmall, x, y + 14, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	if #list == 0 then
		S.Rect(x, y, w, 58, MRP.Radius.MD, Col("Sunken"))
		S.Icon("search", x + 14, y + 17, 24, Col("Muted"))
		S.Text("Aucune affaire", MRP.Font.BodyStrong, x + 50, y + 20, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text("Les rapports du médecin légiste arrivent ici", MRP.Font.Small, x + 50, y + 40, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local d = vuePoste.detail and list[vuePoste.detail]

	if d then
		if S.Button("leg.retour", x, y, 90, 26, "Retour", { variant = "ghost", icon = "chevronleft", font = MRP.Font.Small }) then
			vuePoste.detail = nil
		end
		S.Text(("AFFAIRE N°%d   %s"):format(d.id or 0, string.upper(quand(d.t))), MRP.Font.MonoSmall, x + 100, y + 13,
			Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local ly = y + 36
		local function l(texte, meta, col)
			if ly > y + h - 24 then return end
			S.Rect(x, ly, w, 26, MRP.Radius.SM, Col("Raise"))
			S.Text(S.Fit(texte, MRP.Font.Small, w - 200), MRP.Font.Small, x + 10, ly + 13, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if meta then S.Text(S.Fit(meta, MRP.Font.SmallStrong, 180), MRP.Font.SmallStrong, x + w - 10, ly + 13, col or Col("Soft"),
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
			ly = ly + 29
		end

		l(d.lieu, nil)
		l(d.cause, d.mort and "Décédé" or "Blessé")
		if d.zones ~= "" then l(d.zones, "Zones") end
		for _, r in ipairs(d.resultats or {}) do
			if r.kind == "adn" then
				l(("Profil %s, %s"):format(r.code or "?", L.Minuscule(r.origine or "")),
					r.concordance and r.concordance or r.traits, r.concordance and MRP.Color.Warning or nil)
			else
				l(r.texte or "?", r.kind == "arme" and "Arme" or "Objet")
			end
		end
		return
	end

	local par = math.max(1, math.floor(h / 38))
	local pages = math.ceil(#list / par)
	vuePoste.page = math.Clamp(vuePoste.page, 1, pages)

	local ly = y
	for i = (vuePoste.page - 1) * par + 1, math.min(#list, vuePoste.page * par) do
		local a = list[i]
		local label = ("N°%d   %s   %s"):format(a.id or 0, os.date("%d/%m", a.t or 0), a.lieu)
		if S.Button("leg.aff." .. i, x, ly, w, 34, S.Fit(label, MRP.Font.Small, w - 160), { variant = "ghost", font = MRP.Font.Small,
			icon = "search" }) then
			vuePoste.detail = i
		end
		if a.concordance then
			S.Text("CONCORDANCE", MRP.Font.MonoSmall, x + w - 12, ly + 17, MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		ly = ly + 38
	end

	if pages > 1 then
		if S.Arrow("leg.prev", x + w - 70, y + h - 28, 28, 28, "left", vuePoste.page <= 1) then vuePoste.page = vuePoste.page - 1 end
		if S.Arrow("leg.next", x + w - 32, y + h - 28, 28, 28, "right", vuePoste.page >= pages) then vuePoste.page = vuePoste.page + 1 end
	end
end

 
 
 

hook.Add("MRP_Police.PosteOnglets", "MRP_Legiste.Affaires", function(t, d)
	if ispanel(t) then
		 
		if istable(d) and d.agent and not d.cellules then t:AddTab("affaires", "Affaires", "search") end
	elseif istable(t) then
		t[#t + 1] = { "affaires", "Affaires", "search" }
	end
end)

hook.Add("MRP_Police.PostePage", "MRP_Legiste.Affaires", function(id, a, b, c, d, e)
	if id ~= "affaires" then return end

	demander()

	if ispanel(a) then
		pageAccueil = a
		remplirAccueil(a)
		return true
	end

	 
	posteListe(b, c, d, e)
	return true
end)

net.Receive(L.Net.Affaires, function()
	L.AffairesData = net.ReadTable() or {}
	if IsValid(pageAccueil) then remplirAccueil(pageAccueil) end
end)

