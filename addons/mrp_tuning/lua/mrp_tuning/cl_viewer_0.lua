-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_viewer.lua


















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local DURATION = 0.55
local FOV = 38

 
 
T.Bench = T.Bench or { skip = {}, cpu = 0 }

local SKIP = T.Bench.skip

local PANEL = {}

function PANEL:Init()
	self:SetFOV(FOV)
	self:SetAnimated(false)

	self.m_view = "overview"
	self.m_from = nil
	self.m_to = nil
	self.m_start = 0
	self.m_bounds = nil

	 
	self.m_studio = false
	self.m_focus = nil
	self.m_banner = nil
end

 
 
 
 
 
 
function PANEL:SetVehicleClass(class)
	local model = isstring(class)
		and (scripted_ents.GetMember(class, "ChassisModel") or scripted_ents.GetMember(class, "Model")) or nil

	self.m_class = class

	 
	 
	if not isstring(model) or model == "" or not file.Exists(model, "GAME") then
		self:SetModel("")
		self.m_bounds = nil

		return false
	end

	self:SetModel(model)
	self.m_look, self.m_wheel, self.m_looksKey = nil, nil, nil
	self:SetShowcase(nil)
	self.m_carBounds, self.m_carView, self.m_inShowcase = nil, nil, nil
	self:FreeRoom()
	self.m_floorZ, self.m_room, self.m_lamps = nil, nil, nil
	self.m_demoCache = nil

	local ent = self:GetEntity()
	if not IsValid(ent) then return false end

	local tdm = isstring(class) and scripted_ents.GetMember(class, "TDM") or nil
	local yaw = tdm and tonumber(tdm.deltaYaw) or 0
	ent:SetAngles(Angle(0, yaw, 0))
	ent.mrpFrameYaw = yaw    

	 
	 
	 
	self:ApplyAppearance(ent)
	self:ApplySkin()
	self.m_groupsTouched = nil
	self:ApplyGroups()

	self.m_bounds = self:ComputeBounds(ent, yaw)
	self:BuildStockWheels(ent)
	self:SetMarkers(self.m_markerList)
	self:SetView(self.m_view, true)

	return true
end









function PANEL:SetAppearance(skin, groups)
	self.m_appearance = { skin = tonumber(skin), groups = istable(groups) and groups or nil }

	local ent = self:GetEntity()
	if IsValid(ent) then self:ApplyAppearance(ent) end
end

function PANEL:ApplyAppearance(ent)
	local a = self.m_appearance
	if not (a and IsValid(ent)) then return end

	if a.skin then ent:SetSkin(a.skin) end

	for index, value in pairs(a.groups or {}) do
		ent:SetBodygroup(index, value)
	end

	 
	if self.ApplySkin then self:ApplySkin() end
	if self.ApplyGroups then self:ApplyGroups() end
end








function PANEL:SetKitGroups(groups)
	self.m_kitGroups = istable(groups) and groups or nil
	self:ApplyGroups()
end

function PANEL:SetKeptGroups(groups)
	self.m_keptGroups = istable(groups) and groups or nil
	self:ApplyGroups()
end

function PANEL:ApplyGroups()
	local ent = self:GetEntity()
	if not IsValid(ent) then return end

	local kit, kept = self.m_kitGroups or {}, self.m_keptGroups or {}
	local copied = self.m_appearance and self.m_appearance.groups or {}
	local touched = self.m_groupsTouched or {}
	local now = {}

	for idx = 0, ent:GetNumBodyGroups() - 1 do
		local want = kit[idx]
		if want == nil then want = kept[idx] end

		if want ~= nil then
			now[idx] = true
		elseif touched[idx] then
			want = copied[idx] or 0
		end

		if want ~= nil and want < ent:GetBodygroupCount(idx) and ent:GetBodygroup(idx) ~= want then
			ent:SetBodygroup(idx, want)
		end
	end

	self.m_groupsTouched = now
end

 
 
function PANEL:ComputeBounds(ent, yaw)
	local mins, maxs = ent:GetRenderBounds()
	local ang = Angle(0, yaw, 0)
	local lo = Vector(math.huge, math.huge, math.huge)
	local hi = Vector(-math.huge, -math.huge, -math.huge)

	for i = 0, 7 do
		local corner = Vector(
			bit.band(i, 1) ~= 0 and maxs.x or mins.x,
			bit.band(i, 2) ~= 0 and maxs.y or mins.y,
			bit.band(i, 4) ~= 0 and maxs.z or mins.z)

		corner:Rotate(ang)

		lo.x, lo.y, lo.z = math.min(lo.x, corner.x), math.min(lo.y, corner.y), math.min(lo.z, corner.z)
		hi.x, hi.y, hi.z = math.max(hi.x, corner.x), math.max(hi.y, corner.y), math.max(hi.z, corner.z)
	end

	return { mins = lo, maxs = hi }
end

 
 
 
 
 
 
function PANEL:ViewFor(name)
	local b = self.m_bounds
	if not b then return nil end

	local mins, maxs = b.mins, b.maxs
	local L, W, H = maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z
	local c = (mins + maxs) * 0.5

	 
	 
	if name == "overview" or name == nil then
		local radius = (maxs - mins):Length() * 0.5
		local dist = radius / math.tan(math.rad(FOV * 0.5)) * 1.08
		local dir = Vector(0.55, -1, 0.42)
		dir:Normalize()

		return { look = c, pos = c + dir * dist }
	end

	







	if name == "headlamp" then
		local lx, lz, n = 0, 0, 0

		for _, lp in ipairs(self:Lamps()) do
			lx, lz, n = lx + lp.pos.x, lz + lp.pos.z, n + 1
		end

		lx = n > 0 and lx / n or maxs.x
		lz = n > 0 and lz / n or (mins.z + H * 0.45)

		local floor = self:FloorZ() or mins.z
		local look = Vector(math.max(lx, maxs.x - L * 0.1) + L * 0.08, c.y, floor + (lz - floor) * 0.55)
		local far = self.m_far or 1

		return { look = look, pos = look + Vector(L * 0.62, -W * 0.85, H * 0.55) * far }
	end

	 
	local place = isstring(name) and string.match(name, "^sticker:([%w_]+)$")
	if place then return self:StickerView(place, b) end

	 
	local wheel = Vector(maxs.x - L * 0.2, mins.y + W * 0.08, mins.z + H * 0.28)

	local views = {
		engine = {
			look = Vector(maxs.x - L * 0.22, c.y, maxs.z - H * 0.3),
			pos = Vector(maxs.x + L * 0.45, c.y - W * 0.75, maxs.z + H * 0.75),
		},
		transmission = {
			look = Vector(c.x, c.y, mins.z + H * 0.2),
			pos = Vector(c.x + L * 0.15, mins.y - W * 1.35, mins.z + H * 0.25),
		},
		chassis = {
			look = Vector(c.x, c.y, mins.z + H * 0.3),
			pos = Vector(c.x - L * 0.35, mins.y - W * 1.6, mins.z + H * 0.35),
		},
		wheel = { look = wheel, pos = wheel + Vector(L * 0.22, -W * 1.05, H * 0.2) },
		brake = { look = wheel, pos = wheel + Vector(L * 0.1, -W * 0.62, H * 0.06) },
		rear = {
			look = Vector(mins.x + L * 0.12, c.y, c.z),
			pos = Vector(mins.x - L * 0.65, c.y - W * 0.95, maxs.z + H * 0.45),
		},

		 
		 
		kit_front = {
			look = Vector(maxs.x - L * 0.12, c.y, c.z),
			pos = Vector(maxs.x + L * 0.65, c.y - W * 0.95, maxs.z + H * 0.45),
		},
		kit_side = {
			look = Vector(c.x, c.y, c.z),
			pos = Vector(c.x + L * 0.12, mins.y - W * 1.9, maxs.z + H * 0.35),
		},
		kit_top = {
			look = Vector(c.x, c.y, maxs.z - H * 0.15),
			pos = Vector(c.x + L * 0.45, mins.y - W * 0.9, maxs.z + H * 1.6),
		},

		 
		 
		 
		 
		 
		 
		headlights = {
			look = Vector(maxs.x + L * 0.12, c.y, mins.z + H * 0.3),
			pos = Vector(maxs.x + L * 0.95, c.y - W * 1.55, mins.z + H * 1.05),
		},
		smoke = {
			look = Vector(mins.x + L * 0.08, c.y, mins.z + H * 0.5),
			pos = Vector(mins.x - L * 0.7, c.y - W * 1.7, mins.z + H * 1.05),
		},
		neon = {
			look = Vector(c.x, c.y, mins.z + H * 0.15),
			pos = Vector(c.x + L * 0.45, mins.y - W * 2.1, mins.z + H * 0.55),
		},
		glass = {
			look = Vector(c.x, c.y, maxs.z - H * 0.3),
			pos = Vector(c.x + L * 0.25, mins.y - W * 1.9, maxs.z + H * 0.5),
		},
		 
		seats = {
			look = Vector(c.x - L * 0.05, c.y, c.z),
			pos = Vector(c.x + L * 0.1, mins.y - W * 0.75, maxs.z + H * 0.9),
		},
	}

	local v = views[name]
	if not v then return self:ViewFor("overview") end

	 
	local far = self.m_far or 1
	if far ~= 1 then v = { look = v.look, pos = v.look + (v.pos - v.look) * far } end

	return v
end














local STICKER_WAIT = 4

 
 
local STICKER_FALLBACK = {
	hood            = { look = { 0.79, 0.5, 0.92 }, off = { 0.55, 0, 0.75 } },
	door_l          = { look = { 0.52, 1, 0.42 },   off = { 0, 1.2, 0.25 } },
	door_r          = { look = { 0.52, 0, 0.42 },   off = { 0, -1.2, 0.25 } },
	fender_l        = { look = { 0.74, 1, 0.5 },    off = { 0.1, 1.1, 0.2 } },
	fender_r        = { look = { 0.74, 0, 0.5 },    off = { 0.1, -1.1, 0.2 } },
	rear_window     = { look = { 0.16, 0.5, 0.82 }, off = { -0.6, 0, 0.3 } },
	windshield_band = { look = { 0.62, 0.5, 0.9 },  off = { 0.65, 0, 0.3 } },
}

