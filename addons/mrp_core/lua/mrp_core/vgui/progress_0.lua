-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/progress.lua







local PANEL = {}

AccessorFunc(PANEL, "m_gradient", "Gradient")
AccessorFunc(PANEL, "m_label",    "Label")
AccessorFunc(PANEL, "m_showValue","ShowValue")
AccessorFunc(PANEL, "m_radius",   "Radius")
AccessorFunc(PANEL, "m_speed",    "Speed")

function PANEL:Init()
	 
	 
	self.m_gradient = nil
	self.m_label = nil
	self.m_showValue = false
	self.m_radius = MRP.Radius.Pill
	self.m_speed = MRP.Speed.Base

	self.m_fraction = 0

	self:SetTall(MRP.S(12))
end

 
function PANEL:SetFraction(frac)
	self.m_fraction = math.Clamp(frac or 0, 0, 1)

	return self
end

function PANEL:GetFraction()
	return self.m_fraction
end

 
function PANEL:SetProgress(value, maximum)
	return self:SetFraction(maximum > 0 and value / maximum or 0)
end

 
function PANEL:SetLabel(text)
	self.m_label = text
	self:SetTall(MRP.S(text and 38 or 12))

	return self
end

function PANEL:Paint(w, h)
	local top = 0

	if self.m_label or self.m_showValue then
		top = MRP.S(24)

		if self.m_label then
			MRP.Draw.Text(self.m_label, MRP.Font.Small, 0, 0, MRP.Color.TextSoft)
		end

		if self.m_showValue then
			MRP.Draw.Text(math.Round(self.m_fraction * 100) .. " %", MRP.Font.SmallStrong,
				w, 0, MRP.Color.Text, TEXT_ALIGN_RIGHT)
		end
	end

	local barH = math.max(MRP.S(10), h - top)
	local r = self.m_radius == MRP.Radius.Pill and barH / 2 or MRP.S(self.m_radius)

	MRP.Draw.RoundedBox(0, top, w, barH, r, MRP.Color.BorderStrong)

	local shown = MRP.Motion(self, "fill", self.m_fraction, self.m_speed)
	local filled = w * shown

	if filled > 1 then
		 
		 
		if not self.m_gradient then
			MRP.Draw.RoundedBox(0, top, filled, barH, r, MRP.Color.Text)
		else
			MRP.Draw.MaskStart()
				MRP.Draw.RoundedBox(0, top, filled, barH, r, color_white)
			MRP.Draw.MaskContent()
				MRP.Draw.PaintGradient(0, top, w, barH, self.m_gradient, self.m_gradient.angle or 0)
			MRP.Draw.MaskEnd()
		end
	end
end

vgui.Register("MRPProgress", PANEL, "Panel")







local RING = {}

AccessorFunc(RING, "m_gradient",  "Gradient")
AccessorFunc(RING, "m_thickness", "Thickness")
AccessorFunc(RING, "m_text",      "Text")
AccessorFunc(RING, "m_role",      "Role")

function RING:Init()
	 
	 
	self.m_gradient = nil
	self.m_thickness = 8
	self.m_text = nil
	self.m_role = "H3"
	self.m_speed = MRP.Speed.Base
	self.m_fraction = 0

	self:SetSize(MRP.S(98), MRP.S(98))
end

RING.SetFraction = function(self, frac)
	self.m_fraction = math.Clamp(frac or 0, 0, 1)
	return self
end

RING.GetFraction = function(self) return self.m_fraction end

function RING:Paint(w, h)
	local cx, cy = w / 2, h / 2
	local thickness = MRP.S(self.m_thickness)
	local radius = math.min(w, h) / 2

	MRP.Draw.Arc(cx, cy, radius, thickness, 0, 360, MRP.Color.BorderStrong)

	local shown = MRP.Motion(self, "fill", self.m_fraction, self.m_speed)

	if shown > 0.001 and not self.m_gradient then
		MRP.Draw.Arc(cx, cy, radius, thickness, -90, -90 + 360 * shown, MRP.Color.Text)
	elseif shown > 0.001 then
		 
		 
		local steps = math.max(4, math.ceil(shown * 24))
		local span = 360 * shown

		for i = 0, steps - 1 do
			local a0 = -90 + span * (i / steps)
			local a1 = -90 + span * ((i + 1) / steps) + 0.6

			MRP.Draw.Arc(cx, cy, radius, thickness, a0, a1,
				MRP.GradColor(self.m_gradient, i / steps))
		end
	end

	if self.m_text then
		MRP.Draw.Text(self.m_text, MRP.Font[self.m_role] or MRP.Font.H3,
			cx, cy, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPProgressRing", RING, "Panel")

