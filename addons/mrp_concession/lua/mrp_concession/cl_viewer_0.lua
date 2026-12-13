-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_viewer.lua






























MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

local FOV = 34
local SPIN = 14           
local IDLE = 2.5          
local DRAG = 0.4          
local ZOOM_MIN, ZOOM_MAX = 0.7, 1.6
local PITCH = 18                   
local PITCH_MIN, PITCH_MAX = 2, 80  
local DRAG_Y = 0.3                 
local FRONT = -35                  

local PANEL = {}

function PANEL:Init()
	self:SetFOV(FOV)
	self:SetAnimated(false)

	self.m_yaw = 215
	self.m_pitch = PITCH
	self.m_zoom = 1
	self.m_touched = 0
	self.m_wheels = {}
end

local function removeAll(list)
	for _, w in ipairs(list or {}) do
		if IsValid(w) then w:Remove() end
	end
end

local function toVec(t) return istable(t) and Vector(t[1] or 0, t[2] or 0, t[3] or 0) or Vector() end
local function toAng(t) return istable(t) and Angle(t[1] or 0, t[2] or 0, t[3] or 0) or Angle() end









local function hasModel(model)
	return isstring(model) and model ~= "" and file.Exists(model, "GAME")
end















function C.WheelScale(w, ent)
	local r = tonumber(w.r)

	if r and r > 0 and IsValid(ent) and (w.u or istable(w.ms)) then
		local mins, maxs = ent:GetModelBounds()

		if mins and maxs then
			local box = maxs - mins

			if w.u then
				if box.z > 0 then
					local s = r / (box.z * 0.5)

					return Vector(s, s, s)
				end
			elseif box.x > 0 and box.y > 0 and box.z > 0 then
				local ms = toVec(w.ms)

				return Vector(ms.x * r * 2 / box.x, ms.y * r * 2 / box.y, ms.z * r * 2 / box.z)
			end
		end
	end

	return toVec(w.s)
