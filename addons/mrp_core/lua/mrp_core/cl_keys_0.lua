-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_keys.lua


























































MRP.Keys = MRP.Keys or {}

local K = MRP.Keys

K.Entries = K.Entries or {}    
K.GroupIcons = K.GroupIcons or {}  

 
local FIRE = { [MOUSE_LEFT] = true, [MOUSE_RIGHT] = true }

 
 
 

local seq = 0

local function declare(def, kind)
	if not istable(def) or not isstring(def.id) or not isstring(def.convar) then return end

	local old = K.Entries[def.id]

	seq = seq + 1

	def.kind = kind
	def.group = def.group or "Général"
	def.order = def.order or 100
	def.seq = old and old.seq or seq

	if isstring(def.groupIcon) then K.GroupIcons[def.group] = def.groupIcon end

	if not ConVarExists(def.convar) then
		CreateClientConVar(def.convar, tostring(def.default or 0), true, false, def.label)
	end

	K.Entries[def.id] = def

	return def
end

 
function K.Register(def) return declare(def, "key") end

 
function K.Option(def) return declare(def, "option") end

 
function K.Get(id)
	local def = K.Entries[id]
	if not def or def.kind ~= "key" then return 0 end

	local cv = GetConVar(def.convar)
	local code = cv and cv:GetInt() or 0

	if code <= 0 or (FIRE[code] and not def.allowFire) then return 0 end

	return code
end

 
local DEFAULT_CONTEXT = { "general" }

local function contexts(def)
	local c = def.context

	if isstring(c) then return { c } end
	if istable(c) and #c > 0 then return c end

	return DEFAULT_CONTEXT
end

 
 
function K.ShareContext(a, b)
	for _, x in ipairs(contexts(a)) do
		for _, y in ipairs(contexts(b)) do
			if x == y then return true end
		end
	end

	return false
end

 
 
 

local NAMES = {
	[MOUSE_LEFT]   = "Clic gauche",
	[MOUSE_RIGHT]  = "Clic droit",
	[MOUSE_MIDDLE] = "Clic molette",
	[MOUSE_4]      = "Souris 4 (latéral arrière)",
	[MOUSE_5]      = "Souris 5 (latéral avant)",
	[KEY_SPACE]    = "Espace",
	[KEY_LALT]     = "Alt",
	[KEY_RALT]     = "Alt Gr",
	[KEY_LSHIFT]   = "Maj gauche",
	[KEY_RSHIFT]   = "Maj droite",
	[KEY_LCONTROL] = "Ctrl gauche",
	[KEY_RCONTROL] = "Ctrl droit",
	[KEY_CAPSLOCK] = "Verr. Maj",
	[KEY_TAB]      = "Tab",
	[KEY_ENTER]    = "Entrée",
	[KEY_ESCAPE]   = "Échap",
	[KEY_BACKSPACE] = "Retour arrière",
	[KEY_INSERT]   = "Inser",
	[KEY_DELETE]   = "Suppr",
	[KEY_HOME]     = "Début",
	[KEY_END]      = "Fin",
	[KEY_PAGEUP]   = "Page préc.",
	[KEY_PAGEDOWN] = "Page suiv.",
	[KEY_UP]       = "Flèche haut",
	[KEY_DOWN]     = "Flèche bas",
	[KEY_LEFT]     = "Flèche gauche",
	[KEY_RIGHT]    = "Flèche droite",
	[KEY_LWIN]     = "Windows",
	[KEY_RWIN]     = "Windows",
	[KEY_APP]      = "Menu",
	[KEY_NUMLOCK]  = "Verr. Num",
	[KEY_SCROLLLOCK] = "Arrêt défil.",
	[KEY_PAD_ENTER] = "Entrée (pavé)",
	[KEY_PAD_DIVIDE] = "/ (pavé)",
	[KEY_PAD_MULTIPLY] = "* (pavé)",
	[KEY_PAD_MINUS] = "- (pavé)",
	[KEY_PAD_PLUS] = "+ (pavé)",
	[KEY_PAD_DECIMAL] = ". (pavé)",
	[KEY_SEMICOLON] = ";",
	[KEY_APOSTROPHE] = "'",
	[KEY_BACKQUOTE] = "²",
	[KEY_COMMA]    = ",",
	[KEY_PERIOD]   = ".",
	[KEY_SLASH]    = "/",
	[KEY_BACKSLASH] = "\\",
	[KEY_MINUS]    = "-",
	[KEY_EQUAL]    = "=",
	[KEY_LBRACKET] = "[",
	[KEY_RBRACKET] = "]",
}

