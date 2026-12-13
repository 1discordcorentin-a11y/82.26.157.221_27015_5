-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/frame.lua





























 
 
 

local BACKDROP = {}

function BACKDROP:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:SetZPos(-1)

	self.m_alpha = 0
	self.m_frame = nil
	self.m_veil = true
	self.m_dim = false
	self.m_since = RealTime()
end












function BACKDROP:OnMousePressed()
	local frame = self.m_frame
	if not IsValid(frame) then return end

	frame:MoveToFront()
	frame:RequestFocus()
end







function BACKDROP:Think()
	if self.m_owned and not IsValid(self.m_frame) then self:Remove() end
end

 
 
 
 
function BACKDROP:Paint(w, h)
	if not self.m_dim then return end

	local d = MRP.Dim
	local t = math.Clamp((RealTime() - self.m_since) / d.In, 0, 1)

	t = 1 - (1 - t) ^ 3

	 
	local col = self.m_dimCol

	if not col then
		col = Color(d.Color.r, d.Color.g, d.Color.b, 0)
		self.m_dimCol = col
	end

	col.a = 255 * d.Alpha * t

	MRP.Draw.Box(0, 0, w, h, col)
end

vgui.Register("MRPBackdrop", BACKDROP, "Panel")

 
 
 

local PANEL = {}

AccessorFunc(PANEL, "m_title",     "Title")
AccessorFunc(PANEL, "m_subtitle",  "Subtitle")
AccessorFunc(PANEL, "m_icon",      "Icon")
AccessorFunc(PANEL, "m_radius",    "Radius")
AccessorFunc(PANEL, "m_draggable", "Draggable")
AccessorFunc(PANEL, "m_modal",     "Modal")
AccessorFunc(PANEL, "m_veil",      "Veil")
 
AccessorFunc(PANEL, "m_dim",       "Dim")
AccessorFunc(PANEL, "m_showLogo",  "ShowLogo")
AccessorFunc(PANEL, "m_closable",  "Closable")
 
 
AccessorFunc(PANEL, "m_spark",     "Spark")
 
 
 
AccessorFunc(PANEL, "m_sound",     "Sound")

function PANEL:Init()
	self.m_title = "ModernlyRP"
	self.m_subtitle = nil
	self.m_icon = nil
	self.m_radius = MRP.Radius.XL
	self.m_draggable = true
	self.m_modal = true
	self.m_veil = true
	self.m_dim = false
	 
	self.m_mrpFrame = true
	self.m_showLogo = false
	self.m_closable = true
	self.m_spark = true
	self.m_sound = true

	self.m_opening = 0
	self.m_closing = false
	self.m_lift = 0

	self:SetSize(MRP.S(840), MRP.S(620))

	 
	self.Header = vgui.Create("Panel", self)
	self.Header:Dock(TOP)
	self.Header:SetTall(self:HeaderHeight())
	self.Header.Paint = function() end

	self.CloseButton = vgui.Create("MRPIconButton", self.Header)
	self.CloseButton:SetIcon("close")
	self.CloseButton.DoClick = function() self:Close() end

	 
	self.Body = vgui.Create("Panel", self)
	self.Body:Dock(FILL)
	self.Body.Paint = function() end

	self:SetBodyPadding(MRP.Space.XL)
end

function PANEL:HeaderHeight()
	return MRP.S(self.m_subtitle and 86 or 72)
end

function PANEL:SetTitle(text)
	self.m_title = text
	return self
end

function PANEL:SetSubtitle(text)
	self.m_subtitle = text

	if IsValid(self.Header) then
		self.Header:SetTall(self:HeaderHeight())
	end

	return self
end

 
 
 
 
 
 
function PANEL:SetBodyPadding(space)
	local p = MRP.S(space)

	self.m_bodyPad = space
	self.Body:DockPadding(p, p, p, p)

	return self
end

 
function PANEL:BodyPadding()
	return MRP.S(self.m_bodyPad or MRP.Space.XL)
end

 
 
 
function PANEL:SetResponsiveSize(fracW, fracH, minW, minH, maxW, maxH)
	self:SetSize(MRP.WindowSize(fracW, fracH, minW, minH, maxW, maxH))
	self:Center()

	return self
end

 
function PANEL:Open()
	if self.m_sound then MRP.Play("Open") end

	 
	 
	local posing = MRP.Pose and MRP.Pose.IsOpen and MRP.Pose.IsOpen()

	if self.m_modal and not posing then
		self.m_backdrop = vgui.Create("MRPBackdrop")
		self.m_backdrop:MakePopup()
		self.m_backdrop:SetKeyboardInputEnabled(false)

		 
		 
		self.m_backdrop.m_frame = self
		self.m_backdrop.m_owned = true
		self.m_backdrop.m_veil = self.m_veil ~= false
		self.m_backdrop.m_dim = self.m_dim == true
		self.m_backdrop.m_since = RealTime()
	end

	self:MakePopup()
	self:Center()

	self.m_lift = 0
	self.m_opening = 0

	MRP.Tween(MRP.Duration.Slow, MRP.Ease.OutExpo, function(v)
		if IsValid(self) then self.m_opening = v end
	end, nil, self)

	return self
