-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu_pages.lua











local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local UI = Menu.UI

local function S(n) return MRP.S(n) end

 
local function scroller(body)
	local p = vgui.Create("MRPScrollPanel", body)
	p:Dock(FILL)
	p:SetItemSpacing(MRP.Space.MD)

	return p
end

 
local DESCRIPTIONS = {
	xgui = "Groupes, droits, bans et réglages d'ULX.",
	tickets = "Les tickets ouverts dans sReport.",
	sreport = "Historique et réglages de sReport.",
	logs = "Billy's Logs : tout ce qui s'est passé sur le serveur.",
	warns = "Les avertissements : derniers, à décider, recherche.",
	eprotect = "Anti-exploit : réseau et alertes.",
	gprotect = "Protection des props et tableau de bord.",
	stats = "Fréquentation, économie et performances.",
	config = "Les réglages de tous les addons ModernlyRP.",
	site = "Dossiers, contestations et notes de l'équipe, sur le site (overlay Steam).",
}

local function canConfig()
	local lp = LocalPlayer()

	 
	return MRP.OpenConfig ~= nil and MRP.HasAccess(lp, "mrp_settings")
end

local function openConfig()
	MRP.OpenConfig("mrp_admin")
end

 
 
 

local function confirmEndDuty()
	MRP.Confirm("Quitter ton poste ?", "Tu repasses sur ton personnage, sans les outils du poste.", function()
		if A.IsOnDuty(LocalPlayer()) then A.SendDuty(2) end
	end, { confirmLabel = "Quitter le poste", cancelLabel = "Rester en poste" })
