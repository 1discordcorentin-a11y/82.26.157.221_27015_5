-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/steps.lua














local PANEL = {}

AccessorFunc(PANEL, "m_count",   "Count")
AccessorFunc(PANEL, "m_active",  "Active")
AccessorFunc(PANEL, "m_reached", "Reached")    
AccessorFunc(PANEL, "m_gap",     "Gap")
AccessorFunc(PANEL, "m_thickness", "Thickness")

function PANEL:Init()
	self.m_count = 1
	self.m_active = 1
	self.m_reached = 1
	self.m_gap = MRP.Space.XS
	self.m_thickness = 6

	self:SetTall(MRP.S(24))
	self:SetCursor("hand")
end

function PANEL:SetCount(n)
	self.m_count = math.max(1, math.floor(n or 1))

	return self
end

function PANEL:SetActive(index)
	index = math.Clamp(math.floor(index or 1), 1, self.m_count)

	self.m_active = index
	self.m_reached = math.max(self.m_reached, index)

	return self
end

 
function PANEL:OnStepClicked(index) end

 
function PANEL:StepAt(x)
	local gap = MRP.S(self.m_gap)
	local width = (self:GetWide() - gap * (self.m_count - 1)) / self.m_count

	for i = 1, self.m_count do
		local sx = (i - 1) * (width + gap)

		if x >= sx and x <= sx + width then return i end
	end

	return nil
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local index = self:StepAt(self:CursorPos())

	if not index or index > self.m_reached then return end

	self:OnStepClicked(index)
end

function PANEL:Paint(w, h)
	local gap = MRP.S(self.m_gap)
	local thickness = MRP.S(self.m_thickness)
	local width = (w - gap * (self.m_count - 1)) / self.m_count
	local radius = thickness / 2

	local mx = self:CursorPos()
	local hovered = self:IsHovered() and self:StepAt(mx) or nil

	for i = 1, self.m_count do
		local x = (i - 1) * (width + gap)

		 
		 
		local fill = MRP.Motion(self, "fill" .. i, i <= self.m_active and 1 or 0, MRP.Speed.Fast)
		local lift = MRP.Motion(self, "lift" .. i,
			(hovered == i and i <= self.m_reached) and 1 or 0, MRP.Speed.Fast)

		local th = thickness + lift * MRP.S(3)
		local y = (h - th) / 2

		MRP.Draw.RoundedBox(x, y, width, th, th / 2,
			i <= self.m_reached and MRP.Color.BorderStrong or MRP.Color.Border)

		if fill > 0.01 then
			MRP.Draw.RoundedBox(x, y, width * fill, th, math.min(radius, width * fill / 2),
				MRP.Color.Text)
		end
	end
end

vgui.Register("MRPSteps", PANEL, "Panel")

