-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/placeholder.lua





















local Draw = MRP.Draw

 
 
 

 
MRP.PillTones = MRP.PillTones or {
	neutral = { "BorderStrong", "TextSoft" },
	brand   = { "PrimarySoft", "Accent" },
	success = { "SuccessSoft", "Success" },
	warning = { "WarningSoft", "Warning" },
	danger  = { "DangerSoft", "Danger" },
	info    = { "InfoSoft", "Info" },
}

 
 
 
 
function Draw.Dashed(x, y, w, h, r, col, fill)
	col = col or MRP.Color.Border

	if fill ~= false then Draw.RoundedBox(x, y, w, h, r or 0, fill or MRP.Color.Sunken) end

	local t = math.max(1, math.floor(MRP.S(1.5)))
	local dash, gap = MRP.S(6), MRP.S(5)

	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)

	local p = x

	while p < x + w do
		local len = math.min(dash, x + w - p)
		surface.DrawRect(p, y, len, t)
		surface.DrawRect(p, y + h - t, len, t)
		p = p + dash + gap
	end

	p = y

	while p < y + h do
		local len = math.min(dash, y + h - p)
		surface.DrawRect(x, p, t, len)
		surface.DrawRect(x + w - t, p, t, len)
		p = p + dash + gap
	end
end

 
function Draw.PillWidth(text)
	surface.SetFont(MRP.Font.Micro)

	return surface.GetTextSize(text) + MRP.S(18)
end

 
 
