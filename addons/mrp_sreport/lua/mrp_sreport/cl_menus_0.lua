-- oink.industries
-- lua source: addons/mrp_sreport/lua/mrp_sreport/cl_menus.lua

















local T = MRP_SReport

local function S(n) return MRP.S(n) end

local function jour(t) return os.date("%d/%m/%Y à %H:%M", tonumber(t) or 0) end
local function duree(a, b) return sReport.getDuration and sReport.getDuration(tonumber(a) or 0, tonumber(b) or 0) or "-" end
local function nomMotif(i)
	local r = sReport.reasonTypes or sReport.config.reasons or {}
	return r[tonumber(i) or 0] or "Autre"
end

local function vide(parent, titre, texte)
	local p = parent:Add("MRPPlaceholder")
	p:SetIcon("check")
	p:SetTitle(titre)
	p:SetText(texte)
	return p
end

local function bouton(row, texte, icone, variante, action)
	local b = row:Add("MRPButton")
	b:SetLabel(texte)
	if icone then b:SetIcon(icone) end
	b:SetVariant(variante or "secondary")
	b:SizeToLabel()
	b.DoClick = action
	return b
end

 
local function ligne(parent, titre, detail, meta, metaCol, icone)
	local item = parent:Add("MRPListItem")
	item:SetLabel(titre)
	item:SetIcon(icone or "clock")
	if meta then item:SetMeta(meta) end
	if metaCol then item:SetMetaColor(metaCol) end
	if detail and detail ~= "" then item:SetTooltip(detail) end
	return item
end

 
 
 

 
local vues = {}

local function chaqueVue(fn)
	for i = #vues, 1, -1 do
		local v = vues[i]

		if IsValid(v) then fn(v) else table.remove(vues, i) end
	end
end

local function demanderEntretiens()
	net.Start("sReport:AdminMenu")
	net.WriteUInt(2, 2)
	net.SendToServer()
end










local function envoyerTicket(id)
	net.Start("sReport:Networking")
	net.WriteUInt(1, 3)
	net.WriteUInt(id, 16)
	net.SendToServer()
end

local function envoyerEntretien(id)
	net.Start("sReport:Networking")
	net.WriteUInt(2, 3)
	net.WriteUInt(0, 2)
	net.WriteUInt(id, 16)
	net.SendToServer()
