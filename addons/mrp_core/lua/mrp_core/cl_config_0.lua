-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_config.lua





























local S = MRP.Settings
local UI = MRP.ConfigUI







if not UI or not UI.Build then
	function MRP.OpenConfig()
		MRP.Notify("Le menu de réglages vient d'être mis à jour : il revient après le redémarrage du serveur.", "warning")
	end

	concommand.Add("mrp_config", function() MRP.OpenConfig() end)

	return
end

local CORE = "mrp_core"

 
 
local SEARCH_MAX = 60

 
local SEARCH_DELAY = 0.15

 
local W = MRP.ConfigWindow or {}
MRP.ConfigWindow = W

 
 
 

local function favKey(addon) return "config.fav." .. addon end

function MRP.ConfigIsFavorite(addon)
	return MRP.Recall.GetBool(favKey(addon), false)
end

function MRP.ConfigSetFavorite(addon, on)
	if on then
		MRP.Recall.Set(favKey(addon), true)
	else
		MRP.Recall.Forget(favKey(addon))
	end
end

local function titleOf(addon)
	local info = S.Addons[addon]

	return info and info.title or addon
end









local DOMAINES = {
	{ id = "serveur",   nom = "Serveur et équipe" },
	{ id = "interface", nom = "Interface" },
	{ id = "joueurs",   nom = "Joueurs et personnages" },
	{ id = "voix",      nom = "Voix et radio" },
	{ id = "economie",  nom = "Économie et progression" },
	{ id = "metiers",   nom = "Métiers" },
	{ id = "police",    nom = "Police et secours" },
	{ id = "illegal",   nom = "Illégal et braquages" },
	{ id = "vehicules", nom = "Véhicules" },
	{ id = "armes",     nom = "Armes et combat" },
	{ id = "ville",     nom = "Ville et monde" },
	{ id = "loisirs",   nom = "Loisirs" },
	{ id = "autres",    nom = "Autres" },
}

local RANGEMENT = {
	serveur = { "mrp_admin", "mrp_netguard", "mrp_perf", "mrp_precache", "mrp_contenu", "mrp_interrupteurs",
		"mrp_reprise", "mrp_stats", "mrp_textes", "mrp_tagsteam", "mrp_discord", "mrp_nouveautes" },
	interface = { "mrp_hud", "mrp_f4", "mrp_pause", "mrp_scoreboard", "mrp_chat", "mrp_context", "mrp_weaponselect",
		"mrp_viewfx", "mrp_intro", "mrp_tuto", "mrp_phone", "mrp_gps", "mrp_classement" },
	joueurs = { "mrp_id", "mrp_character", "mrp_style", "mrp_visages", "mrp_tatouage", "mrp_accessories", "mrp_pets",
		"mrp_emotes", "mrp_lean", "mrp_saut", "mrp_inventory", "mrp_afk" },
	voix = { "mrp_voice", "mrp_talkie", "mrp_radio" },
	economie = { "mrp_gold", "mrp_shop", "mrp_bank", "mrp_pass", "mrp_level", "mrp_quests", "mrp_liasses", "mrp_mairie",
		"mrp_gang" },
	metiers = { "mrp_metiers", "mrp_jobranks", "mrp_spawns", "mrp_deratiseur", "mrp_eboueur", "mrp_livreur", "mrp_miner",
		"mrp_bucheron", "mrp_btp", "mrp_construction", "mrp_cityworker", "mrp_peche", "mrp_chasse", "mrp_tresors",
		"mrp_cooking", "mrp_permis", "mrp_entretien", "mrp_cascadeur", "mrp_vendor", "mrp_npcstore", "mrp_pnj" },
	police = { "mrp_police", "mrp_agent", "mrp_armory", "mrp_rpd", "mrp_rpd_bot", "mrp_tenues", "mrp_police_drone",
		"mrp_herse", "mrp_radar", "mrp_balisage", "mrp_cctv", "mrp_bodycam", "mrp_centrale", "mrp_colonne", "mrp_rappel",
		"mrp_banalise", "mrp_bes", "mrp_delits", "mrp_medic", "mrp_incendie", "mrp_legiste" },
	illegal = { "mrp_heist", "mrp_heist_access", "mrp_holdup", "mrp_jewelry", "mrp_casino_heist", "mrp_printer",
		"mrp_methlab", "mrp_fentanyl", "mrp_tabac", "mrp_growop", "mrp_receleur", "mrp_spray", "mrp_egouts", "mrp_tbfy",
		"mrp_hangar" },
	vehicules = { "mrp_glide", "mrp_glideconfig", "mrp_concession", "mrp_tuning", "mrp_plaque", "mrp_trotloc",
		"mrp_fourriere", "mrp_garage", "mrp_driveby" },
	armes = { "mrp_weapons", "mrp_permaweapons", "mrp_gunshop", "mrp_combat" },
	ville = { "mrp_cycle", "mrp_nuit", "mrp_saisons", "mrp_props", "mrp_figurants", "mrp_property", "vip_appartements",
		"mrp_places", "mrp_keypad", "mrp_events" },
	loisirs = { "mrp_casino", "mrp_basket", "mrp_billard", "mrp_flechettes", "mrp_octogone", "mrp_raclette",
		"mrp_boissons" },
}