function PANEL:StickerView(place, b)
	local mins, maxs = b.mins, b.maxs
	local size = maxs - mins
	local radius = size:Length() * 0.5
	local far = self.m_far or 1
	local ent = self:GetEntity()
	local a = IsValid(ent) and T.StickerAnchor and T.StickerAnchor(ent, place) or nil

	if a then
		self.m_stickerWait = nil

		local fm = T.StickerFrame and T.StickerFrame(ent)
		local ang = fm and fm:GetAngles() or ent:GetAngles()
		local look = fm and fm * a.C or ent:LocalToWorld(a.C)
		local n, up = Vector(a.N), Vector(a.U)
		n:Rotate(ang)
		up:Rotate(ang)

		 
		 
		local dir = n.z > 0.7 and (n - up * 0.75) or (n + up * 0.18)
		dir:Normalize()

		local frame = math.max(tonumber(a.W) or 20, (tonumber(a.H) or 10) * 1.6, 16)
		local dist = math.Clamp(frame * 0.62 / math.tan(math.rad(FOV * 0.5)), radius * 0.55, radius * 1.3)

		return { look = look, pos = look + dir * dist * far }
	end

	 
	if not self.m_stickerWait or self.m_stickerWait.place ~= place then
		self.m_stickerWait = { place = place, untilT = RealTime() + STICKER_WAIT, next = 0 }
	end

	local fb = STICKER_FALLBACK[place]
	if not fb then return self:ViewFor("overview") end

	local look = Vector(mins.x + size.x * fb.look[1], mins.y + size.y * fb.look[2], mins.z + size.z * fb.look[3])
	local off = Vector(size.x * fb.off[1], size.y * fb.off[2], size.z * fb.off[3])

	return { look = look, pos = look + off * far * 1.4 }
end

 
function PANEL:SetFraming(far)
	self.m_far = tonumber(far) or 1
	self:SetView(self.m_view, true)
end










local PITCH_MIN, PITCH_MAX = 2, 82
local YAW_PER_PIXEL, PITCH_PER_PIXEL = 0.45, 0.3
local ZOOM_STEP, ZOOM_MIN, ZOOM_MAX = 0.12, 0.45, 2.2

local function toOrbit(view)
	local rel = view.pos - view.look
	local dist = math.max(rel:Length(), 1)

	return {
		look = view.look,
		yaw = math.deg(math.atan2(rel.y, rel.x)),
		pitch = math.Clamp(math.deg(math.asin(math.Clamp(rel.z / dist, -1, 1))), PITCH_MIN, PITCH_MAX),
		dist = dist,
	}
end

 
function PANEL:SetView(name, instant)
	 
	 
	if self.m_showcase and not self.m_showcaseMove then
		self.m_carView = name

		return
	end

	self.m_view = name

	local target = self:ViewFor(name)
	if not target then return end

	target = toOrbit(target)
	self.m_zoom = 1

	if instant or not self.m_to then
		self.m_from, self.m_to, self.m_start = target, target, 0

		return
	end

	 
	 
	local cur = self:CurrentView()
	target.yaw = cur.yaw + math.NormalizeAngle(target.yaw - cur.yaw)

	self.m_from = cur
	self.m_to = target
	self.m_start = RealTime()
end

 
function PANEL:CurrentView()
	local from, to = self.m_from, self.m_to
	if not to then return nil end

	local t = self.m_start > 0 and math.Clamp((RealTime() - self.m_start) / DURATION, 0, 1) or 1

	 
	local e = 1 - (1 - t) ^ 3

	return {
		look = LerpVector(e, from.look, to.look),
		yaw = Lerp(e, from.yaw, to.yaw),
		pitch = Lerp(e, from.pitch, to.pitch),
		dist = Lerp(e, from.dist, to.dist),
	}
end

 
function PANEL:Settle()
	local cur = self:CurrentView()
	if not cur then return nil end

	self.m_from, self.m_to, self.m_start = cur, cur, 0

	return cur
end








local PICK_SLOP = 5
local PICK_EVERY = 1 / 30

function PANEL:SetStickerPick(fn)
	self.m_stickerPick = fn
	self.m_stickerHover = nil
	self:SetCursor("sizeall")
end

 
function PANEL:CursorRay()
	local x, y = self:CursorPos()
	local w, h = self:GetSize()
	local cam, look = self:GetCamPos(), self:GetLookAt()

	if w <= 0 or h <= 0 or not cam or not look then return nil end

	return cam, util.AimVector((look - cam):Angle(), self:GetFOV(), x, y, w, h)
end

 
 
function PANEL:RimsPaintable()
	if not T.WheelPaintable then return nil end

	for _, w in ipairs(self.m_stock or {}) do
		if IsValid(w.ent) then return T.WheelPaintable(w.ent) end
	end

	return nil
end

 
function PANEL:StickerUnderCursor()
	local ent = self:GetEntity()
	if not (IsValid(ent) and T.StickerPick) then return nil end

	local o, d = self:CursorRay()
	if not o then return nil end

	return T.StickerPick(ent, o, d)
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	self.m_pressAt = { x = gui.MouseX(), y = gui.MouseY() }

	 
	local now = RealTime()
	if now - (self.m_lastClick or 0) < 0.3 then
		self.m_lastClick = 0
		self.m_touched = true

		 
		if self.OnRecenter then return self:OnRecenter() end

		return self:SetView("overview")
	end
	self.m_lastClick = now

	if not self:Settle() then return end

	self.m_drag = { x = gui.MouseX(), y = gui.MouseY() }
	self.m_touched = true
	self:MouseCapture(true)
end

function PANEL:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	self.m_drag = nil
	self:MouseCapture(false)

	 
	local p = self.m_pressAt
	self.m_pressAt = nil

	if self.m_stickerPick and p and math.abs(gui.MouseX() - p.x) <= PICK_SLOP and math.abs(gui.MouseY() - p.y) <= PICK_SLOP then
		local place = self:StickerUnderCursor()
		if place then self.m_stickerPick(place) end
	end
end

function PANEL:OnMouseWheeled(delta)
	if not self:Settle() then return end

	self.m_zoom = math.Clamp((self.m_zoom or 1) * (1 - delta * ZOOM_STEP), ZOOM_MIN, ZOOM_MAX)
	self.m_touched = true

	return true
end

function PANEL:OnCursorEntered() self:SetCursor(self.m_stickerHover and "hand" or "sizeall") end

 
function PANEL:Drag()
	local d = self.m_drag
	if not d then return end

	 
	if not input.IsMouseDown(MOUSE_LEFT) then
		self.m_drag = nil
		self:MouseCapture(false)

		return
	end

	local mx, my = gui.MouseX(), gui.MouseY()
	local to = self.m_to

	to.yaw = to.yaw - (mx - d.x) * YAW_PER_PIXEL
	to.pitch = math.Clamp(to.pitch + (my - d.y) * PITCH_PER_PIXEL, PITCH_MIN, PITCH_MAX)
	self.m_from = to

	d.x, d.y = mx, my
end

 
function PANEL:LayoutEntity()
	self:Drag()

	local view = self:CurrentView()
	if not view then return end

	local yaw, pitch = math.rad(view.yaw), math.rad(view.pitch)
	local dist = view.dist * (self.m_zoom or 1)
	local dir = Vector(math.cos(pitch) * math.cos(yaw), math.cos(pitch) * math.sin(yaw), math.sin(pitch))

	 
	local b = self.m_bounds
	local floor = b and (b.maxs - b.mins):Length() * 0.22 or 30

	self:SetCamPos(view.look + dir * math.max(dist, floor))
	self:SetLookAt(view.look)
end







function PANEL:Think()
	 
	 
	if self.m_stickerPick then
		local now = RealTime()

		if now >= (self.m_pickNext or 0) then
			self.m_pickNext = now + PICK_EVERY

			local hover = (self:IsHovered() and not self.m_drag) and self:StickerUnderCursor() or nil

			if hover ~= self.m_stickerHover then
				self.m_stickerHover = hover
				self:SetCursor(hover and "hand" or "sizeall")
			end
		end
	end

	 
	 
	local wait = self.m_stickerWait

	if wait then
		local now = RealTime()

		if now > wait.untilT or self.m_view ~= "sticker:" .. wait.place or self.m_drag then
			self.m_stickerWait = nil
		elseif now >= wait.next then
			wait.next = now + 0.25

			local ent = self:GetEntity()

			if IsValid(ent) and T.StickerAnchor and T.StickerAnchor(ent, wait.place) then
				self.m_stickerWait = nil
				self:SetView(self.m_view)
			end
		end
	end

	if not self.m_class or IsValid(self:GetEntity()) then return end

	local now = RealTime()
	if now < (self.m_retry or 0) then return end
	self.m_retry = now + 1

	if self:SetVehicleClass(self.m_class) and self.m_lastLooks then
		self:SetLooks(unpack(self.m_lastLooks, 1, 7))
	end
end

local paintScene    

function PANEL:Paint(w, h)
	if not T.Bench.on then return self:PaintInner(w, h) end

	 
	local t0 = SysTime()

	if not SKIP.viewer then self:PaintInner(w, h) end

	T.Bench.cpu = T.Bench.cpu + (SysTime() - t0)
end







function PANEL:CapturePhoto(cb)
	self.m_photoShot = cb
end

