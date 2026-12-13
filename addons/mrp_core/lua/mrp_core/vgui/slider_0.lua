-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/slider.lua























local PANEL = {}

AccessorFunc(PANEL, "m_label",    "Label")
AccessorFunc(PANEL, "m_min",      "Min")
AccessorFunc(PANEL, "m_max",      "Max")
AccessorFunc(PANEL, "m_decimals", "Decimals")
AccessorFunc(PANEL, "m_suffix",   "Suffix")
AccessorFunc(PANEL, "m_gradient", "Gradient")

function PANEL:Init()
	self.m_label = nil
	self.m_min = 0
	self.m_max = 100
	self.m_decimals = 0
	self.m_suffix = nil
	 
	 
	self.m_gradient = nil
	self.m_value = 0
	self.m_dragging = false
	self.m_pressValue = 0

	self:SetTall(MRP.S(50))
	self:SetCursor("hand")
end

function PANEL:SetValue(value, silent)
	value = math.Clamp(tonumber(value) or 0, self.m_min, self.m_max)

	if self.m_decimals == 0 then
		value = math.Round(value)
	else
		value = math.Round(value, self.m_decimals)
	end

	if value == self.m_value then return self end

	self.m_value = value

	if not silent then self:OnValueChanged(value) end

	return self
end

function PANEL:GetValue()
	return self.m_value
end

 
function PANEL:OnValueChanged(value) end

 
 
 
function PANEL:OnValueCommitted(value) end

 
function PANEL:IsDragging()
	return self.m_dragging == true
end

 
function PANEL:GetFraction()
	local span = self.m_max - self.m_min

	return span > 0 and (self.m_value - self.m_min) / span or 0
end

function PANEL:TrackGeometry()
	local w = self:GetWide()
	local pad = MRP.S(MRP.Space.SM)

	return pad, w - pad * 2
end

function PANEL:ValueFromCursor()
	local x = self:CursorPos()
	local trackX, trackW = self:TrackGeometry()

	local frac = math.Clamp((x - trackX) / math.max(1, trackW), 0, 1)

	self:SetValue(self.m_min + frac * (self.m_max - self.m_min))
end

 
function PANEL:IsEditing()
	return IsValid(self.m_entry)
end

function PANEL:FormatValue()
	return (self.m_decimals > 0 and ("%." .. self.m_decimals .. "f") or "%d")
		:format(self.m_value)
end

 
function PANEL:ValueRect()
	if not self.m_label then return end

	local font = MRP.Font.SmallStrong
	local pad = MRP.S(MRP.Space.XS)
	local tw = MRP.TextWidth(self:FormatValue() .. (self.m_suffix or ""), font)
	local w = math.max(tw, MRP.S(40)) + pad * 2

	return self:GetWide() - w + pad, 0, w, MRP.S(23)
end

function PANEL:OverValue()
	local x, y, w, h = self:ValueRect()

	if not x then return false end

	local cx, cy = self:CursorPos()

	return cx >= x - MRP.S(4) and cx <= x + w and cy >= y and cy <= y + h
end

 
function PANEL:BeginEdit()
	if self:IsEditing() then return end

	local w = math.max(MRP.TextWidth(self:FormatValue(), MRP.Font.SmallStrong)
		+ MRP.S(MRP.Space.MD) * 3, MRP.S(120))

	local entry = vgui.Create("MRPTextEntry", self)
	entry:SetSize(w, MRP.S(28))
	entry:SetPos(self:GetWide() - w, 0)
	entry:SetRadius(MRP.Radius.SM)
	entry:SetRole("SmallStrong")
	entry:SetNumeric(true)
	if self.m_suffix then entry:SetSuffix(self.m_suffix) end
	entry:SetValue(self:FormatValue())

	 
	 
	entry.OnEnter = function() self:EndEdit(true) end
	entry.OnLoseFocus = function() self:EndEdit(true) end

	self.m_entry = entry

	entry:RequestFocus()
	entry:SelectAllText(true)
end

 
function PANEL:EndEdit(apply)
	local entry = self.m_entry

	if not IsValid(entry) then return end

	self.m_entry = nil

	local text = entry:GetValue()

	 
	entry:SetVisible(false)
	timer.Simple(0, function() if IsValid(entry) then entry:Remove() end end)

	if not apply then return end

	local value = tonumber((tostring(text):gsub(",", ".")))

	if not value then return end

	local before = self.m_value

	self:SetValue(value)

	if self.m_value ~= before then self:OnValueCommitted(self.m_value) end
end

function PANEL:OnRemove()
	self:EndEdit(false)
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

	if self:IsEditing() then
		self:EndEdit(true)
		return
	end

	if self:OverValue() then
		self:BeginEdit()
		return
	end

	self.m_dragging = true
	self.m_pressValue = self.m_value

	self:MouseCapture(true)
	self:ValueFromCursor()
end

function PANEL:OnMouseReleased()
	if not self.m_dragging then return end

	self.m_dragging = false
	self:MouseCapture(false)

	 
	 
	if self.m_value == self.m_pressValue then return end

	self:OnValueCommitted(self.m_value)
end

function PANEL:OnCursorMoved()
	if self.m_dragging then
		self:ValueFromCursor()
		return
	end

	self:SetCursor(self:OverValue() and "beam" or "hand")
end

function PANEL:Paint(w, h)
	local hover = MRP.Motion(self, "hover",
		(self:IsHovered() or self.m_dragging) and 1 or 0, MRP.Speed.Fast)

	local labelH = 0

	if self.m_label then
		labelH = MRP.S(23)

		MRP.Draw.Text(self.m_label, MRP.Font.Small, 0, 0, MRP.Color.TextSoft)

		if not self:IsEditing() then
			 
			local over = MRP.Motion(self, "valueHover",
				(not self.m_dragging and self:IsHovered() and self:OverValue()) and 1 or 0,
				MRP.Speed.Fast)

			if over > 0.01 then
				local vx, vy, vw, vh = self:ValueRect()

				MRP.Draw.RoundedBox(vx - MRP.S(4), vy, vw + MRP.S(4), vh, MRP.S(MRP.Radius.SM),
					MRP.Alpha(MRP.Color.ControlBgHover, 255 * over))
			end

			MRP.Draw.Text(self:FormatValue() .. (self.m_suffix or ""), MRP.Font.SmallStrong, w, 0,
				MRP.Color.Text, TEXT_ALIGN_RIGHT)
		end
	end

	local trackX, trackW = self:TrackGeometry()
	local trackH = MRP.S(10)
	local trackY = labelH + (h - labelH - trackH) / 2

	MRP.Draw.RoundedBox(trackX, trackY, trackW, trackH, trackH / 2, MRP.Color.BorderStrong)

	local frac = self:GetFraction()
	local filled = trackW * frac

	if filled > 1 then
		if self.m_gradient then
			MRP.Draw.GradientRounded(trackX, trackY, filled, trackH, trackH / 2, self.m_gradient)
		else
			MRP.Draw.RoundedBox(trackX, trackY, filled, trackH, trackH / 2, MRP.Color.Text)
		end
	end

	 
	local knob = MRP.S(12) + hover * MRP.S(3)
	local kx = trackX + filled

	 
	 
	MRP.Draw.Circle(kx, trackY + trackH / 2, knob + MRP.S(3), MRP.Color.Base)
	MRP.Draw.Circle(kx, trackY + trackH / 2, knob, MRP.Color.Paper)
end

vgui.Register("MRPSlider", PANEL, "Panel")

