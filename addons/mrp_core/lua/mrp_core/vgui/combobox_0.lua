-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/combobox.lua







local PANEL = {}

AccessorFunc(PANEL, "m_placeholder", "Placeholder")
AccessorFunc(PANEL, "m_radius",      "Radius")
AccessorFunc(PANEL, "m_icon",        "Icon")

function PANEL:Init()
	self.m_placeholder = "Choisir..."
	self.m_radius = MRP.Radius.MD
	self.m_icon = nil

	self.m_choices = {}
	self.m_selected = nil

	self:SetTall(MRP.S(54))
	self:SetCursor("hand")
end

 
 
 
 
function PANEL:AddChoice(text, data, select)
	local entry = { text = text, data = data }

	self.m_choices[#self.m_choices + 1] = entry

	if select then self:SelectEntry(entry, true) end

	return entry
end

function PANEL:Clear()
	self.m_choices = {}
	self.m_selected = nil
	self:CloseMenu()
end

function PANEL:SelectEntry(entry, silent)
	self.m_selected = entry

	if not silent then
		self:OnSelect(entry.text, entry.data)
	end
end

 
function PANEL:ChooseOptionID(id, silent)
	local entry = self.m_choices[id]

	if entry then self:SelectEntry(entry, silent) end
end

 
function PANEL:ChooseByData(data, silent)
	for _, entry in ipairs(self.m_choices) do
		if entry.data == data then
			return self:SelectEntry(entry, silent)
		end
	end
end

 
function PANEL:GetSelected()
	if not self.m_selected then return nil, nil end

	return self.m_selected.text, self.m_selected.data
end

 
function PANEL:OnSelect(text, data) end

function PANEL:IsMenuOpen()
	return IsValid(self.m_menu)
end

function PANEL:CloseMenu()
	local menu = self.m_menu
	self.m_menu = nil

	if not IsValid(menu) then return end

	 
	 
	 
	menu.Think = nil
	menu:SetMouseInputEnabled(false)

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(menu) then
			menu:SetAlpha((1 - v) * 255)
		end
	end, function()
		if IsValid(menu) then menu:Remove() end
	end, menu)
end

function PANEL:OpenMenu()
	self:CloseMenu()

	if #self.m_choices == 0 then return end

	local gap = MRP.S(4)
	local x, y = self:LocalToScreen(0, self:GetTall() + gap)
	local rowH = MRP.S(48)
	local maxH = MRP.S(360)
	local height = math.min(#self.m_choices * rowH + MRP.S(8), maxH)

	 
	local upwards = y + height > ScrH()

	if upwards then
		y = y - height - self:GetTall() - gap * 2
	end

	local menu = vgui.Create("MRPScrollPanel")
	menu:SetSize(self:GetWide(), height)
	menu:SetPos(x, y)
	menu:MakePopup()
	 
	 
	 
	menu:SetDrawOnTop(true)
	menu:MoveToFront()
	menu:SetKeyboardInputEnabled(false)
	menu:DockPadding(MRP.S(4), MRP.S(4), MRP.S(4), MRP.S(4))

	menu.Paint = function(_, w, h)
		MRP.Draw.Shadow(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Elevation.High)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Elevated)
		MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
	end

	 
	 
	 
	 
	menu.Think = function(pnl)
		if not IsValid(self) then pnl:Remove() return end

		if not pnl:IsHovered() and not self:IsHovered()
			and not pnl:IsChildHovered() and input.IsMouseDown(MOUSE_LEFT) then
			self:CloseMenu()
		end
	end

	for i, entry in ipairs(self.m_choices) do
		local row = vgui.Create("DButton", menu:GetCanvas())
		row:Dock(TOP)
		row:SetTall(rowH)
		row:SetText("")
		row:SetCursor("hand")

		row.Paint = function(pnl, w, h)
			local hover = MRP.Motion(pnl, "hover", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
			local current = self.m_selected == entry

			if hover > 0.01 or current then
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.SM),
					current and MRP.Color.PrimarySoft
						or MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
			end

			MRP.Draw.Text(MRP.Truncate(entry.text, MRP.Font.Body, w - MRP.S(24)),
				MRP.Font.Body, MRP.S(MRP.Space.MD), h / 2,
				current and MRP.Color.Text or MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if current then
				local s = MRP.S(19)
				MRP.Icon("check", w - s - MRP.S(MRP.Space.MD), (h - s) / 2, s, MRP.Color.Primary)
			end
		end

		row.DoClick = function()
			self:SelectEntry(entry)
			self:CloseMenu()
			MRP.Play("Select")
		end
	end

	 
	 
	local slide = MRP.S(8) * (upwards and 1 or -1)

	menu:SetAlpha(0)
	menu:SetPos(x, y + slide)

	MRP.Tween(MRP.Duration.Base, MRP.Ease.OutCubic, function(v)
		if IsValid(menu) then
			menu:SetAlpha(v * 255)
			menu:SetPos(x, y + slide * (1 - v))
		end
	end, nil, menu)

	self.m_menu = menu
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

	MRP.Play(self:IsMenuOpen() and "Close" or "Open")

	if self:IsMenuOpen() then
		self:CloseMenu()
	else
		self:OpenMenu()
	end
end

function PANEL:OnRemove()
	self:CloseMenu()
end

function PANEL:Paint(w, h)
	local open = self:IsMenuOpen()
	local hover = MRP.Motion(self, "hover", (self:IsHovered() or open) and 1 or 0, MRP.Speed.Fast)
	local r = MRP.S(self.m_radius)

	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))

	if open then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Primary)
	end

	local pad = MRP.S(MRP.Space.MD)
	local textX = pad

	if self.m_icon then
		local s = MRP.S(23)
		MRP.Icon(self.m_icon, pad, (h - s) / 2, s, MRP.Color.TextMuted)
		textX = pad + s + MRP.S(MRP.Space.SM)
	end

	local label = self.m_selected and self.m_selected.text or self.m_placeholder
	local col = self.m_selected and MRP.Color.Text or MRP.Color.TextDisabled

	MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Body, w - textX - MRP.S(34)),
		MRP.Font.Body, textX, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local s = MRP.S(21)
	local spin = MRP.Motion(self, "spin", open and 1 or 0, MRP.Speed.Fast)

	MRP.Icon(spin > 0.5 and "chevronup" or "chevrondown",
		w - s - pad, (h - s) / 2, s,
		MRP.Mix(MRP.Color.TextMuted, MRP.Color.Primary, hover))
end

vgui.Register("MRPComboBox", PANEL, "Panel")