end

 
 
 
 
 
function T.ConstruireEnCours(parent, colonne)
	local racine = vgui.Create(colonne and "MRPColumn" or "Panel", parent)

	if colonne then
		racine:SetGap(MRP.Space.SM)
	else
		racine:Dock(FILL)
		racine.Paint = function() end
	end

	local onglets = vgui.Create("MRPTabs", racine)
	onglets:Dock(TOP)
	onglets:AddTab("signalements", "Signalements", "flag")
	onglets:AddTab("entretiens", "Entretiens", "users")

	local pages = {}
	for _, id in ipairs({ "signalements", "entretiens" }) do
		local p

		if colonne then
			p = vgui.Create("MRPColumn", racine)
			p:SetGap(MRP.Space.XS)
		else
			p = vgui.Create("MRPScrollPanel", racine)
			p:Dock(FILL)
			p:DockMargin(0, S(MRP.Space.SM), 0, 0)
			p:SetItemSpacing(MRP.Space.XS)
		end

		p:SetVisible(id == "signalements")
		pages[id] = p
	end

	local function relayout(p)
		if not colonne then return end

		p:InvalidateLayout()
		racine:InvalidateLayout()
	end

	onglets.OnTabChanged = function(_, id)
		for k, p in pairs(pages) do p:SetVisible(k == id) end
		relayout(pages[id])
		if id == "entretiens" then demanderEntretiens() end
	end

	racine.Signalements = function()
		local p = pages.signalements
		p:Clear()
		local n = 0
		local lp = LocalPlayer()
		local peutPrendre = sReport.HasPermission(lp, "sReport_Popup")
		local ids = {}

		for k, v in pairs(sReport.reports or {}) do
			if isnumber(k) and istable(v) and IsValid(v.reporter) then ids[#ids + 1] = k end
		end
		table.sort(ids)

		for _, k in ipairs(ids) do
			local v = sReport.reports[k]
			n = n + 1
			local par = IsValid(v.claimed) and v.claimed or nil
			local moi = par == lp
			local vise = IsValid(v.offender) and v.offender or nil
			 
			local parti = not vise and v.offender ~= nil and v.offender ~= ""
			local cible = vise or v.reporter

			local c = p:Add("MRPCard")
			c:SetHeading("flag", nomMotif(v.reason),
				MRP_SReport.Nom(v.reporter) .. (vise and (" signale " .. MRP_SReport.Nom(vise)) or (parti and ", joueur visé parti" or "")),
				moi and "Pris par toi" or (par and ("Pris par " .. MRP_SReport.Nom(par)) or "En attente"),
				par and "success" or "warning")

			if isstring(v.comment) and v.comment ~= "" then
				local l = c:Body():Add("MRPLabel")
				l:Dock(TOP)
				l:SetRole("Small")
				l:SetColor(MRP.Color.TextSoft)
				l:SetWrap(true)
				l:SetText(v.comment)
			end

			if peutPrendre and (moi or not par) then
				local row = c:Body():Add("MRPRow")
				row:Dock(TOP)
				row:SetGap(MRP.Space.XS)
				row:SetAlign("right")

				if not par then
					bouton(row, "Prendre en charge", "flag", "primary", function() envoyerTicket(k) end)
				else
					bouton(row, "Aller", nil, "secondary", function() if IsValid(cible) then sReport["goto"](cible) end end)
					bouton(row, "Amener", nil, "secondary", function() if IsValid(cible) then sReport.bring(cible) end end)
					bouton(row, sReport.IsSitActive and "Finir l'entretien" or "Entretien", "users", "secondary", function()
						envoyerEntretien(k)
					end)
					if vise then
						bouton(row, "Geler / dégeler", "lock", "secondary", function()
							if IsValid(vise) and sReport.toggleFreeze then sReport.toggleFreeze(vise) end
						end)
					end
					bouton(row, "Fermer le ticket", "check", "primary", function() envoyerTicket(k) end)
				end
			end
		end

		if n == 0 then vide(p, "Rien en attente", "Aucun signalement ouvert") end

		relayout(p)
	end

	racine.Entretiens = function()
		local p = pages.entretiens
		p:Clear()
		local liste = sReport.data and sReport.data.activeSits or {}
		local n = 0
		local lp = LocalPlayer()
		local peutRejoindre = sReport.HasPermission(lp, "sReport_ForceJoinSit") and sReport.HasPermission(lp, "sReport_Sit")

		for k, v in pairs(liste) do
			if istable(v) then
				n = n + 1
				local staff
				for _, sp in ipairs(v) do
					local ply = (slib.sid64ToPly and slib.sid64ToPly[sp.sid64]) or (sp.entIndex and Entity(sp.entIndex))
					if IsValid(ply) and sReport.hasSitPerms(ply, k) then staff = sp.nick break end
				end
				local noms = {}
				for _, sp in ipairs(v) do noms[#noms + 1] = sp.nick or "?" end

				local c = p:Add("MRPCard")
				c:SetHeading("users", staff and ("Entretien de " .. staff) or "Entretien sans staff",
					#v .. (#v > 1 and " participants" or " participant") .. ", depuis " .. duree(v.created, os.time()),
					sReport.IsSitActive == k and "Le tien" or nil, "brand")
				local l = c:Body():Add("MRPLabel")
				l:Dock(TOP)
				l:SetRole("Small")
				l:SetColor(MRP.Color.TextMuted)
				l:SetWrap(true)
				l:SetText(table.concat(noms, ", "))

				if peutRejoindre and sReport.IsSitActive ~= k then
					local row = c:Body():Add("MRPRow")
					row:Dock(TOP)
					row:SetGap(MRP.Space.XS)
					row:SetAlign("right")
					bouton(row, "Rejoindre", "users", "primary", function()
						net.Start("sReport:Networking")
						net.WriteUInt(6, 3)
						net.WriteUInt(k, 16)
						net.SendToServer()
					end)
				end
			end
		end

		if n == 0 then vide(p, "Aucun entretien", "Personne n'est en entretien") end

		relayout(p)
	end

	racine.Signalements()
	vide(pages.entretiens, "Chargement", "Lecture des entretiens en cours")
	demanderEntretiens()

	vues[#vues + 1] = racine

	return racine
end

local enCours

 
local function fenetreEnCours()
	if IsValid(enCours) then enCours:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("En cours")
	f:SetSubtitle("Signalements et entretiens ouverts sur le serveur")
	f:SetResponsiveSize(0.42, 0.62, 620, 460, 900, 760)
	enCours = f

	T.ConstruireEnCours(f.Body)
	f:Open()
end

 
function T.OuvrirEnCours()
	local Menu = MRP_Admin and MRP_Admin.Menu

	if Menu and isfunction(Menu.OpenPage) then return Menu.OpenPage("tickets", fenetreEnCours) end

	fenetreEnCours()
end

hook.Add("sR:ReportNetworked", "MRP_SReport.EnCours", function()
	chaqueVue(function(v) v.Signalements() end)
end)

hook.Add("sR:ChangedNWVar", "MRP_SReport.EnCours", function(_, var)
	if var == "sit" and #vues > 0 then
		timer.Create("MRP_SReport.EnCours", 0.5, 1, function()
			demanderEntretiens()
			 
			chaqueVue(function(v) v.Signalements() end)
		end)
	end
end)

 
 
 

local admin

local function etatMenu(ouvert)
	net.Start("sReport:AdminMenu")
	net.WriteUInt(0, 2)
	net.WriteBool(ouvert)
	net.SendToServer()
end

local function demanderPage(genre, page, recherche)
	net.Start("sReport:AdminMenu")
	net.WriteUInt(1, 2)
	net.WriteUInt(genre, 2)
	net.WriteUInt(math.max(1, page or 1), 16)
	net.WriteString(recherche or "")
	net.SendToServer()
end

local GENRES = { performance = 0, signalements = 1, entretiens = 2 }

 
local function pagePaginee(parent, genre, placeholder)
	local page = vgui.Create("Panel", parent)
	page:Dock(FILL)
	page:DockMargin(0, S(MRP.Space.SM), 0, 0)
	page.Paint = function() end
	page.num, page.max = 1, 1

	local recherche = vgui.Create("MRPTextEntry", page)
	recherche:Dock(TOP)
	recherche:SetTall(S(44))
	recherche:SetIcon("search")
	recherche:SetPlaceholder(placeholder)
	page.recherche = recherche

	local pied = vgui.Create("Panel", page)
	pied:Dock(BOTTOM)
	pied:SetTall(S(44))
	pied:DockMargin(0, S(MRP.Space.SM), 0, 0)
	pied.Paint = function(_, w, h)
		MRP.Draw.Text(("Page %d sur %d"):format(page.num, math.max(1, page.max)), MRP.Font.Small, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local prec = vgui.Create("MRPButton", pied)
	prec:Dock(LEFT)
	prec:SetVariant("ghost")
	prec:SetIcon("chevronleft")
	prec:SetLabel("Précédente")
	prec:SizeToLabel(MRP.Space.MD)
	prec.DoClick = function() if page.num > 1 then demanderPage(genre, page.num - 1, recherche:GetValue()) end end

	local suiv = vgui.Create("MRPButton", pied)
	suiv:Dock(RIGHT)
	suiv:SetVariant("ghost")
	suiv:SetLabel("Suivante")
	suiv:SetIcon("chevronright")
	suiv:SizeToLabel(MRP.Space.MD)
	suiv.DoClick = function() if page.num < page.max then demanderPage(genre, page.num + 1, recherche:GetValue()) end end

	local liste = vgui.Create("MRPScrollPanel", page)
	liste:Dock(FILL)
	liste:DockMargin(0, S(MRP.Space.SM), 0, 0)
	liste:SetItemSpacing(MRP.Space.XS)
	page.liste = liste

	recherche.OnChange = function()
		timer.Create("MRP_SReport.Recherche" .. genre, 0.35, 1, function()
			if IsValid(recherche) then demanderPage(genre, 1, recherche:GetValue()) end
		end)
	end

	page.Remplir = function(data)
		page.num, page.max = tonumber(data.cur_page) or 1, tonumber(data.total_pages) or 1
		liste:Clear()
	end

	return page
end

local function stat(parent, titre, fn)
	local c = parent:Add("MRPCard")
	c:SetVariant("elevated")
	c.Think = function(s)
		local v = tostring(fn())
		if v ~= s.vu then s.vu = v s:SetHeading("gauge", v, titre) end
	end
	c:Think()
	return c
end

function T.OuvrirAdministration()
	if IsValid(admin) then admin:Remove() end
	etatMenu(true)

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Signalements : administration")
	f:SetSubtitle("Statistiques, staff et historique")
	f:SetResponsiveSize(0.55, 0.72, 820, 560, 1180, 900)
	f.OnRemove = function() etatMenu(false) end
	admin = f
	sReport.AdminMenu = f

	local onglets = vgui.Create("MRPTabs", f.Body)
	onglets:Dock(TOP)
	onglets:AddTab("stats", "Statistiques", "gauge")
	onglets:AddTab("performance", "Staff", "shield")
	onglets:AddTab("signalements", "Signalements", "flag")
	onglets:AddTab("entretiens", "Entretiens", "users")
	onglets:SetMemory("mrp_sreport.admin")

	 
	local stats = vgui.Create("MRPScrollPanel", f.Body)
	stats:Dock(FILL)
	stats:DockMargin(0, S(MRP.Space.SM), 0, 0)
	stats:SetItemSpacing(MRP.Space.SM)

	local grille = stats:Add("MRPGrid")
	grille:Dock(TOP)
	grille:SetColumns(4)
	grille:SetGap(MRP.Space.SM)
	grille:SetRowHeight(76)
	local ad = function(k) return function() return (sReport.data.adminStats or {})[k] or 0 end end
	stat(grille, "Signalements", ad("reports"))
	stat(grille, "Signalements traités", ad("reportsCompleted"))
	stat(grille, "Entretiens", ad("sits"))
	stat(grille, "Entretiens terminés", ad("sitsCompleted"))

	local classement = stats:Add("MRPCard")
	classement:SetHeading("star", "Classement du staff", "Points gagnés en traitant signalements et entretiens", nil, nil)
	f.Classement = function()
		local b = classement:Body()
		b:Clear()
		local l = sReport.data.performanceLeaderboard or {}
		if #l == 0 then
			local v = b:Add("MRPLabel")
			v:Dock(TOP)
			v:SetRole("Small")
			v:SetColor(MRP.Color.TextMuted)
			v:SetText("Rien pour le moment.")
			return
		end
		for i, v in ipairs(l) do
			local nom = v.admin_nick or (slib.findName and slib.findName(v.sid64)) or v.sid64 or "?"
			local it = b:Add("MRPListItem")
			it:Dock(TOP)
			it:SetLabel(i .. ". " .. nom)
			it:SetIcon(i <= 3 and "star" or "user")
			it:SetMeta(("%s points, %s signalements, %s entretiens"):format(v.points or 0, v.reports or 0, v.sits or 0))
			if i == 1 then it:SetMetaColor(MRP.Color.Accent) end
		end
	end
	f.Classement()

	local pages = { stats = stats }
	pages.performance = pagePaginee(f.Body, GENRES.performance, "Chercher un membre du staff")
	pages.signalements = pagePaginee(f.Body, GENRES.signalements, "Chercher un joueur, un staff, un motif")
	pages.entretiens = pagePaginee(f.Body, GENRES.entretiens, "Chercher un participant")

	 
	 
	local demandees = {}
	local function montrer(id)
		for k, p in pairs(pages) do p:SetVisible(k == id) end
		if GENRES[id] and not demandees[id] then
			demandees[id] = true
			demanderPage(GENRES[id], 1, "")
		end
	end
	onglets.OnTabChanged = function(_, id) montrer(id) end

	 
	f.Performance = function(data)
		local p = pages.performance
		p.Remplir(data)
		for _, v in ipairs(data) do
			local r, s = v.report_count or 0, v.sits_count or 0
			local it = ligne(p.liste, v.nick or "?", nil, ("%s points"):format(v.points or 0), nil, "shield")
			it.DoClick = function()
				MRP.Menu({
					{ label = ("%d signalements, %d traités"):format(r, v.report_finished_count or 0), icon = "flag", onClick = function() end },
					{ label = ("%d entretiens, %d terminés"):format(s, v.sits_finished_count or 0), icon = "users", onClick = function() end },
					{ label = ("%d satisfaits, %d pas satisfaits"):format(v.report_thumbsup or 0, v.report_thumbsdown or 0), icon = "like", onClick = function() end },
					{ label = "Copier le nom", icon = "edit", onClick = function() SetClipboardText(v.nick or "") end },
					{ label = "Copier le SteamID64", icon = "edit", onClick = function() SetClipboardText(v.sid64 or "") end },
				})
			end
		end
		if #data == 0 then vide(p.liste, "Rien trouvé", "Aucun membre du staff pour cette recherche") end
	end

	local NOTES = { [-1] = { "Pas satisfait", MRP.Color.Danger }, [1] = { "Satisfait", MRP.Color.Success } }

	f.Signalements = function(data)
		local p = pages.signalements
		p.Remplir(data)
		for _, v in ipairs(data) do
			local cree, pris, fini = tonumber(v.created) or 0, tonumber(v.claimed) or 0, tonumber(v.finished) or 0
			local sansStaff = not v.admin_sid64 or v.admin_sid64 == "NULL"
			local note = NOTES[tonumber(v.rating) or 0]
			local titre = ("%s, %s"):format(v.reporter_nick or "?", nomMotif(v.reason))
			local meta = note and note[1] or (sansStaff and "Sans staff" or (v.admin_nick or ""))
			local it = ligne(p.liste, titre, v.comment, meta, note and note[2] or nil, "flag")
			it.DoClick = function()
				local attente = (pris == 0 and (fini > 0 or fini == -1)) and "-" or duree(cree, pris == 0 and os.time() or pris)
				local traitement = (pris == 0 or fini == -1) and "-" or duree(pris > 0 and pris or cree, fini)
				MRP.Confirm(titre, ("Ouvert le %s. Staff : %s. Attente : %s, traitement : %s.\n\n%s"):format(
					jour(cree), sansStaff and "aucun" or (v.admin_nick or "?"), attente, traitement,
					(isstring(v.comment) and v.comment ~= "") and v.comment or "Sans commentaire."),
					function() SetClipboardText(v.comment or "") end, { confirmLabel = "Copier le commentaire", cancelLabel = "Fermer" })
			end
		end
		if #data == 0 then vide(p.liste, "Rien trouvé", "Aucun signalement pour cette recherche") end
	end

	f.Entretiens = function(data)
		local p = pages.entretiens
		p.Remplir(data)
		for _, v in ipairs(data) do
			local part = util.JSONToTable(v.participants or "") or {}
			local noms = {}
			for _, x in ipairs(part) do noms[#noms + 1] = x[1] end
			local fini = tonumber(v.finished) or 0
			local it = ligne(p.liste, ("Entretien de %s"):format(part[1] and part[1][1] or "?"), table.concat(noms, ", "),
				jour(v.created) .. ", " .. (fini == -1 and "interrompu" or duree(v.created, fini)), nil, "users")
			it.DoClick = function()
				local items = {}
				for _, x in ipairs(part) do
					items[#items + 1] = { label = "Copier " .. tostring(x[1]), icon = "edit", onClick = function() SetClipboardText(tostring(x[1])) end }
					if x[2] then
						items[#items + 1] = { label = "Copier le SteamID64 de " .. tostring(x[1]), icon = "edit", onClick = function() SetClipboardText(tostring(x[2])) end }
					end
				end
				MRP.Menu(items)
			end
		end
		if #data == 0 then vide(p.liste, "Rien trouvé", "Aucun entretien pour cette recherche") end
	end

	montrer(onglets:GetActiveTab() or "stats")

	f:Open()
end

hook.Add("sR:NetworkedAdminMenu", "MRP_SReport.Administration", function(genre)
	local data = sReport.data[genre]

	if genre == "activeSits" then chaqueVue(function(v) v.Entretiens() end) end
	if not IsValid(admin) then return end

	if genre == "performanceLeaderboard" then admin.Classement()
	elseif genre == "performanceRequest" and istable(data) then admin.Performance(data)
	elseif genre == "reportsRequest" and istable(data) then admin.Signalements(data)
	elseif genre == "sitsRequest" and istable(data) then admin.Entretiens(data)
	elseif genre == "refreshReports" then demanderPage(GENRES.signalements, 1, "")
	elseif genre == "refreshSits" then demanderPage(GENRES.entretiens, 1, "")
	elseif genre == "refreshPerformance" then demanderPage(GENRES.performance, 1, "") end
end)

 
 
 

function T.PoserMenus()
	sReport.openActiveMenu = T.OuvrirEnCours
	sReport.openAdminMenu = T.OuvrirAdministration

	 
	 
	hook.Remove("sR:NetworkedAdminMenu", "sR:PopulateScore")
	hook.Remove("sR:NetworkedAdminMenu", "sR:UpdateSits")
	hook.Remove("sR:ChangedNWVar", "sR:UpdateSits")
	hook.Remove("sR:ReportNetworked", "sR:UpdateReports")
end

