-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_menu.lua














local P = MRP_Perf

local frame

 
 
 

local function text(parent, role, color, value)
	local l = parent:Add("MRPLabel")

	l:SetRole(role)
	l:SetColor(color)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(value or "")

	return l
end

local function sectionTitle(parent, value)
	local l = parent:Add("MRPLabel")

	l:SetRole("Label")
	l:SetUppercase(true)
	l:SetLetterSpacing(1)
	l:SetColor(MRP.Color.TextMuted)
	l:SetText(value)
	l:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	return l
end

 
local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

 
 
local function card(parent)
	local COLUMN = vgui.GetControlTable("MRPColumn")
	local c = parent:Add("MRPColumn")
	local pad = MRP.S(MRP.Space.MD)

	c:SetGap(MRP.Space.XS)
	c:DockPadding(pad, pad, pad, pad)

	c.ContentHeight = function(self)
		local _, top, _, bottom = self:GetDockPadding()

		return COLUMN.ContentHeight(self) + top + bottom
	end

	c.Paint = function(self, w, h)
		MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.LG))
	end

	return c
end

 
 
 

local recent, recentAt = { fps = 0, low = 0 }, 0

local function fpsColor(fps)
	return P.FpsColor(fps)
end

local function benchText()
	local parts = {}

	for _, preset in ipairs(P.Presets) do
		local r = P.Bench[preset.id]

		if r then
			parts[#parts + 1] = ("%s : %d FPS (1 %% bas %d)"):format(preset.label, r.fps, r.low)
		end
	end

	if #parts == 0 then
		return "Mesurez une première fois, changez de préréglage, mesurez encore : les résultats s'affichent ici côte à côte."
	end

	return "Mesures : " .. table.concat(parts, " - ")
end

 
local function shownPreset()
	return P.Choice.preset == "custom" and "custom" or P.EffectivePreset()
end

local function presetHelp()
	local help = P.PresetById[shownPreset()].help

	if P.FollowsServer() then
		help = help .. " Proposé par le serveur tant que vous n'avez rien choisi."
	end

	return help
end

local function buildMeter(scroll)
	local c = card(scroll)

	local row = c:Add("MRPRow")

	row:SetAlign("between")
	row:SetTall(MRP.S(76))

	local counter = row:Add("Panel")

	counter:SetSize(MRP.S(360), MRP.S(76))

	counter.Paint = function(_, w, h)
		 
		 
		if RealTime() - recentAt > 0.5 then
			recent = P.Recent()
			recentAt = RealTime()
		end

		local fps = P.FPS(2)
		local value = tostring(fps)

		MRP.Draw.Text(value, MRP.Font.Display, 0, h / 2, fpsColor(fps), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local x = MRP.TextWidth(value, MRP.Font.Display) + MRP.S(MRP.Space.SM)

		MRP.Draw.Text("images par seconde", MRP.Font.BodyStrong, x, h / 2, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(("1 %% bas : %d"):format(recent.low), MRP.Font.Small, x, h / 2 + MRP.S(2),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local measure = row:Add("MRPButton")

	measure:SetVariant("secondary")
	measure:SetButtonSize("sm")
	measure:SetIcon("refresh")
	measure:SetLabel("Mesurer 10 s")
	measure:SizeToLabel()

	measure.DoClick = function()
		if IsValid(frame) then frame:Close() end

		local label = "Mesure en cours : jouez normalement, sans ouvrir de menu"

		MRP.NotifyProgress("mrp_perf.bench", label, 0)

		P.Measure(10, function(result)
			MRP.NotifyKill("mrp_perf.bench")

			MRP.Notify({
				title = "Performances",
				text = ("%s : %d images par seconde en moyenne, %d dans les moments les plus lourds."):format(
					P.PresetById[result.preset].label, result.fps, result.low),
				kind = "success",
				icon = "gauge",
				life = 8,
			})

			P.Open()
		end, function(frac)
			MRP.NotifyProgress("mrp_perf.bench", label, frac)
		end)
	end

	text(c, "Small", MRP.Color.TextMuted, benchText())

	 
	local current = shownPreset()
	local advice = P.Recommend(P.Bench[current])

	if advice and advice ~= current and P.PresetById[advice] then
		local adv = c:Add("MRPRow")

		adv:SetAlign("between")
		adv:SetTall(MRP.S(40))

		local l = adv:Add("MRPLabel")

		l:SetRole("BodyStrong")
		l:SetColor(MRP.Color.Text)
		l:SetText(("Conseillé pour votre machine : %s"):format(P.PresetById[advice].label))
		l:SizeToContentsX()
		l:SizeToContentsY()

		local apply = adv:Add("MRPButton")

		apply:SetVariant("secondary")
		apply:SetButtonSize("sm")
		apply:SetLabel("Appliquer")
		apply:SizeToLabel()

		apply.DoClick = function()
			P.SetPreset(advice)
			P.Open()
		end
	end

	 
	local row = c:Add("Panel")

	row:SetTall(MRP.S(32))
	row:SetCursor("hand")

	local t = vgui.Create("MRPToggle", row)

	t:Dock(RIGHT)
	t:SetWide(MRP.S(40))
	t:SetChecked(P.Overlay, true)
	t.OnChange = function(_, on) P.SetOverlay(on) end

	row.OnMousePressed = function(_, code) t:OnMousePressed(code) end

	local l = vgui.Create("MRPLabel", row)

	l:Dock(FILL)
	l:SetRole("Body")
	l:SetColor(MRP.Color.Text)
	l:SetText("Afficher le compteur en jeu, à côté du logo")
	l:SetMouseInputEnabled(false)
end

 
 
 

 
 
 
local function presetCard(grid, preset)
	local b = grid:Add("Panel")

	b:SetCursor("hand")

	b.Paint = function(self, w, h)
		local selected = shownPreset() == preset.id
		local r = MRP.S(MRP.Radius.LG)
		local pad = MRP.S(MRP.Space.MD)

		if selected then
			MRP.PaintSurface(self, 0, 0, w, h, "gradient", r)
		else
			MRP.PaintSurface(self, 0, 0, w, h, "outline", r, nil, nil,
				self:IsHovered() and MRP.Color.Elevated or nil)
		end

		local main = selected and MRP.Color.TextOnBrand or MRP.Color.Text
		local soft = selected and MRP.Color.TextOnBrand or MRP.Color.TextMuted

		MRP.Draw.Text(preset.label, MRP.Font.Title, pad, h / 2, main, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(preset.short or "", MRP.Font.Small, pad, h / 2 + MRP.S(2), soft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	b.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end

		MRP.Play("Click")

		if P.Choice.preset ~= preset.id then P.SetPreset(preset.id) end
	end
end

local function buildPresets(scroll, refs)
	local c = card(scroll)

	text(c, "Title", MRP.Color.Text, "Choisissez un niveau")

	local grid = c:Add("MRPGrid")

	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.XS)
	grid:SetRowHeight(78)

	for _, preset in ipairs(P.Presets) do presetCard(grid, preset) end

	refs.presetHelp = text(c, "Small", MRP.Color.TextMuted, presetHelp())

	text(c, "Caption", MRP.Color.TextMuted,
		"Ces réglages ne valent que sur ce serveur : vos valeurs d'origine sont notées et rendues quand vous changez d'avis ou quittez le serveur.")
end

 
 
 

local function statusOf(opt)
	local ok, why = P.Available(opt)

	if not ok then
		return "Indisponible ici : " .. (why or "réglage absent de votre jeu") .. ".", MRP.Color.TextMuted
	end

	if P.Blocked(opt) and not P.IsOff(P.ValueOf(opt)) then
		return "Coupé après deux fermetures brutales du jeu. Rallumez-le pour réessayer.", MRP.Color.Warning
	end

	local failed = P.FailedOf(opt)

	if #failed > 0 and P.IsActive(opt) then
		return "Refusé par votre jeu : " .. table.concat(failed, ", ") .. ".", MRP.Color.Danger
	end

	if P.IsActive(opt) then return "Actif.", MRP.Color.Success end

	return nil
end

local function updateStatus(ref, opt)
	local value, color = statusOf(opt)
	local label = ref.status

	if not IsValid(label) then return end

	local visible = value ~= nil

	if visible then
		label:SetText(value)
		label:SetColor(color)
	end

	if label:IsVisible() ~= visible then
		label:SetVisible(visible)
		label:GetParent():InvalidateLayout()
	end
end

local function shownValue(opt)
	if P.Blocked(opt) then return P.OffValue(opt) end

	return P.ValueOf(opt)
end

local function buildOption(scroll, opt, refs)
	local c = card(scroll)
	local ref = {}
	local available = P.Available(opt)

	 
	local head = c:Add("Panel")

	head:SetTall(MRP.S(38))

	if not available then
		local badge = vgui.Create("MRPBadge", head)

		badge:SetVariant("neutral")
		badge:SetLabel("Indisponible")
		badge:Dock(RIGHT)
		badge:DockMargin(0, MRP.S(4), 0, MRP.S(4))
	elseif opt.kind == "toggle" then
		local t = vgui.Create("MRPToggle", head)

		t:Dock(RIGHT)
		t:SetWide(MRP.S(40))
		t:SetChecked(shownValue(opt) == true, true)

		t.OnChange = function(_, on) P.SetOption(opt.id, on) end

		 
		head:SetCursor("hand")
		head.OnMousePressed = function(_, code) t:OnMousePressed(code) end

		ref.set = function(v) t:SetChecked(v == true, true) end
	end

	local title = vgui.Create("MRPLabel", head)

	title:Dock(FILL)
	title:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)
	title:SetRole("Title")
	title:SetColor(available and MRP.Color.Text or MRP.Color.TextMuted)
	title:SetText(opt.label)
	title:SetMouseInputEnabled(false)

	text(c, "Small", MRP.Color.TextMuted, opt.help)

	if opt.warn and available then text(c, "Small", MRP.Color.Warning, opt.warn) end

	if available and opt.kind == "choice" then
		local box = c:Add("MRPComboBox")
		local current = shownValue(opt)

		for _, choice in ipairs(opt.choices) do
			if not opt.allows or opt.allows(choice.value) then
				box:AddChoice(choice.label, choice.value, choice.value == current)
			end
		end

		box.OnSelect = function(_, _, data) P.SetOption(opt.id, data) end

		ref.set = function(v) box:ChooseByData(v, true) end
	end

	ref.status = text(c, "SmallStrong", MRP.Color.Success, "")
	ref.status:SetVisible(false)

	updateStatus(ref, opt)

	refs.options[opt.id] = ref

	return c
end

local function refresh(refs)
	 
	if P.Choice.preset == "custom" and refs.setDetails and not refs.detailsOpen then
		refs.setDetails(true)
	end

	if IsValid(refs.presetHelp) then
		refs.presetHelp:SetText(presetHelp())
	end

	for id, ref in pairs(refs.options) do
		local opt = P.OptionById[id]

		if ref.set then ref.set(shownValue(opt)) end

		updateStatus(ref, opt)
	end
end

local function buildMine(body)
	local scroll = vgui.Create("MRPScrollPanel", body)

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	local refs = { options = {} }

	buildMeter(scroll)
	buildPresets(scroll, refs)

	 
	 
	local bar = scroll:Add("MRPRow")

	bar:SetAlign("between")
	bar:SetTall(MRP.S(48))

	local barLabel = bar:Add("MRPLabel")

	barLabel:SetRole("BodyStrong")
	barLabel:SetColor(MRP.Color.Text)
	barLabel:SetText(("Réglages détaillés (%d options)"):format(#P.Options))
	barLabel:SizeToContentsX()
	barLabel:SizeToContentsY()

	local toggle = bar:Add("MRPButton")

	toggle:SetVariant("secondary")
	toggle:SetButtonSize("sm")

	local details = {}

	for _, group in ipairs(P.Groups) do
		details[#details + 1] = sectionTitle(scroll, group.label)

		for _, opt in ipairs(P.Options) do
			if opt.group == group.id then details[#details + 1] = buildOption(scroll, opt, refs) end
		end
	end

	refs.setDetails = function(open)
		refs.detailsOpen = open
		cookie.Set("mrp_perf.details", open and "1" or "0")

		for _, panel in ipairs(details) do
			if IsValid(panel) then panel:SetVisible(open) end
		end

		toggle:SetLabel(open and "Masquer" or "Afficher")
		toggle:SetIcon(open and "chevronup" or "chevrondown")
		toggle:SizeToLabel()
		bar:InvalidateLayout()
		scroll:InvalidateLayout()
	end

	toggle.DoClick = function() refs.setDetails(not refs.detailsOpen) end

	refs.setDetails(P.Choice.preset == "custom" or cookie.GetString("mrp_perf.details", "0") == "1")

	local reset = scroll:Add("MRPRow")

	reset:SetAlign("right")
	reset:SetTall(MRP.S(54))

	local b = reset:Add("MRPButton")

	b:SetVariant("ghost")
	b:SetButtonSize("sm")
	b:SetIcon("refresh")
	b:SetLabel("Tout rendre comme avant")
	b:SizeToLabel()

	b.DoClick = function()
		MRP.Confirm("Tout rendre comme avant",
			"Toutes les options sont coupées et vos réglages d'origine sont rétablis.",
			function() P.Reset() end, { confirmLabel = "Rétablir" })
	end

	 
	hook.Add("MRP_Perf.Applied", scroll, function() refresh(refs) end)
	hook.Add("MRP_Perf.Verified", scroll, function() refresh(refs) end)
end

 
 
 

net.Receive(P.Net.Stats, function()
	local st = MRP.Net.ReadTable(32000)

	if not istable(st) then return end

	P.ServerSnapshot = st
	hook.Run("MRP_Perf.Stats", st)
end)

local function serverLines(st)
	local out = {}

	local function add(fmt, ...) out[#out + 1] = fmt:format(...) end

	add("Vitesse : %d %% (%d ticks/s sur %d), plus long arrêt sur 1 s : %d ms",
		math.floor(st.speed * 100), math.floor(st.speed * st.tickrate), st.tickrate, st.gap)
	add("Joueurs : %d / %d", st.players, st.maxplayers)
	add("Entités : %s%s", MRP.Number(st.entities),
		st.edicts and (" (%s edicts sur 8 192)"):format(MRP.Number(st.edicts)) or "")
	add("Sièges : %d, dont %d endormis%s", st.seats, st.seatsAsleep,
		st.seatsOn and "" or " (optimisation coupée)")
	add("Props de joueurs en mouvement : %d", st.moving)
	add("Mémoire Lua : %.1f Mo", st.lua)
	add("Hooks : Think %d, Tick %d, PlayerTick %d, SetupMove %d",
		st.hooks.Think, st.hooks.Tick, st.hooks.PlayerTick, st.hooks.SetupMove)

	if st.last then
		add("Dernière alerte il y a %s : %d %%, %d props gelés%s",
			MRP.FormatDuration(st.now - st.last.at), math.floor(st.last.speed * 100), st.last.frozen,
			st.last.culprit and (", surtout de %s (%s)"):format(st.last.culprit, st.last.culpritId) or "")
	else
		add("Aucune alerte depuis le démarrage.")
	end

	return table.concat(out, "\n")
end

local function topLines(st)
	local out = {}

	for _, row in ipairs(st.top or {}) do
		out[#out + 1] = ("%6d  %s"):format(row.n, row.class)
	end

	return table.concat(out, "\n")
end

local function profileLines(st)
	if st.profiling then return "Profil en cours…" end

	local r = st.profile

	if not r then return "" end

	local out = { ("Le %s, %d s, %d joueurs"):format(os.date("%d/%m %H:%M", r.at), r.duration, r.players) }

	for _, a in ipairs(r.addons or {}) do
		out[#out + 1] = ("%7.2f ms/s  %s"):format(a.ms, a.addon)
	end

	if r.hooks and r.hooks[1] then
		out[#out + 1] = ""

		for _, h in ipairs(r.hooks) do
			out[#out + 1] = ("%7.2f ms/s  %s / %s"):format(h.ms, h.event, h.name)
		end
	end

	return table.concat(out, "\n")
end

local function buildServer(body)
	local scroll = vgui.Create("MRPScrollPanel", body)

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	local c = card(scroll)

	text(c, "Title", MRP.Color.Text, "Vitesse du serveur, dernière minute")

	local chart = c:Add("Panel")

	chart:SetTall(MRP.S(90))

	chart.Paint = function(_, w, h)
		local st = P.ServerSnapshot
		local hist = st and st.history or {}
		local threshold = (tonumber(P.Setting("watch_speed")) or 75) / 100
		local n = 60
		local gap = MRP.S(2)
		local bw = math.max(1, (w - gap * (n - 1)) / n)

		for i = 1, n do
			local s = hist[#hist - n + i]
			local x = (i - 1) * (bw + gap)

			MRP.Draw.RoundedBox(x, 0, bw, h, MRP.S(2), MRP.Alpha(MRP.Color.TextMuted, 25))

			if s then
				local bh = math.max(MRP.S(2), h * s)
				local col = s >= threshold and MRP.Color.Success or MRP.Color.Danger

				MRP.Draw.RoundedBox(x, h - bh, bw, bh, MRP.S(2), col)
			end
		end

		 
		local y = math.floor(h * (1 - threshold))

		surface.SetDrawColor(MRP.Color.Warning)
		surface.DrawRect(0, y, w, 1)
	end

	local summary = text(c, "Body", MRP.Color.Text, "Lecture de l'état du serveur…")

	local c2 = card(scroll)

	text(c2, "Title", MRP.Color.Text, "Entités les plus nombreuses")

	local top = text(c2, "Mono", MRP.Color.TextSoft, "")
	local topEmpty = placeholder(c2, "layers", "Aucune entité", "Le décompte s'affiche à chaque lecture du serveur")

	local c3 = card(scroll)

	text(c3, "Title", MRP.Color.Text, "Qui coûte : profil des hooks et du réseau")
	text(c3, "Small", MRP.Color.TextMuted,
		"30 secondes de chronométrage de chaque hook et de chaque message réseau, classés par addon. Détail complet dans votre console et dans data/mrp_perf/.")

	local profile = text(c3, "Mono", MRP.Color.TextSoft, "")
	local profileEmpty = placeholder(c3, "clock", "Aucun profil", "Lancez « Profiler 30 s » pour chronométrer les addons")

	local actions = c3:Add("MRPRow")

	actions:SetAlign("left")
	actions:SetTall(MRP.S(44))

	local function staffButton(label, variant, action, arg)
		local b = actions:Add("MRPButton")

		b:SetVariant(variant)
		b:SetButtonSize("sm")
		b:SetLabel(label)
		b:SizeToLabel()

		b.DoClick = function()
			net.Start(P.Net.Staff)
				MRP.Net.WriteString(action, 16)
				net.WriteUInt(arg or 0, 8)
			net.SendToServer()
		end
	end

	staffButton("Profiler 30 s", "primary", "profile", 30)
	staffButton("Journal 24 h en console", "secondary", "journal", 24)

	text(scroll, "Caption", MRP.Color.TextMuted,
		"Même lecture en console : mrp_perf_status, mrp_perf_profile, mrp_perf_journal. Les réglages sont dans mrp_config, onglet Performances.")

	 
	local function fill(label, slot, value)
		local empty = value == ""

		label:SetText(value)

		if label:IsVisible() == empty or slot:IsVisible() ~= empty then
			label:SetVisible(not empty)
			slot:SetVisible(empty)
			label:GetParent():InvalidateLayout()
			scroll:InvalidateLayout()
		end
	end

	fill(top, topEmpty, "")
	fill(profile, profileEmpty, "")

	local function show(st)
		if not IsValid(summary) then return end

		summary:SetText(serverLines(st))
		fill(top, topEmpty, topLines(st))
		fill(profile, profileEmpty, profileLines(st))
	end

	if P.ServerSnapshot then show(P.ServerSnapshot) end

	hook.Add("MRP_Perf.Stats", scroll, function(_, st) show(st) end)

	 
	local ticker = vgui.Create("Panel", body)
	local nextAsk = 0

	ticker:SetSize(0, 0)
	ticker.Paint = function() end

	ticker.Think = function()
		if not scroll:IsVisible() or RealTime() < nextAsk then return end

		nextAsk = RealTime() + 2

		net.Start(P.Net.Stats)
		net.SendToServer()
	end
end

 
 
 

function P.IsStaff()
	local ply = LocalPlayer()

	return IsValid(ply) and MRP.HasAccess(ply, P.PRIV)
end

function P.Open()
	if not P.ModuleOn() then
		MRP.Notify("Le module Performances est désactivé sur ce serveur.", "info", 4)
		return
	end

	if IsValid(frame) then frame:Remove() end

	frame = vgui.Create("MRPFrame")

	frame:SetTitle("Performances")
	frame:SetSubtitle("Plus d'images par seconde, réglé pour votre machine")
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.5, 0.8, 640, 520, 940, 960)
	frame:Open()

	if not P.IsStaff() then
		buildMine(frame.Body)
		return
	end

	local tabs = vgui.Create("MRPTabs", frame.Body)

	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	tabs:AddTab("mine", "Mon jeu", "gauge")
	tabs:AddTab("server", "Serveur", "layers")
	tabs:SetMemory("mrp_perf.tabs")

	local page = vgui.Create("Panel", frame.Body)

	page:Dock(FILL)
	page.Paint = function() end

	local function build(id)
		page:Clear()

		if id == "server" then
			buildServer(page)
		else
			buildMine(page)
		end
	end

	tabs.OnTabChanged = function(_, id) build(id) end

	build(tabs:GetActiveTab())
end

function P.Close()
	if IsValid(frame) then frame:Close() end
end

function P.IsOpen()
	return IsValid(frame)
end

