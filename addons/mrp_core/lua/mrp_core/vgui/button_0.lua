-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/button.lua














local PANEL = {}

AccessorFunc(PANEL, "m_variant",  "Variant")
AccessorFunc(PANEL, "m_size",     "ButtonSize")
AccessorFunc(PANEL, "m_icon",     "Icon")
AccessorFunc(PANEL, "m_iconRight","IconRight")
AccessorFunc(PANEL, "m_radius",   "Radius")
AccessorFunc(PANEL, "m_loading",  "Loading")
AccessorFunc(PANEL, "m_grad",     "Gradient")
AccessorFunc(PANEL, "m_full",     "FullWidth")

 
local SIZES = {
	sm = { height = 42, role = "SmallStrong", pad = 17, icon = 19 },
	md = { height = 54, role = "BodyStrong",  pad = 24, icon = 23 },
	lg = { height = 66, role = "Title",       pad = 32, icon = 27 },
}

function PANEL:Init()
	 
	 
	self.m_variant = "primary"
	self.m_size = "md"
	self.m_icon = nil
	self.m_iconRight = false
	self.m_radius = MRP.Radius.MD
	self.m_loading = false
	self.m_grad = nil
	self.m_full = false

	self.m_label = ""

	self:SetText("")
	self:SetCursor("hand")
	self:ApplySize()
end

function PANEL:SetLabel(text)
	self.m_label = tostring(text or "")

	return self
end

function PANEL:GetLabel()
	return self.m_label
end

 
function PANEL:ApplySize()
	local def = SIZES[self.m_size] or SIZES.md
	self:SetTall(MRP.S(def.height))

	return self
end

function PANEL:SetButtonSize(size)
	self.m_size = size
	self:ApplySize()

	return self
end

 
function PANEL:SizeToLabel(extra)
	local def = SIZES[self.m_size] or SIZES.md

	surface.SetFont(MRP.Font[def.role])
	local tw = surface.GetTextSize(self.m_label)

	local w = tw + MRP.S(def.pad) * 2 + MRP.S(extra or 0)

	if self.m_icon then
		w = w + MRP.S(def.icon) + MRP.S(MRP.Space.SM)
	end

	self:SetWide(w)

	return self
end

 
 
 
function PANEL:Resolve(hover, press)
	local v = self.m_variant

	if not self:IsEnabled() then
		return nil, MRP.Color.ControlBg, MRP.Color.BorderSoft, MRP.Color.TextDisabled
	end

	if v == "primary" then
		return self.m_grad or (hover > 0.5 and MRP.Grad.ActionHover or MRP.Grad.Action),
			nil, nil, MRP.Color.TextOnBrand
	end

	




	if v == "danger" then
		if self.m_grad then return self.m_grad, nil, nil, MRP.Color.TextOnBrand end

		return nil, MRP.Alpha(MRP.Color.DangerSoft, MRP.Color.DangerSoft.a * (1 + hover * 0.8)),
			nil, MRP.Color.Danger
	end

	if v == "success" then
		if self.m_grad then return self.m_grad, nil, nil, MRP.Color.TextOnBrand end

		return nil, MRP.Alpha(MRP.Color.SuccessSoft, MRP.Color.SuccessSoft.a * (1 + hover * 0.8)),
			nil, MRP.Color.Success
	end

	if v == "secondary" then
		return nil,
			MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover),
			MRP.Mix(MRP.Color.Border, MRP.Color.BorderStrong, hover),
			MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover)
	end

	if v == "outline" then
		return nil,
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover),
			nil,  
			MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover)
	end

	 
	return nil,
		MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover),
		nil,
		MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hover)
end

