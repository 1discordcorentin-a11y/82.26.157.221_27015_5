-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_talkie/cl_menu.lua












local T = MRP_Talkie

local ICONS = {
	police = "shield",
	cmd    = "star",
	ems    = "medkit",
	inter  = "users",
}

local function add(parent, class)
	local p = parent:Add(class)
	p:Dock(TOP)
	return p
end

local function section(parent, text)
	local t = add(parent, "MRPSectionTitle")
	t:SetText(text)
	t:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))
	return t
end

local function hint(parent, text)
	local l = add(parent, "MRPLabel")
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	l:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	return l
end

local function channelItem(parent, id, selected, onClick)
	local ch = T.ById[id]

	local item = add(parent, "MRPListItem")
	item:SetLabel(ch and ch.label or ("Bande libre " .. T.FreqOf(id)))
	item:SetMeta(T.FreqOf(id))
	item:SetIcon(ch and ICONS[id] or "mic")
	item:SetSelected(selected)
	item:DockMargin(0, 0, 0, MRP.S(MRP.Space.XXS))
	item.DoClick = onClick

	return item
end

 
local function freeRow(parent, current, buttonLabel, command)
	 
	 
	local row = add(parent, "Panel")
	row:SetTall(MRP.S(54))
	row.Paint = nil
	row:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)

	local entry = row:Add("MRPTextEntry")
	entry:Dock(FILL)
	entry:SetPlaceholder("140.0 à 149.9")
	entry:SetIcon("mic")
	entry:SetSuffix("MHz")

	local tenths = T.FreeTenths(current or "")
	if tenths then entry:SetValue(string.format("%.1f", tenths / 10)) end

	local btn = row:Add("MRPButton")
	btn:Dock(RIGHT)
	btn:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
	btn:SetVariant("secondary")
	btn:SetLabel(buttonLabel)
	btn:SizeToLabel()

	local function submit()
		local id = T.FreeId(entry:GetValue())

		if not id then
			MRP.Notify("Fréquence invalide : de 140.0 à 149.9", "warning")
			return
		end

		RunConsoleCommand(command, id)
	end

	btn.DoClick = submit
	entry.OnEnter = submit

	return row
end

 
local function signature(me)
	return table.concat({
		T.ChannelOf(me) or "-", T.ScanOf(me) or "-",
		tostring(T.HasService(me)), tostring(T.HasTalkie(me)), tostring(T.HasScanner(me)),
		tostring(MRP.Keys and MRP.Keys.Get("talkie_ptt") or 0),
		tostring(T.FreeEnabled()), tostring(T.PushToTalk()),
	}, "|")
end