for i = 0, 9 do
	if _G["KEY_PAD_" .. i] then NAMES[_G["KEY_PAD_" .. i]] = i .. " (pavé)" end
end

if MOUSE_WHEEL_UP then NAMES[MOUSE_WHEEL_UP] = "Molette haut" end
if MOUSE_WHEEL_DOWN then NAMES[MOUSE_WHEEL_DOWN] = "Molette bas" end

 
 
local SHORT = {
	[MOUSE_4]      = "Souris 4",
	[MOUSE_5]      = "Souris 5",
	[KEY_LSHIFT]   = "Maj",
	[KEY_RSHIFT]   = "Maj",
	[KEY_LCONTROL] = "Ctrl",
	[KEY_RCONTROL] = "Ctrl",
}

 
function K.Name(code, short)
	if short and SHORT[code] then return SHORT[code] end
	if NAMES[code] then return NAMES[code] end

	local name = input.GetKeyName(code)
	if not name or name == "" then return "Touche " .. code end

	return string.upper(name)
end
















local DEFAULT_BINDS = {
	["+use"] = "E", ["+reload"] = "R", ["+jump"] = "Espace", ["+duck"] = "Ctrl",
	["+speed"] = "Maj", ["+walk"] = "Alt", ["+attack"] = "Clic gauche",
	["+attack2"] = "Clic droit", ["+attack3"] = "Clic molette",
	["+forward"] = "W", ["+back"] = "S", ["+moveleft"] = "A", ["+moveright"] = "D",
	["+menu"] = "Q", ["+menu_context"] = "C", ["+showscores"] = "Tab",
	["+zoom"] = "B", ["+voicerecord"] = "X",
	["impulse 100"] = "F", ["impulse 201"] = "T", ["noclip"] = "V",
	["gm_showhelp"] = "F1", ["gm_showteam"] = "F2",
	["gm_showspare1"] = "F3", ["gm_showspare2"] = "F4",
	["messagemode"] = "Y", ["messagemode2"] = "U",
	["invprev"] = "Molette haut", ["invnext"] = "Molette bas",
	["lastinv"] = "Q",
}

 
function K.NameOf(keyName, short)
	if not isstring(keyName) or keyName == "" then return nil end

	local code = input.GetKeyCode(keyName)
	if code and code > 0 then return K.Name(code, short ~= false) end

	return string.upper(keyName)
end

function K.Bind(bind, fallback)
	local key = input.LookupBinding(bind, true) or input.LookupBinding(bind)
	local name = key and K.NameOf(key)

	return name or DEFAULT_BINDS[bind] or fallback or "non assignée"
end

 
function K.Of(id, none)
	local code = K.Get(id)
	if code <= 0 then return none or "non assignée" end

	return K.Name(code, true)
end













local fillCache, fillStamp = {}, 0
local find, gsub = string.find, string.gsub

local function token(spec)
	if string.sub(spec, 1, 1) == "@" then return K.Of(string.sub(spec, 2)) end

	return K.Bind(spec)
end

function K.Fill(text)
	if not isstring(text) or not find(text, "{touche:", 1, true) then return text end

	local now = RealTime()

	if now - fillStamp > 1 then fillCache, fillStamp = {}, now end

	local done = fillCache[text]

	if not done then
		done = gsub(text, "{touche:([^}]+)}", token)
		fillCache[text] = done
	end

	return done
end

 
 
 

 
 
