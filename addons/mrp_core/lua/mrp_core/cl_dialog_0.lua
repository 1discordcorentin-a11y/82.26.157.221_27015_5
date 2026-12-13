-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_dialog.lua






















local WIDTH = 420
local PADDING = MRP.Space.LG

 
 
 
local function baseDialog(title, subtitle)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle)
	frame:SetBodyPadding(PADDING)
	frame:SetDraggable(false)

	 
	 
	frame:SetSize(MRP.S(WIDTH), MRP.S(200))

	return frame
end

 
 
 
 
local function layout(frame)
	frame:InvalidateLayout(true)
	frame.Body:InvalidateLayout(true)
end

 
 
 
 
 
local function present(frame)
	layout(frame)

	local tall = 0

	for _, child in ipairs(frame.Body:GetChildren()) do
		if child:IsVisible() then
			local _, top, _, bottom = child:GetDockMargin()

			tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
		end
	end

	local total = frame:HeaderHeight() + frame:BodyPadding() * 2 + tall

	 
	 
	frame:SetTall(math.min(total, ScrH() * 0.9))

	frame:Open()

	return frame
end

 
 
 
local function footer(parent, confirmLabel, confirmVariant, onConfirm, onCancel, cancelLabel)
	local row = vgui.Create("Panel", parent)
	row:Dock(BOTTOM)
	row:SetTall(MRP.S(44))
	row:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	row.Paint = function() end

	local confirm = vgui.Create("MRPButton", row)
	confirm:Dock(RIGHT)
	confirm:SetVariant(confirmVariant or "primary")
	confirm:SetLabel(confirmLabel or "Confirmer")
	confirm:SizeToLabel(MRP.Space.MD)
	confirm.DoClick = onConfirm

	local cancel = vgui.Create("MRPButton", row)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel(cancelLabel or "Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = onCancel

	return row, confirm, cancel
end

 
 
 

 
 
 
 
function MRP.Confirm(title, message, onConfirm, opts)
	opts = opts or {}

	local frame = baseDialog(title, nil)

	local text = vgui.Create("MRPLabel", frame.Body)
	text:Dock(TOP)
	text:SetRole("Body")
	text:SetColor(MRP.Color.TextSoft)
	text:SetWrap(true)
	text:SetText(message or "")

	footer(frame.Body, opts.confirmLabel, opts.variant, function()
		frame:Close()

		if onConfirm then onConfirm() end
	end, function()
		frame:Close()

		if opts.onCancel then opts.onCancel() end
	end, opts.cancelLabel)

	 
	 
	layout(frame)
	text:SizeToContentsY()

	return present(frame)
end

 
 
 

 
 
 
 
 
 
 
 
function MRP.Prompt(title, label, onConfirm, opts)
	opts = opts or {}

	local frame = baseDialog(title, opts.subtitle)

	local caption

	if label then
		caption = vgui.Create("MRPLabel", frame.Body)
		caption:Dock(TOP)
		caption:SetRole("Small")
		caption:SetColor(MRP.Color.TextMuted)
		caption:SetWrap(true)
		caption:SetText(label)
		caption:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	end

	local entry = vgui.Create("MRPTextEntry", frame.Body)
	entry:Dock(TOP)
	entry:SetPlaceholder(opts.placeholder or "")
	entry:SetSuffix(opts.suffix)

	if opts.numeric then entry:SetNumeric(true) end
	if opts.default then entry:SetValue(tostring(opts.default)) end

	entry:RequestFocus()

	local function validate()
		local raw = entry:GetValue()

		if opts.numeric then
			local n = tonumber(raw)

			if not n then
				return MRP.Notify("Veuillez saisir un nombre.", "warning")
			end

			if opts.min and n < opts.min then
				return MRP.Notify(("Minimum : %s"):format(MRP.Number(opts.min)), "warning")
			end

			if opts.max and n > opts.max then
				return MRP.Notify(("Maximum : %s"):format(MRP.Number(opts.max)), "warning")
			end

			raw = n
		elseif raw == "" and not opts.allowEmpty then
			return MRP.Notify("Veuillez remplir le champ.", "warning")
		end

		if opts.keepOpen then
			if onConfirm then onConfirm(raw, frame, entry) end
			return
		end

		frame:Close()

		if onConfirm then onConfirm(raw) end
	end

	entry.OnEnter = validate

	footer(frame.Body, opts.confirmLabel or "Valider", nil, validate, function()
		frame:Close()

		if opts.onCancel then opts.onCancel() end
	end, opts.cancelLabel)

	if caption then
		layout(frame)
		caption:SizeToContentsY()
	end

	present(frame)

	return frame, entry
end

 
 
 

 
 
 
 
 
 
 
 
 
function MRP.ChooseJobs(title, current, onConfirm, opts)
	opts = opts or {}

	if not (MRP.ConfigUI and MRP.ConfigUI.JobPick) then return end

	 
	 
	local frame = baseDialog(title, opts.subtitle or (MRP.JobsEmptyText and MRP.JobsEmptyText(opts.empty))
		or "Cochez les métiers concernés.")
	local value = istable(current) and table.concat(current, ", ") or tostring(current or "")

	layout(frame)

	MRP.ConfigUI.JobPick(frame.Body, { maxrows = 64 }, {
		get = function() return value end,
		push = function(v) value = v end,
	})

	footer(frame.Body, opts.confirmLabel or "Valider", "primary", function()
		frame:Close()

		local list = {}

		for cmd in string.gmatch(value, "[^,]+") do list[#list + 1] = string.Trim(cmd) end

		if onConfirm then onConfirm(value, list) end
	end, function()
		frame:Close()

		if opts.onCancel then opts.onCancel() end
	end)

	return present(frame)
end

 
 
 
 
 
 
 
 
 
 
function MRP.ChooseMany(title, choices, onConfirm, opts)
	opts = opts or {}

	local frame = baseDialog(title, opts.subtitle)

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:SetPlaceholder(opts.placeholder or "Rechercher...")
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local itemH = MRP.S(34)
	local gap = MRP.S(MRP.Space.XS)
	local rows = math.Clamp(#choices, 1, 10)

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(TOP)
	list:SetItemSpacing(MRP.Space.XS)
	list:SetTall(rows * itemH + (rows - 1) * gap)

	local boxes, checked = {}, {}
	local _, confirm

	local function count()
		local n = 0
		for _ in pairs(checked) do n = n + 1 end
		return n
	end

	local function relabel()
		if not IsValid(confirm) then return end

		local n = count()

		confirm:SetLabel(n > 0 and ("%s (%d)"):format(opts.confirmLabel or "Ajouter", n) or (opts.confirmLabel or "Ajouter"))
		confirm:SizeToLabel(MRP.Space.MD)
		confirm:SetEnabled(n > 0 or opts.allowEmpty == true)
		confirm:GetParent():InvalidateLayout(true)
	end

	for i, choice in ipairs(choices) do
		local box = list:Add("MRPCheckBox")
		box:SetLabel(choice.label or tostring(choice.data))
		box.OnChange = function(_, on)
			checked[i] = on or nil
			relabel()
		end

		if isfunction(opts.checked) and opts.checked(choice.data) then
			box:SetChecked(true, true)
			checked[i] = true
		end

		boxes[i] = { panel = box, text = string.lower((choice.search or "") .. " " .. (choice.label or "")) }
	end

	 
	search.OnSearch = function(_, text)
		text = string.lower(string.Trim(text or ""))

		for _, b in ipairs(boxes) do
			b.panel:SetVisible(text == "" or string.find(b.text, text, 1, true) ~= nil)
		end

		list:GetCanvas():InvalidateLayout(true)
		list:InvalidateLayout(true)
	end

	_, confirm = footer(frame.Body, opts.confirmLabel or "Ajouter", "primary", function()
		local out = {}

		for i, choice in ipairs(choices) do
			if checked[i] then out[#out + 1] = choice.data end
		end

		if #out == 0 and opts.allowEmpty ~= true then return end

		frame:Close()

		if onConfirm then onConfirm(out) end
	end, function()
		frame:Close()

		if opts.onCancel then opts.onCancel() end
	end)

	relabel()
	search:RequestFocus()

	return present(frame)
end

function MRP.Choose(title, choices, onConfirm, opts)
	opts = opts or {}

	local frame = baseDialog(title, opts.subtitle)

	local itemH = MRP.S(38)
	local gap = MRP.S(MRP.Space.XS)

	 
	 
	 
	local rows = math.min(#choices, 6)

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(TOP)
	list:SetItemSpacing(MRP.Space.XS)
	list:SetTall(rows * itemH + math.max(0, rows - 1) * gap)

	for i, choice in ipairs(choices) do
		local label = isstring(choice) and choice or choice.label
		local data = isstring(choice) and choice or choice.data

		local btn = list:Add("MRPButton")
		btn:SetVariant("secondary")
		btn:SetLabel(label)
		btn:SetIcon(not isstring(choice) and choice.icon or nil)
		btn:SetTall(itemH)

		btn.DoClick = function()
			frame:Close()

			if onConfirm then onConfirm(i, label, data) end
		end
	end

	 
	 
	local bar = vgui.Create("Panel", frame.Body)
	bar:Dock(BOTTOM)
	bar:SetTall(MRP.S(34))
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	bar.Paint = function() end

	local cancel = vgui.Create("MRPButton", bar)
	cancel:Dock(RIGHT)
	cancel:SetVariant("ghost")
	cancel:SetButtonSize("sm")
	cancel:SetLabel(opts.cancelLabel or "Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function()
		frame:Close()

		if opts.onCancel then opts.onCancel() end
	end

	return present(frame)
end

