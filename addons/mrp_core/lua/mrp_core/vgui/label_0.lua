-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/label.lua











local PANEL = {}

AccessorFunc(PANEL, "m_role",     "Role")    
AccessorFunc(PANEL, "m_color",    "Color")
AccessorFunc(PANEL, "m_align",    "Align")
AccessorFunc(PANEL, "m_wrap",     "Wrap")
AccessorFunc(PANEL, "m_gradient", "Gradient")
AccessorFunc(PANEL, "m_uppercase","Uppercase")
AccessorFunc(PANEL, "m_spacing",  "LetterSpacing")
 
 
AccessorFunc(PANEL, "m_leading",  "Leading")

function PANEL:Init()
	self.m_role = "Body"
	self.m_color = MRP.Color.Text
	self.m_align = TEXT_ALIGN_LEFT
	self.m_wrap = false
	self.m_gradient = nil
	self.m_uppercase = false
	self.m_spacing = 0

	 
	self.m_autoHeight = nil

	self.m_text = ""
	self.m_lines = nil

	self:SetMouseInputEnabled(false)

	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	self:SetTall(MRP.LineHeight(self.m_role))
end

 
 
 
 
 
 
function PANEL:SetRole(role)
	self.m_role = role
	self.m_lines = nil

	self:SetTall(MRP.LineHeight(role))

	return self
end

function PANEL:SetText(text)
	self.m_text = tostring(text or "")
	self.m_lines = nil

	 
	if self.m_wrap then self:InvalidateLayout() end

	return self
end

 
 
 
 
 
 
 
 
 
 
function PANEL:SetAutoHeight(on)
	self.m_autoHeight = on and true or false
	return self
end

function PANEL:GetAutoHeight()
	return self:AutoHeightOn()
end

function PANEL:AutoHeightOn()
	if self.m_autoHeight ~= nil then return self.m_autoHeight end
	if not self.m_wrap then return false end

	local dock = self:GetDock()
	return dock == TOP or dock == BOTTOM
end

function PANEL:GetText()
	return self.m_text
end

 
 
 
 
 
 
function PANEL:SizeToContentsY()
	local font = MRP.Font[self.m_role] or MRP.Font.Body

	if self.m_wrap and self:GetWide() <= 0 then return self end

	if self.m_wrap then
		self:RebuildLines()
		self:SetTall(#(self.m_lines or {}) * MRP.LineHeight(self.m_role, self.m_leading))
	else
		surface.SetFont(font)
		local _, th = surface.GetTextSize(self:DisplayText())
		self:SetTall(th)
	end

	return self
end

 
function PANEL:SizeToContentsX(extra)
	surface.SetFont(MRP.Font[self.m_role] or MRP.Font.Body)

	local tw = surface.GetTextSize(self:DisplayText())
	self:SetWide(tw + MRP.S(extra or 0))

	return self
end

 
 
 
 
 
 
 
 
 
 
 
 
function PANEL:PerformLayout(w)
	if w <= 0 or not self:AutoHeightOn() then return end

	local before = self:GetTall()

	self:SizeToContentsY()

	if self:GetTall() == before then return end

	local parent = self:GetParent()

	if IsValid(parent) then parent:InvalidateLayout() end
end

function PANEL:DisplayText()
	 
	local text = MRP.Keys and MRP.Keys.Fill and MRP.Keys.Fill(self.m_text) or self.m_text

	return self.m_uppercase and MRP.Upper(text) or text
end

function PANEL:RebuildLines()
	self.m_lines = MRP.WrapText(self:DisplayText(),
		MRP.Font[self.m_role] or MRP.Font.Body, self:GetWide())
	self.m_lineWidth = self:GetWide()
end

function PANEL:Paint(w, h)
	local font = MRP.Font[self.m_role] or MRP.Font.Body
	local text = self:DisplayText()

	local x = self.m_align == TEXT_ALIGN_CENTER and w / 2
		or self.m_align == TEXT_ALIGN_RIGHT and w
		or 0

	if self.m_wrap then
		 
		if not self.m_lines or self.m_lineWidth ~= w then self:RebuildLines() end

		local lh = MRP.LineHeight(self.m_role, self.m_leading)

		for i, line in ipairs(self.m_lines) do
			MRP.Draw.Text(line, font, x, (i - 1) * lh, self.m_color, self.m_align)
		end

		return
	end

	if self.m_spacing > 0 then
		return self:PaintTracked(text, font, x, h)
	end

	 
	 
	if self.m_gradient then
		MRP.Draw.TextGradient(text, font, x, h / 2, self.m_gradient,
			self.m_align, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.Text(text, font, x, h / 2, self.m_color, self.m_align, TEXT_ALIGN_CENTER)
end

 
 
 
function PANEL:PaintTracked(text, font, x, h)
	local spacing = MRP.S(self.m_spacing)

	 
	 
	local chars = MRP.Chars(text)

	surface.SetFont(font)

	local total = 0
	local widths = {}

	for i, char in ipairs(chars) do
		local cw = surface.GetTextSize(char)
		widths[i] = cw
		total = total + cw + spacing
	end

	total = total - spacing

	local cx = self.m_align == TEXT_ALIGN_CENTER and (x - total / 2)
		or self.m_align == TEXT_ALIGN_RIGHT and (x - total)
		or x

	for i, char in ipairs(chars) do
		MRP.Draw.Text(char, font, cx, h / 2, self.m_color,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + widths[i] + spacing
	end
end

vgui.Register("MRPLabel", PANEL, "Panel")








local TITLE = {}

function TITLE:Init()
	self:SetRole("Label")
	self:SetColor(MRP.Color.TextSoft)
	self:SetUppercase(true)
	self:SetLetterSpacing(1.4)
	self:SetTall(MRP.S(20))
end

vgui.Register("MRPSectionTitle", TITLE, "MRPLabel")