end

 
local function keyOf(view)
	if not istable(view) or not isstring(view.model) then return nil end

	local parts = { view.model, tostring(view.yaw or 0) }

	 
	 
	for _, w in ipairs(view.wheels or {}) do
		parts[#parts + 1] = tostring(w.m) .. "@" .. tostring(w.d) .. "/" .. tostring(w.r)
	end

	return table.concat(parts, "|")
end

 
local function onScreen(pnl)
	while IsValid(pnl) do
		if not pnl:IsVisible() then return false end
		pnl = pnl:GetParent()
	end

	return true
end

 
function PANEL:Unload()
	removeAll(self.m_wheels)
	self.m_wheels = {}
	self.m_bounds = nil
	self.m_loaded = nil

	if IsValid(self:GetEntity()) then self:SetModel("") end
end

 
 
 
function PANEL:SetVehicle(view)
	local key = keyOf(view)

	 
	if key and key == self.m_key then return end

	self:Unload()

	self.m_view = view
	self.m_key = key
	self.m_retry = 0
end

 
 
function PANEL:Load()
	local view = self.m_view

	removeAll(self.m_wheels)
	self.m_wheels = {}
	self.m_bounds = nil
	self.m_loaded = true

	local model = istable(view) and view.model or nil

	if not hasModel(model) then
		self:SetModel("")

		return false
	end

	self:SetModel(model)

	local ent = self:GetEntity()
	if not IsValid(ent) then return false end

	ent:SetSkin(self.m_skin or 0)

	for i, v in pairs(self.m_groups or {}) do ent:SetBodygroup(i, v) end

	ent:SetAngles(Angle(0, tonumber(view.yaw) or 0, 0))
	ent:SetPos(vector_origin)

	local lo, hi = self:Bounds(ent, tonumber(view.yaw) or 0)

	for _, w in ipairs(view.wheels or {}) do
		if hasModel(w.m) then
			local m = ClientsideModel(w.m, RENDERGROUP_OPAQUE)

			if IsValid(m) then
				m:SetNoDraw(true)

				local mat = Matrix()
				mat:SetTranslation(toVec(w.o))
				mat:SetAngles(toAng(w.a))
				mat:SetScale(C.WheelScale(w, m))
				m:EnableMatrix("RenderMultiply", mat)

				m:SetPos(toVec(w.p) - Vector(0, 0, tonumber(w.d) or 0))
				m:SetAngles(angle_zero)

				self.m_wheels[#self.m_wheels + 1] = m

				 
				local p = m:GetPos()
				lo.z = math.min(lo.z, p.z - 20)
			end
		end
	end

	self.m_bounds = { mins = lo, maxs = hi }

	return true
end

 
function PANEL:Bounds(ent, yaw)
	local mins, maxs = ent:GetRenderBounds()
	local rot = Angle(0, yaw, 0)
	local lo = Vector(math.huge, math.huge, math.huge)
	local hi = Vector(-math.huge, -math.huge, -math.huge)

	for i = 0, 7 do
		local c = Vector(
			bit.band(i, 1) ~= 0 and maxs.x or mins.x,
			bit.band(i, 2) ~= 0 and maxs.y or mins.y,
			bit.band(i, 4) ~= 0 and maxs.z or mins.z)

		c:Rotate(rot)

		lo.x, lo.y, lo.z = math.min(lo.x, c.x), math.min(lo.y, c.y), math.min(lo.z, c.z)
		hi.x, hi.y, hi.z = math.max(hi.x, c.x), math.max(hi.y, c.y), math.max(hi.z, c.z)
	end

	return lo, hi
end

 
function PANEL:SetSkin(skin)
	self.m_skin = math.max(0, math.floor(tonumber(skin) or 0))

	local ent = self:GetEntity()
	if IsValid(ent) then ent:SetSkin(self.m_skin) end
end

 
 
function PANEL:SetBodygroups(groups)
	local ent = self:GetEntity()

	if IsValid(ent) then
		for i in pairs(self.m_groups or {}) do ent:SetBodygroup(i, 0) end
		for i, v in pairs(groups or {}) do ent:SetBodygroup(i, v) end
	end

	self.m_groups = table.Copy(groups or {})
end

 
function PANEL:SetPaint(col)
	self:SetColor(IsColor(col) and col or color_white)
end

 
 
 

 
 
 
function PANEL:SetStatic(static)
	self.m_static = static and true or nil
	if static then
		self.m_yaw = FRONT
		self.m_pitch = PITCH
	end
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	 
	local now = RealTime()
	if now - (self.m_lastClick or 0) < 0.3 then
		self.m_lastClick = 0
		self.m_yaw, self.m_pitch, self.m_zoom = FRONT, PITCH, 1
		self.m_touched = now
		return
	end
	self.m_lastClick = now

	self.m_dragX, self.m_dragY = gui.MouseX(), gui.MouseY()
	self.m_dragFrom, self.m_dragPitch = self.m_yaw, self.m_pitch
	self:MouseCapture(true)
end

function PANEL:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	self.m_dragX = nil
	self.m_touched = RealTime()
	self:MouseCapture(false)
end

function PANEL:OnMouseWheeled(delta)
	self.m_zoom = math.Clamp(self.m_zoom - delta * 0.08, ZOOM_MIN, ZOOM_MAX)
	self.m_touched = RealTime()

	return true
end

function PANEL:OnCursorEntered() self:SetCursor("sizeall") end

function PANEL:LayoutEntity()
	local b = self.m_bounds
	if not b then return end

	local now = RealTime()
	local dt = FrameTime()

	if self.m_dragX then
		if not input.IsMouseDown(MOUSE_LEFT) then
			self.m_dragX = nil
			self.m_touched = now
			self:MouseCapture(false)
		else
			self.m_yaw = self.m_dragFrom + (self.m_dragX - gui.MouseX()) * DRAG
			self.m_pitch = math.Clamp(self.m_dragPitch + (gui.MouseY() - self.m_dragY) * DRAG_Y, PITCH_MIN, PITCH_MAX)
		end
	elseif not self.m_static and now - self.m_touched > IDLE then
		self.m_yaw = self.m_yaw + SPIN * dt
	end

	local center = (b.mins + b.maxs) * 0.5
	local size = b.maxs - b.mins
	local radius = math.max(size:Length() * 0.5, 20)

	 
	local dist = radius / math.sin(math.rad(FOV * 0.5)) * 0.92 * self.m_zoom
	local yaw, pitch = math.rad(self.m_yaw), math.rad(self.m_pitch or PITCH)

	local pos = center + Vector(math.cos(pitch) * math.cos(yaw), math.cos(pitch) * math.sin(yaw), math.sin(pitch)) * dist

	self:SetCamPos(pos)
	self:SetLookAt(center - Vector(0, 0, size.z * 0.08))
end

 
 
 

 
 
 
 
function PANEL:Think()
	if not self.m_view or IsValid(self:GetEntity()) then return end
	if not onScreen(self) then return end

	local now = RealTime()
	if now < (self.m_retry or 0) then return end
	self.m_retry = now + 1

	self:Load()
end

function PANEL:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "sunken", MRP.S(MRP.Radius.XL))

	if not IsValid(self:GetEntity()) then
		MRP.Draw.Text((self.m_view and self.m_loaded) and "Aperçu indisponible" or "", MRP.Font.Small,
			w * 0.5, h * 0.5, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	 
	 
	baseclass.Get("DModelPanel").Paint(self, w, h)
end

function PANEL:PostDrawModel()
	if #self.m_wheels == 0 then return end

	 
	render.SetColorModulation(1, 1, 1)

	for _, m in ipairs(self.m_wheels) do
		if IsValid(m) then m:DrawModel() end
	end
end

function PANEL:OnRemove()
	removeAll(self.m_wheels)
end

vgui.Register("MRPConcessionViewer", PANEL, "DModelPanel")

 
 
 






















local STUDIO_BASE = "MRPTuningViewer"
local STUDIO_SPIN = 8         

local STUDIO = {}

local function studioBase()
	return vgui.GetControlTable(STUDIO_BASE) or {}
end

 
function C.HasStudio()
	local base = vgui.GetControlTable(STUDIO_BASE)

	return base ~= nil and isfunction(base.SetStudio) and isfunction(base.SetVehicleClass)
		and isfunction(base.SetLooks)
end

function STUDIO:Init()
	self.m_lastTouch = 0

	self:SetStudio(true)
	self:SetLight(cookie.GetString("mrp_concession_light", "studio"))
end

 
 
function STUDIO:SetLight(mode)
	mode = mode == "night" and "night" or "studio"

	self.m_light = mode
	self:SetLighting(mode)
	 
	self:SetFocusLayer(mode == "night" and "headlight" or nil)
end

function STUDIO:GetLight() return self.m_light end

 
function STUDIO:SetVehicle(view, class)
	self.m_want = isstring(class) and class ~= "" and class or nil
	 
	 
	self.m_dealerView = istable(view) and view or nil
end

 
function STUDIO:SetSkin(skin)
	self.m_skinPick = math.max(0, math.floor(tonumber(skin) or 0))
	self:SetAppearance(self.m_skinPick, self.m_groupsPick)
end

 
function STUDIO:SetBodygroups(groups)
	self.m_groupsPick = table.Copy(groups or {})
	self:SetAppearance(self.m_skinPick or 0, self.m_groupsPick)
end

function STUDIO:SetPaint(col)
	self.m_paintCol = IsColor(col) and { col.r, col.g, col.b } or nil

	if self.m_shown then self:ApplyPaint() end
end

function STUDIO:ApplyPaint()
	self:SetLooks(nil, 1, nil, nil, self.m_paintCol, nil, nil)
end

 
function STUDIO:Recenter()
	self.m_lastTouch = RealTime()
	self:SetView("overview")
end

function STUDIO:Think()
	if self.m_want ~= self.m_shown and onScreen(self) then
		self.m_shown = self.m_want

		if self.m_want then
			self:SetVehicleClass(self.m_want)
			self:SetView("overview", true)
			self:ApplyPaint()
		else
			self.m_class = nil
			self:SetModel("")
		end
	end

	local think = studioBase().Think
	if think then think(self) end
end

function STUDIO:OnMousePressed(code)
	self.m_lastTouch = RealTime()

	return studioBase().OnMousePressed(self, code)
end

function STUDIO:OnMouseReleased(code)
	self.m_lastTouch = RealTime()

	return studioBase().OnMouseReleased(self, code)
end

function STUDIO:OnMouseWheeled(delta)
	self.m_lastTouch = RealTime()

	return studioBase().OnMouseWheeled(self, delta)
end

function STUDIO:LayoutEntity(ent)
	local to = self.m_to

	 
	 
	if to and not self.m_drag and RealTime() - self.m_lastTouch > IDLE
		and (self.m_from == to or RealTime() - (self.m_start or 0) > 1) then
		self.m_from = to
		to.yaw = to.yaw + STUDIO_SPIN * FrameTime()
	end

	return studioBase().LayoutEntity(self, ent)
end

vgui.Register("MRPConcessionStudio", STUDIO, STUDIO_BASE)

 
 
 
 
 
function C.CreateViewer(parent)
	if C.HasStudio() then
		local ok, pnl = pcall(vgui.Create, "MRPConcessionStudio", parent)

		if ok and IsValid(pnl) then return pnl, true end

		 
		for _, child in ipairs(IsValid(parent) and parent:GetChildren() or {}) do
			if child:GetName() == "MRPConcessionStudio" then child:Remove() end
		end
	end

	return vgui.Create("MRPConcessionViewer", parent), false
end

 
 
 
 
 
 
 
 
 
 
 
 
 

C.VitrineClass = "mrp_concession_vitrine"

local VIEWS = { src = nil, byClass = {} }

 
local function viewOf(class)
	local data = MRP.Sync and MRP.Sync.Get("mrp_concession.catalog")
	local list = istable(data) and data.vehicles or nil

	if list ~= VIEWS.src then
		VIEWS.src, VIEWS.byClass = list, {}

		for _, v in ipairs(list or {}) do
			if v.class and istable(v.view) then VIEWS.byClass[v.class] = v.view end
		end
	end

	return VIEWS.byClass[class]
end

do
	local ENT = {}
	ENT.Type = "anim"
	ENT.Base = "base_anim"
	ENT.PrintName = "Vitrine de concession"
	ENT.Spawnable = false
	ENT.AdminOnly = true
	ENT.RenderGroup = RENDERGROUP_OPAQUE

	function ENT:SetupDataTables()
		self:NetworkVar("String", 0, "VClass")
		self:NetworkVar("Float", 0, "Spin")
	end

	function ENT:Unload()
		local p = self.m_parts

		if p then
			if IsValid(p.body) then p.body:Remove() end
			removeAll(p.wheels)
		end

		self.m_parts = nil
	end

	function ENT:OnRemove() self:Unload() end

	 
	function ENT:Load(class, view)
		self:Unload()
		self.m_class = class
		self.m_key = keyOf(view)

		if not (view and hasModel(view.model)) then return false end

		local body = ClientsideModel(view.model, RENDERGROUP_OPAQUE)
		if not IsValid(body) then return false end

		body:SetNoDraw(true)

		local yaw = tonumber(view.yaw) or 0
		local p = { body = body, wheels = {}, yaw = yaw }

		 
		local mins, maxs = body:GetRenderBounds()
		local rot = Angle(0, yaw, 0)
		local lo = Vector(math.huge, math.huge, math.huge)
		local hi = Vector(-math.huge, -math.huge, -math.huge)

		for i = 0, 7 do
			local c = Vector(
				bit.band(i, 1) ~= 0 and maxs.x or mins.x,
				bit.band(i, 2) ~= 0 and maxs.y or mins.y,
				bit.band(i, 4) ~= 0 and maxs.z or mins.z)

			c:Rotate(rot)
			lo.x, lo.y, lo.z = math.min(lo.x, c.x), math.min(lo.y, c.y), math.min(lo.z, c.z)
			hi.x, hi.y, hi.z = math.max(hi.x, c.x), math.max(hi.y, c.y), math.max(hi.z, c.z)
		end

		 
		 
		 
		local bottom = lo.z

		for _, w in ipairs(view.wheels or {}) do
			if hasModel(w.m) then
				local m = ClientsideModel(w.m, RENDERGROUP_OPAQUE)

				if IsValid(m) then
					m:SetNoDraw(true)

					local mat = Matrix()
					mat:SetTranslation(toVec(w.o))
					mat:SetAngles(toAng(w.a))
					mat:SetScale(C.WheelScale(w, m))
					m:EnableMatrix("RenderMultiply", mat)

					local local_ = toVec(w.p) - Vector(0, 0, tonumber(w.d) or 0)
					local wmins, wmaxs = m:GetRenderBounds()
					local size = wmaxs - wmins
					local s = C.WheelScale(w, m)
					local radius = math.max(size.x, size.y, size.z) * 0.5 * math.max(s.x, s.y, s.z)

					bottom = math.min(bottom, local_.z + toVec(w.o).z - radius)

					p.wheels[#p.wheels + 1] = { ent = m, pos = local_ }
				end
			end
		end

		p.center = Vector((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, bottom)

		local r = math.sqrt(((hi.x - lo.x) * 0.5) ^ 2 + ((hi.y - lo.y) * 0.5) ^ 2) + 10
		self:SetRenderBounds(Vector(-r, -r, 0), Vector(r, r, hi.z - bottom + 10))

		self.m_parts = p

		return true
	end

	function ENT:Draw()
		local class = self:GetVClass()
		local view = viewOf(class)

		 
		 
		 
		local lost = self.m_parts and not IsValid(self.m_parts.body)

		if class ~= self.m_class or view ~= self.m_viewRef or lost then
			if RealTime() >= (self.m_retry or 0) then
				self.m_retry = RealTime() + 1

				if lost or class ~= self.m_class or keyOf(view) ~= self.m_key then self:Load(class, view) end

				self.m_viewRef = view
			end
		end

		local p = self.m_parts
		if not p then return end

		 
		 
		local spin = (self:GetAngles().y + CurTime() * self:GetSpin()) % 360
		local frame = Angle(0, spin, 0)

		 
		local offset = Vector(p.center.x, p.center.y, p.center.z)
		offset:Rotate(frame)

		local origin = self:GetPos() - offset

		local body = p.body
		body:SetPos(origin)
		body:SetAngles(Angle(0, spin + p.yaw, 0))
		body:SetupBones()
		body:DrawModel()

		for _, w in ipairs(p.wheels) do
			if IsValid(w.ent) then
				local pos = Vector(w.pos.x, w.pos.y, w.pos.z)
				pos:Rotate(frame)

				w.ent:SetPos(origin + pos)
				w.ent:SetAngles(frame)
				w.ent:SetupBones()
				w.ent:DrawModel()
			end
		end
	end

	scripted_ents.Register(ENT, C.VitrineClass)
end

