-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/listitem.lua






















local PANEL = {}

AccessorFunc(PANEL, "m_meta",     "Meta")       









AccessorFunc(PANEL, "m_metaColor", "MetaColor")
AccessorFunc(PANEL, "m_icon",     "Icon")
AccessorFunc(PANEL, "m_selected", "Selected")
AccessorFunc(PANEL, "m_muted",    "Muted")      
AccessorFunc(PANEL, "m_radius",   "Radius")
AccessorFunc(PANEL, "m_role",     "Role")







AccessorFunc(PANEL, "m_sub",      "Sub")

function PANEL:Init()
	 
	 
	self:SetText("")

	self.m_label = ""
	self.m_meta = nil
	self.m_metaColor = nil
	self.m_icon = nil
	self.m_selected = false
	self.m_muted = false
	self.m_radius = MRP.Radius.MD
	self.m_role = "BodyStrong"

	self:SetTall(MRP.S(52))
	self:SetCursor("hand")
end

function PANEL:SetLabel(text)
	self.m_label = tostring(text or "")

	return self
end

function PANEL:GetLabel()
	return self.m_label
end

function PANEL:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = MRP.S(self.m_radius)
	local pad = MRP.S(MRP.Space.SM)

	 
	 
	if self.m_selected then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.SurfaceHover)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	elseif hover > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, r,
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
	end

	local text = MRP.Color.Text
	local soft = MRP.Color.TextMuted

	if self.m_selected then
		soft = MRP.Color.TextSoft
	elseif self.m_muted then
		text = MRP.Color.TextMuted
		soft = MRP.Color.TextDisabled
	end

	local x = pad

	if self.m_icon then
		local size = MRP.S(20)

		MRP.Icon(self.m_icon, x, (h - size) / 2, size, soft)

		x = x + size + pad
	end

	local room = w - x - pad

	if self.m_meta then
		 
		 
		local meta = MRP.Truncate(self.m_meta, MRP.Font.Caption, math.max(0, room * 0.5))
		local metaWidth = MRP.TextWidth(meta, MRP.Font.Caption)
		local col = not self.m_selected and self.m_metaColor or nil

		if col then
			local inset = MRP.S(MRP.Space.XS)
			local chipW = metaWidth + inset * 2
			local chipH = MRP.S(26)

			MRP.Draw.RoundedBox(w - pad - chipW, (h - chipH) / 2, chipW, chipH,
				chipH / 2, MRP.Alpha(col, 38))

			MRP.Draw.Text(meta, MRP.Font.Caption, w - pad - inset, h / 2,
				self.m_muted and MRP.Alpha(col, 170) or col,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			metaWidth = chipW
		else
			MRP.Draw.Text(meta, MRP.Font.Caption, w - pad, h / 2, soft,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		room = room - metaWidth - pad
	end

	local font = MRP.Font[self.m_role] or MRP.Font.BodyStrong
	local label = MRP.Truncate(self.m_label, font, math.max(0, room))

	if self.m_sub and self.m_sub ~= "" then
		MRP.Draw.Text(label, font, x, h / 2 + MRP.S(1), text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate(self.m_sub, MRP.Font.Micro, math.max(0, room)), MRP.Font.Micro, x, h / 2 + MRP.S(3), soft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	else
		MRP.Draw.Text(label, font, x, h / 2, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPListItem", PANEL, "DButton")