end

 
function PANEL:Close()
	if self.m_closing then return end

	self.m_closing = true

	if self.m_sound then MRP.Play("Close") end

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	if IsValid(self.m_backdrop) then
		self.m_backdrop:SetMouseInputEnabled(false)
		self.m_backdrop:MRPFadeOut(MRP.Duration.Fast)
	end

	self:OnClose()

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(self) then self.m_opening = 1 - v end
	end, function()
		if IsValid(self) then self:Remove() end
	end, self)
end

 
function PANEL:OnClose() end

function PANEL:OnRemove()
	if IsValid(self.m_backdrop) then self.m_backdrop:Remove() end
end

 
function PANEL:DropBackdrop()
	self.m_modal = false

	if IsValid(self.m_backdrop) then self.m_backdrop:Remove() end

	self.m_backdrop = nil
end

function PANEL:OnKeyCodePressed(key)
	if key == KEY_ESCAPE and self.m_closable then
		self:Close()
		return true
	end
end

 
 
 

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.m_draggable then return end

	local _, my = self:CursorPos()
	if my > self:HeaderHeight() then return end

	local mx = select(1, self:CursorPos())

	self.m_drag = { x = mx, y = my }
	self:MouseCapture(true)
end

function PANEL:OnMouseReleased()
	self.m_drag = nil
	self:MouseCapture(false)
end

function PANEL:Think()
	self:ApplyOpening()

	if not self.m_drag then return end

	local mx, my = input.GetCursorPos()

	self:SetPos(
		math.Clamp(mx - self.m_drag.x, -self:GetWide() + MRP.S(80), ScrW() - MRP.S(80)),
		math.Clamp(my - self.m_drag.y, 0, ScrH() - MRP.S(40)) + self.m_lift
	)
end

 
 
 
 
 
function PANEL:ApplyOpening()
	local t = self.m_opening

	self:SetAlpha(t * 255)

	local lift = (1 - t) * MRP.S(14)

	if math.abs(lift - self.m_lift) > 0.1 then
		local x, y = self:GetPos()

		self:SetPos(x, y - self.m_lift + lift)
		self.m_lift = lift
	end
end

 
 
 

function PANEL:PerformLayout(w, h)
	if IsValid(self.CloseButton) then
		local size = MRP.S(42)
		local pad = MRP.S(MRP.Space.LG)

		self.CloseButton:SetSize(size, size)
		self.CloseButton:SetPos(w - size - pad, (self:HeaderHeight() - size) / 2)
		self.CloseButton:SetVisible(self.m_closable)
	end
end

 
function PANEL:HasSpark()
	if not self.m_spark then return false end

	return self:GetWide() < ScrW() * 0.98 or self:GetTall() < ScrH() * 0.98
end

function PANEL:Paint(w, h)
	if self.m_opening <= 0.001 then return end

	local r = MRP.S(self.m_radius)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Base)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	self:PaintHeader(0, 0, w, self:HeaderHeight(), r)

	if self:HasSpark() then MRP.Draw.Spark(0, 0) end
end

function PANEL:PaintHeader(x, y, w, h, radius)
	 
	 
	local pad = MRP.S(MRP.Space.XL)
	local cx = x + pad
	local cy = y + h / 2

	if self.m_showLogo then
		 
		 
		 
		local size = math.max(MRP.S(MRP.LogoSize.Min), h - MRP.S(MRP.Space.LG))
		local drawn = MRP.Logo.DrawWord(cx, cy - size / 2, size)

		if drawn > 0 then
			cx = cx + drawn + MRP.S(MRP.Space.LG)
			MRP.Draw.Box(cx, cy - MRP.S(14), MRP.S(1), MRP.S(28), MRP.Color.Border)
			cx = cx + MRP.S(MRP.Space.LG)
		end

	elseif self.m_icon then
		local size = MRP.S(28)

		MRP.Icon(self.m_icon, cx, cy - size / 2, size, MRP.Color.Primary)
		cx = cx + size + MRP.S(MRP.Space.MD)
	end

	if self.m_subtitle then
		MRP.Draw.Text(self.m_title, MRP.Font.H3, cx, cy - MRP.S(13),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		MRP.Draw.Text(MRP.Truncate(self.m_subtitle, MRP.Font.Small, w - pad * 2 - MRP.S(40)),
			MRP.Font.Small, cx, cy + MRP.S(14),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.Text(self.m_title, MRP.Font.H3, cx, cy,
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.Box(x, y + h - MRP.S(1), w, MRP.S(1), MRP.Color.Border)
end

vgui.Register("MRPFrame", PANEL, "EditablePanel")

