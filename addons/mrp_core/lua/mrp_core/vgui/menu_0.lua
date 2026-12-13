-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/menu.lua























local PANEL = {}

AccessorFunc(PANEL, "m_minWidth", "MinWidth")    
AccessorFunc(PANEL, "m_maxWidth", "MaxWidth")

local ROW_HEIGHT = 46
local SEPARATOR  = 9

function PANEL:Init()
	self.m_minWidth = 180
	self.m_maxWidth = 360

	self.Rows = {}
	self.m_items = {}
	self.m_armed = false

	self:SetPaintedManually(false)
	self:SetKeyboardInputEnabled(true)
end

 
 
 
 
 
function PANEL:AddItem(def)
	self.m_items[#self.m_items + 1] = def

	if def.separator then return nil end

	local row = vgui.Create("DButton", self)

	 
	row:SetText("")
	 
	row.OnMouseWheeled = function(_, delta) return self:OnMouseWheeled(delta) end
	row:SetTall(MRP.S(ROW_HEIGHT))
	row:SetCursor(def.enabled ~= false and "hand" or "no")

	row.m_def = def

	row.Paint = function(pnl, w, h)
		local on = def.enabled ~= false
		local hover = MRP.Motion(pnl, "hover", (on and pnl:IsHovered()) and 1 or 0, MRP.Speed.Fast)
		local danger = def.variant == "danger"

		local col = danger and MRP.Color.Danger or MRP.Color.Text

		if not on then col = MRP.Color.TextDisabled end

		if hover > 0.01 then
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.SM),
				danger and MRP.Alpha(MRP.Color.Danger, 26 * hover)
					or MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
		end

		local pad = MRP.S(MRP.Space.SM)
		local x = pad

		if def.icon then
			local s = MRP.S(19)

			MRP.Icon(def.icon, x, (h - s) / 2, s, col)

			x = x + s + MRP.S(MRP.Space.XS)
		end

		MRP.Draw.Text(MRP.Truncate(def.label or "", MRP.Font.Body, w - x - pad),
			MRP.Font.Body, x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	row.DoClick = function()
		if def.enabled == false then return end

		MRP.Play("Select")

		 
		 
		self:Close()

		if def.onClick then def.onClick() end
	end

	self.Rows[#self.Rows + 1] = row

	return row
end

 
function PANEL:MeasureWidth()
	local widest = 0

	for _, def in ipairs(self.m_items) do
		if not def.separator then
			local w = MRP.TextWidth(def.label or "", MRP.Font.Body)

			if def.icon then w = w + MRP.S(19) + MRP.S(MRP.Space.XS) end

			widest = math.max(widest, w)
		end
	end

	return math.Clamp(widest + MRP.S(MRP.Space.SM) * 2 + MRP.S(MRP.Space.MD),
		MRP.S(self.m_minWidth), MRP.S(self.m_maxWidth))
end

 
function PANEL:MeasureHeight()
	local tall = MRP.S(MRP.Space.XS) * 2

	for _, def in ipairs(self.m_items) do
		tall = tall + MRP.S(def.separator and SEPARATOR or ROW_HEIGHT)
	end

	return tall
end








function PANEL:MaxScroll()
	return math.max(0, (self.m_contentH or 0) - self:GetTall())
end

function PANEL:OnMouseWheeled(delta)
	local max = self:MaxScroll()
	if max <= 0 then return end

	self.m_scroll = math.Clamp((self.m_scroll or 0) - delta * MRP.S(ROW_HEIGHT) * 2, 0, max)
	self:InvalidateLayout()

	return true
end

function PANEL:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.XS)
	local y = pad - (self.m_scroll or 0)
	local index = 0

	for _, def in ipairs(self.m_items) do
		if def.separator then
			y = y + MRP.S(SEPARATOR)
		else
			index = index + 1

			local row = self.Rows[index]

			if IsValid(row) then
				row:SetPos(pad, y)
				row:SetSize(w - pad * 2, MRP.S(ROW_HEIGHT))
			end

			y = y + MRP.S(ROW_HEIGHT)
		end
	end
end

 
 
function PANEL:Open(x, y)
	if not x or not y then x, y = input.GetCursorPos() end

	 
	 
	self.m_returnFocus = vgui.GetKeyboardFocus()

	local w, h = self:MeasureWidth(), self:MeasureHeight()

	 
	 
	local margin = MRP.S(8)

	 
	self.m_contentH, self.m_scroll = h, 0
	h = math.min(h, ScrH() - margin * 2)

	if x + w > ScrW() - margin then x = math.max(margin, x - w) end
	if y + h > ScrH() - margin then y = math.max(margin, y - h) end
	y = math.Clamp(y, margin, ScrH() - margin - h)

	self:SetSize(w, h)
	self:SetPos(x, y)
	self:MakePopup()
	self:MoveToFront()

	self.m_x, self.m_y = x, y

	









	timer.Simple(0, function()
		if IsValid(self) and not self.m_closing then self:MoveToFront() end
	end)

	 
	local slide = MRP.S(6)

	self:SetAlpha(0)
	self:SetPos(x, y + slide)

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutCubic, function(v)
		if IsValid(self) then
			self:SetAlpha(v * 255)
			self:SetPos(x, y + slide * (1 - v))
		end
	end, nil, self)

	return self
