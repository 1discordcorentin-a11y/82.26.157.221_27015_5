-- oink.industries
-- lua source: addons/mrp_keypad/lua/mrp_keypad/cl_reglages.lua
















local K = MRP_Keypad

K.Donnees = K.Donnees or setmetatable({}, { __mode = "k" })

local function S(n) return MRP.S(n) end

local MODES = {
	{ id = 0, cle = "code", label = "Code", icon = "lock" },
	{ id = 1, cle = "fingerprint", label = "Empreinte", icon = "user" },
	{ id = 2, cle = "keycard", label = "Carte", icon = "license" },
}

 
 
 

function K.EnvoyerReglage(ent, cle)
	local data = K.Donnees[ent]
	if not IsValid(ent) or not data then return end

	local valeur = data[cle]

	net.Start("sK:Handeler")
		net.WriteUInt(3, 2)
		net.WriteEntity(ent)
		net.WriteString(cle)

		if isbool(valeur) then
			net.WriteUInt(3, 2)
			net.WriteBool(valeur)
		elseif isnumber(valeur) then
			net.WriteUInt(1, 2)
			net.WriteUInt(math.Clamp(math.floor(valeur), 0, 16383), 14)
		elseif istable(valeur) then
			net.WriteUInt(2, 2)
			net.WriteString(util.TableToJSON(valeur))
		else
			net.WriteUInt(0, 2)
		end
	net.SendToServer()
end

local function acheter(ent, cle)
	net.Start("sK:Handeler")
		net.WriteUInt(2, 2)
		net.WriteEntity(ent)
		net.WriteString(cle)
	net.SendToServer()
end

 
 
 

local function titre(page, texte)
	local t = page:Add("MRPSectionTitle")
	t:SetText(texte)
	return t
end

local function aide(page, texte)
	local l = page:Add("MRPLabel")
	l:SetRole("Caption")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(texte)
	return l
end

local function interrupteur(page, label, description, valeur, onChange)
	local t = page:Add("MRPToggle")
	t:SetLabel(label)
	if description then t:SetDescription(description) end
	t:SetChecked(valeur and true or false, true)
	t.OnChange = function(_, etat) onChange(etat) end
	return t
end

 
 
 

local function sectionMode(f, page, ent, data)
	titre(page, "Mode d'ouverture")

	local row = page:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	local desactives = sKeypad.config.DisabledModes or {}
	local boutons = {}

	local function rafraichir()
		for id, b in pairs(boutons) do
			b:SetVariant(data.mode == id and "primary" or "secondary")
		end
	end

	for _, m in ipairs(MODES) do
		if not desactives[m.cle] then
			local b = row:Add("MRPButton")
			b:SetLabel(m.label)
			b:SetIcon(m.icon)
			b:SizeToLabel()
			if b:GetTall() > row:GetTall() then row:SetTall(b:GetTall()) end

			b.DoClick = function()
				if data.mode == m.id then return end
				data.mode = m.id
				K.EnvoyerReglage(ent, "mode")
				rafraichir()
				if f.Reconstruire then f.Reconstruire() end
			end

			boutons[m.id] = b
		end
	end

	rafraichir()
end

local function sectionCode(page, ent, data)
	titre(page, "Code d'accès")

	local e = page:Add("MRPTextEntry")
	e:SetTall(S(46))
	e:SetIcon("key")
	e:SetPlaceholder("4 chiffres")
	e:SetNumeric(true)
	e:SetMaximumCharCount(4)
	e:SetSecret(true)
	e:SetValue(data.code and tostring(data.code) or "")

	local function valider()
		local texte = string.Trim(tostring(e:GetValue() or ""))
		if texte == "" then return end

		if not string.match(texte, "^%d%d?%d?%d?$") then
			MRP.Notify("Le code fait de 1 à 4 chiffres.", "warning")
			return
		end

		local code = tonumber(texte)
		if code == data.code then return end

		data.code = code
		K.EnvoyerReglage(ent, "code")
		MRP.Notify("Code enregistré.", "success")
	end

	e.OnEnter = valider
	e.OnLoseFocus = valider

	aide(page, "Tapé sur le pavé du clavier, puis OK. Les touches 0 à 9 du pavé numérique marchent aussi.")
end