function PANEL:PaintInner(w, h)
	local shot = self.m_photoShot

	if shot and self.m_studio and IsValid(self:GetEntity()) then
		self.m_photoShot = nil

		paintScene(self, w, h)

		local x, y = self:LocalToScreen(0, 0)
		local ok, data = pcall(render.Capture, { format = "jpeg", quality = 90, x = x, y = y, w = math.floor(w), h = math.floor(h) })

		shot(ok and data or nil)
	end

	if self.m_studio and IsValid(self:GetEntity()) then
		 
		 
		 
		 
		if SKIP.clip then
			paintScene(self, w, h)
		else
			MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.LG), paintScene, self, w, h)
		end

		MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		self:PaintStudioOverlay(w, h)
		self:PaintCaption(w, h)

		return
	end

	MRP.PaintSurface(self, 0, 0, w, h, "sunken", MRP.S(MRP.Radius.LG))

	if not IsValid(self:GetEntity()) then
		MRP.Draw.Text("Aperçu indisponible", MRP.Font.Small, w * 0.5, h * 0.5,
			MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	 
	 
	baseclass.Get("DModelPanel").Paint(self, w, h)

	 
	if not self.m_touched and not self.m_showcase then
		MRP.Draw.Text("Glisser pour tourner, molette pour zoomer, double-clic pour recadrer", MRP.Font.Small,
			w / 2, MRP.S(MRP.Space.MD), MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end

	self:PaintCaption(w, h)
end

 
 
function PANEL:PaintCaption(w, h)
	local cap = self.m_caption
	if not cap or self.m_showcase then return end

	local pad = MRP.S(MRP.Space.MD)
	surface.SetFont(MRP.Font.BodyStrong)
	local tw, th = surface.GetTextSize(cap)
	local bw, bh = tw + pad * 2, th + MRP.S(MRP.Space.SM) * 2

	MRP.Draw.RoundedBox(pad, h - pad - bh, bw, bh, MRP.S(MRP.Radius.Pill), MRP.Alpha(MRP.Color.Surface, 230))
	MRP.Draw.Circle(pad + pad * 0.6, h - pad - bh / 2, MRP.S(4), MRP.Color.Accent)
	MRP.Draw.Text(cap, MRP.Font.BodyStrong, pad + pad * 1.2, h - pad - bh / 2, MRP.Color.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 

local WHEEL_BONES = { "Wheel_FL", "Wheel_FR", "Wheel_RL", "Wheel_RR" }

local function removeAll(list)
	for _, m in ipairs(list or {}) do
		if IsValid(m.ent) then m.ent:Remove() end
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function PANEL:SetLooks(exhaustLook, wheelScale, showcaseLook, mods, paint, rim, paintjob)
	wheelScale = wheelScale or 1
	self.m_lastLooks = { exhaustLook, wheelScale, showcaseLook, mods, paint, rim, paintjob }

	 
	 
	 
	self.m_paintCodes = istable(paintjob) and paintjob or nil
	self.m_paintJob = self.m_livePaint or (T.JobFromCodes and T.JobFromCodes(self.m_paintCodes) or nil)
	self:ApplySkin()

	local primary = self.m_paintJob and self.m_paintJob.primary
	if primary then paint = T.HexRGB(primary.a) end

	local sink = self:RideSink(mods)

	local key = tostring(exhaustLook) .. "|" .. wheelScale .. "|" .. tostring(showcaseLook)
		.. "|" .. (sink and ("%.2f"):format(sink) or "-")
		.. "|" .. (istable(paint) and table.concat(paint, ",") or "-")
		.. "|" .. tostring(rim)
	if self.m_looksKey == key then return end
	self.m_looksKey = key

	self.m_look, self.m_wheel, self.m_sink, self.m_paint = exhaustLook, wheelScale, sink, paint
	self.m_floorZ = nil
	self:PoseStockWheels()

	local ent = self:GetEntity()

	if IsValid(ent) then
		 
		 
		 
		 
		 
		 
		local col = istable(paint) and Color(paint[1], paint[2], paint[3]) or color_white
		self:SetColor(col)

		 
		 
		 
		ent:SetColor(col)

		for _, name in ipairs(WHEEL_BONES) do
			local bone = ent:LookupBone(name)
			if bone then ent:ManipulateBoneScale(bone, Vector(1, wheelScale, wheelScale)) end
		end

		self:ApplyRide(ent, sink)
	end

	removeAll(self.m_extras)
	self.m_extras = {}

	local placements = exhaustLook and T.ExhaustPlacements and T.ExhaustPlacements(exhaustLook, self.m_class) or {}

	self.m_rim = rim
	self:BuildRims(ent, rim, wheelScale)

	for _, p in ipairs(placements) do
		local m = ClientsideModel(p.model, RENDERGROUP_OPAQUE)

		if IsValid(m) then
			m:SetNoDraw(true)
			m:SetModelScale(p.scale)
			m:SetPos(p.pos)
			m:SetAngles(p.ang)
			self.m_extras[#self.m_extras + 1] = { ent = m }
		end
	end

	self:SetShowcase(showcaseLook)
end









local POSE_HEIGHT = {
	"vehicle_wheel_fl_height", "vehicle_wheel_fr_height",
	"vehicle_wheel_rl_height", "vehicle_wheel_rr_height",
}
local POSE_KEYS = { "fl", "fr", "rl", "rr" }

 
local function wheelLift(radius, scale)
	return T.WheelLift and T.WheelLift(radius, scale) or 0
end

 
function PANEL:RideSink(mods)
	 
	local t = self.m_class and scripted_ents.GetMember(self.m_class, "TDM")
	if not (t and T.RideSink) then return nil end

	return T.RideSink(t.suspensionLength, mods or {})
end

function PANEL:ApplyRide(ent, sink)
	local t = self.m_class and scripted_ents.GetMember(self.m_class, "TDM")
	if not (t and sink) then return end

	local travel = tonumber(t.heightTravel) or 0
	if travel < 0.5 then travel = math.max(tonumber(t.suspensionLength) or 10, 0.01) end

	local hC, hE = t.heightAtCompressed or 0, t.heightAtExtended or 1

	 
	 
	for i, name in ipairs(POSE_HEIGHT) do
		if ent:LookupPoseParameter(name) >= 0 then
			local w = istable(t.wheels) and t.wheels[POSE_KEYS[i]]
			local lift = wheelLift(istable(w) and w.radius or 15, self.m_wheel or 1)

			ent:SetPoseParameter(name, hC + (hE - hC) * math.Clamp((sink + lift) / travel, 0, 1))
		end
	end

	ent:InvalidateBoneCache()
end








local WHEEL_KEYS = { Wheel_FL = "fl", Wheel_FR = "fr", Wheel_RL = "rl", Wheel_RR = "rr" }








local function rimMatrix(m, rim, data, radius, right)
	local mat = Matrix()
	local fit = T.RimFit and T.RimFit(rim)

	if fit then
		local s = radius * 2 / fit.diameter
		local a = right and (fit.angle + Angle(0, 180, 0)) or fit.angle

		 
		local c = fit.center * s
		c:Rotate(a)

		mat:SetTranslation(-c)
		mat:SetAngles(a)
		mat:SetScale(Vector(s, s, s))

		return mat
	end

	local angle = data.angle or Angle(0, 90, 0)
	local size = (data.scale or Vector(1, 1, 1)) * radius * 2
	local obb = m:OBBMaxs() - m:OBBMins()

	mat:SetAngles(right and (angle + Angle(0, 180, 0)) or angle)
	mat:SetScale(Vector(size.x / math.max(obb.x, 0.01), size.y / math.max(obb.y, 0.01), size.z / math.max(obb.z, 0.01)))

	return mat
end

function PANEL:BuildRims(ent, rim, wheelScale)
	removeAll(self.m_rims)
	self.m_rims = {}
	self.m_floorZ = nil

	if not IsValid(ent) then return end

	 
	 
	 
	local valid = false
	for _, r in ipairs(T.Rims or {}) do
		if r.model == rim then valid = true break end
	end

	 
	if valid then
		for bone in pairs(WHEEL_KEYS) do
			local index = ent:LookupBone(bone)
			if index then ent:ManipulateBoneScale(index, vector_origin) end
		end
	end

	 
	 
	if not valid or not file.Exists(rim, "GAME") then return end

	local t = self.m_class and scripted_ents.GetMember(self.m_class, "TDM") or {}
	local data = list.Get("GlideWheelModels")[rim] or {}
	local angle = data.angle or Angle(0, 90, 0)

	







	if not istable(t.wheels) then
		for _, w in ipairs(self.m_stock or {}) do
			if w.pos then
				local m = ClientsideModel(rim, RENDERGROUP_OPAQUE)

				if IsValid(m) then
					m:SetNoDraw(true)

					local radius = (w.radius or 15) * (wheelScale or 1)
					local mat = rimMatrix(m, rim, data, radius, w.pos.y < 0)

					m:EnableMatrix("RenderMultiply", mat)
					m:SetPos(w.pos)
					m:SetAngles(angle_zero)

					self.m_rims[#self.m_rims + 1] = { ent = m, mat = mat, pos = w.pos, rear = w.rear }
				end
			end
		end

		return
	end

	 
	 
	 
	 
	local sink = self.m_sink or 0

	for _, key in pairs(WHEEL_KEYS) do
		local w = t.wheels and t.wheels[key]
		local radius = (w and w.radius or 15) * (wheelScale or 1)

		if w and isvector(w.offset) then
			local m = ClientsideModel(rim, RENDERGROUP_OPAQUE)

			if IsValid(m) then
				m:SetNoDraw(true)

				 
				local mat = rimMatrix(m, rim, data, radius, key:sub(2, 2) == "r")

				m:EnableMatrix("RenderMultiply", mat)

				 
				local pos = w.offset - Vector(0, 0, sink + wheelLift(w.radius or 15, wheelScale))

				m:SetPos(pos)
				m:SetAngles(angle_zero)

				 
				self.m_rims[#self.m_rims + 1] = { ent = m, mat = mat, pos = pos,
					rear = key:sub(1, 1) == "r" }
			end
		end
	end
end









local function toVec(t) return istable(t) and Vector(t[1] or 0, t[2] or 0, t[3] or 0) or Vector() end
local function toAng(t) return istable(t) and Angle(t[1] or 0, t[2] or 0, t[3] or 0) or Angle() end

local function dealerView(class)
	local data = MRP.Sync and MRP.Sync.Get("mrp_concession.catalog")

	for _, v in ipairs(istable(data) and istable(data.vehicles) and data.vehicles or {}) do
		if v.class == class then return v.view end
	end
end

function PANEL:BuildStockWheels(ent)
	removeAll(self.m_stock)
	self.m_stock, self.m_wheelPos = {}, {}

	self.m_floorZ = nil

	 
	 
	local view = self.m_dealerView or (self.m_class and dealerView(self.m_class))
	if not (IsValid(ent) and istable(view)) then return end

	 
	local b = self.m_bounds
	local midX = b and (b.mins.x + b.maxs.x) * 0.5 or 0

	for _, w in ipairs(view.wheels or {}) do
		local pos = toVec(w.p) - Vector(0, 0, tonumber(w.d) or 0)
		self.m_wheelPos[#self.m_wheelPos + 1] = pos

		if isstring(w.m) and w.m ~= "" and file.Exists(w.m, "GAME") then
			local m = ClientsideModel(w.m, RENDERGROUP_OPAQUE)

			if IsValid(m) then
				m:SetNoDraw(true)
				 
				local C = MRP_Concession
				local scale = C and isfunction(C.WheelScale) and C.WheelScale(w, m) or toVec(w.s)

				self.m_stock[#self.m_stock + 1] = { ent = m, pos = pos, base = pos, o = toVec(w.o), a = toAng(w.a), s = scale,
					rear = pos.x < midX }
			end
		end
	end

	self:PoseStockWheels()
end

 
 







local function wheelBounds(ent)
	local fit = T.RimFit and T.RimFit(ent:GetModel())
	if fit and fit.mins then return fit.mins, fit.maxs end

	return ent:GetModelBounds()
end

local function stockRadius(w)
	local mins, maxs = wheelBounds(w.ent)
	if not (mins and maxs) then return 0 end

	local mat = Matrix()
	mat:SetAngles(w.a)
	mat:SetScale(w.s)

	local lo, hi = math.huge, -math.huge

	for i = 0, 7 do
		local z = (mat * Vector(
			bit.band(i, 1) ~= 0 and maxs.x or mins.x,
			bit.band(i, 2) ~= 0 and maxs.y or mins.y,
			bit.band(i, 4) ~= 0 and maxs.z or mins.z)).z

		lo, hi = math.min(lo, z), math.max(hi, z)
	end

	return (hi - lo) * 0.5
end

 
 
function PANEL:PoseStockWheels()
	local scale = self.m_wheel or 1
	self.m_floorZ = nil

	for _, w in ipairs(self.m_stock or {}) do
		if IsValid(w.ent) then
			local mat = Matrix()
			mat:SetTranslation(w.o)
			mat:SetAngles(w.a)
			mat:SetScale(w.s * scale)
			w.mat = mat

			w.radius = w.radius or stockRadius(w)
			w.pos = (w.base or w.pos) - Vector(0, 0, wheelLift(w.radius, scale))

			w.ent:EnableMatrix("RenderMultiply", mat)
			w.ent:SetPos(w.pos)
			w.ent:SetAngles(angle_zero)
		end
	end
end











local HL = CreateMaterial("mrp_tuning_hl", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
})
local HL_THROUGH = CreateMaterial("mrp_tuning_hl_noz", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
	["$ignorez"] = 1,
})

local WHERE = {
	hood = "sous le capot", grille = "à la calandre", wheels = "aux roues", under = "sous la caisse",
	rear = "à l'arrière", body = "sur toute la caisse", roof = "sur le pavillon", tip = "à la sortie d'échappement",
}

 
local ZONE_OF = { hood = "hood", grille = "grille", wheel = "wheels", under = "under", rear = "rear", side = "body", roof = "roof", tip = "tip" }

 
local ZONE_OVERRIDE = { dampers = { "wheels" }, springs = { "wheels" }, ride = { "wheels" } }

 
function PANEL:Frame()
	local b = self.m_inShowcase and self.m_carBounds or self.m_bounds
	if not b then return nil end

	local mins, maxs = b.mins, b.maxs
	local fr = { mins = mins, maxs = maxs, front = maxs.x * 0.55, rear = mins.x * 0.6 }
	local wheels = self.m_wheelPos or {}

	if #wheels >= 4 then
		local hi, lo = -math.huge, math.huge
		for _, w in ipairs(wheels) do hi, lo = math.max(hi, w.x), math.min(lo, w.x) end
		fr.front, fr.rear = hi, lo
	end

	return fr
end

 
local function zonesOf(slot, class)
	if ZONE_OVERRIDE[slot] then return ZONE_OVERRIDE[slot] end

	local out, seen = {}, {}

	for _, def in ipairs(T.PointPlanOf and T.PointPlanOf(slot, class) or {}) do
		local z = ZONE_OF[def[1]]
		if z and not seen[z] then seen[z] = true out[#out + 1] = z end
	end

	 
	if seen.body then return { "body" } end

	return out
end

 
 
 
function PANEL:SetMarkers(list)
	self.m_markerList = list
	self.m_zones = {}
	self.m_caption = nil

	if not istable(list) then return end

	for _, mk in ipairs(list) do
		local zones = zonesOf(mk.slot, self.m_class)

		for _, z in ipairs(zones) do
			self.m_zones[z] = math.max(self.m_zones[z] or 0, mk.focus and 2 or 1)
		end

		if mk.focus and zones[1] then
			local where = #zones == 1 and WHERE[zones[1]] or nil
			self.m_caption = (mk.name or "") .. (where and (" - " .. where) or "")
		end
	end
end

 
function PANEL:ZonePlanes(zone, fr)
	local mins, maxs = fr.mins, fr.maxs
	local L, H = maxs.x - mins.x, maxs.z - mins.z

	if zone == "hood" then
		return { { Vector(1, 0, 0), fr.front - L * 0.1 }, { Vector(0, 0, 1), mins.z + H * 0.3 } }
	elseif zone == "grille" then
		return { { Vector(1, 0, 0), maxs.x - L * 0.13 } }
	elseif zone == "under" then
		return { { Vector(0, 0, -1), -(mins.z + H * 0.3) } }
	elseif zone == "rear" then
		return { { Vector(-1, 0, 0), -(mins.x + L * 0.16) } }
	elseif zone == "roof" then
		return { { Vector(0, 0, 1), maxs.z - H * 0.24 } }
	elseif zone == "tip" then
		return { { Vector(-1, 0, 0), -(mins.x + L * 0.18) }, { Vector(0, 0, -1), -(mins.z + H * 0.42) } }
	elseif zone == "body" then
		return {}
	end
end

 
 
local function veil(draw, strength)
	local a = RealTime()
	local breathe = 0.5 + 0.5 * math.sin(a * 2.2)
	local col = MRP.Color.Accent
	local front = (strength >= 2 and 0.28 or 0.18) + (strength >= 2 and 0.06 * breathe or 0)
	local through = strength >= 2 and 0.12 or 0.07

	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)

	render.MaterialOverride(HL_THROUGH)
	render.SetBlend(through)
	draw()

	render.MaterialOverride(HL)
	render.SetBlend(front)
	draw()

	render.MaterialOverride(nil)
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
end

function PANEL:DrawMarkers(ent)
	local zones = self.m_zones
	if not zones or next(zones) == nil or self.m_showcase or not IsValid(ent) then return end

	local fr = self:Frame()
	if not fr then return end

	for zone, strength in pairs(zones) do
		if zone == "wheels" then
			 
			local list = (#(self.m_rims or {}) > 0) and self.m_rims or self.m_stock or {}

			veil(function()
				for _, w in ipairs(list) do if IsValid(w.ent) then w.ent:DrawModel() end end
			end, strength)
		elseif zone == "tip" and #(self.m_extras or {}) > 0 then
			 
			veil(function()
				for _, m in ipairs(self.m_extras) do if IsValid(m.ent) then m.ent:DrawModel() end end
			end, strength)
		else
			local planes = self:ZonePlanes(zone, fr)

			if planes then
				local old = render.EnableClipping(true)
				for _, pl in ipairs(planes) do render.PushCustomClipPlane(pl[1], pl[2]) end

				veil(function() ent:DrawModel() end, strength)

				for _ = 1, #planes do render.PopCustomClipPlane() end
				render.EnableClipping(old)
			end
		end
	end
end

 
function PANEL:SetShowcase(lookKey)
	if self.m_showcaseKey == lookKey then return end
	self.m_showcaseKey = lookKey

	removeAll(self.m_showcase and { self.m_showcase } or nil)
	self.m_showcase = nil

	local def = lookKey and T.ExhaustLooks and T.ExhaustLooks[lookKey]

	if def and util.IsValidModel(def.model) then
		local m = ClientsideModel(def.model, RENDERGROUP_OPAQUE)

		if IsValid(m) then
			m:SetNoDraw(true)
			m:SetPos(vector_origin)
			self.m_showcase = { ent = m }

			 
			 
			 
			local mins, maxs = m:GetRenderBounds()
			local r = math.max(maxs.x - mins.x, maxs.y - mins.y) * 0.5
			local c = (mins + maxs) * 0.5
			if not self.m_inShowcase then
				self.m_carBounds = self.m_bounds
				self.m_carView = self.m_view
				self.m_inShowcase = true
			end

			self.m_bounds = {
				mins = Vector(-r, -r, mins.z - c.z),
				maxs = Vector(r, r, maxs.z - c.z),
			}
			self.m_showcaseCenter = c

			self.m_showcaseMove = true
			self:SetView("overview")
			self.m_showcaseMove = nil

			return
		end
	end

	 
	if self.m_inShowcase then
		self.m_inShowcase = nil
		self.m_bounds = self.m_carBounds
		self.m_carBounds = nil
		self:SetView(self.m_carView or "overview")
		self.m_carView = nil
	end
end

 
 
 
 
function PANEL:SetLivePaint(codes)
	 
	 
	 
	self.m_liveCodes = codes
	self.m_livePaint = codes and T.JobFromCodes(codes) or nil
	self.m_paintJob = self.m_livePaint or T.JobFromCodes(self.m_paintCodes)

	self:ApplySkin()
end







function PANEL:SetKeptSkin(skin)
	self.m_keptSkin = tonumber(skin)
	self:ApplySkin()
end

function PANEL:ApplySkin()
	local ent = self:GetEntity()
	if not (IsValid(ent) and T.SkinForCodes) then return end

	local kept = self.m_keptSkin or (self.m_appearance and self.m_appearance.skin) or 0
	local n = T.SkinForCodes(self.m_liveCodes or self.m_paintCodes, kept)
	local count = ent:SkinCount() or 1

	if n >= count then n = math.Clamp(kept, 0, count - 1) end
	if ent:GetSkin() ~= n then ent:SetSkin(n) end
end









local STICKER_LIGHT = {
	studio = Vector(0.96, 0.96, 0.96),
	day    = Vector(1, 0.97, 0.92),
	night  = Vector(0.3, 0.33, 0.45),
}

function PANEL:DrawStickers(ent)
	if not T.DrawStickers then return end

	local codes = self.m_liveCodes or self.m_paintCodes
	if not istable(codes) then return end

	 
	local any = false

	for _, layer in ipairs(T.StickerLayers or {}) do
		local c = codes[layer.id]
		if c and c ~= "1" then any = true break end
	end

	if not any then return end

	T.DrawStickers(ent, codes, { light = STICKER_LIGHT[self.m_lighting] or STICKER_LIGHT.studio })
end

 
 
function PANEL:SetLiveGradient() end






local LIGHTING = {
	studio = { amb = Color(70, 70, 76), key = Color(150, 150, 153), fill = Color(150, 156, 170), rim = Color(210, 214, 230) },
	day    = { amb = Color(110, 112, 118), key = Color(152, 146, 136), fill = Color(120, 140, 170), rim = Color(160, 170, 190) },
	night  = { amb = Color(18, 20, 30), key = Color(90, 104, 150), fill = Color(30, 34, 52), rim = Color(255, 170, 90) },
}


















local function spot(x, y, z, r, g, b)
	return {
		type = MATERIAL_LIGHT_POINT,
		color = Vector(r, g, b),
		pos = Vector(x, y, z),
		range = 0,
		constantFalloff = 1, linearFalloff = 0, quadraticFalloff = 0,
	}
end

local MODEL_LIGHTS = {
	 
	 
	 
	studio = { spot(420, 330, 620, 0.85, 0.85, 0.87), spot(-460, -420, 480, 0.42, 0.42, 0.46) },
	day    = { spot(420, 330, 620, 0.85, 0.8, 0.72), spot(-460, -420, 480, 0.36, 0.4, 0.46) },
	night  = { spot(420, 330, 620, 0.1, 0.11, 0.17), spot(-460, -420, 480, 0.12, 0.08, 0.05) },
}

 
 
function PANEL:ModelLights()
	return MODEL_LIGHTS[self.m_lighting] or MODEL_LIGHTS.studio
end

function PANEL:SetLighting(mode)
	local l = LIGHTING[mode] or LIGHTING.studio

	self.m_lighting = mode
	self:SetAmbientLight(l.amb)
	self:SetDirectionalLight(BOX_TOP, l.key)
	self:SetDirectionalLight(BOX_FRONT, l.fill)
	self:SetDirectionalLight(BOX_LEFT, l.fill)
	self:SetDirectionalLight(BOX_BACK, l.rim)
	self:SetDirectionalLight(BOX_RIGHT, l.rim)
	self:SetDirectionalLight(BOX_BOTTOM, Color(l.amb.r * 0.5, l.amb.g * 0.5, l.amb.b * 0.5))
end

 
 
 



















local TILE = 52             
local LINE_W = 0.7          
local FLOOR_DIV = 8         










local function tone(a, b, t)
	local c = MRP.Mix(a, b, t)

	return { c.r, c.g, c.b }
end

local INK, PAPER = MRP.Brand.Ink, MRP.Brand.Paper
local PEACH, CORAL = MRP.Brand.Peach, MRP.Brand.Coral

local ROOM_PALETTE = {
	studio = { floor = tone(PAPER, INK, 0.08), wall = tone(PAPER, INK, 0.13), line = tone(PAPER, INK, 0.22),
		bg = tone(PAPER, INK, 0.2), ribbonA = { PEACH.r, PEACH.g, PEACH.b }, ribbonB = { CORAL.r, CORAL.g, CORAL.b } },
	day    = { floor = tone(PAPER, PEACH, 0.08), wall = tone(PAPER, INK, 0.1), line = tone(PAPER, INK, 0.2),
		bg = tone(PAPER, INK, 0.17), ribbonA = { PEACH.r, PEACH.g, PEACH.b }, ribbonB = { CORAL.r, CORAL.g, CORAL.b } },
	night  = { floor = tone(INK, PAPER, 0.12), wall = tone(INK, PAPER, 0.07), line = tone(INK, PAPER, 0.04),
		bg = tone(INK, PAPER, 0.02), ribbonA = tone(PEACH, INK, 0.35), ribbonB = tone(CORAL, INK, 0.35) },
}

local RIBBON_Z, RIBBON_H = 0.42, 0.07    

 
 
local FX_LIGHT = {
	studio = { add = 0.45, tint = 90, smoke = 1, shadow = 105 },
	day    = { add = 0.35, tint = 90, smoke = 1, shadow = 115 },
	night  = { add = 1,    tint = 60, smoke = 0.55, shadow = 150 },
}

local ROOM_MAT = CreateMaterial("mrp_tuning_room", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1,
})
local FX_BLEND = CreateMaterial("mrp_tuning_fx_blend", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1,
})
local FX_ADD = CreateMaterial("mrp_tuning_fx_add", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
})
 
local GLOW = CreateMaterial("mrp_tuning_fx_glow", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow01", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
})
 
local SMOKE = CreateMaterial("mrp_tuning_fx_smoke", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_smokegrenade", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1,
})

