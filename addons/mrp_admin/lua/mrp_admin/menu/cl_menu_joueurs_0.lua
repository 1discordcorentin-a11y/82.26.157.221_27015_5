-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu_joueurs.lua













local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local UI = Menu.UI

local function S(n) return MRP.S(n) end
local function noop() end

local function fold(s) return MRP.Fold(tostring(s or "")) end

 
 
 

 
local function fact(parent, label, value, tone)
	local p = parent:Add("Panel")

	 
	p:SetTall(S(40))
	p.Paint = function(_, w, h)
		local inner = w - S(MRP.Space.SM) * 2

		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Sunken)
		MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Micro, inner), MRP.Font.Micro, S(MRP.Space.SM), S(3), MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.Text(MRP.Truncate(tostring(value or "-"), MRP.Font.SmallStrong, inner), MRP.Font.SmallStrong,
			S(MRP.Space.SM), h - S(3), UI.TONES[tone or ""] or MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return p
end

local function badge(row, text, variant, icon)
	local b = row:Add("MRPBadge")

	if icon then b:SetIcon(icon) end
	b:SetVariant(variant or "neutral")
	b:SetLabel(text)

	return b
end

 
local function duree(secs)
	secs = tonumber(secs)

	if not secs or secs <= 0 then return "inconnu" end

	return MRP.FormatDuration and MRP.FormatDuration(secs) or (math.floor(secs / 3600) .. " h")
end

local function argent(n)
	n = tonumber(n) or 0

	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or ("$" .. (MRP.Number and MRP.Number(n) or tostring(n)))
end

local function finDuBan(ban)
	if not ban then return nil end

	local fin = tonumber(ban.fin) or 0

	if fin <= 0 then return "définitivement" end

	return "jusqu'au " .. Menu.Date(fin)
end

 
local function sigHead(d)
	return table.concat({
		tostring(d.enligne), tostring(d.uid), tostring(d.nom), tostring(d.rp), tostring(d.rang),
		tostring(d.poste), tostring(d.afk), table.concat(d.etat or {}, ","), tostring(d.metier),
		tostring(d.pv), tostring(d.armure), tostring(d.avert), tostring(d.ban and d.ban.fin), tostring(d.viser),
		tostring(d.liquide), d.banque and (tostring(d.banque.compte) .. ":" .. tostring(d.banque.livret)) or "-",
	}, "|")
end

local function sigTab(d)
	local parts = { tostring(d.enligne), tostring(d.viser), tostring(d.avert), tostring(d.ban and d.ban.fin) }

	for _, g in ipairs(d.gestes or {}) do parts[#parts + 1] = g.id .. "=" .. tostring(g.actif) end
	for _, o in ipairs(d.onglets or {}) do parts[#parts + 1] = o.id end

	return table.concat(parts, "|")
end

 
 
 

Menu.Builders.joueurs = function(body, ctx)
	local caps = Menu.Caps or {}
	local absents = caps.droits and caps.droits.mrp_admin_menu_absents == true

	local root = vgui.Create("Panel", body)
	root:Dock(FILL)
	root.Paint = noop

	local st = {
		online = {},      
		avert = {},       
		results = nil,    
		searching = nil,  
		selected = nil,   
		fiche = nil,
		req = 0,
	}

	 
	local left = vgui.Create("Panel", root)
	left:Dock(LEFT)
	left:SetWide(S(330))
	left.Paint = noop

	local filter = vgui.Create("MRPTextEntry", left)
	filter:Dock(TOP)
	filter:SetIcon("filter")
	filter:SetPlaceholder(absents and "Filtrer, ou chercher un absent" or "Filtrer les joueurs en ligne")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XS)

	 
	local right = vgui.Create("Panel", root)
	right:Dock(FILL)
	right:DockMargin(S(MRP.Space.LG), 0, 0, 0)
	right.Paint = noop

	local function isSelected(uid, sid)
		local s = st.selected

		if not s then return false end
		if s.uid and uid and s.uid == uid then return true end

		return s.sid ~= nil and sid ~= nil and s.sid == sid
	end

	local openFiche  

	local function header(text)
		local l = list:Add("MRPLabel")

		l:SetRole("Label")
		l:SetColor(MRP.Color.TextMuted)
		l:SetText(text)
		l:SetTall(S(26))

		return l
	end

	local function fillList()
		if not IsValid(list) then return end

		local scroll = list:GetVBar() and list:GetVBar():GetScroll() or 0

		list:Clear()

		local q = fold(string.Trim(filter:GetValue() or ""))
		local shown, onlineSids = {}, {}

		for _, j in ipairs(st.online) do
			onlineSids[j.sid64 or ""] = true

			local hay = fold(j.rp) .. " " .. fold(j.nom) .. " " .. tostring(j.sid64 or "") .. " "
				.. fold(j.sid64 and util.SteamIDFrom64(j.sid64) or "") .. " " .. fold(j.rang)

			if q == "" or string.find(hay, q, 1, true) then shown[#shown + 1] = j end
		end

		table.sort(shown, function(a, b) return fold(Menu.NomDe(a)) < fold(Menu.NomDe(b)) end)

		header(("En ligne (%d)"):format(#shown))

		if #shown == 0 then
			UI.label(list, q ~= "" and "Personne en ligne sous ce nom." or "Personne en ligne.", "Small", MRP.Color.TextMuted)
		end

		for _, j in ipairs(shown) do
			local item = list:Add("MRPListItem")
			local n = st.avert[j.sid64 or ""]

			item:SetLabel(Menu.NomDe(j))
			item:SetIcon(j.bot and "tool" or (j.afk and "moon" or (j.poste and "shield" or "user")))
			item:SetSelected(isSelected(j.uid, j.sid64))

			if j.etat then
				item:SetMeta(j.etat)
				item:SetMetaColor(MRP.Color.Warning)
			elseif n and n > 0 then
				item:SetMeta(n .. " avert.")
				item:SetMetaColor(MRP.Color.Warning)
			elseif j.poste then
				item:SetMeta("en poste")
				item:SetMetaColor(MRP.Color.Info)
			elseif j.rang then
				item:SetMeta(j.rang)
			end

			item.DoClick = function() openFiche({ uid = j.uid, sid = j.sid64 }) end
		end

		 
		if absents and utf8.len(q) and utf8.len(q) >= 3 then
			header("Absents")

			if st.searching then
				UI.label(list, "Recherche…", "Small", MRP.Color.TextMuted)
			elseif st.results then
				local n = 0

				for _, r in ipairs(st.results) do
					if not onlineSids[r.sid64] then
						local item = list:Add("MRPListItem")
						local nom = (r.rps and r.rps[1]) or r.nom or r.steamid or r.sid64

						item:SetLabel(nom)
						item:SetIcon("user")
						item:SetMuted(true)
						item:SetSelected(isSelected(nil, r.sid64))

						if r.banni then
							item:SetMeta("banni")
							item:SetMetaColor(MRP.Color.Danger)
						elseif r.rang then
							item:SetMeta(r.rang)
						elseif r.vu then
							item:SetMeta(Menu.Depuis(r.vu))
						end

						item:SetTooltip(table.concat({
							r.nom and ("Steam : " .. r.nom) or nil,
							r.rps and ("Personnages : " .. table.concat(r.rps, ", ")) or nil,
							r.steamid,
							r.vu and ("Vu " .. Menu.Depuis(r.vu)) or nil,
						}, "\n"))

						item.DoClick = function() openFiche({ uid = r.uid, sid = r.sid64 }) end

						n = n + 1
					end
				end

				if n == 0 then UI.label(list, "Aucun absent trouvé.", "Small", MRP.Color.TextMuted) end
			end
		elseif absents and q ~= "" then
			UI.label(list, "Trois caractères pour chercher aussi parmi les absents (nom RP, pseudo, SteamID).",
				"Small", MRP.Color.TextMuted)
		end

		 
		timer.Simple(0, function()
			if IsValid(list) and list:GetVBar() then list:GetVBar():SetScroll(scroll) end
		end)
	end

	local function loadOnline()
		Menu.Request("joueurs", nil, function(ok, res)
			if not IsValid(root) or not ok then return end

			st.online = istable(res.joueurs) and res.joueurs or {}
			st.avert = {}

			for _, a in ipairs(istable(res.avert) and res.avert or {}) do
				if istable(a) and a.sid then st.avert[a.sid] = tonumber(a.n) or 0 end
			end

			fillList()
		end)
	end

	 
	local function search()
		local raw = string.Trim(filter:GetValue() or "")

		if not absents or (utf8.len(raw) or 0) < 3 then
			st.results, st.searching = nil, nil

			return fillList()
		end

		st.searching = raw
		fillList()

		local function ask()
			if not IsValid(root) or st.searching ~= raw then return end

			Menu.Request("recherche", { q = string.sub(raw, 1, 64) }, function(ok, res)
				if not IsValid(root) or st.searching ~= raw then return end

				 
				if not ok and isstring(res) and string.StartWith(res, "Doucement") then
					return timer.Create("MRP_Admin.Menu.Recherche", 1, 1, ask)
				end

				st.searching = nil
				st.results = ok and istable(res.resultats) and res.resultats or {}

				if not ok then MRP.Notify(res, "warning") end

				fillList()
			end)
		end

		timer.Create("MRP_Admin.Menu.Recherche", 0.6, 1, ask)
	end

	filter.OnChange = function() search() end
	filter.OnEnter = function() search() end

	 
	local view = {}

	local function emptyRight(icon, title, text)
		right:Clear()

		local holder = vgui.Create("MRPScrollPanel", right)
		holder:Dock(FILL)

		UI.empty(holder, icon, title, text)
	end

	local function drawHead(d)
		if IsValid(view.head) then view.head:Remove() end

		local card = vgui.Create("MRPCard", right)
		card:Dock(TOP)
		card:SetVariant("elevated")
		card:SetZPos(-10)

		view.head = card

		local b = card:Body()

		 
		 
		local top = b:Add("Panel")
		top:SetTall(S(64))
		top.Paint = noop

		local av = vgui.Create("MRPAvatar", top)
		av:SetSize(S(64), S(64))
		av:Dock(LEFT)
		if d.sid64 and string.match(d.sid64, "^7656119%d+$") then av:SetSteamID(d.sid64, 128) end

		 
		local links = vgui.Create("MRPRow", top)
		links:Dock(RIGHT)
		links:SetGap(MRP.Space.XS)
		links:SetVAlign("top")

		local function lien(texte, icone, fn)
			local bt = UI.button(links, "", icone, "ghost", fn)

			bt:SetButtonSize("sm")
			bt:SizeToLabel(-MRP.Space.SM)
			bt:SetTooltip(texte)
		end

		lien("Copier les SteamID", "edit", function() Menu.Liens.copier(d) end)

		if d.sid64 and string.match(d.sid64, "^7656119%d+$") then
			lien("Profil Steam", "external", function() Menu.Liens.profil(d) end)

			if A.HasPlayerLogs and A.HasPlayerLogs() then
				lien("Ses logs", "menu", function() Menu.Liens.logs(d) end)
			end

			if A.CanWarn and A.CanWarn() then
				lien("Ses avertissements", "warning", function() Menu.Liens.warns(d) end)
			end
		end

		local largeur = 0
		for i, c in ipairs(links:GetChildren()) do largeur = largeur + c:GetWide() + (i > 1 and S(MRP.Space.XS) or 0) end
		links:SetWide(largeur)

		local col = vgui.Create("Panel", top)
		col:Dock(FILL)
		col:DockMargin(S(MRP.Space.MD), 0, S(MRP.Space.SM), 0)
		col.Paint = function(_, w, h)
			local nom = MRP.Truncate(Menu.NomDe(d), MRP.Font.H3, w)

			MRP.Draw.Text(nom, MRP.Font.H3, 0, 0, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			 
			local sub = {}

			if d.nom and d.nom ~= Menu.NomDe(d) then sub[#sub + 1] = d.nom end
			sub[#sub + 1] = d.steamid or d.sid64

			surface.SetFont(MRP.Font.H3)
			local nw, nh = surface.GetTextSize(nom)
			local x = nw + S(MRP.Space.SM)

			if w - x > S(60) then
				MRP.Draw.Text(MRP.Truncate(table.concat(sub, ", "), MRP.Font.Small, w - x), MRP.Font.Small, x, nh - S(4),
					MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end
		end

		local tags = vgui.Create("MRPRow", col)
		tags:Dock(BOTTOM)
		tags:SetTall(S(28))
		tags:SetGap(MRP.Space.XS)

		if d.enligne then badge(tags, "En ligne", "success") else badge(tags, "Déconnecté", "neutral") end
		if d.rang then badge(tags, d.rang, "neutral") end
		if d.bot then badge(tags, "Bot", "neutral") end
		if d.poste then badge(tags, "En poste", "info") end
		if d.ban then badge(tags, "Banni", "danger") end

		for _, e in ipairs(d.etat or {}) do badge(tags, e, "warning") end

		 
		local grid = b:Add("MRPGrid")
		grid:SetMinColumn(100)
		grid:SetGap(MRP.Space.XS)

		if d.enligne then
			fact(grid, "Métier", d.metier or "-")
			fact(grid, "Santé", (d.pv or 0) .. " PV" .. ((tonumber(d.armure) or 0) > 0 and (", " .. d.armure .. " armure") or ""))
		end

		if d.liquide then fact(grid, "Liquide", argent(d.liquide)) end

		if d.banque then
			fact(grid, "Compte courant", argent(d.banque.compte))
			if d.banque.livret then fact(grid, "Livret", argent(d.banque.livret)) end

			for _, j in ipairs(d.banque.communs or {}) do fact(grid, "Compte « " .. tostring(j.nom) .. " »", argent(j.solde)) end
		end

		fact(grid, "Temps de jeu", duree(d.jeu))
		fact(grid, "1re venue", d.premier and Menu.Date(d.premier) or "inconnue")
		fact(grid, "Dernière venue", d.enligne and "en ce moment" or Menu.Depuis(d.dernier))
		fact(grid, "Avertissements", tostring(d.avert or 0), (tonumber(d.avert) or 0) > 0 and "warning" or nil)

		if d.ban then fact(grid, "Banni", finDuBan(d.ban), "danger") end

		if d.pourquoi then UI.label(b, d.pourquoi, "Small", MRP.Color.TextMuted) end
	end

	local reloadFiche  

	local function loadTab(id)
		if not IsValid(view.content) or not st.fiche then return end

		local d = st.fiche
		local token = st.req

		view.tab = id
		view.content:Clear()

		UI.label(view.content, "Chargement…", "Small", MRP.Color.TextMuted)

		local args = Menu.Args(d)

		args.onglet = id

		Menu.Request("onglet", args, function(ok, res)
			if not IsValid(view.content) or token ~= st.req or view.tab ~= id then return end

			view.content:Clear()

			if not ok then return UI.empty(view.content, "warning", "Onglet indisponible", tostring(res)) end

			Menu.Blocs(view.content, res.blocs, { fiche = st.fiche, after = reloadFiche })
		end)
	end

	local function drawFiche(d)
		right:Clear()

		view = {}

		drawHead(d)

		local onglets = d.onglets or {}

		if #onglets == 0 then
			local holder = vgui.Create("MRPScrollPanel", right)
			holder:Dock(FILL)
			holder:DockMargin(0, S(MRP.Space.SM), 0, 0)

			return UI.empty(holder, "lock", "Aucun onglet", "Ton grade ne voit aucun onglet de la fiche (XGUI, catégorie ModernlyRP).")
		end

		local tabs = vgui.Create("MRPTabs", right)
		tabs:Dock(TOP)
		tabs:DockMargin(0, S(MRP.Space.SM), 0, 0)

		for _, o in ipairs(onglets) do tabs:AddTab(o.id, o.titre, o.icone) end

		tabs:SetMemory("mrp_admin.menu.fiche")

		local content = vgui.Create("MRPScrollPanel", right)
		content:Dock(FILL)
		content:DockMargin(0, S(MRP.Space.SM), 0, 0)
		content:SetItemSpacing(MRP.Space.SM)

		view.tabs = tabs
		view.content = content

		tabs.OnTabChanged = function(_, id) loadTab(id) end

		loadTab(tabs:GetActiveTab())
	end

	 
	 
	 
	 
	local function fetchFiche(mode)
		local s = st.selected

		if not s then return end

		local token = st.req

		Menu.Request("fiche", Menu.Args(s), function(ok, d)
			if not IsValid(root) or token ~= st.req then return end

			if not ok then
				 
				 
				if st.fiche then
					if st.fiche.enligne and s.sid then s.uid = nil end

					return
				end

				return emptyRight("warning", "Fiche indisponible", tostring(d))
			end

			local before = st.fiche

			st.fiche = d
			s.sid = d.sid64 or s.sid
			s.uid = d.uid

			if not before or not IsValid(view.content) then return drawFiche(d) end

			 
			 
			if mode == "geste" or sigTab(before) ~= sigTab(d) then
				drawHead(d)

				return loadTab(view.tab or (IsValid(view.tabs) and view.tabs:GetActiveTab()))
			end

			if sigHead(before) ~= sigHead(d) then drawHead(d) end
		end)
	end

	reloadFiche = function() fetchFiche("geste") end

	openFiche = function(cible)
		local args = Menu.Args(cible)

		if not args.uid and not args.sid then return end

		st.req = st.req + 1
		st.selected = { uid = args.uid, sid = args.sid }
		st.fiche = nil

		fillList()
		emptyRight("user", "Chargement de la fiche…", "")

		fetchFiche("ouvrir")
	end

	 
	fillList()
	loadOnline()

	local arg = ctx.arg

	if istable(arg) and isstring(arg.q) and arg.q ~= "" then
		filter:SetValue(string.sub(arg.q, 1, 64))
		search()

		 
		local q = string.Trim(arg.q)

		if string.match(q, "^7656119%d+$") then openFiche({ sid = q }) end
	end

	if istable(arg) and (arg.uid or arg.sid) then
		openFiche(arg)
	elseif not st.selected then
		emptyRight("users", "Choisis un joueur",
			absents and "Dans la liste, ou tape son nom RP, son pseudo ou son SteamID : les absents sortent aussi."
			or "Dans la liste des joueurs en ligne.")
	end

	 
	ctx.refresh = function()
		if not IsValid(root) then return end

		loadOnline()

		if st.selected and st.fiche then fetchFiche("rafraichir") end
	end
end