end

 
function PANEL:Close()
	if self.m_closing then return end

	self.m_closing = true

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	if IsValid(self.m_returnFocus) then self.m_returnFocus:RequestFocus() end

	if MRP.__menu == self then MRP.__menu = nil end

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(self) then self:SetAlpha((1 - v) * 255) end
	end, function()
		if IsValid(self) then self:Remove() end
	end, self)
end

function PANEL:Think()
	if self.m_closing then return end

	local down = input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)

	






	if not self.m_armed then
		self.m_armed = not down

		return
	end

	 
	 
	if down and not self:IsHovered() and not self:IsChildHovered() then
		self:Close()
	end
end

function PANEL:OnKeyCodePressed(key)
	if key == KEY_ESCAPE then self:Close() end
end

function PANEL:Paint(w, h)
	local r = MRP.S(MRP.Radius.MD)

	MRP.Draw.Shadow(0, 0, w, h, r, MRP.Elevation.High)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	 
	local pad = MRP.S(MRP.Space.XS)
	local y = pad - (self.m_scroll or 0)

	for _, def in ipairs(self.m_items) do
		if def.separator then
			local step = MRP.S(SEPARATOR)
			local ly = math.floor(y + step / 2)

			if ly > 0 and ly < h then
				surface.SetDrawColor(MRP.Color.Border)
				surface.DrawRect(pad * 2, ly, w - pad * 4, 1)
			end

			y = y + step
		else
			y = y + MRP.S(ROW_HEIGHT)
		end
	end

	 
	local max = self:MaxScroll()

	if max > 0 then
		local tw = MRP.S(3)
		local track = h - pad * 2
		local th = math.max(MRP.S(24), track * h / self.m_contentH)
		local ty = pad + (track - th) * ((self.m_scroll or 0) / max)

		MRP.Draw.RoundedBox(w - tw - MRP.S(3), ty, tw, th, tw / 2, MRP.Alpha(MRP.Color.TextDisabled, 210))
	end
end

vgui.Register("MRPMenu", PANEL, "EditablePanel")

 
 
 

 
function MRP.CloseMenu()
	if IsValid(MRP.__menu) then MRP.__menu:Close() end

	MRP.__menu = nil
end

 
 
 
 
 
 
function MRP.Menu(items, x, y)
	MRP.CloseMenu()

	if not istable(items) or #items == 0 then return nil end

	local menu = vgui.Create("MRPMenu")

	for _, def in ipairs(items) do
		if istable(def) then menu:AddItem(def) end
	end

	menu:Open(x, y)

	MRP.__menu = menu

	return menu
end

