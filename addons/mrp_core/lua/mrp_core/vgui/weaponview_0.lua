-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/weaponview.lua



























local VIEW = {}

function VIEW:Init()
	self:SetMouseInputEnabled(false)
	self.m_yaw = 25
	self.m_spin = false
end

function VIEW:SetWeapon(class)
	if self.m_class == class then return end

	self.m_class = class

	if self.m_display then self.m_display:Remove() self.m_display = nil end

	if isstring(class) and class ~= "" and MRP.Weapon and MRP.Weapon.Display
		and (not MRP.Weapon.Exists or MRP.Weapon.Exists(class)) then
		self.m_display = MRP.Weapon.Display(class)
	end
end

function VIEW:GetWeapon() return self.m_class end

 
function VIEW:HasWeapon() return self.m_display ~= nil end

 
 
 
function VIEW:SetSpin(state) self.m_spin = state and true or false end

 
 
function VIEW:SetInteractive(state)
	self.m_interactive = state and true or false
	self.m_zoom = self.m_zoom or 1
	self:SetMouseInputEnabled(self.m_interactive)
	self:SetCursor(self.m_interactive and "sizewe" or "arrow")
end

function VIEW:OnMousePressed(code)
	if not self.m_interactive or code ~= MOUSE_LEFT then return end

	self.m_dragX = gui.MouseX()
	self.m_spin = false
	self:MouseCapture(true)
end

function VIEW:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	self.m_dragX = nil
	self:MouseCapture(false)
end

function VIEW:OnMouseWheeled(delta)
	if not self.m_interactive then return end

	self.m_zoom = math.Clamp((self.m_zoom or 1) * (delta > 0 and 1.12 or 1 / 1.12), 0.6, 2.5)
	self.m_spin = false

	return true
end

function VIEW:Think()
	if not self.m_dragX then return end

	if not input.IsMouseDown(MOUSE_LEFT) then
		self.m_dragX = nil
		self:MouseCapture(false)
		return
	end

	local mx = gui.MouseX()
	self.m_yaw = (self.m_yaw + (mx - self.m_dragX) * 0.5) % 360
	self.m_dragX = mx
end

 
local function visibleRect(panel) return MRP.VisibleRect(panel) end

 
local function framing(self, display, w, h)
	local mins, maxs = display:Bounds()
	if not mins then return nil end

	local ang = Angle(0, self.m_yaw, 0)

	 
	 
	 
	local tmin, tmax = mins, maxs
	if display.TightBounds then tmin, tmax = display:TightBounds() end
	local center = ((tmin or mins) + (tmax or maxs)) / 2
	center:Rotate(ang)

	display:SetTransform(-center, ang, 1)

	 
	 
	 
	local size = (tmin and tmax) and (tmax - tmin):Length() or display:Size()
	local aspect = w / math.max(h, 1)
	local dist = math.max(size * 0.95, size * 0.55 * aspect) / (2 * math.tan(math.rad(15)))
	dist = dist / (self.m_zoom or 1)

	return Vector(dist * 0.12, dist, dist * 0.18), dist
end

 
local function drawLit(display) return MRP.Weapon.DrawLit(display) end

function VIEW:Paint(w, h)
	local display = self.m_display
	if not display then return end

	local mins = display:Bounds()
	if not mins then return end

	local cx, cy, cx2, cy2 = visibleRect(self)
	if cx2 <= cx or cy2 <= cy then return end

	if self.m_spin then self.m_yaw = (self.m_yaw + FrameTime() * 30) % 360 end

	local camPos, dist = framing(self, display, w, h)
	local x, y = self:LocalToScreen(0, 0)

	render.SetScissorRect(cx, cy, cx2, cy2, true)
	cam.Start3D(camPos, (-camPos):Angle(), 30, x, y, w, h, 1, dist * 4)
		drawLit(display)
	cam.End3D()
	render.SetScissorRect(0, 0, 0, 0, false)
end

 
 
 
function VIEW:PhotoScene(rtw, rth, w, h)
	local display = self.m_display
	if not display then return end

	local camPos, dist = framing(self, display, w, h)
	if not camPos then return end

	cam.Start({ type = "3D", origin = camPos, angles = (-camPos):Angle(), fov = 30,
		x = 0, y = 0, w = rtw, h = rth, aspect = w / math.max(h, 1), znear = 1, zfar = dist * 4 })
		drawLit(display)
	cam.End3D()
end

 
function VIEW:PhotoReady()
	local d = self.m_display

	return d ~= nil and d.linked and (d.measureLeft or 0) <= 0
end

function VIEW:OnRemove()
	if self.m_display then self.m_display:Remove() self.m_display = nil end
end

vgui.Register("MRPWeaponView", VIEW, "Panel")