local function sectionComportement(page, ent, data)
	titre(page, "Comportement")

	local delai = sKeypad.config.GrantedDelay or { min = 5, max = 15 }
	local s = page:Add("MRPSlider")
	s:SetLabel("Durée d'ouverture")
	s:SetMin(delai.min)
	s:SetMax(delai.max)
	s:SetDecimals(0)
	s:SetSuffix(" s")
	s:SetValue(math.Clamp(tonumber(data.timer) or delai.min, delai.min, delai.max), true)
	s.OnValueCommitted = function(_, v)
		data.timer = math.floor(v)
		K.EnvoyerReglage(ent, "timer")
	end

	interrupteur(page, "Porte effacée au repos", "La porte est ouverte par défaut ; un accès la referme.",
		data.inverse, function(v) data.inverse = v K.EnvoyerReglage(ent, "inverse") end)

	interrupteur(page, "Bascule", "Un accès ouvre, le suivant referme.",
		data.toggle, function(v) data.toggle = v K.EnvoyerReglage(ent, "toggle") end)

	interrupteur(page, "Les personnes autorisées peuvent régler", "Elles changent le code, la durée et la liste.",
		data.canauthedit, function(v) data.canauthedit = v K.EnvoyerReglage(ent, "canauthedit") end)
end

local function sectionAmeliorations(f, page, ent, data)
	if not DarkRP then return end

	local liste = {}
	for cle, def in pairs(sKeypad.config.Upgrades or {}) do
		if istable(def) and isnumber(def.price) and def.price > -1 then
			liste[#liste + 1] = { cle = cle, def = def }
		end
	end
	if #liste == 0 then return end

	table.sort(liste, function(a, b) return (a.def.sortOrder or 0) < (b.def.sortOrder or 0) end)

	titre(page, "Améliorations")

	local perma = ent:GetPersisted()
	local groupe = LocalPlayer():GetUserGroup()
	local installees = data.upgrades or {}

	for _, u in ipairs(liste) do
		local nom = K.Ameliorations[u.cle] or { nom = u.cle }
		local installee = installees[u.cle] == true
		local reserve = istable(u.def.groups) and not table.IsEmpty(u.def.groups) and not u.def.groups[groupe]

		 
		 
		 
		 
		local row = page:Add("Panel")
		row.Paint = nil

		local it = row:Add("MRPListItem")
		it:SetLabel(nom.nom)
		it:SetIcon(installee and "check" or "shield")

		if installee then
			it:SetMeta("Installée")
			it:SetMetaColor(MRP.Color.Success)
		elseif reserve then
			it:SetMeta("Rang requis")
		else
			it:SetMeta(perma and "Gratuit" or MRP.Money(u.def.price))
		end

		row:SetTall(it:GetTall())

		 
		 
		if perma or not installee then
			local b = row:Add("MRPButton")
			b:SetVariant("secondary")
			b:SetLabel(perma and (installee and "Désactiver" or "Activer") or "Acheter")
			b:SizeToLabel()
			if reserve then b:SetEnabled(false) end
			if b:GetTall() > row:GetTall() then row:SetTall(b:GetTall()) end
			b:Dock(RIGHT)
			b:DockMargin(S(MRP.Space.XS), 0, 0, 0)

			b.DoClick = function()
				if not perma and not (MRP.PeutPayer and MRP.PeutPayer(LocalPlayer(), u.def.price) or LocalPlayer():canAfford(u.def.price)) then
					MRP.Notify("Vous n'avez pas de quoi payer cette amélioration.", "danger")
					return
				end

				acheter(ent, u.cle)
			end
		end

		it:Dock(FILL)

		if nom.aide then aide(page, nom.aide) end
	end
end

local function sectionAutorisations(page, ent, data)
	data.authed = istable(data.authed) and data.authed or {}

	local function basculer(cle, v)
		data.authed[cle] = v or nil
		K.EnvoyerReglage(ent, "authed")
	end

	titre(page, "Joueurs autorisés")

	local n = 0
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) and not ply:IsBot() and (ply ~= LocalPlayer() or ent:GetPersisted()) then
			local sid = ply:SteamID()
			interrupteur(page, ply:Nick(), nil, data.authed[sid], function(v) basculer(sid, v) end)
			n = n + 1
		end
	end

	if n == 0 then
		local slot = page:Add("MRPPlaceholder")
		slot:SetIcon("users")
		slot:SetTitle("Personne en ligne")
		slot:SetText("Aucun autre joueur n'est connecté pour l'instant")
	end

	 
	if DarkRP and RPExtraTeams and MRP_Keypad.PeutMetiers(LocalPlayer()) then
		titre(page, "Métiers autorisés")
		aide(page, "Tous les joueurs de ce métier ouvrent le clavier, quel que soit leur grade.")

		for id in SortedPairs(RPExtraTeams) do
			local nom = team.GetName(id)
			if nom and nom ~= "" then
				interrupteur(page, nom, nil, data.authed[nom], function(v) basculer(nom, v) end)
			end
		end
	end

	local extras = {}
	if BlobsPartyConfig or party or sPartySystem then extras[#extras + 1] = { "party", "Membres de mon groupe" } end
	if VoidFactions then extras[#extras + 1] = { "faction", "Membres de ma faction" } end
	if FPP then extras[#extras + 1] = { "fppbuddy", "Mes amis (FPP)" } end

	if #extras > 0 then
		titre(page, "Groupes")
		for _, e in ipairs(extras) do
			interrupteur(page, e[2], nil, data.authed[e[1]], function(v) basculer(e[1], v) end)
		end
	end
end

 
 
 

function K.OuvrirReglages(ent)
	if not IsValid(ent) or ent:GetClass() ~= "s_keypad" then return end

	local data = K.Donnees[ent]
	if not data then return end

	if IsValid(K.Fenetre) then K.Fenetre:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Clavier")
	f:SetSubtitle(ent:GetPersisted() and "Clavier permanent" or "Réglages")
	f:SetResponsiveSize(0.3, 0.72, 480, 520, 620, 880)
	f:Open()

	K.Fenetre = f
	f.Clavier = ent

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)

	local page

	function f.Reconstruire()
		if IsValid(page) then page:Remove() end

		page = body:Add("MRPColumn")
		page:Dock(TOP)
		page:SetGap(MRP.Space.XS)

		sectionMode(f, page, ent, data)
		if data.mode == 0 then sectionCode(page, ent, data) end
		sectionComportement(page, ent, data)
		sectionAmeliorations(f, page, ent, data)
		sectionAutorisations(page, ent, data)

		timer.Simple(0, function()
			if IsValid(page) then page:InvalidateLayout(true) end
			if IsValid(body) then body:InvalidateLayout(true) end
		end)
	end

	f.Reconstruire()

	return f
end

 
 
 

function K.RecevoirClient()
	local action = net.ReadUInt(2)

	if action == 1 then
		local ent = net.ReadEntity()
		local len = net.ReadUInt(32)
		if not len or len <= 0 or len > 65000 then return end

		local brut = util.Decompress(net.ReadData(len))
		local data = brut and util.JSONToTable(brut)
		if not IsValid(ent) or not istable(data) then return end

		data.upgrades = istable(data.upgrades) and data.upgrades or {}
		data.authed = istable(data.authed) and data.authed or {}
		K.Donnees[ent] = data

		 
		local f = K.Fenetre
		if IsValid(f) and f.Clavier == ent and f.Reconstruire then f.Reconstruire() end
	elseif action == 2 then
		K.OuvrirReglages(net.ReadEntity())
	end
end

 
 
 

function K.PoserClient()
	sKeypad.DrawScreen = K.DrawScreen
	sKeypad.DrawKeypad = K.DrawKeypad

	local clavier = scripted_ents.GetStored("s_keypad")
	if clavier and clavier.t then clavier.t.Draw = K.DessinerClavier end

	for _, ent in ipairs(ents.FindByClass("s_keypad")) do ent.Draw = K.DessinerClavier end

	local cracker = scripted_ents.GetStored("s_deployable_cracker")
	if cracker and cracker.t then cracker.t.Draw = K.DessinerCracker end

	net.Receive("sK:Handeler", K.RecevoirClient)
end

function K.ClientEnPlace()
	local clavier = scripted_ents.GetStored("s_keypad")

	return sKeypad.DrawScreen == K.DrawScreen
		and clavier ~= nil and clavier.t.Draw == K.DessinerClavier
		and K.EstLaNotre(net.Receivers["sk:handeler"], K.RecevoirClient)
end

