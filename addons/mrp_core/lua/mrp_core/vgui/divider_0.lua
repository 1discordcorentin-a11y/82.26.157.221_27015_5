-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/divider.lua








local PANEL = {}

AccessorFunc(PANEL, "m_vertical", "Vertical")

function PANEL:Init()
	self.m_label = nil
	self.m_vertical = false
	self.m_theme = MRP.ThemeSerial

	self:SetColor(MRP.Color.Border)
	self:SetTall(MRP.S(1))
end

 
 
 
function PANEL:SetColor(col)
	self.m_color = col

	local clear = MRP.Alpha(col, 0)

	self.m_fade  = { angle = 0,  { col = clear, pos = 0 }, { col = col, pos = 0.5 }, { col = clear, pos = 1 } }
	self.m_fadeV = { angle = 90, { col = clear, pos = 0 }, { col = col, pos = 0.5 }, { col = clear, pos = 1 } }
	self.m_in    = { angle = 0,  { col = clear, pos = 0 }, { col = col, pos = 1 } }
	self.m_out   = { angle = 0,  { col = col,   pos = 0 }, { col = clear, pos = 1 } }

	return self
end

function PANEL:GetColor()
	return self.m_color
end

 
function PANEL:SetLabel(text)
	self.m_label = text
	self:SetTall(MRP.S(text and 26 or 1))

	return self
end

function PANEL:GetLabel()
	return self.m_label
end

function PANEL:Paint(w, h)
	 
	 
	 
	 
	 
	if self.m_theme ~= MRP.ThemeSerial then
		self.m_theme = MRP.ThemeSerial
		self:SetColor(self.m_color)
	end

	local thickness = MRP.S(1)

	if self.m_vertical then
		return MRP.Draw.GradientBox(w / 2 - thickness / 2, 0, thickness, h, self.m_fadeV)
	end

	if not self.m_label then
		return MRP.Draw.GradientBox(0, h / 2 - thickness / 2, w, thickness, self.m_fade)
	end

	local font = MRP.Font.Label
	surface.SetFont(font)

	local text = MRP.Upper(self.m_label)
	local tw = surface.GetTextSize(text)
	local side = (w - tw) / 2 - MRP.S(MRP.Space.MD)

	if side > 0 then
		MRP.Draw.GradientBox(0, h / 2, side, thickness, self.m_in)
		MRP.Draw.GradientBox(w - side, h / 2, side, thickness, self.m_out)
	end

	MRP.Draw.Text(text, font, w / 2, h / 2, MRP.Color.TextMuted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPDivider", PANEL, "Panel")