local HEADLIGHT_STOCK = { 255, 248, 236 }    
local SMOKE_STOCK = { 230, 230, 230 }        

local lastError = 0

local function report(err)
	if RealTime() - lastError < 5 then return end
	lastError = RealTime()

	ErrorNoHalt("[mrp_tuning] aperçu du studio : " .. tostring(err) .. "\n")
end

 
function PANEL:SetStudio(on)
	self.m_studio = on and true or false
end

 
function PANEL:SetSmokeShowcase(on)
	self.m_smokeShow = on and true or nil
end

 
function PANEL:SetFocusLayer(layerID)
	self.m_focus = layerID
end

 
function PANEL:SetBanner(title, sub)
	self.m_banner = isstring(title) and { title = title, sub = sub } or nil
end

 
function PANEL:CarBounds()
	return self.m_inShowcase and self.m_carBounds or self.m_bounds
end

 
local function wheelLow(w)
	if not (IsValid(w.ent) and w.mat and w.pos) then return nil end

	local mins, maxs = wheelBounds(w.ent)
	if not (mins and maxs) then return nil end

	local low = math.huge

	for i = 0, 7 do
		local corner = Vector(
			bit.band(i, 1) ~= 0 and maxs.x or mins.x,
			bit.band(i, 2) ~= 0 and maxs.y or mins.y,
			bit.band(i, 4) ~= 0 and maxs.z or mins.z)

		low = math.min(low, (w.mat * corner).z)
	end

	return w.pos.z + low
