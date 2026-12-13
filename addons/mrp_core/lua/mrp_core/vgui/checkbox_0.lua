-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/checkbox.lua








local PANEL = {}

AccessorFunc(PANEL, "m_label", "Label")

function PANEL:Init()
	self.m_label = ""
	self.m_checked = false
	self.m_role = "Body"
	self.m_box = 28

	self:SetTall(MRP.S(34))
	self:SetCursor("hand")
end

 
 
 
function PANEL:SetCompact(on)
	self.m_role = on and "Small" or "Body"
	self.m_box = on and 22 or 28

	self:SetTall(MRP.S(on and 30 or 34))

	return self
end

local function labelGap(self)
	return MRP.S(self.m_box < 28 and MRP.Space.SM or MRP.Space.MD)
end

 
function PANEL:ContentWidth()
	local w = MRP.S(self.m_box)

	if self.m_label ~= "" then
		w = w + labelGap(self) + MRP.TextWidth(self.m_label, MRP.Font[self.m_role] or MRP.Font.Body)
	end

	return math.ceil(w)
end

function PANEL:SizeToContents()
	self:SetWide(self:ContentWidth())

	return self
end

function PANEL:SetChecked(state, silent)
	state = state and true or false

	if state == self.m_checked then return self end

	self.m_checked = state

	if not silent then self:OnChange(state) end

	return self
end

function PANEL:GetChecked()
	return self.m_checked
end

function PANEL:Toggle()
	self:SetChecked(not self.m_checked)
end

 
function PANEL:OnChange(checked) end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

	MRP.Play(self.m_checked and "ToggleOff" or "ToggleOn")
	self:Toggle()
end

function PANEL:Paint(w, h)
	local box = MRP.S(self.m_box)
	local y = (h - box) / 2
	local r = MRP.S(MRP.Radius.SM)

	local on = MRP.Motion(self, "on", self.m_checked and 1 or 0, MRP.Speed.Fast)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	if on > 0.99 then
		 
		MRP.Draw.RoundedBox(0, y, box, box, r, MRP.Color.Primary)
	else
		MRP.Draw.RoundedBox(0, y, box, box, r,
			MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))

		MRP.Draw.Outline(0, y, box, box, r, MRP.S(MRP.Stroke.Hair),
			MRP.Mix(MRP.Color.BorderStrong, MRP.Color.Text, math.max(hover * 0.5, on)))

		if on > 0.01 then
			MRP.Draw.RoundedBox(box * (1 - on) / 2, y + box * (1 - on) / 2,
				box * on, box * on, r * on, MRP.Color.Primary)
		end
	end

	 
	if on > 0.15 then
		local t = math.min(1, (on - 0.15) / 0.85)
		local thickness = MRP.S(3)
		local col = MRP.Color.TextOnBrand

		local x1, y1 = box * 0.26, y + box * 0.52
		local x2, y2 = box * 0.44, y + box * 0.70
		local x3, y3 = box * 0.76, y + box * 0.32

		if t < 0.45 then
			local k = t / 0.45
			MRP.Draw.Stroke(x1, y1, x1 + (x2 - x1) * k, y1 + (y2 - y1) * k, thickness, col)
		else
			local k = (t - 0.45) / 0.55
			MRP.Draw.Stroke(x1, y1, x2, y2, thickness, col)
			MRP.Draw.Stroke(x2, y2, x2 + (x3 - x2) * k, y2 + (y3 - y2) * k, thickness, col)
		end
	end

	if self.m_label ~= "" then
		local font = MRP.Font[self.m_role] or MRP.Font.Body
		local x = box + labelGap(self)

		 
		MRP.Draw.Text(MRP.Truncate(self.m_label, font, w - x), font, x, h / 2,
			MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, math.max(hover, on)),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPCheckBox", PANEL, "Panel")