local DOMAINE_DE = {}
for dom, liste in pairs(RANGEMENT) do
	for _, addon in ipairs(liste) do DOMAINE_DE[addon] = dom end
end

local function domaineDe(addon)
	local info = S.Addons[addon]
	local d = info and info.domaine

	if isstring(d) and RANGEMENT[d] ~= nil then return d end

	return DOMAINE_DE[addon] or "autres"
end

local function domKey(id) return "config.dom." .. id end

 
local function orderedAddons()
	local favs, rest = {}, {}
	local hasCore = false

	for _, addon in ipairs(S.List) do
		if addon == CORE then
			hasCore = true
		elseif MRP.ConfigIsFavorite(addon) then
			favs[#favs + 1] = addon
		else
			rest[#rest + 1] = addon
		end
	end

	local function byTitle(a, b)
		local fa, fb = MRP.Fold(titleOf(a)), MRP.Fold(titleOf(b))

		if fa == fb then return a < b end

		return fa < fb
	end

	table.sort(favs, byTitle)
	table.sort(rest, byTitle)

	return hasCore, favs, rest
end

 
 
 
 
 
local function listeTexte(addon, key, def)
	if def.type ~= "rows" and def.type ~= "pairlist" then return "" end

	local value = S.Get(addon, key)
	if not istable(value) or #value == 0 then return "" end

	local labels = {}

	if isfunction(def.options) then
		local ok, opts = pcall(def.options)

		if ok and istable(opts) then
			for _, o in ipairs(opts) do
				if istable(o) and o.value ~= nil then labels[tostring(o.value)] = o.label end
			end
		end
	end

	local parts = {}

	for _, r in ipairs(value) do
		if istable(r) then
			local k = tostring(r.key or "")

			parts[#parts + 1] = k
			if isstring(labels[k]) then parts[#parts + 1] = labels[k] end

			for ck, cv in pairs(r) do
				if ck ~= "key" and isstring(cv) and #cv <= 200 then parts[#parts + 1] = cv end
			end
		end
	end

	return table.concat(parts, " ")
end

 
 
local function defTexte(addon, key, def)
	return table.concat({
		key, def.label or "", def.help or "", isstring(def.keywords) and def.keywords or "",
		listeTexte(addon, key, def),
	}, " ")
end

 
 
 
 
 
local function addonTerms(addon)
	local info = S.Addons[addon]
	local terms = { info and info.desc or "" }

	for _, key in ipairs(S.Order[addon] or {}) do
		local def = S.Defs[addon][key]

		if def and def.type ~= "section" then terms[#terms + 1] = defTexte(addon, key, def) end
	end

	return table.concat(terms, " ")
end

 
local function fillTabs(tabs)
	local active = tabs:GetActiveTab()
	local scroll = tabs.m_scroll or 0
	local filter = tabs:GetFilter()

	tabs:Clear()

	local hasCore, favs, rest = orderedAddons()

	local function add(addon)
		local info = S.Addons[addon]
		local tab = tabs:AddTab(addon, info and info.title or addon, info and info.icon)

		tab.terms = addonTerms(addon)
		tab.pinned = MRP.ConfigIsFavorite(addon)

		return tab
	end

	if hasCore then add(CORE) end

	if #favs > 0 then
		tabs:AddHeader("Favoris")

		for _, addon in ipairs(favs) do add(addon) end
	end

	 
	local parDomaine = {}

	for _, addon in ipairs(rest) do
		local d = domaineDe(addon)
		parDomaine[d] = parDomaine[d] or {}
		table.insert(parDomaine[d], addon)
	end

	for _, d in ipairs(DOMAINES) do
		local liste = parDomaine[d.id]

		if liste and #liste > 0 then
			local head = tabs:AddHeader(d.nom, { collapsible = true, collapsed = MRP.Recall.GetBool(domKey(d.id), false) })
			head.domaine = d.id

			for _, addon in ipairs(liste) do add(addon) end
		end
	end

	tabs.OnHeaderToggled = function(_, head)
		if not head.domaine then return end

		if head.collapsed then MRP.Recall.Set(domKey(head.domaine), true) else MRP.Recall.Forget(domKey(head.domaine)) end
	end

	if active then tabs:SetActiveTab(active, true) end
	if filter then tabs:SetFilter(filter) end

	tabs.m_scroll = scroll
	tabs:InvalidateLayout()

	W.listed = #S.List
end

 
 
 
 
 
 

local function sectionKey(addon, key) return "config.sec." .. addon .. "." .. key end

local function sectionCollapsed(addon, key)
	return MRP.Recall.GetBool(sectionKey(addon, key), false)
end

 
 
 
local function sectionHeader(parent, def, count, collapsed, onToggle)
	local head = parent:Add("Panel")

	local hasHelp = def.help ~= nil and def.help ~= ""

	head:Dock(TOP)
	head:SetTall(MRP.S(hasHelp and 58 or 40))
	head:SetCursor("hand")
	head:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XS))

	head.m_collapsed = collapsed

	head.Paint = function(self, w, h)
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local col = MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover)
		local titleY = hasHelp and MRP.S(18) or h / 2

		MRP.Draw.Text(def.label or "", MRP.Font.Title, 0, titleY, col,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local tw = MRP.TextWidth(def.label or "", MRP.Font.Title)

		MRP.Draw.Text(tostring(count), MRP.Font.Small, tw + MRP.S(MRP.Space.SM), titleY,
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if hasHelp then
			local room = w - MRP.S(20) - MRP.S(MRP.Space.MD)

			MRP.Draw.Text(MRP.Truncate(def.help, MRP.Font.Small, math.max(room, 0)), MRP.Font.Small,
				0, MRP.S(42), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local s = MRP.S(20)

		MRP.Icon(self.m_collapsed and "chevrondown" or "chevronup", w - s - MRP.S(MRP.Space.XS),
			titleY - s / 2, s, col)

		 
		surface.SetDrawColor(MRP.Color.BorderSoft)
		surface.DrawRect(0, h - MRP.S(1), w, MRP.S(1))
	end

	head.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end

		self.m_collapsed = not self.m_collapsed

		MRP.Play(self.m_collapsed and "Close" or "Open")
		onToggle(self.m_collapsed)
	end

	return head
end

 
 
 

 
local function register(live, addon, key, handle)
	live[addon] = live[addon] or {}
	live[addon][key] = handle
end

local function tallyText(addon)
	local shown, locked = 0, 0

	for _, key in ipairs(S.Order[addon] or {}) do
		local def = S.Defs[addon][key]

		if def and UI.CanBuild(def) and not def.hidden and def.type ~= "section" then
			shown = shown + 1
			if S.Locked(addon, key) then locked = locked + 1 end
		end
	end

	if shown == 0 then return nil end

	return locked == shown and ("Tous les réglages sont validés (%d)"):format(shown)
		or ("%d réglage%s validé%s sur %d"):format(locked, locked > 1 and "s" or "",
			locked > 1 and "s" or "", shown), locked == shown
end

 
 
 
local function buildPage(body, addon, live)
	body:Clear()
	table.Empty(live)

	local page = { addon = addon, cards = {}, sections = {}, built = #(S.Order[addon] or {}) }

	local scroll = body:Add("MRPScrollPanel")

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	 
	 
	scroll:SetMemory("mrp_config." .. tostring(addon))

	page.scroll = scroll

	local info = S.Addons[addon]

	if info and info.desc then
		local desc = scroll:Add("MRPLabel")

		desc:Dock(TOP)
		desc:SetRole("Body")
		desc:SetColor(MRP.Color.TextMuted)
		desc:SetWrap(true)
		desc:SetAutoHeight(true)
		desc:SetText(info.desc)
	end

	local keys = S.Order[addon] or {}

	if #keys == 0 then
		local empty = scroll:Add("MRPEmptyState")

		empty:Dock(TOP)
		empty:SetTall(MRP.S(200))
		empty:SetTitle("Aucun réglage")
		empty:SetDescription("Cet addon n'expose rien pour le moment.")

		return page
	end

	local tally = scroll:Add("MRPLabel")

	tally:Dock(TOP)
	tally:SetRole("SmallStrong")

	page.tally = tally

	local function refreshTally()
		local text, all = tallyText(addon)

		tally:SetVisible(text ~= nil)
		tally:SetText(text or "")
		tally:SetColor(all and MRP.Color.Success or MRP.Color.TextSoft)
	end

	page.refreshTally = refreshTally
	refreshTally()

	




	local current = nil

	 
	local counts, owner = {}, nil

	for _, key in ipairs(keys) do
		local def = S.Defs[addon][key]

		if def and def.type == "section" then
			owner = key
			counts[owner] = 0
		elseif def and owner and UI.CanBuild(def) and not def.hidden then
			counts[owner] = counts[owner] + 1
		end
	end

	for _, key in ipairs(keys) do
		local def = S.Defs[addon][key]

		if def and def.type == "section" then
			local group = { key = key, def = def, cards = {} }

			group.collapsed = sectionCollapsed(addon, key)
			group.header = sectionHeader(scroll, def, counts[key] or 0, group.collapsed, function(collapsed)
				group.collapsed = collapsed

				if collapsed then
					MRP.Recall.Set(sectionKey(addon, key), true)
				else
					MRP.Recall.Forget(sectionKey(addon, key))
				end

				for _, c in ipairs(group.cards) do
					if IsValid(c) then c:SetVisible(not collapsed) end
				end

				scroll:InvalidateLayout()
			end)

			page.sections[key] = group
			current = group

		 
		 
		 
		elseif def and UI.CanBuild(def) and not def.hidden then
			local h = UI.Build(scroll, def, UI.SettingBinding(addon, def))

			if h then
				register(live, addon, key, h)

				page.cards[key] = h.card
				h.section = current

				if current then
					current.cards[#current.cards + 1] = h.card

					if current.collapsed then h.card:SetVisible(false) end
				end
			end
		end
	end

	return page
end

 
 
 

 
 
 
local function searchSettings(text)
	local needle = MRP.Fold(text)
	local out, total = {}, 0

	if needle == "" then return out, 0 end

	local hasCore, favs, rest = orderedAddons()
	local order = {}

	if hasCore then order[#order + 1] = CORE end
	for _, a in ipairs(favs) do order[#order + 1] = a end
	for _, a in ipairs(rest) do order[#order + 1] = a end

	for _, addon in ipairs(order) do
		local info = S.Addons[addon]
		local titleHit = string.find(MRP.Fold((info and info.title or "") .. " " .. addon), needle, 1, true)
		local matches = {}
		local section

		for _, key in ipairs(S.Order[addon] or {}) do
			local def = S.Defs[addon][key]

			if def and def.type == "section" then
				section = def
			elseif def and UI.CanBuild(def) then
				local hay = MRP.Fold(defTexte(addon, key, def) .. " " .. (section and section.label or ""))

				if string.find(hay, needle, 1, true) then
					matches[#matches + 1] = { key = key, def = def, section = section }
				end
			end
		end

		if #matches > 0 or titleHit then
			out[#out + 1] = { addon = addon, matches = matches, titleHit = titleHit ~= nil }
			total = total + #matches
		end
	end

	return out, total
end

 
local function resultHeader(parent, addon, count, onOpen)
	local info = S.Addons[addon]
	local head = parent:Add("Panel")

	head:Dock(TOP)
	head:SetTall(MRP.S(44))
	head:SetCursor("hand")
	head:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	head.Paint = function(self, w, h)
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

		if hover > 0.01 then
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD),
				MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
		end

		local x = MRP.S(MRP.Space.SM)

		if info and info.icon then
			local s = MRP.S(22)

			MRP.Icon(info.icon, x, (h - s) / 2, s, MRP.Color.Accent)
			x = x + s + MRP.S(MRP.Space.SM)
		end

		local title = info and info.title or addon

		MRP.Draw.Text(title, MRP.Font.Title, x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local tw = MRP.TextWidth(title, MRP.Font.Title)

		MRP.Draw.Text(count > 0 and ("%d réglage%s"):format(count, count > 1 and "s" or "") or "Ouvrir l'onglet",
			MRP.Font.Small, x + tw + MRP.S(MRP.Space.SM), h / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local s = MRP.S(18)

		MRP.Icon("chevronright", w - s - MRP.S(MRP.Space.SM), (h - s) / 2, s,
			MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hover))
	end

	head.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then onOpen() end
	end

	return head
end

 
 
 
local function buildResults(body, text, live)
	body:Clear()
	table.Empty(live)

	local page = { results = true, cards = {}, built = 0 }

	local scroll = body:Add("MRPScrollPanel")

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	page.scroll = scroll

	local groups, total = searchSettings(text)

	local summary = scroll:Add("MRPLabel")

	summary:Dock(TOP)
	summary:SetRole("SmallStrong")
	summary:SetColor(MRP.Color.TextSoft)

	if #groups == 0 then
		summary:SetText("")

		local empty = scroll:Add("MRPEmptyState")

		empty:Dock(TOP)
		empty:SetTall(MRP.S(200))
		empty:SetIcon("search")
		empty:SetTitle("Aucun réglage ne porte ce mot")
		empty:SetDescription("Essayez un mot de l'intitulé ou de l'explication, sans accent si besoin.")

		return page
	end

	summary:SetText(("%d réglage%s dans %d addon%s"):format(total, total > 1 and "s" or "",
		#groups, #groups > 1 and "s" or ""))

	local built = 0

	for _, group in ipairs(groups) do
		local addon = group.addon
		local first = group.matches[1]

		resultHeader(scroll, addon, #group.matches, function()
			MRP.OpenConfig(addon, first and first.key or nil)
		end)

		local lastSection

		for _, m in ipairs(group.matches) do
			if built >= SEARCH_MAX then break end

			 
			if m.section and m.section ~= lastSection then
				local path = scroll:Add("MRPLabel")

				path:Dock(TOP)
				path:SetRole("Caption")
				path:SetColor(MRP.Color.TextMuted)
				path:SetText(titleOf(addon) .. "  ›  " .. (m.section.label or ""))

				lastSection = m.section
			end

			 
			 
			if m.def.hidden then
				local note = scroll:Add("MRPLabel")

				note:Dock(TOP)
				note:SetRole("Caption")
				note:SetColor(MRP.Color.TextMuted)
				note:SetText("Caché dans l'onglet : il se règle d'ordinaire dans un éditeur de l'addon.")
			end

			local h = UI.Build(scroll, m.def, UI.SettingBinding(addon, m.def))

			if h then
				register(live, addon, m.key, h)
				built = built + 1
			end
		end

		if built >= SEARCH_MAX then break end
	end

	if total > built then
		local more = scroll:Add("MRPLabel")

		more:Dock(TOP)
		more:SetRole("Small")
		more:SetColor(MRP.Color.TextMuted)
		more:SetWrap(true)
		more:SetAutoHeight(true)
		more:SetText(("%d autres réglages répondent : précisez la recherche, ou ouvrez l'onglet d'un addon.")
			:format(total - built))
	end

	page.built = built

	return page
end

 
 
 
 
 
 
 
 

local function bar(page)
	local scroll = page and page.scroll

	return IsValid(scroll) and scroll.VBar or nil
end

 
local function scrollToCard(page, key)
	local c = page and page.cards and page.cards[key]
	if not IsValid(c) then return end

	 
	for skey, group in pairs(page.sections or {}) do
		for _, card in ipairs(group.cards) do
			if card == c and group.collapsed then
				group.collapsed = false
				group.header.m_collapsed = false

				MRP.Recall.Forget(sectionKey(page.addon, skey))

				for _, other in ipairs(group.cards) do
					if IsValid(other) then other:SetVisible(true) end
				end
			end
		end
	end

	 
	if IsValid(page.scroll) then page.scroll:StopRestore() end

	page.target = { card = c, untilT = RealTime() + 0.6 }

	if c.Flash then c:Flash("focus") end
end

 
local function settleScroll(page)
	local vbar = bar(page)
	if not vbar or not vbar.SetScroll then return end

	local now = RealTime()

	if page.target then
		local c = page.target.card

		if IsValid(c) and now < page.target.untilT then
			local _, y = c:GetPos()
			local want = math.max(0, y - MRP.S(MRP.Space.MD))

			if vbar.AnimateTo and not page.target.animated and y > 0 then
				vbar:AnimateTo(want, 0.25, 0, 0.3)
				page.target.animated = true
				page.target.want = want
			elseif page.target.animated and page.target.want ~= want then
				 
				vbar:SetScroll(want)
				page.target.want = want
			end
		else
			page.target = nil
		end
	end
end

 
 
 

local function removeHooks()
	hook.Remove("MRP.SettingChanged", "MRP.ConfigWindow")
	hook.Remove("MRP.SettingLockChanged", "MRP.ConfigWindow")
	hook.Remove("MRP.SettingsSynced", "MRP.ConfigWindow")
end

 
 
 
 
 
 
 
 
function MRP.OpenConfig(addon, key)
	local lp = LocalPlayer()

	if not (IsValid(lp) and MRP.HasAccess(lp, "mrp_settings")) then
		if IsValid(W.frame) then W.frame:Remove() end
		MRP.Notify("Réglages réservés à la haute direction", "danger")

		return nil
	end

	if addon and not S.Addons[addon] then addon = nil end

	if IsValid(W.frame) and IsValid(W.tabs) then
		W.frame:MoveToFront()

		 
		 
		if W.listed ~= #S.List then fillTabs(W.tabs) end

		 
		if addon then
			W.clearSearch()
			W.show(addon, key)
		end

		return W.frame
	end

	local frame = vgui.Create("MRPFrame")

	frame:SetTitle("Réglages ModernlyRP")
	frame:SetSubtitle("Enregistrés en base, appliqués à tout le serveur")
	frame:SetResponsiveSize(0.62, 0.74, 720, 480, 1180, 900)

	 
	local posing = MRP.Pose and MRP.Pose.IsOpen and MRP.Pose.IsOpen()

	frame:Open()

	W.frame = frame

	 
	if posing then MRP.Pose.SetMode("cursor") end

	if #S.List == 0 then
		local empty = vgui.Create("MRPEmptyState", frame.Body)

		empty:Dock(FILL)
		empty:SetTitle("Rien à régler")
		empty:SetDescription("Aucun addon n'a déclaré de réglage.")

		return frame
	end

	





	local side = vgui.Create("Panel", frame.Body)

	side:Dock(LEFT)
	side:SetWide(MRP.S(230))
	side.Paint = function() end

	local search = vgui.Create("MRPSearch", side)

	search:Dock(TOP)
	search:SetTall(MRP.S(44))
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	search:SetPlaceholder("Rechercher un réglage…")

	




	local none = vgui.Create("MRPLabel", side)

	none:Dock(TOP)
	none:SetRole("Caption")
	none:SetColor(MRP.Color.TextMuted)
	none:SetWrap(true)
	none:SetAutoHeight(true)
	none:SetText("Aucun réglage ne porte ce mot.")
	none:SetVisible(false)

	local tabs = vgui.Create("MRPTabs", side)

	tabs:Dock(FILL)
	tabs:SetVertical(true)
	tabs:SetPinnable(true)

	local body = vgui.Create("Panel", frame.Body)

	body:Dock(FILL)
	body:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	body.Paint = function() end

	W.tabs, W.search, W.body = tabs, search, body

	fillTabs(tabs)

	 
	 
	tabs:SetMemory("mrp_core.config")

	if addon then tabs:SetActiveTab(addon, true) end

	local live = {}
	local page
	local query = ""

	 
	W.live = live
	W.page = function() return page end

	local function showPage(id)
		page = buildPage(body, id, live)
	end

	W.show = function(id, k)
		if tabs:GetActiveTab() ~= id then
			tabs:SetActiveTab(id, true)
			showPage(id)
		elseif not page or page.results then
			showPage(id)
		end

		if k then scrollToCard(page, k) end
	end

	 

	local pendingSearch

	W.applySearch = function(text)
		pendingSearch = nil
		query = text or ""

		if MRP.Fold(query) == "" then
			if page and page.results then showPage(tabs:GetActiveTab()) end
			return
		end

		page = buildResults(body, query, live)
	end

	search.OnSearch = function(_, text)
		 
		local found = tabs:SetFilter(text)

		none:SetVisible(found == 0 and MRP.Fold(text) ~= "")
		side:InvalidateLayout()

		 
		pendingSearch = { text = text, at = RealTime() + SEARCH_DELAY }
	end

	 
	W.clearSearch = function()
		if search:GetValue() ~= "" then search:SetValue("") end

		tabs:SetFilter("")
		none:SetVisible(false)

		pendingSearch = nil
		query = ""
	end

	 

	tabs.OnTabChanged = function(_, id)
		 
		 
		showPage(id)
	end

	tabs.OnActiveClicked = function(_, id)
		if page and page.results then showPage(id) end
	end

	tabs.OnTabPinned = function(_, id)
		MRP.ConfigSetFavorite(id, not MRP.ConfigIsFavorite(id))
		fillTabs(tabs)

		 
		if page and page.addon == id then page = buildPage(body, id, live) end
	end

	tabs.OnTabRightClicked = function(_, id)
		local on = MRP.ConfigIsFavorite(id)

		MRP.Menu({
			{ label = on and "Retirer des favoris" or "Épingler en favori", icon = "pin",
			  onClick = function() tabs:OnTabPinned(id) end },
			{ label = "Ouvrir", icon = "chevronright",
			  onClick = function() W.show(id) end },
		})
	end

	showPage(tabs:GetActiveTab())

	if key then scrollToCard(page, key) end

	 

	




	hook.Add("MRP.SettingChanged", "MRP.ConfigWindow", function(a, k)
		if not IsValid(frame) then return removeHooks() end

		local h = live[a] and live[a][k]

		if h then h:Sync() end
	end)

	hook.Add("MRP.SettingLockChanged", "MRP.ConfigWindow", function(a, k, entry)
		if not IsValid(frame) then return removeHooks() end

		local h = live[a] and live[a][k]

		if h then h:SetLock(entry) end
		if page and page.refreshTally then page.refreshTally() end
	end)

	





	hook.Add("MRP.SettingsSynced", "MRP.ConfigWindow", function()
		if not IsValid(frame) then return removeHooks() end

		if page and page.addon and #(S.Order[page.addon] or {}) ~= page.built then
			page = buildPage(body, page.addon, live)

			return
		end

		for a, keys in pairs(live) do
			for k, h in pairs(keys) do
				if IsValid(h) then
					h:Sync()
					h:SetLock(S.Locked(a, k))
				end
			end
		end

		if page and page.refreshTally then page.refreshTally() end
	end)

	 
	local baseRemove = frame.OnRemove

	frame.OnRemove = function(self)
		if baseRemove then baseRemove(self) end

		removeHooks()
		W.frame, W.tabs, W.search, W.body = nil, nil, nil, nil
	end

	 
	 
	body.Think = function()
		if pendingSearch and RealTime() >= pendingSearch.at then
			W.applySearch(pendingSearch.text)
		end

		for _, keys in pairs(live) do
			for _, h in pairs(keys) do h:Settle() end
		end

		settleScroll(page)
	end

	return frame
end

 
local function completeConfig(cmd, args)
	local typed = string.Trim(args or "")
	local first, rest = string.match(typed, "^(%S*)%s*(.*)$")
	local out = {}

	if rest == "" and not string.find(typed, "%s$") then
		for _, addon in ipairs(S.List) do
			if string.StartWith(addon, first or "") then out[#out + 1] = cmd .. " " .. addon end
		end
	elseif S.Addons[first] then
		for _, key in ipairs(S.Order[first] or {}) do
			local def = S.Defs[first][key]

			if def and def.type ~= "section" and string.StartWith(key, rest or "") then
				out[#out + 1] = cmd .. " " .. first .. " " .. key
			end
		end
	end

	table.sort(out)

	return out
end

concommand.Add("mrp_config", function(_, _, args)
	MRP.OpenConfig(args and args[1], args and args[2])
end, completeConfig)

 
 
 
 
 
 
 
 
 
 
 

concommand.Add("mrp_panels", function(_, _, args)
	local root = vgui.GetWorldPanel()
	local index = tonumber(args and args[1])

	local found = {}

	for _, p in ipairs(root:GetChildren()) do
		if IsValid(p) and p:IsVisible() and p:IsMouseInputEnabled() then
			found[#found + 1] = p
		end
	end

	 
	 
	if index then
		local target = found[index]

		if IsValid(target) then
			MsgC(MRP.Color.Warning, ("[mrp_core] retrait de %s\n"):format(target:GetName()))
			target:Remove()
		else
			MsgC(MRP.Color.Danger, "[mrp_core] aucun panel a cet index\n")
		end

		return
	end

	if #found == 0 then
		MsgC(MRP.Color.Success, "[mrp_core] aucun panel ne retient le curseur.\n")
		MsgC(MRP.Color.TextMuted, "  Le blocage vient d'ailleurs : addon tiers, ou bind.\n")
		return
	end

	MsgC(MRP.Color.Warning, ("[mrp_core] %d panel(s) captent la souris :\n"):format(#found))

	for i, p in ipairs(found) do
		MsgC(MRP.Color.Text, ("  %d. %-22s %4dx%-4d clavier=%s\n"):format(
			i, p:GetName() or "?", p:GetWide(), p:GetTall(),
			tostring(p:IsKeyboardInputEnabled())))
	end

	MsgC(MRP.Color.TextMuted, "  mrp_panels <numero> pour en retirer un.\n")
end)