end

 
 
 
 
function PANEL:FloorZ()
	if self.m_floorZ then return self.m_floorZ end

	local b = self:CarBounds()
	if not b then return nil end

	local low = math.huge
	local t = self.m_class and scripted_ents.GetMember(self.m_class, "TDM")
	local sink = self.m_sink or 0
	local scale = self.m_wheel or 1
	local rear = {}

	 
	if t and istable(t.wheels) then
		for key, w in pairs(t.wheels) do
			if istable(w) and isvector(w.offset) then
				local radius = tonumber(w.radius) or 15
				local hang = sink + wheelLift(radius, scale)

				low = math.min(low, w.offset.z - hang - radius * scale)

				if isstring(key) and key:sub(1, 1) == "r" then rear[#rear + 1] = w.offset - Vector(0, 0, hang) end
			end
		end
	end

	if low == math.huge then
		for _, list in ipairs({ self.m_rims or {}, self.m_stock or {} }) do
			for _, w in ipairs(list) do
				local z = wheelLow(w)
				if z then low = math.min(low, z) end
			end
		end
	end

	 
	if low == math.huge or math.abs(low - b.mins.z) > 40 then low = b.mins.z end

	 
	 
	if #rear == 0 then
		for _, list in ipairs({ self.m_rims or {}, self.m_stock or {} }) do
			if #rear == 0 then
				for _, w in ipairs(list) do
					if w.rear and isvector(w.pos) then rear[#rear + 1] = w.pos end
				end
			end
		end
	end

	if #rear == 0 then
		local L, W = b.maxs.x - b.mins.x, b.maxs.y - b.mins.y
		local cy = (b.mins.y + b.maxs.y) * 0.5

		rear = { Vector(b.mins.x + L * 0.2, cy + W * 0.4, low), Vector(b.mins.x + L * 0.2, cy - W * 0.4, low) }
	end

	self.m_floorZ = low
	self.m_rearWheels = rear

	return low
end

local function quad(list, a, b, c, d, sa, sb, sc, sd, kind, side)
	list[#list + 1] = { a, b, c, d, s = { sa, sb, sc, sd }, kind = kind, side = side }
end

 
function PANEL:Room()
	local b = self:CarBounds()
	local z = self:FloorZ()
	if not (b and z) then return nil end

	 
	 
	local cur = self.m_room
	if cur and cur.bounds == b and cur.z == z then return cur end

	local key = ("%.1f %.1f %.1f %.1f %.1f %.1f"):format(b.mins.x, b.maxs.x, b.mins.y, b.maxs.y, b.maxs.z, z)

	if cur and cur.key == key then
		cur.bounds = b
		return cur
	end

	 
	self:FreeRoom()

	local L, W, H = b.maxs.x - b.mins.x, b.maxs.y - b.mins.y, math.max(b.maxs.z - z, 10)
	local cx, cy = (b.mins.x + b.maxs.x) * 0.5, (b.mins.y + b.maxs.y) * 0.5

	 
	local n = math.ceil(math.max(L * 1.6, W * 2.6, TILE * 6) / TILE)
	local half = n * TILE
	local m = math.ceil(math.max(H * 3, TILE * 4) / TILE)
	local top = z + m * TILE
	local x0, x1, y0, y1 = cx - half, cx + half, cy - half, cy + half

	local quads = {}

	 
	local function floorShade(x, y)
		local d = math.min(1, math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) / half)

		return 1 - 0.16 * d ^ 1.6
	end

	local step = half * 2 / FLOOR_DIV

	for i = 0, FLOOR_DIV - 1 do
		for j = 0, FLOOR_DIV - 1 do
			local ax, ay = x0 + i * step, y0 + j * step
			local bx, by = ax + step, ay + step

			quad(quads, Vector(ax, ay, z), Vector(bx, ay, z), Vector(bx, by, z), Vector(ax, by, z),
				floorShade(ax, ay), floorShade(bx, ay), floorShade(bx, by), floorShade(ax, by), "floor")
		end
	end

	 
	 
	local band = z + TILE * 0.6
	local walls = {
		{ "px", Vector(x1, y0, 0), Vector(x1, y1, 0), Vector(-1, 0, 0) },
		{ "nx", Vector(x0, y1, 0), Vector(x0, y0, 0), Vector(1, 0, 0) },
		{ "py", Vector(x1, y1, 0), Vector(x0, y1, 0), Vector(0, -1, 0) },
		{ "ny", Vector(x0, y0, 0), Vector(x1, y0, 0), Vector(0, 1, 0) },
	}

	local function at(v, height) return Vector(v.x, v.y, height) end

	for _, wl in ipairs(walls) do
		local side, p, q = wl[1], wl[2], wl[3]

		quad(quads, at(p, z), at(q, z), at(q, band), at(p, band), 0.84, 0.84, 0.97, 0.97, "wall", side)
		quad(quads, at(p, band), at(q, band), at(q, top), at(p, top), 0.97, 0.97, 0.88, 0.88, "wall", side)

		 
		 
		local inward = wl[4]
		local r0, r1 = z + TILE * RIBBON_Z, z + TILE * (RIBBON_Z + RIBBON_H)
		local o = inward * 0.4

		quad(quads, at(p, r0) + o, at(q, r0) + o, at(q, r1) + o, at(p, r1) + o, 1, 1, 1, 1, "ribbon", side)
	end

	 
	 
	local hw, lift = LINE_W * 0.5, 0.3

	local function line(a, dir, len, across, side)
		local o1, o2 = a - across * hw, a + across * hw

		quad(quads, o1, o1 + dir * len, o2 + dir * len, o2, 0.95, 0.95, 0.95, 0.95, "line", side)
	end

	for k = 1, 2 * n - 1 do
		line(Vector(x0, y0 + k * TILE, z + lift), Vector(1, 0, 0), half * 2, Vector(0, 1, 0), nil)
		line(Vector(x0 + k * TILE, y0, z + lift), Vector(0, 1, 0), half * 2, Vector(1, 0, 0), nil)
	end

	for _, wl in ipairs(walls) do
		local side, p, q, inward = wl[1], wl[2], wl[3], wl[4]
		local along = q - p
		along:Normalize()

		local base = Vector(p.x, p.y, z) + inward * lift

		for k = 1, 2 * n - 1 do
			line(base + along * (k * TILE), Vector(0, 0, 1), top - z, along, side)
		end

		for j = 1, m - 1 do
			line(base + Vector(0, 0, j * TILE), along, half * 2, Vector(0, 0, 1), side)
		end
	end

	self.m_room = { key = key, bounds = b, quads = quads, x0 = x0, x1 = x1, y0 = y0, y1 = y1, z = z, cx = cx, cy = cy,
		L = L, W = W, meshes = {} }

	return self.m_room
end

 
function PANEL:FreeRoom()
	local room = self.m_room

	for key, m in pairs(room and room.meshes or {}) do
		if m then m:Destroy() end
		room.meshes[key] = nil
	end
end

 
local WALL_BITS = { px = 1, nx = 2, py = 4, ny = 8 }

local function wallVisible(mask, side)
	return bit.band(mask, WALL_BITS[side]) ~= 0
end

 
 
local TRI = { 1, 2, 3, 1, 3, 4 }

 
 
local function buildRoomMesh(room, pal, mask)
	local verts = {}

	for _, q in ipairs(room.quads) do
		if not q.side or wallVisible(mask, q.side) then
			local c, s = pal[q.kind], q.s
			local cols = {}

			for k = 1, 4 do
				local f = s[k]

				 
				if q.kind == "ribbon" then c = (k == 1 or k == 4) and pal.ribbonA or pal.ribbonB end

				cols[k] = Color(math.floor(c[1] * f), math.floor(c[2] * f), math.floor(c[3] * f), 255)
			end

			for _, k in ipairs(TRI) do
				verts[#verts + 1] = { pos = q[k], color = cols[k], u = 0, v = 0 }
			end
		end
	end

	if #verts == 0 then return false end

	local m = Mesh(ROOM_MAT)
	m:BuildFromTriangles(verts)

	return m
end

 
 
local function drawRoomDynamic(room, pal, mask)
	local count = 0

	for _, q in ipairs(room.quads) do
		if not q.side or wallVisible(mask, q.side) then count = count + 1 end
	end

	if count == 0 then return end

	render.SetMaterial(ROOM_MAT)
	mesh.Begin(MATERIAL_QUADS, count)

	for _, q in ipairs(room.quads) do
		if not q.side or wallVisible(mask, q.side) then
			local c, s = pal[q.kind], q.s

			for k = 1, 4 do
				local f = s[k]

				if q.kind == "ribbon" then c = (k == 1 or k == 4) and pal.ribbonA or pal.ribbonB end

				mesh.Position(q[k])
				mesh.TexCoord(0, 0, 0)
				mesh.Color(math.floor(c[1] * f), math.floor(c[2] * f), math.floor(c[3] * f), 255)
				mesh.AdvanceVertex()
			end
		end
	end

	mesh.End()
end











local function drawRoom(room, pal, mode, cam)
	local mask = (cam.x < room.x1 and 1 or 0) + (cam.x > room.x0 and 2 or 0)
		+ (cam.y < room.y1 and 4 or 0) + (cam.y > room.y0 and 8 or 0)

	local key = mode .. mask
	local m = room.meshes[key]

	if m == nil then
		local ok, res = pcall(buildRoomMesh, room, pal, mask)

		if not ok then report(res) end

		m = ok and res or false
		room.meshes[key] = m
		room.failed = room.failed or not ok
	end

	if m then
		render.SetMaterial(ROOM_MAT)
		m:Draw()
	elseif room.failed then
		drawRoomDynamic(room, pal, mask)
	end
end

 
local ringCache = {}

local function unitRing(p, seg)
	local key = p .. "|" .. seg
	if ringCache[key] then return ringCache[key] end

	local ring, e = {}, 2 / p

	for k = 0, seg do
		local t = k / seg * math.pi * 2
		local c, s = math.cos(t), math.sin(t)

		ring[k] = { (c >= 0 and 1 or -1) * math.abs(c) ^ e, (s >= 0 and 1 or -1) * math.abs(s) ^ e }
	end

	ringCache[key] = ring

	return ring
end

 
 
local VTX = Vector(0, 0, 0)

local function vtx(x, y, z, r, g, b, a)
	VTX.x, VTX.y, VTX.z = x, y, z
	mesh.Position(VTX)
	mesh.TexCoord(0, 0.5, 0.5)
	mesh.Color(r, g, b, a)
	mesh.AdvanceVertex()
end

local SPOT_SEG = 32

 
 
 
 
local function softSpot(add, cx, cy, z, ax, ay, inner, r, g, b, a)
	local ring = unitRing(4, SPOT_SEG)
	local er, eg, eb = r, g, b

	if add then
		local k = a / 255
		r, g, b = math.floor(r * k), math.floor(g * k), math.floor(b * k)
		er, eg, eb = 0, 0, 0
	end

	render.SetMaterial(add and FX_ADD or FX_BLEND)
	mesh.Begin(MATERIAL_TRIANGLES, SPOT_SEG * 3)

	for k = 0, SPOT_SEG - 1 do
		local p1, p2 = ring[k], ring[k + 1]
		local ix1, iy1 = cx + p1[1] * ax * inner, cy + p1[2] * ay * inner
		local ix2, iy2 = cx + p2[1] * ax * inner, cy + p2[2] * ay * inner
		local ox1, oy1 = cx + p1[1] * ax, cy + p1[2] * ay
		local ox2, oy2 = cx + p2[1] * ax, cy + p2[2] * ay

		vtx(cx, cy, z, r, g, b, a) vtx(ix1, iy1, z, r, g, b, a) vtx(ix2, iy2, z, r, g, b, a)
		vtx(ix1, iy1, z, r, g, b, a) vtx(ox1, oy1, z, er, eg, eb, 0) vtx(ox2, oy2, z, er, eg, eb, 0)
		vtx(ix1, iy1, z, r, g, b, a) vtx(ox2, oy2, z, er, eg, eb, 0) vtx(ix2, iy2, z, r, g, b, a)
	end

	mesh.End()
end

 
 
 
 
 
local POOL_CORNERS = { { 0, 0 }, { 0, 1 }, { 1, 1 }, { 1, 0 } }
local POOL_ROW_A = { 0.6, 1, 0 }
local POOL_COL_A = { 0, 1, 1, 0 }

 
 
local poolXs, poolHws, poolFe = { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }

local function poolPoint(add, cy, r, g, b, a, row, col)
	local hw, fe = poolHws[row], poolFe[row]
	local y = col == 1 and (cy - hw - fe) or col == 2 and (cy - hw) or col == 3 and (cy + hw) or (cy + hw + fe)
	local k = POOL_ROW_A[row] * POOL_COL_A[col]

	if add then
		local f = k * a / 255

		return poolXs[row], y, math.floor(r * f), math.floor(g * f), math.floor(b * f), math.floor(a * k)
	end

	return poolXs[row], y, r, g, b, math.floor(a * k)
end

local function lightPool(add, fx, cy, z, hw0, len, W, r, g, b, a)
	poolXs[1], poolXs[2], poolXs[3] = fx, fx + len * 0.35, fx + len
	poolHws[1], poolHws[2], poolHws[3] = hw0, math.max(hw0, W * 0.75), math.max(hw0, W * 1.15)
	poolFe[1], poolFe[2], poolFe[3] = W * 0.12, W * 0.3, W * 0.45

	render.SetMaterial(add and FX_ADD or FX_BLEND)
	mesh.Begin(MATERIAL_QUADS, 6)

	for row = 1, 2 do
		for col = 1, 3 do
			for _, rc in ipairs(POOL_CORNERS) do
				local x, y, cr, cg, cb, ca = poolPoint(add, cy, r, g, b, a, row + rc[1], col + rc[2])
				vtx(x, y, z, cr, cg, cb, ca)
			end
		end
	end

	mesh.End()
end









local function lightBeams(lamps, room, c, k)
	local n = #lamps
	if n == 0 then return end

	local z = room.z + 0.8
	local spread = room.W * 0.42
	local r, g, b = math.floor(c[1] * 0.3 * k), math.floor(c[2] * 0.3 * k), math.floor(c[3] * 0.3 * k)

	render.SetMaterial(FX_ADD)
	mesh.Begin(MATERIAL_QUADS, n)

	for _, lp in ipairs(lamps) do
		local p = lp.pos
		local fx = p.x + 2
		local len = math.max(math.min(math.max(room.L * 1.1, 200), room.x1 - fx - 6), 20)

		vtx(fx, p.y - 2.5, p.z, r, g, b, 255)
		vtx(fx, p.y + 2.5, p.z, r, g, b, 255)
		vtx(fx + len, p.y + spread, z, 0, 0, 0, 0)
		vtx(fx + len, p.y - spread, z, 0, 0, 0, 0)
	end

	mesh.End()
end

 
 
 
 
function PANEL:Lamps()
	if self.m_lamps then return self.m_lamps end

	 
	 
	local class = self.m_class
	local sprites = class and scripted_ents.GetMember(class, "LightSprites")
	local heads = class and scripted_ents.GetMember(class, "Headlights")
	local out = {}

	for _, s in ipairs(istable(sprites) and sprites or {}) do
		if istable(s) and s.type == "headlight" and isvector(s.offset) then
			local dir = isvector(s.dir) and s.dir:GetNormalized() or Vector(1, 0, 0)
			out[#out + 1] = { pos = Vector(s.offset), dir = dir, size = tonumber(s.size) or 30 }
		end
	end

	if #out == 0 then
		for _, h in ipairs(istable(heads) and heads or {}) do
			if istable(h) and isvector(h.offset) then
				out[#out + 1] = { pos = Vector(h.offset), dir = Vector(1, 0, 0), size = 30 }
			end
		end
	end

	local b = self:CarBounds()

	if #out == 0 and b then
		local L, W, H = b.maxs.x - b.mins.x, b.maxs.y - b.mins.y, b.maxs.z - b.mins.z
		local cy = (b.mins.y + b.maxs.y) * 0.5

		for _, side in ipairs({ 1, -1 }) do
			out[#out + 1] = { pos = Vector(b.maxs.x - L * 0.02, cy + side * W * 0.33, b.mins.z + H * 0.45),
				dir = Vector(1, 0, 0), size = 28 }
		end
	end

	self.m_lamps = out

	return out
end

 
 
 
 
 
 
function PANEL:DemoState()
	local focus = self.m_focus

	 
	 
	local cache = self.m_demoCache
	if cache and cache.job == self.m_paintJob and cache.focus == focus then return cache.st end

	local job = self.m_paintJob or {}
	local st = {}

	if job.neon then st.neon = T.HexRGB(job.neon.a) end

	if job.headlight or focus == "headlight" then
		st.headlight = job.headlight and T.HexRGB(job.headlight.a) or HEADLIGHT_STOCK
	end

	if focus == "smoke" then
		st.smoke = job.smoke and T.HexRGB(job.smoke.a) or SMOKE_STOCK
	elseif job.smoke then
		st.smoke = T.HexRGB(job.smoke.a)
		st.burst = true
	end

	 
	 
	st.rainbow = st.smoke ~= nil and job.smoke ~= nil and job.smoke.rainbow == true or nil

	 
	st.beam = focus == "headlight" and st.headlight ~= nil

	self.m_demoCache = { job = self.m_paintJob, focus = focus, st = st }

	return st
end

local SMOKE_LIFE = 2.4         
local SMOKE_PUFFS = 14         
local BURST_PERIOD, BURST_ON = 8, 3










local RAINBOW_SPEED = 0.3      
local RAINBOW_STEP = 0.137     
local RAINBOW_SAT = 0.8
local SPARK_LIFE = 1.1         
local SPARKS = 12              
local SPARK_FALL = 260         

 
local function hsv255(h, s, v)
	h = (h % 1) * 6

	local i = math.floor(h)
	local f = h - i
	local p, q, u = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
	local r, g, b

	if i == 0 then r, g, b = v, u, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, u
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = u, p, v
	else r, g, b = v, p, q end

	return r * 255, g * 255, b * 255
end

 
local function hash01(x)
	local v = math.sin(x * 12.9898) * 43758.5453

	return v - math.floor(v)
end

 
local function smoking(st, t)
	if not st.smoke then return false end

	return not st.burst or (t % BURST_PERIOD) < BURST_ON
end

 
function PANEL:DrawStudioFloor()
	local room = self:Room()
	if not room then return end

	local mode = self.m_lighting or "studio"
	local pal = ROOM_PALETTE[mode] or ROOM_PALETTE.studio
	local fxl = FX_LIGHT[mode] or FX_LIGHT.studio
	local cam = self:GetCamPos() or Vector(0, 0, 0)

	 
	local mr, mg, mb = render.GetColorModulation()
	local blend = render.GetBlend()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)

	drawRoom(room, pal, mode, cam)

	local z = room.z + 0.5
	local L, W = room.L, room.W

	 
	softSpot(false, room.cx, room.cy, z, L * 0.58, W * 0.64, 0.5, 0, 0, 0, fxl.shadow)

	local st = self:DemoState()
	self.m_demo = st

	 
	if st.neon then
		local c = st.neon
		z = z + 0.2

		softSpot(false, room.cx, room.cy, z, L * 0.66, W * 0.82, 0.45, c[1], c[2], c[3], fxl.tint)
		softSpot(true, room.cx, room.cy, z + 0.1, L * 0.62, W * 0.78, 0.5, c[1], c[2], c[3], math.floor(255 * fxl.add))
	end

	 
	if st.headlight then
		local c = st.headlight
		local lamps = self:Lamps()
		local front, spread = -math.huge, 0

		for _, lp in ipairs(lamps) do
			front = math.max(front, lp.pos.x)
			spread = math.max(spread, math.abs(lp.pos.y - room.cy))
		end

		if front > -math.huge then
			local len = math.min(math.max(L * 1.3, 240), room.x1 - front - 6)

			if len > 20 then
				z = z + 0.2
				lightPool(false, front + 4, room.cy, z, spread + 10, len, W, c[1], c[2], c[3], fxl.tint)
				lightPool(true, front + 4, room.cy, z + 0.1, spread + 10, len, W, c[1], c[2], c[3], math.floor(255 * fxl.add))
			end
		end
	end

	render.SetColorModulation(mr, mg, mb)
	render.SetBlend(blend)
end

local spriteCol = Color(255, 255, 255, 255)

 
local function farFirst(a, b) return a.d > b.d end

 
function PANEL:DrawStudioFx()
	local st = self.m_demo
	local room = self.m_room
	if not (st and room) then return end

	local mode = self.m_lighting or "studio"
	local fxl = FX_LIGHT[mode] or FX_LIGHT.studio
	local cam = self:GetCamPos() or Vector(0, 0, 0)
	local t = RealTime()

	local mr, mg, mb = render.GetColorModulation()
	render.SetColorModulation(1, 1, 1)

	 
	 
	if st.headlight then
		local c = st.headlight

		if st.beam then lightBeams(self:Lamps(), room, c, fxl.add) end

		render.SetMaterial(GLOW)
		if render.DepthRange then render.DepthRange(0, 0.9995) end

		for _, lp in ipairs(self:Lamps()) do
			local pos = lp.pos + lp.dir * 1.5
			local to = cam - pos
			to:Normalize()

			local k = math.Clamp((to:Dot(lp.dir) + 0.25) / 0.75, 0, 1)

			if k > 0 then
				local s = lp.size * (0.6 + 0.9 * k)

				spriteCol.r, spriteCol.g, spriteCol.b, spriteCol.a = c[1], c[2], c[3], 255
				render.DrawSprite(pos, s * 1.8, s * 1.8, spriteCol)

				spriteCol.r, spriteCol.g, spriteCol.b, spriteCol.a = 255, 255, 255, math.floor(255 * k)
				render.DrawSprite(pos, s * 0.6, s * 0.6, spriteCol)
			end
		end

		if render.DepthRange then render.DepthRange(0, 1) end
	end

	 
	 
	 
	if st.smoke then
		local c = st.smoke
		local wheels = self.m_rearWheels or {}
		local stepAge = SMOKE_LIFE / SMOKE_PUFFS

		 
		 
		 
		local pool = self.m_puffPool or {}
		local puffs = self.m_puffOrder or {}
		local n = 0

		self.m_puffPool, self.m_puffOrder = pool, puffs

		for wi, wpos in ipairs(wheels) do
			local side = wpos.y >= room.cy and 1 or -1

			for i = 1, SMOKE_PUFFS do
				local age = (t + i * stepAge + wi * 0.37) % SMOKE_LIFE
				local birth = t - age

				 
				if not st.burst or (birth % BURST_PERIOD) < BURST_ON then
					local k = age / SMOKE_LIFE
					local seed = i * 1.7 + wi * 5.3

					n = n + 1

					local p = pool[n]
					if not p then p = { pos = Vector(0, 0, 0) } pool[n] = p end

					local pos = p.pos
					pos.x = wpos.x - age * 58 - age * age * 9
					pos.y = wpos.y + side * age * 20 + math.sin(seed + age * 2) * 6
					pos.z = room.z + 6 + age * 26 + age * age * 8

					p.size = 16 + age * 46
					p.a = 170 * (1 - k) ^ 1.4 * math.min(1, age * 5)
					p.d = cam:DistToSqr(pos)

					 
					if st.rainbow then
						p.r, p.g, p.b = hsv255(birth * RAINBOW_SPEED + i * RAINBOW_STEP + wi * 0.5, RAINBOW_SAT, 1)
					end

					puffs[n] = p
				end
			end
		end

		for i = #puffs, n + 1, -1 do puffs[i] = nil end

		table.sort(puffs, farFirst)

		render.SetMaterial(SMOKE)

		local f = fxl.smoke
		local rainbow = st.rainbow

		 
		 
		 
		 
		local show = self.m_smokeShow

		if show then
			f = 1

			local base = rainbow and SMOKE_STOCK or c

			for _, p in ipairs(puffs) do
				spriteCol.r, spriteCol.g, spriteCol.b = base[1], base[2], base[3]
				spriteCol.a = math.min(255, math.floor(p.a * 1.3))
				render.DrawSprite(p.pos, p.size * 1.15, p.size * 1.15, spriteCol)
			end
		end

		for _, p in ipairs(puffs) do
			if rainbow then
				spriteCol.r, spriteCol.g, spriteCol.b = math.floor(p.r * f), math.floor(p.g * f), math.floor(p.b * f)
			else
				spriteCol.r, spriteCol.g, spriteCol.b = math.floor(c[1] * f), math.floor(c[2] * f), math.floor(c[3] * f)
			end

			spriteCol.a = math.floor(p.a)
			render.DrawSprite(p.pos, p.size, p.size, spriteCol)
		end

		if rainbow then self:DrawSparks(st, wheels, room, t) end
	end

	render.SetColorModulation(mr, mg, mb)
end

local sparkPos = Vector(0, 0, 0)









function PANEL:DrawSparks(st, wheels, room, t)
	local stepAge = SPARK_LIFE / SPARKS
	local floorZ = room.z + 1

	for pass = 1, 2 do
		render.SetMaterial(pass == 1 and SMOKE or GLOW)

		for wi, wpos in ipairs(wheels) do
			local side = wpos.y >= room.cy and 1 or -1

			for j = 1, SPARKS do
				local age = (t + j * stepAge + wi * 0.29) % SPARK_LIFE
				local birth = t - age

				if not st.burst or (birth % BURST_PERIOD) < BURST_ON then
					local seed = j * 3.1 + wi * 7.7 + math.floor(birth / SPARK_LIFE + 0.5) * 1.3
					local k = age / SPARK_LIFE
					local vx = -(30 + 70 * hash01(seed))
					local vy = side * (15 + 55 * hash01(seed + 1)) * (hash01(seed + 2) > 0.25 and 1 or -0.5)
					local vz = 70 + 100 * hash01(seed + 3)

					sparkPos.x = wpos.x + vx * age
					sparkPos.y = wpos.y + vy * age
					sparkPos.z = math.max(floorZ, room.z + 4 + vz * age - 0.5 * SPARK_FALL * age * age)

					local flicker = 0.55 + 0.45 * math.sin(t * 31 + seed * 5)
					local a = 255 * (1 - k) ^ 0.7
					local r, g, b = hsv255(birth * RAINBOW_SPEED + j * 0.21 + wi * 0.5, 0.65, 1)

					if pass == 1 then
						local s = 4.5 * (1 - k * 0.5)

						spriteCol.r, spriteCol.g, spriteCol.b, spriteCol.a = r, g, b, math.floor(a * 0.9)
						render.DrawSprite(sparkPos, s, s, spriteCol)
					else
						local s = 10 * (1 - k * 0.4) * flicker

						spriteCol.r, spriteCol.g, spriteCol.b, spriteCol.a = r, g, b, math.floor(a * flicker)
						render.DrawSprite(sparkPos, s, s, spriteCol)

						spriteCol.r, spriteCol.g, spriteCol.b = 255, 255, 255
						render.DrawSprite(sparkPos, s * 0.3, s * 0.3, spriteCol)
					end
				end
			end
		end
	end
end

 
function PANEL:WheelSpin()
	local st = self.m_demo
	local t = RealTime()

	if not (self.m_studio and st and smoking(st, t)) then return nil end

	return (t * 540) % 360
end

 
 
paintScene = function(self, w, h)
	local pal = ROOM_PALETTE[self.m_lighting or "studio"] or ROOM_PALETTE.studio

	surface.SetDrawColor(pal.bg[1], pal.bg[2], pal.bg[3], 255)
	surface.DrawRect(0, 0, w, h)

	local ok, err = pcall(baseclass.Get("DModelPanel").Paint, self, w, h)
	if not ok then report(err) end
end

 
function PANEL:PaintStudioOverlay(w, h)
	local pad = MRP.S(MRP.Space.MD)
	local inner = MRP.S(MRP.Space.SM)
	local b = self.m_banner

	if b then
		local maxW = math.min(w - pad * 2, MRP.S(760))
		local title = MRP.Truncate(b.title, MRP.Font.BodyStrong, maxW - inner * 2)
		local sub = isstring(b.sub) and b.sub ~= "" and MRP.Truncate(b.sub, MRP.Font.Small, maxW - inner * 2) or nil
		local bw = math.max(MRP.TextWidth(title, MRP.Font.BodyStrong), sub and MRP.TextWidth(sub, MRP.Font.Small) or 0)
			+ inner * 2
		local th = draw.GetFontHeight(MRP.Font.BodyStrong)
		local sh = sub and draw.GetFontHeight(MRP.Font.Small) or 0
		local bh = inner * 2 + th + (sub and (sh + MRP.S(2)) or 0)

		MRP.Draw.RoundedBox(pad, pad, bw, bh, MRP.S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Surface, 238))
		MRP.Draw.Outline(pad, pad, bw, bh, MRP.S(MRP.Radius.MD), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		MRP.Draw.Text(title, MRP.Font.BodyStrong, pad + inner, pad + inner, MRP.Color.Text)

		if sub then
			MRP.Draw.Text(sub, MRP.Font.Small, pad + inner, pad + inner + th + MRP.S(2), MRP.Color.TextSoft)
		end
	end

	 
	if not self.m_touched then
		local text = "Glisser pour tourner, molette pour zoomer, double-clic pour recadrer"
		local tw = MRP.TextWidth(text, MRP.Font.Small) + inner * 2
		local th = draw.GetFontHeight(MRP.Font.Small) + MRP.S(MRP.Space.XS) * 2
		local x, y = (w - tw) / 2, h - pad - th

		MRP.Draw.RoundedBox(x, y, tw, th, MRP.S(MRP.Radius.Pill), MRP.Alpha(MRP.Color.Surface, 225))
		MRP.Draw.Text(text, MRP.Font.Small, w / 2, y + th / 2, MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
function PANEL:PreDrawModel(ent)
	if self.m_studio and not SKIP.room then
		local ok, err = pcall(self.DrawStudioFloor, self)
		if not ok then report(err) end
	end

	if SKIP.car then return false end

	local sc = self.m_showcase

	if not (sc and IsValid(sc.ent)) then
		 
		if not SKIP.lights then
			render.SetLocalModelLights(self:ModelLights())
			self.m_modelLights = true
		end

		self.m_paintState = not SKIP.paint and T.PaintFxPre and IsValid(ent)
			and T.PaintFxPre(ent, self.m_paintJob, self.m_livePaint ~= nil) or nil

		return true
	end

	 
	 
	local ang = Angle(0, (RealTime() * 25) % 360, 0)
	local offset = -self.m_showcaseCenter
	offset:Rotate(ang)

	sc.ent:SetAngles(ang)
	sc.ent:SetPos(offset)
	sc.ent:DrawModel()

	return false
end

local spinAng = Angle(0, 0, 0)

 
 
local function drawWheel(w, spin, job, live)
	if not IsValid(w.ent) then return end

	if w.rear and spin then
		spinAng.p = spin
		w.ent:SetAngles(spinAng)
		w.spun = true
	elseif w.spun then
		w.ent:SetAngles(angle_zero)
		w.spun = nil
	end

	render.SetColorModulation(1, 1, 1)

	if T.DrawPaintedWheel then
		T.DrawPaintedWheel(w.ent, job, live)
	else
		w.ent:DrawModel()
	end
end









function PANEL:PostDrawModel(ent)
	if T.PaintFxPost then
		T.PaintFxPost(ent, self.m_paintJob, self.m_paintState, not SKIP.pattern, self.m_livePaint ~= nil)
		self.m_paintState = nil
	end

	 
	if not SKIP.stickers then
		local okSt, errSt = pcall(self.DrawStickers, self, ent)
		if not okSt then report(errSt) end
	end

	 
	if self.m_stickerPick and self.m_stickerHover and T.DrawStickerOutline then
		local okO, errO = pcall(T.DrawStickerOutline, ent, self.m_stickerHover, MRP.Color.Primary, 3)
		if not okO then report(errO) end
	end

	local job = self.m_paintJob
	local live = self.m_livePaint ~= nil
	local mr, mg, mb = render.GetColorModulation()

	render.SetColorModulation(1, 1, 1)

	for _, m in ipairs(self.m_extras or {}) do
		if IsValid(m.ent) then m.ent:DrawModel() end
	end

	 
	local spin = self:WheelSpin()

	if not SKIP.wheels then
		for _, r in ipairs(self.m_rims or {}) do drawWheel(r, spin, job, live) end
	end

	 
	if #(self.m_rims or {}) == 0 and not SKIP.wheels then
		for _, w in ipairs(self.m_stock or {}) do drawWheel(w, spin, job, live) end
	end

	render.SetColorModulation(mr, mg, mb)

	 
	 
	if self.m_modelLights then
		render.SetLocalModelLights({})
		self.m_modelLights = nil
	end

	if self.m_studio and not SKIP.fx then
		local ok, err = pcall(self.DrawStudioFx, self)
		if not ok then report(err) end
	end

	self:DrawMarkers(ent)
end

 
function PANEL:OnRemove()
	 
	 
	local base = baseclass.Get("DModelPanel")
	if base and base.OnRemove then base.OnRemove(self) end

	removeAll(self.m_stock)
	removeAll(self.m_extras)
	removeAll(self.m_rims)
	removeAll(self.m_showcase and { self.m_showcase } or nil)

	self:FreeRoom()
end

vgui.Register("MRPTuningViewer", PANEL, "DModelPanel")

 
 
 











local BENCH_STEPS = {
	{ "tout (référence)" },
	{ "sans le reste du menu", "ui" },
	{ "sans l'aperçu 3D", "viewer" },
	{ "fenêtre vide (ni menu ni aperçu)", "empty" },
	{ "sans le masque arrondi", "clip" },
	{ "sans la pièce", "room" },
	{ "sans la voiture (pièce seule)", "car" },
	{ "sans la peinture (matière d'usine)", "paint" },
	{ "sans motif ni vitres teintées", "pattern" },
	{ "sans les stickers", "stickers" },
	{ "sans les roues", "wheels" },
	{ "sans phares, néons, fumée", "fx" },
	{ "sans les projecteurs", "lights" },
	{ "tout (référence, fin)" },
}

local BENCH_SETTLE, BENCH_MEASURE = 0.4, 1.2

concommand.Add("mrp_tuning_studio_bench", function()
	local B = T.Bench

	if B.on then return print("[mrp_tuning] mesure déjà en cours.") end

	local frame = IsValid(T.StudioUI) and T.StudioUI or (IsValid(T.UI) and T.UI:IsVisible() and T.UI) or nil
	local viewer = frame and frame.Viewer

	if not IsValid(viewer) then
		return print("[mrp_tuning] ouvrez d'abord la cabine de peinture (ou l'atelier), puis relancez la commande.")
	end

	 
	local around = {}
	local p = viewer

	while IsValid(p) and p ~= frame do
		local parent = p:GetParent()
		if not IsValid(parent) then break end

		for _, sibling in ipairs(parent:GetChildren()) do
			if sibling ~= p and sibling:IsVisible() then around[#around + 1] = sibling end
		end

		p = parent
	end

	local function setUI(visible)
		for _, pnl in ipairs(around) do
			if IsValid(pnl) then pnl:SetVisible(visible) end
		end
	end

	local codes = {}

	for layer, code in pairs(viewer.m_liveCodes or viewer.m_paintCodes or {}) do
		codes[#codes + 1] = tostring(layer) .. ":" .. tostring(code)
	end

	table.sort(codes)

	local ent = viewer:GetEntity()
	local fpsMax = GetConVar("fps_max")
	local out = {
		("[mrp_tuning] mesure du studio - %dx%d, fps_max %s, aperçu %dx%d, %s"):format(ScrW(), ScrH(),
			fpsMax and fpsMax:GetString() or "?", viewer:GetWide(), viewer:GetTall(), frame == T.StudioUI and "studio" or "atelier"),
		"  modèle : " .. (IsValid(ent) and ent:GetModel() or "aucun") .. " - éclairage " .. tostring(viewer.m_lighting),
		"  travail : " .. (#codes > 0 and table.concat(codes, " | ") or "aucun"),
	}

	local index, phaseEnd, measuring = 0, 0, false
	local frames, started = 0, 0

	local function finish()
		hook.Remove("Think", "mrp_tuning.StudioBench")
		table.Empty(B.skip)
		setUI(true)
		B.on = nil

		local text = table.concat(out, "\n")

		print(text)
		file.Write("mrp_tuning_bench.txt", text)
		SetClipboardText(text)

		if MRP.Notify then MRP.Notify("Mesure terminée : résultat copié dans le presse-papiers (et en console).", "success") end
	end

	local function nextStep()
		index = index + 1

		local step = BENCH_STEPS[index]
		if not step then return finish() end

		table.Empty(B.skip)
		setUI(step[2] ~= "ui" and step[2] ~= "empty")

		if step[2] == "empty" then
			B.skip.viewer = true
		elseif step[2] and step[2] ~= "ui" then
			B.skip[step[2]] = true
		end

		measuring = false
		phaseEnd = SysTime() + BENCH_SETTLE
	end

	B.on = true
	nextStep()

	hook.Add("Think", "mrp_tuning.StudioBench", function()
		 
		if not IsValid(viewer) then
			out[#out + 1] = "  (interrompue : le studio a été fermé)"
			return finish()
		end

		local now = SysTime()

		if measuring then frames = frames + 1 end
		if now < phaseEnd then return end

		if not measuring then
			measuring, frames, started = true, 0, now
			B.cpu = 0
			phaseEnd = now + BENCH_MEASURE

			return
		end

		local n = math.max(frames, 1)
		local ms = (now - started) / n * 1000

		out[#out + 1] = ("  %-36s %6.1f ips  %6.2f ms/image  (calcul de l'aperçu %5.2f ms)"):format(
			BENCH_STEPS[index][1], 1000 / ms, ms, B.cpu / n * 1000)

		nextStep()
	end)
end)