function PANEL:Paint(w, h)
	local def = SIZES[self.m_size] or SIZES.md
	local enabled = self:IsEnabled() and not self.m_loading

	local hover = MRP.Motion(self, "hover", (enabled and self:IsHovered()) and 1 or 0, MRP.Speed.Fast)
	local press = MRP.Motion(self, "press", (enabled and self:IsDown()) and 1 or 0, MRP.Speed.Snap)

	 
	local inset = press * MRP.S(1.5)
	local x, y = inset, inset
	local bw, bh = w - inset * 2, h - inset * 2

	local r = MRP.S(self.m_radius)
	local grad, bg, border, textCol = self:Resolve(hover, press)

	if grad then
		MRP.Draw.GradientRounded(x, y, bw, bh, r, grad)
	elseif bg and bg.a > 0 then
		MRP.Draw.RoundedBox(x, y, bw, bh, r, bg)
	end

	 
	 

	if self.m_variant == "outline" and enabled then
		MRP.Draw.Outline(x, y, bw, bh, r, MRP.S(MRP.Stroke.Thin),
			MRP.Mix(MRP.Color.BorderStrong, MRP.Color.Text, hover))
	elseif border then
		MRP.Draw.Outline(x, y, bw, bh, r, MRP.S(MRP.Stroke.Hair), border)
	end

	self:PaintContent(x, y, bw, bh, def, textCol, enabled)
end



















function PANEL:PaintHoverRim(x, y, w, h, r, hover)
	if hover <= 0.01 then return end

	local step = MRP.S(1)

	for i = 0, 2 do
		local inset = step * i
		local alpha = (46 - i * 16) * hover

		if alpha > 1 and w - inset * 2 > 0 and h - inset * 2 > 0 then
			 
			 
			 
			MRP.Draw.Outline(x + inset, y + inset, w - inset * 2, h - inset * 2,
				r > 0 and math.max(step, r - inset) or 0,
				step, MRP.Alpha(MRP.Color.White, alpha))
		end
	end
end

function PANEL:PaintContent(x, y, w, h, def, textCol, enabled)
	local cy = y + h / 2

	if self.m_loading then
		 
		 
		local size = MRP.S(def.icon)
		local a = (RealTime() * 360) % 360

		MRP.Draw.Arc(x + w / 2, cy, size / 2, math.max(2, MRP.S(2.5)), a, a + 270, MRP.Alpha(textCol, 220))

		return
	end

	local iconSize = MRP.S(def.icon)
	local gap = MRP.S(MRP.Space.SM)
	local font = MRP.Font[def.role]

	surface.SetFont(font)
	local tw = surface.GetTextSize(self.m_label)

	local hasIcon = self.m_icon ~= nil
	local hasText = self.m_label ~= ""

	local contentW = tw + (hasIcon and (iconSize + (hasText and gap or 0)) or 0)
	local cx = x + (w - contentW) / 2

	if hasIcon and not self.m_iconRight then
		MRP.Icon(self.m_icon, cx, cy - iconSize / 2, iconSize, textCol)
		cx = cx + iconSize + (hasText and gap or 0)
	end

	if hasText then
		MRP.Draw.Text(self.m_label, font, cx, cy, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + tw
	end

	if hasIcon and self.m_iconRight then
		MRP.Icon(self.m_icon, cx + (hasText and gap or 0), cy - iconSize / 2, iconSize, textCol)
	end
end

function PANEL:OnCursorEntered()
	if self:IsEnabled() and not self.m_loading then
		MRP.Play("Hover")
	end
end

 
 
 
 
function PANEL:DoClickInternal()
	if self.m_loading then return end

	MRP.Play("Click")
end

vgui.Register("MRPButton", PANEL, "DButton")





local ICON = {}

AccessorFunc(ICON, "m_iconColor",      "IconColor")
AccessorFunc(ICON, "m_iconHoverColor", "IconHoverColor")
 
 
AccessorFunc(ICON, "m_filled",         "Filled")

function ICON:Init()
	 
	self.m_label = ""
	self.m_loading = false
	self.m_icon = "close"
	self.m_radius = MRP.Radius.SM
	self.m_iconColor = MRP.Color.TextMuted
	self.m_iconHoverColor = MRP.Color.Text
	self.m_iconScale = 0.55

	self:SetSize(MRP.S(42), MRP.S(42))
	self:SetText("")
	self:SetCursor("hand")
end

 
function ICON:SetButtonSize(size)
	self:SetSize(MRP.S(size), MRP.S(size))

	return self
end

function ICON:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	if self.m_filled then
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(self.m_radius),
			MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))
	elseif hover > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(self.m_radius),
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
	end

	local size = math.min(w, h) * self.m_iconScale

	MRP.Icon(self.m_icon, (w - size) / 2, (h - size) / 2, size,
		MRP.Mix(self.m_iconColor, self.m_iconHoverColor, hover))
end

vgui.Register("MRPIconButton", ICON, "MRPButton")