end

 
 
 
function Menu.Actions(keys)
	local lp = LocalPlayer()
	local links = {}

	for _, l in ipairs(A.AvailableLinks and A.AvailableLinks() or {}) do links[l.id] = l end

	local out = {}

	for _, key in ipairs(keys or {}) do
		if key == "poste" then
			if A.IsStaff and A.IsStaff(lp) and A.SendDuty then
				local on = A.IsOnDuty(lp)

				out[#out + 1] = {
					label = on and "Quitter mon poste" or "Prendre mon poste",
					icon = on and "logout" or "shield",
					run = function()
						if A.IsOnDuty(LocalPlayer()) then confirmEndDuty() else A.SendDuty(1) end

						timer.Simple(0.8, function() if IsValid(Menu.Frame) then Menu.Go("accueil") end end)
					end,
				}
			end
		elseif key == "annonce" then
			if A.AskAnnonce and MRP.HasAccess(lp, "mrp_admin_annonce") then
				out[#out + 1] = { label = "Annonce", icon = "bell", run = A.AskAnnonce }
			end
		elseif key == "config" then
			if canConfig() then out[#out + 1] = { label = "mrp_config", icon = "settings", run = openConfig } end
		elseif links[key] and key ~= "sanctions" then
			local l = links[key]

			out[#out + 1] = { label = l.label, icon = l.icon, run = l.open }
		end
	end

	return out
end

 
 
 

Menu.Builders.accueil = function(body, ctx)
	local page = scroller(body)
	local lp = LocalPlayer()

	 
	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("home", "Bonjour " .. (lp:Nick() or ""),
		A.IsOnDuty and A.IsOnDuty(lp) and "Tu es en poste." or "Tu n'es pas en poste.",
		(Menu.Caps and Menu.Caps.rang) or nil, "neutral")

	local actions = Menu.Actions(Menu.Caps and Menu.Caps.actions)

	if #actions > 0 then
		local grid = UI.add(head:Body(), "MRPGrid")

		grid:SetMinColumn(200)
		grid:SetGap(MRP.Space.XS)

		for i, a in ipairs(actions) do
			local b = grid:Add("MRPButton")

			b:SetLabel(a.label)
			b:SetIcon(a.icon)
			b:SetVariant(i == 1 and "primary" or "secondary")
			b:SetFullWidth(true)
			b.DoClick = function()
				local ok, err = pcall(a.run)

				if not ok then ErrorNoHalt("[mrp_admin] action rapide : " .. tostring(err) .. "\n") end
			end
		end
	else
		UI.label(head:Body(), "Aucune action rapide pour ton grade (mrp_config > Administration > Modernly Menu).",
			"Small", MRP.Color.TextMuted)
	end

	 
	local holder = UI.add(page, "MRPColumn")

	holder:SetGap(MRP.Space.MD)

	UI.label(holder, "Lecture des chiffres…", "Small", MRP.Color.TextMuted)

	local last = 0

	local function load()
		last = RealTime()

		Menu.Request("accueil", nil, function(ok, res)
			if not IsValid(holder) then return end

			holder:Clear()

			if not ok then return UI.label(holder, tostring(res), "Small", MRP.Color.Warning) end

			if istable(res.tuiles) and #res.tuiles > 0 then
				Menu.Render.tuiles(holder, { tuiles = res.tuiles })
			end

			if istable(res.courbe) then
				Menu.Render.barres(holder, { titre = "Joueurs connectés sur 24 h (pic de chaque heure)", points = res.courbe })
			end

			holder:InvalidateLayout()
		end)
	end

	load()

	 
	ctx.refresh = function()
		local every = math.max(10, (Menu.Caps and Menu.Caps.rafraichir) or 3)

		if RealTime() - last >= every then load() end
	end
end

 
 
 

Menu.Builders.tickets = function(body, ctx)
	local page = scroller(body)

	 
	 
	 
	local T = MRP_SReport
	local integre = istable(T) and isfunction(T.ConstruireEnCours) and istable(sReport)
		and isfunction(sReport.HasPermission) and sReport.HasPermission(LocalPlayer(), "sReport_ActiveMenu") == true

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("bell", "Tickets", integre and "Les signalements et entretiens de sReport, pris et réglés d'ici"
		or "sReport les gère : ses fenêtres s'ouvrent d'ici, rien n'est refait")

	local links = {}

	for _, l in ipairs(A.AvailableLinks and A.AvailableLinks() or {}) do links[l.id] = l end

	local boutons = {}

	 
	if links.tickets and not integre then boutons[#boutons + 1] = links.tickets end
	if links.sreport then boutons[#boutons + 1] = { label = "Historique et statistiques", icon = "layers", open = links.sreport.open } end

	if #boutons > 0 then
		local row = UI.row(head:Body())

		for i, l in ipairs(boutons) do
			UI.button(row, l.label, l.icon, (i == 1 and not integre) and "primary" or "secondary", l.open)
		end
	elseif not integre then
		UI.label(head:Body(), "sReport ne t'ouvre aucune de ses fenêtres (ses droits, ou la prise de poste).",
			"Small", MRP.Color.TextMuted)
	end

	local holder = UI.add(page, "MRPColumn")

	holder:SetGap(MRP.Space.MD)

	if integre then
		local zone = UI.add(page, "MRPColumn")
		local ok, err = pcall(T.ConstruireEnCours, zone, true)

		if not ok then
			integre = false
			ErrorNoHalt("[mrp_admin] Tickets : vue de mrp_sreport : " .. tostring(err) .. "\n")
		end
	end

	local function load()
		Menu.Request("tickets", nil, function(ok, d)
			if not IsValid(holder) then return end

			holder:Clear()

			if not ok then return UI.label(holder, tostring(d), "Small", MRP.Color.Warning) end

			if d.absent then
				return UI.empty(holder, "bell", "sReport absent", "Les tickets reviendront ici dès que sReport sera chargé.")
			end

			local open = tonumber(d.ouverts) or 0

			Menu.Render.tuiles(holder, { tuiles = {
				{ label = "Tickets ouverts", valeur = tostring(open), ton = open > 0 and "warning" or nil, icone = "bell" },
				{ label = "Pris en charge", valeur = tostring(d.pris or 0), icone = "check" },
				{ label = "Entretiens en cours", valeur = tostring(d.entretiens or 0), icone = "message" },
			} })

			 
			if integre then return holder:InvalidateLayout() end

			if not d.voit then
				return UI.label(holder, "La liste des tickets suit les droits de sReport : elle s'affiche à qui les voit déjà (en poste).",
					"Small", MRP.Color.TextMuted)
			end

			local lignes = {}

			for _, t in ipairs(istable(d.liste) and d.liste or {}) do
				lignes[#lignes + 1] = {
					titre = ("#%d %s"):format(tonumber(t.id) or 0, t.raison ~= "" and t.raison or "sans motif"),
					sous = "par " .. tostring(t.par or "?") .. (t.contre and (", contre " .. t.contre) or ""),
					tag = t.pris and ("pris par " .. t.pris) or "libre",
					ton = t.pris and nil or "warning",
					icone = t.pris and "check" or "bell",
				}
			end

			Menu.Render.liste(holder, { icone = "bell", titre = "En cours", lignes = lignes, vide = "Aucun ticket ouvert." })

			holder:InvalidateLayout()
		end)
	end

	load()

	ctx.refresh = load
end

 
 
 

Menu.Builders.outils = function(body)
	local page = scroller(body)

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("menu", "Outils", "Les menus des addons du staff, chacun avec ses propres droits")

	local items = {}

	for _, l in ipairs(A.AvailableLinks and A.AvailableLinks() or {}) do
		 
		if l.id ~= "sanctions" and l.id ~= "tickets" then items[#items + 1] = { id = l.id, label = l.label, icon = l.icon, run = l.open } end
	end

	if canConfig() then
		items[#items + 1] = { id = "config", label = "mrp_config", icon = "settings", run = openConfig }
	end

	 
	local site = Menu.Site and Menu.Site("/equipe/")

	if site and Menu.Caps and Menu.Caps.droits and Menu.Caps.droits.mrp_admin_menu_dossier then
		items[#items + 1] = { id = "site", label = "Le site : page Équipe", icon = "external", run = function() gui.OpenURL(site) end }
	end

	if #items == 0 then
		return UI.empty(page, "menu", "Aucun outil", "Aucun menu d'addon n'est ouvert à ton grade.")
	end

	local grid = UI.add(page, "MRPGrid")

	grid:SetMinColumn(260)
	grid:SetGap(MRP.Space.SM)

	for _, it in ipairs(items) do
		local card = grid:Add("MRPCard")

		card:SetHeading(it.icon or "menu", it.label, DESCRIPTIONS[it.id])

		local row = card:Body():Add("MRPRow")

		row:SetAlign("right")

		UI.button(row, "Ouvrir", "external", "secondary", function()
			local ok, err = pcall(it.run)

			if not ok then ErrorNoHalt("[mrp_admin] outil " .. it.id .. " : " .. tostring(err) .. "\n") end
		end)
	end
end