function Draw.Pill(text, tone, right, cy)
	local pal = MRP.PillTones[tone] or MRP.PillTones.neutral
	local pw, ph = Draw.PillWidth(text), MRP.S(26)
	local x = right - pw

	Draw.RoundedBox(x, cy - ph / 2, pw, ph, ph / 2, MRP.Color[pal[1]])
	Draw.Text(text, MRP.Font.Micro, x + pw / 2, cy, MRP.Color[pal[2]], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return pw
end

 
 
 
 
function Draw.IconTile(icon, x, y, s, empty, col)
	local r = MRP.S(MRP.Radius.SM)
	local is = math.floor(s * 0.5)

	if empty then
		Draw.RoundedBox(x, y, s, s, r, MRP.Color.ControlBg)
		MRP.Icon(icon, x + (s - is) / 2, y + (s - is) / 2, is, MRP.Color.TextDisabled)
	else
		local tint = col or MRP.Color.Accent

		Draw.RoundedBox(x, y, s, s, r, col and MRP.Alpha(col, 40) or MRP.Color.PrimarySoft)
		MRP.Icon(icon, x + (s - is) / 2, y + (s - is) / 2, is, tint)
	end
end

 
 
function Draw.CardHeading(w, h, icon, title, sub, tag, tone, iconCol)
	local s = MRP.S(40)

	Draw.IconTile(icon, 0, (h - s) / 2, s, false, iconCol)

	local x = s + MRP.S(MRP.Space.SM)
	local right = w

	if tag then right = w - Draw.Pill(tag, tone, w, h / 2) - MRP.S(MRP.Space.SM) end

	local room = right - x

	if sub then
		Draw.Text(MRP.Truncate(title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2 - MRP.S(11), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Draw.Text(MRP.Truncate(sub, MRP.Font.Small, room), MRP.Font.Small,
			x, h / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		Draw.Text(MRP.Truncate(title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local CARD = {}

function CARD:Init()
	self:SetVariant("surface")

	self.m_pad = MRP.S(MRP.Space.MD)

	self.m_body = vgui.Create("MRPColumn", self)
	self.m_body:Dock(TOP)
	self.m_body:DockMargin(self.m_pad, self.m_pad, self.m_pad, self.m_pad)
	self.m_body:SetGap(MRP.Space.SM)
end

 
function CARD:Body() return self.m_body end

 
 
 
 
function CARD:SetHeading(icon, title, sub, tag, tone, iconCol)
	local spec = { icon = icon, title = title, sub = sub, tag = tag, tone = tone, col = iconCol }

	if not IsValid(self.m_head) then
		self.m_head = vgui.Create("Panel", self.m_body)
		self.m_head:SetMouseInputEnabled(false)
		self.m_head.Paint = function(head, w, h)
			local sp = head.spec

			Draw.CardHeading(w, h, sp.icon, sp.title, sp.sub, sp.tag, sp.tone, sp.col)
		end
		self.m_head:MoveToBack()
	end

	self.m_head.spec = spec
	self.m_head:SetTall(MRP.S(sub and 48 or 40))

	return self
end







function CARD:PerformLayout()
	local want = self.m_body:GetTall() + self.m_pad * 2

	if want ~= self.m_want then
		self.m_want = want
		self:SetTall(want)

		local p = self:GetParent()
		if IsValid(p) then p:InvalidateLayout() end
	end
end

vgui.Register("MRPCard", CARD, "MRPPanel")

 
 
 

local SLOT = {}

AccessorFunc(SLOT, "m_icon",  "Icon")
AccessorFunc(SLOT, "m_title", "Title")
AccessorFunc(SLOT, "m_text",  "Text")







AccessorFunc(SLOT, "m_overlay", "Overlay", FORCE_BOOL)

 
function Draw.Slot(x, y, w, h, icon, title, text, overlay, right)
	local C = MRP.Color
	local r = MRP.S(MRP.Radius.MD)
	local pad = MRP.S(MRP.Space.SM)
	local s = math.min(MRP.S(38), h - pad * 2)
	local ty = y + (h - s) / 2

	if overlay then
		Draw.Dashed(x, y, w, h, r, C.OverlayTrack, C.OverlayGlass)
		Draw.RoundedBox(x + pad, ty, s, s, MRP.S(MRP.Radius.SM), C.OverlayRaise)
		local is = math.floor(s * 0.5)
		MRP.Icon(icon, x + pad + (s - is) / 2, ty + (s - is) / 2, is, C.OverlayMuted)
	else
		Draw.Dashed(x, y, w, h, r)
		Draw.IconTile(icon, x + pad, ty, s, true)
	end

	local tx = x + pad + s + pad
	local room = (right or (x + w - pad)) - tx
	local titleCol = overlay and C.OverlaySoft or C.TextMuted
	local textCol = overlay and C.OverlayMuted or C.TextDisabled

	if text then
		Draw.Text(MRP.Truncate(MRP.Upper(title or ""), MRP.Font.Micro, room), MRP.Font.Micro,
			tx, y + h / 2 - MRP.S(10), titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Draw.Text(MRP.Truncate(text, MRP.Font.Small, room), MRP.Font.Small,
			tx, y + h / 2 + MRP.S(11), textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		Draw.Text(MRP.Truncate(MRP.Upper(title or ""), MRP.Font.Micro, room), MRP.Font.Micro,
			tx, y + h / 2, titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function SLOT:Init()
	self.m_icon = "plus"
	self.m_title = ""
	self.m_text = nil

	self:SetTall(MRP.S(60))
	self:SetMouseInputEnabled(true)
end

 
 
function SLOT:SetAction(label, onClick, icon, variant)
	if IsValid(self.m_action) then self.m_action:Remove() end

	local b = vgui.Create("MRPButton", self)
	b:SetVariant(variant or "secondary")
	b:SetButtonSize("sm")
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel(MRP.Space.MD)
	b.DoClick = onClick

	self.m_action = b
	self:InvalidateLayout()

	return b
end

function SLOT:PerformLayout(w, h)
	local b = self.m_action

	if IsValid(b) then b:SetPos(w - b:GetWide() - MRP.S(MRP.Space.SM), (h - b:GetTall()) / 2) end
end

function SLOT:Paint(w, h)
	local right

	if IsValid(self.m_action) then right = self.m_action:GetX() - MRP.S(MRP.Space.SM) end

	Draw.Slot(0, 0, w, h, self.m_icon, self.m_title, self.m_text, self.m_overlay, right)
end

vgui.Register("MRPPlaceholder", SLOT, "Panel")

