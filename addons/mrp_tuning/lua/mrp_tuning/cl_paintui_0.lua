-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_paintui.lua

















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
function T.GradientSwatch(look)
	local a = Color(look.a[1], look.a[2], look.a[3])
	local b = Color(look.b[1], look.b[2], look.b[3])

	if look.dir == 2 then
		 
		return { angle = 90, { col = b, pos = 0 }, { col = a, pos = 1 } }
	end

	return { angle = look.dir == 3 and 45 or 0, { col = a, pos = 0 }, { col = b, pos = 1 } }
end

local function toHex(c)
	return ("%02X%02X%02X"):format(c.r, c.g, c.b)
end

local function fromHex(text)
	local h = string.match(string.upper(text or ""), "^#?(%x%x%x%x%x%x)$")
	if not h then return nil end

	return Color(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
end

 
 
 
 
local function colorField(parent, title, initial, onChange)
	local box = vgui.Create("Panel", parent)

	local label = vgui.Create("MRPLabel", box)
	label:Dock(TOP)
	label:SetRole("SmallStrong")
	label:SetText(title)

	local hex = vgui.Create("MRPTextEntry", box)
	hex:Dock(BOTTOM)
	hex:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	hex:SetTall(MRP.S(40))
	hex:SetPlaceholder("Code couleur, ex. F5A27D")
	hex:SetMaximumCharCount(7)

	local area = vgui.Create("Panel", box)
	area:Dock(FILL)
	area:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)

	local hue = vgui.Create("DRGBPicker", area)
	hue:Dock(RIGHT)
	hue:SetWide(MRP.S(26))
	hue:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)

	local cube = vgui.Create("DColorCube", area)
	cube:Dock(FILL)

	local current = Color(initial.r, initial.g, initial.b)

	local function set(col, fromText)
		current = Color(col.r, col.g, col.b)

		if not fromText then hex:SetValue(toHex(current)) end

		onChange(current)
	end

	 
	local function setBase(col)
		local h = ColorToHSV(col)
		local base = HSVToColor(h, 1, 1)

		hue:SetRGB(base)
		cube:SetBaseRGB(base)
		cube:SetColor(col)
	end

	hue.OnChange = function(_, col)
		cube:SetBaseRGB(col)
		set(cube:GetRGB())
	end

	cube.OnUserChanged = function(_, col) set(col) end

	hex.OnChange = function()
		local col = fromHex(hex:GetValue())

		if col then
			setBase(col)
			set(col, true)
		end
	end

	setBase(current)
	hex:SetValue(toHex(current))

	return box
end

 
 
 
 
 
 
 
 
 
 
function T.OpenGradientComposer(look, onDone, opts)
	opts = opts or {}

	if IsValid(T.ComposerUI) then T.ComposerUI:Remove() end

	look = look or { a = { 245, 162, 125 }, b = { 237, 107, 82 }, dir = 1 }

	local state = {
		a = Color(look.a[1], look.a[2], look.a[3]),
		b = Color(look.b[1], look.b[2], look.b[3]),
		dir = look.dir or 1,
	}

	local function current()
		return {
			a = { state.a.r, state.a.g, state.a.b },
			b = { state.b.r, state.b.g, state.b.b },
			dir = state.dir,
		}
	end

	local function changed()
		if opts.onChange then opts.onChange(current()) end
	end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Dégradé sur mesure")
	frame:SetSubtitle("La voiture suit vos réglages")
	frame:SetDraggable(false)
	frame:SetSize(MRP.S(500), MRP.S(820))

	T.ComposerUI = frame

	local body = frame.Body
	local done = false

	 
	local footer = vgui.Create("Panel", body)
	footer:Dock(BOTTOM)
	footer:SetTall(MRP.S(44))
	footer:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	local ok = vgui.Create("MRPButton", footer)
	ok:Dock(RIGHT)
	ok:SetLabel("Utiliser ce dégradé")
	ok:SetIcon("check")
	ok:SizeToLabel()

	local cancel = vgui.Create("MRPButton", footer)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local dirBox = vgui.Create("MRPComboBox", body)
	dirBox:Dock(BOTTOM)
	dirBox:SetTall(MRP.S(40))
	dirBox:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	for _, d in ipairs(T.GradientDirs) do
		dirBox:AddChoice(d.name, d.id, d.id == state.dir)
	end

	dirBox.OnSelect = function(_, _, data)
		state.dir = tonumber(data) or 1
		changed()
	end

	 
	local preview = vgui.Create("Panel", body)
	preview:Dock(BOTTOM)
	preview:SetTall(MRP.S(36))
	preview:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	preview.Paint = function(_, w, h)
		local g = T.GradientSwatch(current())

		MRP.Draw.GradientRounded(0, 0, w, h, MRP.S(MRP.Radius.MD), g, g.angle)
		MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.S(MRP.Stroke.Thin), MRP.Color.Border)
	end

	 
	 
	local fields = vgui.Create("Panel", body)
	fields:Dock(FILL)

	local first = colorField(fields, "Couleur A (avant, ou bas)", state.a, function(c) state.a = c changed() end)
	local second = colorField(fields, "Couleur B (arrière, ou haut)", state.b, function(c) state.b = c changed() end)

	fields.PerformLayout = function(_, w, h)
		local gap = MRP.S(MRP.Space.LG)
		local half = math.floor((h - gap) / 2)

		first:SetPos(0, 0)
		first:SetSize(w, half)
		second:SetPos(0, half + gap)
		second:SetSize(w, h - half - gap)
	end

	ok.DoClick = function()
		done = true

		local c = current()
		frame:Close()

		if onDone then onDone(T.EncodeGradient(c.a, c.b, c.dir)) end
	end

	frame.OnClose = function()
		if not done and opts.onCancel then opts.onCancel() end
	end

	frame:Open()

	 
	 
	local anchor = opts.anchor

	if IsValid(anchor) then
		local ax, ay = anchor:LocalToScreen(0, 0)
		local aw, ah = anchor:GetSize()
		local w = math.max(MRP.S(460), aw)
		local h = math.min(math.max(MRP.S(700), ah), ScrH() - MRP.S(40))

		frame:SetSize(w, h)
		frame:SetPos(math.Clamp(ax + aw - w, 0, ScrW() - w), math.Clamp(ay + (ah - h) / 2, 0, ScrH() - h))
	end

	changed()
end