local function build(f, me)
	local body = f.Content
	body:Clear()

	local chan = T.ChannelOf(me)
	local scan = T.ScanOf(me)

	local service = T.HasService(me)
	local talkie = T.HasTalkie(me)
	local scanner = T.HasScanner(me)

	if not (service or talkie or scanner) then
		local empty = add(body, "MRPEmptyState")
		empty:SetTall(MRP.S(220))
		empty:SetIcon("mic")
		empty:SetTitle("Aucune radio")
		empty:SetDescription("Les métiers de service reçoivent un talkie à la prise de poste.")
		return
	end

	 
	 
	if service then
		section(body, "Canaux")

		for _, ch in ipairs(T.Channels) do
			if T.ServiceAllows(me, ch) then
				channelItem(body, ch.id, chan == ch.id, function()
					RunConsoleCommand("mrp_talkie_tune", ch.id)
				end):SetTooltip(ch.help)
			end
		end
	end

	if (service or talkie) and T.FreeEnabled() then
		section(body, "Bande libre")
		hint(body, "Cent canaux ouverts à tous les talkies. N'importe qui peut s'y régler, et un scanner les capte.")

		if T.FreeTenths(chan or "") then
			channelItem(body, chan, true, function() end)
		end

		freeRow(body, chan, "Régler", "mrp_talkie_tune")
	end

	if (service or talkie) and chan then
		local off = add(body, "MRPButton")
		off:SetVariant("ghost")
		off:SetIcon("close")
		off:SetLabel("Éteindre la radio")
		off:SetTall(MRP.S(40))
		off:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		off.DoClick = function() RunConsoleCommand("mrp_talkie_tune", "off") end
	end

	 
	if scanner then
		section(body, "Scanner")
		hint(body, "Écoute seulement.")

		for _, ch in ipairs(T.Channels) do
			if ch.scannable then
				channelItem(body, ch.id, scan == ch.id, function()
					RunConsoleCommand("mrp_talkie_scan", ch.id)
				end)
			end
		end

		if T.FreeTenths(scan or "") then
			channelItem(body, scan, true, function() end)
		end

		if T.FreeEnabled() then freeRow(body, scan, "Écouter", "mrp_talkie_scan") end

		if scan then
			local off = add(body, "MRPButton")
			off:SetVariant("ghost")
			off:SetIcon("close")
			off:SetLabel("Couper le scanner")
			off:SetTall(MRP.S(40))
			off:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
			off.DoClick = function() RunConsoleCommand("mrp_talkie_scan", "off") end
		end
	end

	 
	 
	if T.PushToTalk() then
		section(body, "Touches")

		local code = MRP.Keys and MRP.Keys.Get("talkie_ptt") or 0
		hint(body, code > 0
			and ("Parler à la radio : " .. MRP.Keys.Name(code) .. ". Ou en console : bind <touche> +mrp_talkie")
			or "Aucune touche pour parler à la radio. Choisissez-en une, ou en console : bind <touche> +mrp_talkie")

		local keys = add(body, "MRPButton")
		keys:SetVariant(code > 0 and "outline" or "primary")
		keys:SetIcon("keyboard")
		keys:SetLabel("Choisir mes touches")
		keys:SetTall(MRP.S(40))
		keys.DoClick = function()
			if MRP.Keys then MRP.Keys.Open("Radio") end
		end
	end

	 
	if chan and T.ById[chan] and T.ServiceAllows(me, T.ById[chan]) then
		section(body, "Urgence")
		hint(body, "Alerte le canal " .. T.ById[chan].label .. " avec votre position.")

		local sos = add(body, "MRPButton")
		sos:SetVariant("danger")
		sos:SetIcon("warning")
		sos:SetLabel("Bouton d'urgence")
		sos:SetTall(MRP.S(44))
		sos.DoClick = function()
			RunConsoleCommand("mrp_talkie_urgence")
			f:Close()
		end
	end
end








local MAX_FRAC, MAX_H = 0.66, 820

local function fit(f)
	if not IsValid(f) or not IsValid(f.Content) then return end

	local scroll = f.Content
	local canvas = scroll:GetCanvas()

	f:InvalidateLayout(true)
	f.Body:InvalidateLayout(true)
	scroll:InvalidateLayout(true)
	canvas:InvalidateLayout(true)

	local content = 0

	for _, child in ipairs(canvas:GetChildren()) do
		if IsValid(child) and child:IsVisible() then
			child:InvalidateLayout(true)

			local _, top, _, bottom = child:GetDockMargin()
			content = content + child:GetTall() + top + bottom
		end
	end

	local h = f:HeaderHeight() + f:BodyPadding() * 2 + content
	h = math.min(math.ceil(h), math.floor(math.min(ScrH() * MAX_FRAC, MRP.S(MAX_H))))

	if f:GetTall() ~= h then
		f:SetTall(h)
		f:SetY(math.floor((ScrH() - h) / 2))
	end
end

local function rebuild(f, me)
	build(f, me)
	fit(f)
	timer.Simple(0, function() fit(f) end)
end

function T.OpenMenu()
	if IsValid(T.Frame) then
		T.Frame:Close()
		return
	end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	 
	 
	if not T.HasAny(me) then
		MRP.Notify({ title = "Radio", text = "Vous n'avez pas de talkie-walkie sur vous.", kind = "warning", icon = "mic", life = 4 })
		return
	end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Radio")
	f:SetSubtitle(T.HasService(me) and "Radio de service" or (T.HasTalkie(me) and "Talkie-walkie" or "Scanner de fréquences"))
	f:SetResponsiveSize(0.3, 0.66, 440, 480, 580, 820)
	if f.SetVeil then f:SetVeil(false) end
	f:Open()

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	f.Content = scroll

	T.Frame = f

	local sig = signature(me)
	rebuild(f, me)

	 
	local nextCheck = 0
	local think = f.Think

	f.Think = function(self, ...)
		if think then think(self, ...) end

		if RealTime() < nextCheck then return end
		nextCheck = RealTime() + 0.25

		 
		if not T.HasAny(me) then
			self:Close()
			return
		end

		local now = signature(me)
		if now ~= sig then
			sig = now
			rebuild(self, me)
		end
	end
end