local function shown(def)
	if not isfunction(def.visible) then return true end

	local ok, yes = pcall(def.visible)

	return not ok or yes ~= false
end

 
local function sortedGroups()
	local groups, byName = {}, {}

	for _, def in pairs(K.Entries) do
		if not shown(def) then continue end

		local g = byName[def.group]

		if not g then
			g = { name = def.group, first = def.seq, entries = {} }
			byName[def.group] = g
			groups[#groups + 1] = g
		end

		g.first = math.min(g.first, def.seq)
		g.entries[#g.entries + 1] = def
	end

	table.sort(groups, function(a, b) return a.first < b.first end)

	for _, g in ipairs(groups) do
		table.sort(g.entries, function(a, b)
			if a.order ~= b.order then return a.order < b.order end

			return a.seq < b.seq
		end)
	end

	return groups
end

 
 
 
 
 
 
function K.Resolve(focus)
	if not isstring(focus) or focus == "" then return nil end

	local id = string.sub(focus, 1, 1) == "@" and string.sub(focus, 2) or focus
	local def = K.Entries[id]

	if def and shown(def) then return def.group, def.id end

	for _, d in pairs(K.Entries) do
		if d.convar == focus and shown(d) then return d.group, d.id end
	end

	local low = string.lower(focus)

	for _, g in ipairs(sortedGroups()) do
		if g.name == focus then return g.name end
	end

	for _, g in ipairs(sortedGroups()) do
		if string.lower(g.name) == low then return g.name end
	end

	return nil
end

 
 
 







local LAST = MOUSE_LAST or 113

 
 
local function firstDown(ignore)
	for code = 1, LAST do
		local down = input.IsButtonDown(code)

		if ignore[code] then
			if not down then ignore[code] = nil end
		elseif down then
			return code
		end
	end
end

local function snapshotDown()
	local t = {}

	for code = 1, LAST do
		if input.IsButtonDown(code) then t[code] = true end
	end

	return t
end

 
 
 
local function assign(def, code)
	local notes = {}

	for id, other in pairs(K.Entries) do
		if id ~= def.id and other.kind == "key" and K.Get(id) == code and K.ShareContext(def, other) then
			RunConsoleCommand(other.convar, "0")
			notes[#notes + 1] = ("retirée de « %s »"):format(other.label)
		end
	end

	RunConsoleCommand(def.convar, tostring(code))

	local bound = input.LookupKeyBinding(code)

	if bound and bound ~= "" then
		notes[#notes + 1] = ("elle sert aussi à « %s » dans le jeu"):format(bound)
	end

	if #notes == 0 then return end

	return ("%s : %s."):format(K.Name(code), table.concat(notes, ", "))
end
 
 
 







local capture         
local captureEnd = 0  

 
 
 
 
function K.IsCapturing()
	if capture and IsValid(capture.view.root) then return true end

	return RealTime() - captureEnd < 0.25
end

local function stopCapture()
	capture = nil
	captureEnd = RealTime()
end

 
local function reread(view)
	view.refresh()

	timer.Simple(0, function()
		if IsValid(view.root) then view.refresh() end
	end)
end

hook.Add("Think", "MRP.Keys.Capture", function()
	local cap = capture
	if not cap then return end

	if not IsValid(cap.view.root) then
		stopCapture()
		return
	end

	local code = firstDown(cap.ignore)
	if not code then return end

	local def = cap.def

	if code == KEY_ESCAPE then
		stopCapture()
	elseif code == KEY_BACKSPACE then
		stopCapture()
		RunConsoleCommand(def.convar, "0")
	elseif FIRE[code] and not def.allowFire then
		 
		 
		if not (IsValid(cap.button) and cap.button:IsHovered()) then
			stopCapture()
			reread(cap.view)
			return
		end

		MRP.Notify("Le tir et la visée ne peuvent pas servir de raccourci.", "warning", 4)

		cap.ignore[code] = true
		return
	elseif isfunction(def.reject) and def.reject(code) then
		MRP.Notify(tostring(def.reject(code)), "warning", 5)

		cap.ignore[code] = true
		return
	else
		stopCapture()

		local note = assign(def, code)

		if note then MRP.Notify(note, "info", 6) end
	end

	reread(cap.view)
end)

 
 
 
 
 
 
 
 
 

local CARD = 58      
local KEY_W = 240    
local MIN_COL = 460  

local function cardTall()
	return MRP.S(CARD) + MRP.S(MRP.Space.MD) * 2
end

 
 
local FLASH = 3.5

local function flashAlpha(view, id)
	if not view.flashId or view.flashId ~= id then return 0 end

	local t = RealTime() - (view.flashAt or 0)

	if t < 0 or t > FLASH then return 0 end

	 
	local beat = 0.55 + 0.45 * math.cos(t * math.pi * 2 / 1.1)

	return beat * math.Clamp((FLASH - t) / 0.6, 0, 1)
end

local function paintCard(card, w, h, hot, flash)
	local r = MRP.S(MRP.Radius.LG)

	MRP.PaintSurface(card, 0, 0, w, h, "elevated", r)

	if hot then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Accent)
	elseif flash and flash > 0.01 then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Medium), MRP.Alpha(MRP.Color.Accent, 255 * flash))
	end
end

 
 
local function paintText(def, x, room, h)
	if room <= 0 then return end

	if def.help then
		MRP.Draw.Text(MRP.Truncate(def.label, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2 - MRP.S(12), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(def.help, MRP.Font.Small, room), MRP.Font.Small,
			x, h / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.Text(MRP.Truncate(def.label, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
 
local function keyCard(grid, def, view)
	local card = vgui.Create("Panel", grid)
	card:SetTall(cardTall())

	if def.help then card:MRPTooltip(def.help) end

	





	local clear = vgui.Create("MRPIconButton", card)
	clear:SetIcon("close")
	clear:MRPTooltip("Retirer la touche")

	local b = vgui.Create("MRPButton", card)
	b:SetIcon("keyboard")

	clear.DoClick = function()
		if capture and capture.def.id == def.id then stopCapture() end
		if K.Get(def.id) <= 0 then return end

		RunConsoleCommand(def.convar, "0")
		reread(view)
	end

	b.DoClick = function()
		capture = { def = def, ignore = snapshotDown(), view = view, button = b }

		 
		view.refresh()
	end

	card.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local bh = MRP.S(42)
		local cw = MRP.S(42)
		local bw = math.min(MRP.S(KEY_W), math.floor(w * 0.46))

		clear:SetSize(cw, bh)
		clear:SetPos(w - pad - cw, math.floor((h - bh) / 2))

		b:SetSize(bw, bh)
		b:SetPos(w - pad - cw - MRP.S(MRP.Space.XS) - bw, math.floor((h - bh) / 2))
	end

	card.Paint = function(_, w, h)
		paintCard(card, w, h, capture ~= nil and capture.def.id == def.id and capture.view == view,
			flashAlpha(view, def.id))

		local pad = MRP.S(MRP.Space.MD)

		paintText(def, pad, b:GetX() - pad - MRP.S(MRP.Space.MD), h)
	end

	view.buttons[def.id] = b
	view.clears[def.id] = clear
	view.cards[def.id] = card

	return card
end

 
 
local function optionCard(grid, def, view)
	local card = vgui.Create("Panel", grid)
	card:SetTall(cardTall())

	local t = vgui.Create("MRPToggle", card)
	t:SetLabel(def.label)
	if def.help then t:SetDescription(def.help) end

	local cv = GetConVar(def.convar)

	t:SetChecked(cv and cv:GetBool() or false, true)
	t.OnChange = function(_, on) RunConsoleCommand(def.convar, on and "1" or "0") end

	card.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)

		t:SetWide(w - pad * 2)
		t:SetPos(pad, math.floor((h - t:GetTall()) / 2))
	end

	card.Paint = function(_, w, h) paintCard(card, w, h, false, flashAlpha(view, def.id)) end

	view.cards[def.id] = card

	return card
end










local focusSeq = 0

local function scrollToFocus(list, box, card, view)
	if not (list.GetCanvas and list.VBar) then return end

	focusSeq = focusSeq + 1
	local name = "MRP.Keys.Focus." .. focusSeq
	local last, still, tries = nil, 0, 0

	timer.Create(name, 0.05, 60, function()
		tries = tries + 1
		if not IsValid(list) or not IsValid(box) then timer.Remove(name) return end

		local canvas = list:GetCanvas()
		local _, by = canvas:GetChildPosition(box)
		local cy = IsValid(card) and select(2, canvas:GetChildPosition(card)) or by
		local sig = by .. ":" .. cy .. ":" .. canvas:GetTall() .. ":" .. list:GetTall()

		still = (sig == last) and (still + 1) or 0
		last = sig

		 
		if still < 3 and tries < 60 then return end

		timer.Remove(name)

		local margin = MRP.S(MRP.Space.SM)
		local want = by - margin

		if IsValid(card) and cy + card:GetTall() + margin > by + list:GetTall() then
			want = cy - margin
		end

		want = math.Clamp(want, 0, math.max(0, canvas:GetTall() - list:GetTall()))
		list.VBar:AnimateTo(want, 0.3, 0, 0.4)

		 
		view.flashAt = RealTime()
	end)
end








local function groupKey(name) return "keys.open." .. util.CRC(name) end






local GROUP_ICONS = {
	["Général"]     = "settings",
	["Combat"]      = "combat",
	["Déplacement"] = "arrowdown",
	["Véhicules"]   = "key",
	["Conduite"]    = "gauge",
	["Aéronefs"]    = "arrowup",
	["Police"]      = "shield",
	["Mairie"]      = "flag",
	["Radio"]       = "mic",
	["Vue"]         = "eye",
	["Votes"]       = "like",
	["Personnage"]  = "user",
	["Émotes"]      = "smiley",
	["Staff"]       = "lock",
}

local function groupIcon(name)
	return K.GroupIcons[name] or GROUP_ICONS[name] or "keyboard"
end

local function groupOpen(name)
	return MRP.Recall.GetBool(groupKey(name), false)
end

local function rememberGroup(name, open)
	if open then
		MRP.Recall.Set(groupKey(name), true)
	else
		MRP.Recall.Forget(groupKey(name))
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
function K.Build(list, opts)
	opts = opts or {}

	local view = { root = list, buttons = {}, clears = {}, cards = {} }

	 
	 
	 
	local focusGroup, focusId = K.Resolve(opts.focus or opts.focusGroup)
	view.flashId = focusId or (focusGroup and ("#" .. focusGroup)) or nil
	view.flashAt = math.huge

	function view.refresh()
		local cap = capture and capture.view == view and capture.def.id

		for id, b in pairs(view.buttons) do
			if IsValid(b) then
				if cap == id then
					b:SetLabel("Appuyez sur une touche…")
					b:SetVariant("primary")
				else
					local code = K.Get(id)

					b:SetLabel(code > 0 and K.Name(code) or "Aucune touche")
					b:SetVariant("secondary")
				end
			end
		end

		for id, c in pairs(view.clears) do
			if IsValid(c) then
				local has = K.Get(id) > 0

				c:SetEnabled(has)
				c:SetCursor(has and "hand" or "arrow")
				c:SetIconColor(has and MRP.Color.TextMuted or MRP.Color.TextDisabled)
				c:SetIconHoverColor(has and MRP.Color.Text or MRP.Color.TextDisabled)
			end
		end
	end

	if opts.hint then
		local hint = list:Add("MRPLabel")
		hint:SetRole("Small")
		hint:SetColor(MRP.Color.TextMuted)
		hint:SetWrap(true)
		hint:SetAutoHeight(true)
		hint:SetText("Cliquez une touche puis appuyez sur la nouvelle. Échap annule, la croix la retire.")
	end

	local groups = sortedGroups()
	local focusPanel

	if #groups == 0 then
		local empty = list:Add("MRPLabel")
		empty:SetColor(MRP.Color.TextMuted)
		empty:SetText("Aucune touche à régler pour l'instant.")
	end

	for _, g in ipairs(groups) do
		local box = list:Add("MRPCategory")
		box:SetTitle(g.name)
		box:SetIcon(groupIcon(g.name))
		box:SetCount(#g.entries)
		box:SetPadding(MRP.Space.MD)

		local focused = g.name == focusGroup

		if focusGroup then
			box:SetExpanded(focused, true)
		else
			box:SetExpanded(groupOpen(g.name), true)
		end

		if focused then
			focusPanel = box

			 
			if not focusId then
				local id = "#" .. g.name
				box.PaintOver = function(_, w, h)
					local a = flashAlpha(view, id)
					if a > 0.01 then
						MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Medium),
							MRP.Alpha(MRP.Color.Accent, 255 * a))
					end
				end
			end
		end

		box.OnToggled = function(_, open)
			rememberGroup(g.name, open)

			 
			if not open and capture and capture.view == view and capture.def.group == g.name then
				stopCapture()
				reread(view)
			end
		end

		 
		 
		local col = box:Add("MRPColumn")
		col:SetGap(MRP.Space.SM)

		 
		local withDefault = {}

		for _, def in ipairs(g.entries) do
			if def.kind == "key" and (tonumber(def.default) or 0) > 0 then
				withDefault[#withDefault + 1] = def
			end
		end

		if #withDefault > 0 then
			local row = col:Add("Panel")
			row:SetTall(MRP.S(40))

			local reset = row:Add("MRPButton")
			reset:Dock(LEFT)
			reset:SetVariant("secondary")
			reset:SetIcon("refresh")
			reset:SetLabel("Rétablir les touches par défaut")
			reset:SizeToLabel()
			reset.DoClick = function()
				for _, def in ipairs(withDefault) do
					RunConsoleCommand(def.convar, tostring(def.default))
				end

				MRP.Notify(("Touches « %s » rétablies."):format(g.name), "info", 4)
				reread(view)
			end
		end

		local grid = col:Add("MRPGrid")
		grid:SetMinColumn(opts.minColumn or MIN_COL)
		grid:SetGap(MRP.Space.SM)

		for _, def in ipairs(g.entries) do
			if def.kind == "key" then
				keyCard(grid, def, view)
			else
				optionCard(grid, def, view)
			end
		end
	end

	if IsValid(focusPanel) then
		scrollToFocus(list, focusPanel, focusId and view.cards[focusId] or nil, view)
	end

	view.refresh()

	return view
end

 
 
 

local frame

function K.Open(focus)
	if IsValid(frame) then frame:Close() end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Touches")
	frame:SetSubtitle("Vos raccourcis, retenus d'une partie à l'autre")
	 
	 
	frame:SetResponsiveSize(0.52, 0.8, 760, 560, 1180, 1000)

	local f = frame

	 
	local baseKey = f.OnKeyCodePressed

	f.OnKeyCodePressed = function(s, key)
		if K.IsCapturing() then return true end

		return baseKey(s, key)
	end

	 
	 
	local footer = f.Body:Add("Panel")
	footer:Dock(BOTTOM)
	footer:SetTall(MRP.S(48))
	footer:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	local close = footer:Add("MRPButton")
	close:Dock(RIGHT)
	close:SetLabel("Terminé")
	close:SizeToLabel()
	close.DoClick = function() f:Close() end

	local hint = footer:Add("MRPLabel")
	hint:Dock(FILL)
	hint:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)
	hint:SetRole("Small")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Cliquez une touche puis appuyez sur la nouvelle. Échap annule, la croix la retire.")

	local list = f.Body:Add("MRPScrollPanel")
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	K.Build(list, { focus = focus })

	f:Open()
end

 
concommand.Add("mrp_touches", function(_, _, args) K.Open(args and args[1]) end)

