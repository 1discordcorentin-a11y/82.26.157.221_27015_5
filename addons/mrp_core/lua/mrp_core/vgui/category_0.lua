-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/category.lua


















local PANEL = {}

AccessorFunc(PANEL, "m_title",   "Title")
AccessorFunc(PANEL, "m_icon",    "Icon")
AccessorFunc(PANEL, "m_variant", "Variant")
AccessorFunc(PANEL, "m_radius",  "Radius")
AccessorFunc(PANEL, "m_count",   "Count")
AccessorFunc(PANEL, "m_accent",  "Accent")

function PANEL:Init()
	self.m_title = ""
	self.m_icon = nil
	self.m_variant = "surface"
	self.m_radius = MRP.Radius.LG
	self.m_count = nil
	self.m_accent = nil

	self.m_expanded = true
	self.m_open = 1
	self.m_contentH = 0
	self.m_padding = MRP.Space.SM

	self.Body = vgui.Create("Panel", self)
	self.Body.Paint = function() end

	self:SetCursor("hand")
	self:SetTall(self:HeaderHeight())
end

function PANEL:HeaderHeight()
	return MRP.S(48)
end

 
function PANEL:SetPadding(space)
	self.m_padding = space
	self:InvalidateLayout()

	return self
end

 
 
 
function PANEL:Add(class)
	local panel = isstring(class) and vgui.Create(class, self.Body) or class

	panel:SetParent(self.Body)

	return panel
end

function PANEL:SetExpanded(state, instant)
	self.m_expanded = state and true or false

	if instant then
		self.m_open = self.m_expanded and 1 or 0
	end

	self:InvalidateLayout()

	return self
end

function PANEL:GetExpanded()
	return self.m_expanded
end

function PANEL:Toggle()
	self:SetExpanded(not self.m_expanded)
	self:OnToggled(self.m_expanded)
end

 
function PANEL:OnToggled(state) end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local _, my = self:CursorPos()
	if my > self:HeaderHeight() then return end

	 
	 
	MRP.Play(self.m_expanded and "Close" or "Open")
	self:Toggle()
end

 
function PANEL:ContentHeight()
	local tall = 0

	for _, child in ipairs(self.Body:GetChildren()) do
		if child:IsVisible() then
			local _, y = child:GetPos()
			tall = math.max(tall, y + child:GetTall())
		end
	end

	return tall
end

function PANEL:PerformLayout(w, h)
	local header = self:HeaderHeight()
	local pad = MRP.S(self.m_padding)
	local bodyW = math.max(0, w - pad * 2)

	 
	 
	self.Body:SetPos(pad, header + pad)
	self.Body:SetWide(bodyW)

	 
	 
	for _, child in ipairs(self.Body:GetChildren()) do
		child:SetPos(0, 0)
		child:SetWide(bodyW)
		child:InvalidateLayout(true)
	end

	self.m_contentH = self:ContentHeight()
	self.Body:SetTall(self.m_contentH)

	self:ApplyHeight()
end

 
function PANEL:ApplyHeight()
	local want = self:HeaderHeight() + (self.m_contentH + MRP.S(self.m_padding) * 2) * self.m_open

	if math.abs(self:GetTall() - want) >= 1 then
		self:SetTall(math.floor(want))

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function PANEL:Think()
	local target = self.m_expanded and 1 or 0

	if self.m_open ~= target then
		self.m_open = MRP.Approach(self.m_open, target, MRP.Speed.Fast)
		self:ApplyHeight()
	end

	














	if self.m_open > 0.01 then
		local content = self:ContentHeight()

		if math.abs(content - self.m_contentH) >= 1 then
			self.m_contentH = content
			self.Body:SetTall(content)

			self:ApplyHeight()
		end
	end

	 
	self.Body:SetVisible(self.m_open > 0.01)
end

function PANEL:Paint(w, h)
	local r = MRP.S(self.m_radius)
	local header = self:HeaderHeight()

	MRP.PaintSurface(self, 0, 0, w, h, self.m_variant, r)

	local hovered = self:IsHovered()
	local my = select(2, self:CursorPos())
	local onHeader = hovered and my <= header

	 
	 
	 
	 
	local headHover = MRP.Motion(self, "headhover", onHeader and 1 or 0, MRP.Speed.Fast)

	if headHover > 0.01 then
		MRP.Draw.RoundedBoxEx(0, 0, w, math.min(h, header), r, r,
			h <= header and r or 0, h <= header and r or 0,
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * headHover))
	end

	local x = MRP.S(MRP.Space.MD)

	 
	if self.m_accent then
		local barW = MRP.S(3)
		local barH = header - MRP.S(MRP.Space.MD) * 2

		MRP.Draw.RoundedBox(x, (header - barH) / 2, barW, barH, barW / 2, self.m_accent)
		x = x + barW + MRP.S(MRP.Space.SM)
	end

	if self.m_icon then
		local s = MRP.S(20)

		MRP.Icon(self.m_icon, x, (header - s) / 2, s, MRP.Color.TextSoft)
		x = x + s + MRP.S(MRP.Space.SM)
	end

	MRP.Draw.Text(self.m_title, MRP.Font.BodyStrong, x, header / 2,
		MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if self.m_count then
		local tw = MRP.TextWidth(self.m_title, MRP.Font.BodyStrong)

		MRP.Draw.Text(tostring(self.m_count), MRP.Font.Small,
			x + tw + MRP.S(MRP.Space.SM), header / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local s = MRP.S(20)
	local cx = w - MRP.S(MRP.Space.MD) - s

	MRP.Icon(self.m_open > 0.5 and "chevronup" or "chevrondown", cx, (header - s) / 2, s,
		onHeader and MRP.Color.Text or MRP.Color.TextMuted)

	if self.m_open > 0.01 then
		surface.SetDrawColor(MRP.Color.BorderSoft.r, MRP.Color.BorderSoft.g,
			MRP.Color.BorderSoft.b, MRP.Color.BorderSoft.a * self.m_open)
		surface.DrawRect(MRP.S(MRP.Space.MD), header - MRP.S(1),
			w - MRP.S(MRP.Space.MD) * 2, MRP.S(1))
	end
end

vgui.Register("MRPCategory", PANEL, "Panel")

