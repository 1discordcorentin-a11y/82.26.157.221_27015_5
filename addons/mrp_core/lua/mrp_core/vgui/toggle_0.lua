-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/toggle.lua








local PANEL = {}

AccessorFunc(PANEL, "m_label",       "Label")
AccessorFunc(PANEL, "m_description", "Description")
AccessorFunc(PANEL, "m_icon",        "Icon")







local RAIL_W, RAIL_H = 40, 22

function PANEL:Init()
	self.m_label = ""
	self.m_description = nil
	self.m_icon = nil
	self.m_checked = false

	self:SetTall(MRP.S(38))
	self:SetCursor("hand")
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

function PANEL:OnChange(checked) end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

	MRP.Play(self.m_checked and "ToggleOff" or "ToggleOn")
	self:SetChecked(not self.m_checked)
end

function PANEL:Paint(w, h)
	local tw, th = MRP.S(RAIL_W), MRP.S(RAIL_H)
	local x = w - tw
	local y = (h - th) / 2

	local on = MRP.Motion(self, "on", self.m_checked and 1 or 0, MRP.Speed.Fast)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	 
	if on > 0.01 then
		MRP.Draw.RoundedBox(x, y, tw, th, th / 2, MRP.Alpha(MRP.Color.Primary, 255 * on))
	end

	if on < 0.99 then
		MRP.Draw.RoundedBox(x, y, tw, th, th / 2,
			MRP.Alpha(MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover), 255 * (1 - on)))
	end

	MRP.Draw.Outline(x, y, tw, th, th / 2, MRP.S(MRP.Stroke.Hair),
		MRP.Alpha(MRP.Color.Border, 255 * (1 - on)))

	 
	local pad = MRP.S(3)
	local size = th - pad * 2
	local travel = tw - size - pad * 2

	MRP.Draw.Circle(x + pad + size / 2 + travel * on, y + th / 2, size / 2,
		on > 0.5 and MRP.Color.TextOnBrand or MRP.Color.TextSoft)

	local textX = 0
	local textCol = MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, math.max(hover, on))

	if self.m_icon then
		local s = MRP.S(20)

		MRP.Icon(self.m_icon, 0, h / 2 - s / 2, s,
			self.m_description and MRP.Color.Text or textCol)

		textX = s + MRP.S(MRP.Space.SM)
	end

	if self.m_label ~= "" then
		local labelW = x - textX - MRP.S(MRP.Space.MD)

		if self.m_description then
			MRP.Draw.Text(self.m_label, MRP.Font.BodyStrong, textX, h / 2 - MRP.S(12),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			MRP.Draw.Text(MRP.Truncate(self.m_description, MRP.Font.Small, labelW),
				MRP.Font.Small, textX, h / 2 + MRP.S(12),
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			MRP.Draw.Text(MRP.Truncate(self.m_label, MRP.Font.Body, labelW),
				MRP.Font.Body, textX, h / 2, textCol,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

 
function PANEL:SetDescription(text)
	self.m_description = text
	self:SetTall(MRP.S(text and 58 or 38))

	return self
end

vgui.Register("MRPToggle", PANEL, "Panel")










local PANEL = {}

function PANEL:Init()
	self:SetSize(0, 0)
	self:SetVisible(false)
end

vgui.Register("MRPThemeSwitch", PANEL, "Panel")

