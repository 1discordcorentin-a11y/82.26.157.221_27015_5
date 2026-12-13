-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/emptystate.lua















local PANEL = {}

 
 
local TILE, TILE_Y = 56, 54

AccessorFunc(PANEL, "m_icon",        "Icon")
AccessorFunc(PANEL, "m_title",       "Title")
AccessorFunc(PANEL, "m_description", "Description")

function PANEL:Init()
	self.m_icon = "sparkle"
	self.m_title = "Rien a afficher"
	self.m_description = nil
	self.m_action = nil
end

 
 
function PANEL:SetAction(label, onClick, icon)
	if IsValid(self.m_action) then self.m_action:Remove() end

	local btn = vgui.Create("MRPButton", self)
	btn:SetVariant("secondary")
	btn:SetButtonSize("sm")
	btn:SetLabel(label)
	btn:SetIcon(icon)
	btn:SizeToLabel()
	btn.DoClick = onClick

	self.m_action = btn
	self:InvalidateLayout()

	return btn
end

 
 
 
local function wrapWidth(w)
	return math.min(w - MRP.S(40), MRP.S(320))
end

 
 
 
 
 
 
function PANEL:ContentTall(w)
	local above = MRP.S(TILE_Y) + MRP.S(TILE) / 2

	local below = MRP.S(12) + MRP.LineHeight("Small", 1.35) / 2

	if self.m_description then
		local lines = MRP.WrapLines(self.m_description, MRP.Font.Small, wrapWidth(w))
		local lh = MRP.LineHeight("Small", 1.35)

		below = MRP.S(12) + math.max(#lines - 1, 0) * lh + lh / 2
	end

	if IsValid(self.m_action) then
		below = math.max(below, MRP.S(52) + self.m_action:GetTall())
	end

	return math.max(above, below) * 2 + MRP.S(MRP.Space.MD)
end

function PANEL:PerformLayout(w, h)
	




	local dock = self:GetDock()

	if dock == TOP or dock == BOTTOM or dock == NODOCK then
		local want = self:ContentTall(w)

		if want > h then
			self:SetTall(want)
			self:InvalidateParent()

			h = want
		end
	end

	if IsValid(self.m_action) then
		self.m_action:SetPos((w - self.m_action:GetWide()) / 2, h / 2 + MRP.S(52))
	end
end







function PANEL:Paint(w, h)
	local cy = h / 2

	if MRP.Draw.Dashed then MRP.Draw.Dashed(0, 0, w, h, MRP.S(MRP.Radius.MD)) end

	local tile = MRP.S(TILE)
	local ty = cy - MRP.S(TILE_Y) - tile / 2

	MRP.Draw.RoundedBox((w - tile) / 2, ty, tile, tile, MRP.S(MRP.Radius.SM), MRP.Color.ControlBg)

	 
	local pulse = 0.9 + math.sin(RealTime() * 1.6) * 0.1
	local size = MRP.S(30) * pulse

	MRP.Icon(self.m_icon, (w - size) / 2, ty + (tile - size) / 2, size, MRP.Color.TextDisabled)

	MRP.Draw.Text(self.m_title, MRP.Font.H3, w / 2, cy - MRP.S(8),
		MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if self.m_description then
		local lines = MRP.WrapLines(self.m_description, MRP.Font.Small, wrapWidth(w))
		local lh = MRP.LineHeight("Small", 1.35)

		for i, line in ipairs(lines) do
			MRP.Draw.Text(line, MRP.Font.Small, w / 2, cy + MRP.S(12) + (i - 1) * lh,
				MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

vgui.Register("MRPEmptyState", PANEL, "Panel")

