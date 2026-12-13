-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/cl_ui.lua

















MRP.IconImage("music", MRP.IconFile("music", "music_note.png"))

 
local function scroller(parent)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)
	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)
	return column
end

local function hint(column, text, color)
	local l = column:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(color or MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	return l
end

 
 
 
 
local function row(column, opts)
	local p = column:Add("MRPPanel")
	p:SetVariant("surface")
	p:SetRadius(MRP.Radius.MD)
	p:SetTall(MRP.S(58))

	local btn
	if opts.button then
		btn = vgui.Create("MRPButton", p)
		btn:SetButtonSize("sm")
		btn:SetVariant(opts.variant or "secondary")
		btn:SetLabel(opts.button)
		btn:SetIcon(opts.buttonIcon)
		btn:SizeToLabel()
		btn.DoClick = opts.onClick
		btn:SetEnabled(opts.enabled ~= false)
	end

	p.PerformLayout = function(_, w, h)
		if IsValid(btn) then btn:SetPos(w - btn:GetWide() - MRP.S(MRP.Space.SM), (h - btn:GetTall()) / 2) end
	end
	p.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local s = MRP.S(20)
		MRP.Icon("music", pad, (h - s) / 2, s, opts.on and MRP.Color.Success or MRP.Color.TextSoft)
		local x = pad + s + MRP.S(MRP.Space.SM)
		local room = w - x - pad - (IsValid(btn) and btn:GetWide() + MRP.S(MRP.Space.SM) or 0)
		if opts.subtitle then
			MRP.Draw.Text(MRP.Truncate(opts.title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong, x, h / 2 - MRP.S(1),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(opts.subtitle, MRP.Font.Small, x, h / 2 + MRP.S(2),
				opts.on and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		else
			MRP.Draw.Text(MRP.Truncate(opts.title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong, x, h / 2,
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	return p, btn
end

MRP_Radio.UI = { scroller = scroller, hint = hint, row = row }

 
local picker

function MRP_Radio.OpenPicker(opts)
	if IsValid(picker) then picker:Close() end

	local f = vgui.Create("MRPFrame")
	picker = f
	f:SetIcon(opts.icon or "music")
	f:SetTitle(opts.title or "Radio")
	f:SetSubtitle(opts.subtitle or "")
	f:SetResponsiveSize(0.34, 0.66, 500, 480, 720, 820)
	 
	f:SetVeil(false)

	 
	local bar = vgui.Create("Panel", f.Body)
	bar:Dock(BOTTOM)
	bar:SetTall(MRP.S(64))
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	local slider = vgui.Create("MRPSlider", bar)
	slider:Dock(FILL)
	slider:SetLabel("Votre volume")
	slider:SetMin(0)
	slider:SetMax(100)
	slider:SetDecimals(0)
	slider:SetSuffix(" %")
	slider:SetValue(math.Round(MRP_Radio.Volume() * 100), true)
	slider.OnValueChanged = function(_, v)
		RunConsoleCommand("mrp_radio_volume", tostring(math.Clamp(v / 100, 0, 1)))
	end

	local body = vgui.Create("Panel", f.Body)
	body:Dock(FILL)

	local shown
	local function build()
		body:Clear()
		local column = scroller(body)
		local current = opts.current() or ""
		shown = current

		if not opts.canControl then hint(column, opts.readOnly or "Vous écoutez seulement. Votre volume, lui, est à vous.") end

		local st = MRP_Radio.ByID(current)
		row(column, {
			title = st and st.name or "Éteinte", subtitle = st and "En cours" or "Choisissez une station", on = st ~= nil,
			button = (st and opts.canControl) and "Éteindre" or nil, buttonIcon = "close", variant = "ghost",
			onClick = function() opts.onPick("") end,
		})

		local title = column:Add("MRPSectionTitle")
		title:SetText("Stations")
		for _, r in ipairs(MRP_Radio.Stations()) do
			local on = r.id == current
			row(column, {
				title = r.name, subtitle = on and "En cours" or nil, on = on,
				button = (not on) and "Écouter" or nil, buttonIcon = "check",
				enabled = opts.canControl,
				onClick = function() opts.onPick(r.id) end,
			})
		end
	end
	build()

	 
	 
	local baseThink = f.Think
	f.Think = function(self)
		baseThink(self)
		if self.m_closing then return end
		if opts.valid and not opts.valid() then return self:Close() end
		if (opts.current() or "") ~= shown then build() end
	end

	f:Open()
	return f
end

 
local editor

function MRP_Radio.OpenEditor()
	if IsValid(editor) then editor:Close() end

	local f = vgui.Create("MRPFrame")
	editor = f
	f:SetTitle("Stations de radio")
	f:SetSubtitle("Nom et adresse du flux (MP3 ou OGG direct)")
	f:SetIcon("music")
	f:SetResponsiveSize(0.5, 0.78, 700, 540, 980, 900)

	local list = {}
	for _, r in ipairs(MRP_Radio.Stations()) do list[#list + 1] = { name = r.name, url = r.url } end

	local column
	 
	 
	local function sync()
		for _, r in ipairs(list) do
			if IsValid(r.nameEntry) then r.name = r.nameEntry:GetValue() end
			if IsValid(r.urlEntry) then r.url = r.urlEntry:GetValue() end
		end
	end

	local function refresh()
		column:Clear()
		hint(column, "Un lien de page (YouTube, Spotify, site de la radio) ne marche pas : il faut l'adresse du flux lui-même. 30 stations au plus. Une station retirée se tait partout où elle passait.")
		for i, r in ipairs(list) do
			local card = column:Add("MRPPanel")
			card:SetVariant("surface")
			card:SetRadius(MRP.Radius.MD)
			card:SetTall(MRP.S(64))
			local name = vgui.Create("MRPTextEntry", card)
			name:SetPlaceholder("Nom")
			name:SetValue(r.name or "")
			r.nameEntry = name
			local url = vgui.Create("MRPTextEntry", card)
			url:SetPlaceholder("https://…/flux.mp3")
			url:SetValue(r.url or "")
			r.urlEntry = url
			local del = vgui.Create("MRPIconButton", card)
			del:SetIcon("trash")
			del.DoClick = function() sync() table.remove(list, i) refresh() end
			card.PerformLayout = function(_, w, h)
				local pad, gap = MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM)
				local dw = MRP.S(36)
				local inner = w - pad * 2 - dw - gap
				local nw = math.floor(inner * 0.3)
				name:SetPos(pad, (h - name:GetTall()) / 2) name:SetWide(nw)
				url:SetPos(pad + nw + gap, (h - url:GetTall()) / 2) url:SetWide(inner - nw - gap)
				del:SetSize(dw, dw) del:SetPos(w - pad - dw, (h - dw) / 2)
			end
		end
	end

	local bar = vgui.Create("MRPRow", f.Body)
	bar:Dock(BOTTOM)
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	bar:SetGap(MRP.Space.SM)
	bar:SetAlign("right")
	local function button(label, icon, variant, fn)
		local b = bar:Add("MRPButton")
		b:SetVariant(variant) b:SetLabel(label) b:SetIcon(icon) b:SizeToLabel()
		b.DoClick = fn
	end
	button("Valeurs de départ", "refresh", "ghost", function()
		list = {}
		for _, r in ipairs(MRP_Radio.Config.DefaultStations) do list[#list + 1] = { name = r.name, url = r.url } end
		refresh()
	end)
	button("Ajouter", "plus", "secondary", function()
		if #list >= MRP_Radio.Config.MaxStations then return MRP.Notify("30 stations au plus.", "warning") end
		sync()
		list[#list + 1] = { name = "", url = "" }
		refresh()
	end)
	button("Enregistrer", "check", "primary", function()
		sync()
		local payload = {}
		for _, r in ipairs(list) do
			local name, url = string.Trim(r.name or ""), string.Trim(r.url or "")
			if name ~= "" or url ~= "" then payload[#payload + 1] = { name = name, url = url } end
		end
		local kept = #MRP_Radio.Clean(payload)
		if kept < #payload then
			return MRP.Notify(("%d station(s) illisible(s) : un nom, et une adresse qui commence par https://."):format(#payload - kept), "danger")
		end
		net.Start("mrp_radio.Save")
		MRP.Net.WriteTable(payload)
		net.SendToServer()
		f:Close()
	end)

	column = scroller(f.Body)
	refresh()
	f:Open()
end

