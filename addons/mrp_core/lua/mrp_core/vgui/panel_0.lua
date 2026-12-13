-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/panel.lua











local PANEL = {}

AccessorFunc(PANEL, "m_radius",    "Radius")
AccessorFunc(PANEL, "m_variant",   "Variant")
AccessorFunc(PANEL, "m_gradient",  "Gradient")
AccessorFunc(PANEL, "m_gradAngle", "GradientAngle")
AccessorFunc(PANEL, "m_elevation", "Elevation")
AccessorFunc(PANEL, "m_borderCol", "BorderColor")
AccessorFunc(PANEL, "m_bgCol",     "BackgroundColor")

function PANEL:Init()
	self.m_radius = MRP.Radius.LG
	self.m_variant = "surface"
	self.m_gradient = nil
	self.m_gradAngle = nil
	self.m_elevation = nil
	self.m_borderCol = nil
	self.m_bgCol = nil

	self.m_padding = 0
end

 
 
function PANEL:SetPadding(space)
	self.m_padding = space
	self:DockPadding(MRP.S(space), MRP.S(space), MRP.S(space), MRP.S(space))

	return self
end

 
function PANEL:SetPaddingEx(left, top, right, bottom)
	self:DockPadding(MRP.S(left), MRP.S(top), MRP.S(right), MRP.S(bottom))

	return self
end

 
 
 
function MRP.PaintSurface(panel, x, y, w, h, variant, radius, gradient, angle, bgCol, borderCol)
	radius = radius or MRP.S(MRP.Radius.LG)

	if variant == "ghost" then
		 

	elseif variant == "gradient" then
		 
		 
		 
		MRP.Draw.GradientRounded(x, y, w, h, radius, gradient or MRP.Grad.Brand, angle)

	elseif variant == "outline" then
		MRP.Draw.RoundedBox(x, y, w, h, radius, bgCol or MRP.Color.Surface)
		MRP.Draw.Outline(x, y, w, h, radius, MRP.S(MRP.Stroke.Hair), borderCol or MRP.Color.Border)

	elseif variant == "elevated" then
		MRP.Draw.RoundedBox(x, y, w, h, radius, bgCol or MRP.Color.Elevated)
		MRP.Draw.Outline(x, y, w, h, radius, MRP.S(MRP.Stroke.Hair), borderCol or MRP.Color.BorderSoft)

	elseif variant == "sunken" then
		MRP.Draw.RoundedBox(x, y, w, h, radius, bgCol or MRP.Color.Sunken)

	else  
		MRP.Draw.RoundedBox(x, y, w, h, radius, bgCol or MRP.Color.Surface)
	end
end

function PANEL:Paint(w, h)
	local r = MRP.S(self.m_radius)

	if self.m_elevation then
		MRP.Draw.Shadow(0, 0, w, h, r, self.m_elevation)
	end

	MRP.PaintSurface(self, 0, 0, w, h, self.m_variant, r,
		self.m_gradient, self.m_gradAngle, self.m_bgCol, self.m_borderCol)
end

vgui.Register("MRPPanel", PANEL, "Panel")
























local ROW = {}

AccessorFunc(ROW, "m_gap",    "Gap")
AccessorFunc(ROW, "m_align",  "Align")    
AccessorFunc(ROW, "m_valign", "VAlign")   

function ROW:Init()
	self.m_gap = MRP.Space.SM
	self.m_align = "left"
	self.m_valign = "center"

	self:SetTall(MRP.S(40))
end

 
function ROW:Add(class)
	local panel = isstring(class) and vgui.Create(class, self) or class

	panel:SetParent(self)
	self:InvalidateLayout()

	return panel
end

 
function ROW:SizeToChildren()
	local tallest = 0

	for _, child in ipairs(self:GetChildren()) do
		if child:IsVisible() then
			tallest = math.max(tallest, child:GetTall())
		end
	end

	if tallest > 0 then self:SetTall(tallest) end

	return self
end

function ROW:PerformLayout(w, h)
	local gap = MRP.S(self.m_gap)
	local visible = {}
	local content = 0

	for _, child in ipairs(self:GetChildren()) do
		if child:IsVisible() then
			visible[#visible + 1] = child
			content = content + child:GetWide()
		end
	end

	local count = #visible
	if count == 0 then return end

	








	if self.m_valign ~= "stretch" then
		local tallest = 0

		for _, child in ipairs(visible) do
			tallest = math.max(tallest, child:GetTall())
		end

		if tallest > h then
			self:SetTall(tallest)
			self:InvalidateParent()

			h = tallest
		end
	end

	local spacing = gap
	local x = 0

	if self.m_align == "between" and count > 1 then
		






		spacing = math.max(gap, (w - content) / (count - 1))
	else
		local total = content + gap * (count - 1)

		if self.m_align == "center" then
			x = (w - total) / 2
		elseif self.m_align == "right" then
			x = w - total
		end
	end

	for _, child in ipairs(visible) do
		if self.m_valign == "stretch" then
			child:SetTall(h)
		end

		local ch = child:GetTall()
		local y = (h - ch) / 2

		if self.m_valign == "top" then
			y = 0
		elseif self.m_valign == "bottom" then
			y = h - ch
		elseif self.m_valign == "stretch" then
			y = 0
		end

		child:SetPos(math.floor(x), math.floor(y))

		x = x + child:GetWide() + spacing
	end
end

function ROW:Paint() end

vgui.Register("MRPRow", ROW, "Panel")























local COLUMN = {}

AccessorFunc(COLUMN, "m_gap", "Gap")

function COLUMN:Init()
	self.m_gap = MRP.Space.SM

	self:SetTall(0)
end

 
function COLUMN:Add(class)
	local panel = isstring(class) and vgui.Create(class, self) or class

	panel:SetParent(self)
	panel:Dock(TOP)
	panel:DockMargin(0, 0, 0, MRP.S(self.m_gap))

	self:InvalidateLayout()

	return panel
end








function COLUMN:OnChildAdded(child)
	child:Dock(TOP)
	child:DockMargin(0, 0, 0, MRP.S(self.m_gap or MRP.Space.SM))

	self:InvalidateLayout()
end

 
 
 
 
 
 
 
 
 
 
function COLUMN:ContentHeight()
	local total, lastBottom = 0, 0

	for _, child in ipairs(self:GetChildren()) do
		if child:IsVisible() then
			local _, top, _, bottom = child:GetDockMargin()
			total = total + child:GetTall() + top + bottom
			lastBottom = bottom
		end
	end

	return total - math.min(lastBottom, MRP.S(self.m_gap))
end

function COLUMN:PerformLayout()
	local wanted = self:ContentHeight()

	 
	 
	if math.abs(wanted - self:GetTall()) > 0.5 then
		self:SetTall(wanted)

		local parent = self:GetParent()

		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function COLUMN:Paint() end

vgui.Register("MRPColumn", COLUMN, "Panel")





local SPACER = {}

function SPACER:Init()
	self:SetTall(MRP.S(MRP.Space.MD))
end

 
function SPACER:SetSpace(space)
	self:SetTall(MRP.S(space))

	return self
end

function SPACER:Paint() end

vgui.Register("MRPSpacer", SPACER, "Panel")

