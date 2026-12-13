-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/badge.lua







local PANEL = {}

AccessorFunc(PANEL, "m_variant", "Variant")
AccessorFunc(PANEL, "m_icon",    "Icon")
AccessorFunc(PANEL, "m_dot",     "Dot")

 
 
 
local VARIANTS = {
	neutral = { bg = "ControlBg",   text = "TextSoft" },
	brand   = { bg = "PrimarySoft", text = "Accent" },
	aurora  = { bg = "PrimarySoft", text = "Accent" },
	success = { bg = "SuccessSoft", text = "Success" },
	warning = { bg = "WarningSoft", text = "Warning" },
	danger  = { bg = "DangerSoft",  text = "Danger" },
	info    = { bg = "InfoSoft",    text = "Info" },
}

function PANEL:Init()
	self.m_variant = "neutral"
	self.m_icon = nil
	self.m_dot = false
	self.m_label = ""

	self:SetTall(MRP.S(30))
end

function PANEL:SetLabel(text)
	self.m_label = tostring(text or "")
	self:SizeToLabel()

	return self
end

function PANEL:GetLabel()
	return self.m_label
end

 
function PANEL:SizeToLabel()
	surface.SetFont(MRP.Font.Micro)

	local tw = surface.GetTextSize(self.m_label)
	local extra = 0

	if self.m_icon then extra = MRP.S(17) + MRP.S(MRP.Space.XS) end
	if self.m_dot then extra = MRP.S(8) + MRP.S(MRP.Space.XS) end

	self:SetWide(tw + extra + MRP.S(MRP.Space.SM) * 2)

	return self
end

function PANEL:Paint(w, h)
	local def = VARIANTS[self.m_variant] or VARIANTS.neutral
	local r = h / 2

	if def.grad then
		MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad[def.grad])
	else
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color[def.bg])
	end

	local textCol = MRP.Color[def.text]
	local x = MRP.S(MRP.Space.SM)

	if self.m_dot then
		MRP.Draw.Circle(x + MRP.S(4), h / 2, MRP.S(4), textCol)
		x = x + MRP.S(8) + MRP.S(MRP.Space.XS)
	elseif self.m_icon then
		local s = MRP.S(17)
		MRP.Icon(self.m_icon, x, (h - s) / 2, s, textCol)
		x = x + s + MRP.S(MRP.Space.XS)
	end

	MRP.Draw.Text(self.m_label, MRP.Font.Micro, x, h / 2, textCol,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPBadge", PANEL, "Panel")

