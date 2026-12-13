-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/grid.lua
















local PANEL = {}

AccessorFunc(PANEL, "m_cols",    "Columns")
AccessorFunc(PANEL, "m_gap",     "Gap")         
AccessorFunc(PANEL, "m_minCol",  "MinColumn")   
AccessorFunc(PANEL, "m_rowTall", "RowHeight")   

function PANEL:Init()
	self.m_cols = 3
	self.m_gap = MRP.Space.SM
	self.m_minCol = nil
	self.m_rowTall = nil

	self:SetTall(0)
end

 
function PANEL:VisibleChildren()
	local out = {}

	for _, child in ipairs(self:GetChildren()) do
		if child:IsVisible() then out[#out + 1] = child end
	end

	return out
end








function PANEL:Resolve(w)
	if self.m_minCol then
		return MRP.Columns(w, self.m_minCol, self.m_gap)
	end

	local cols = math.max(1, self.m_cols)
	local gap = MRP.S(self.m_gap)

	return cols, math.floor((w - gap * (cols - 1)) / cols)
end

function PANEL:PerformLayout(w, h)
	local kids = self:VisibleChildren()
	local gap = MRP.S(self.m_gap)
	local cols, colW = self:Resolve(w)

	 
	 
	local rows = {}

	for i, child in ipairs(kids) do
		local row = math.floor((i - 1) / cols) + 1
		local tall = self.m_rowTall and MRP.S(self.m_rowTall) or child:GetTall()

		rows[row] = math.max(rows[row] or 0, tall)
	end

	local y = 0
	local rowY = {}

	for row = 1, #rows do
		rowY[row] = y
		y = y + rows[row] + gap
	end

	for i, child in ipairs(kids) do
		local row = math.floor((i - 1) / cols) + 1
		local col = (i - 1) % cols

		child:SetPos(col * (colW + gap), rowY[row])
		child:SetSize(colW, rows[row])
	end

	local total = #rows > 0 and (y - gap) or 0

	 
	 
	if self:GetTall() ~= total then
		self:SetTall(total)

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

vgui.Register("MRPGrid", PANEL, "Panel")

