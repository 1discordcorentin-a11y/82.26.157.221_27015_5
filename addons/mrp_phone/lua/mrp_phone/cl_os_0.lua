-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_os.lua






















local P = MRP_Phone
local Draw = MRP.Draw
local T = MRP.Phone

P.OS = P.OS or {}
local OS = P.OS

local function clock() return P.ClockText() end

 
 
 

OS.state = OS.state or "hidden"       
OS.locked = true

function OS.IsVisible() return OS.state ~= "hidden" end
function OS.IsFocused() return OS.state == "active" end

function OS.Root()
	return IsValid(OS.root) and OS.root or nil
end

 
 
 
 
 
 
function OS.LockCovers()
	local r = OS.Root()
	if not (r and OS.locked) then return false end

	local lock = r.Lock
	return IsValid(lock) and lock:IsVisible() and lock.t ~= nil and lock.t.x <= 0.0008
end

function OS.HomeVisible()
	local r = OS.Root()
	return r and OS.IsVisible() and not OS.locked and not OS.app and not (r.Shade and r.Shade.open)
end

 
 
 
 
 
 
 
 

local M = P.Model

local function geometry()
	local H = P.S(T.Height)
	local s = H / (M.outer.z * 2)
	local W = M.outer.y * 2 * s
	local pad = math.ceil(W * 0.14)

	return {
		s = s, pad = pad, phoneW = W, phoneH = H,
		w = math.floor(W + pad * 2), h = math.floor(H + pad * 2),
		sx = math.floor(pad + (M.outer.y - M.glass.y) * s) + (M.nudge or 0),
		sy = math.floor(pad + (M.outer.z - M.glass.z) * s),
		sw = math.floor(M.glass.y * 2 * s),
		sh = math.floor(M.glass.z * 2 * s),
		sr = M.glass.r * s,
		fr = (M.glass.r + (M.outer.y - M.glass.y)) * s,
	}
end
OS.Geometry = geometry

 
local function yFor(p, g)
	local hidden = ScrH() + MRP.S(24) - g.pad
	local peek = ScrH() - g.phoneH * T.Peek - g.pad
	local active = ScrH() - g.phoneH - MRP.S(T.Margin) * 0.5 - g.pad

	if p <= 1 then return Lerp(p, hidden, peek) end
	return Lerp(p - 1, peek, active)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local SEG = 10
local cornerBuf = {}
for i = 1, SEG + 2 do cornerBuf[i] = { x = 0, y = 0, u = 0, v = 0 } end

local frameMat = CreateMaterial("mrp_phone_under", "UnlitGeneric", {
	["$basetexture"] = "_rt_FullFrameFB",
	["$ignorez"] = 1,
})

 
 
 
 
 
local function fillet(cx, cy, px, py, r, a0, ox, oy, sw, sh)
	local function put(p, x, y)
		p.x, p.y = x, y
		p.u, p.v = (x + ox) / sw, (y + oy) / sh
	end

	put(cornerBuf[1], px, py)

	for i = 0, SEG do
		local a = math.rad(a0 + 90 * (SEG - i) / SEG)
		put(cornerBuf[i + 2], cx + math.cos(a) * r, cy + math.sin(a) * r)
	end

	surface.DrawPoly(cornerBuf)
end

local function corners(x, y, w, h, r, ox, oy)
	local sw, sh = ScrW(), ScrH()

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(frameMat)

	fillet(x + r, y + r, x, y, r, 180, ox, oy, sw, sh)
	fillet(x + w - r, y + r, x + w, y, r, 270, ox, oy, sw, sh)
	fillet(x + w - r, y + h - r, x + w, y + h, r, 0, ox, oy, sw, sh)
	fillet(x + r, y + h - r, x, y + h, r, 90, ox, oy, sw, sh)
end

local function frameColor(t)
	local frame = P.Frame()
	if frame.id == "accent" then return MRP.GradColor(P.Accent().grad, t or 0.5), P.Accent() end
	return frame.col, nil
end

 
 
 

local ROOT = {}

function ROOT:Init()
	self.pos = P.SpringAt(0)
	self.tilt = P.SpringAt(0)
	self.yaw = P.SpringAt(0)
	self.steady = true
	self.toast = nil

	 
	 
	local screen = vgui.Create("Panel", self)
	self.Screen = screen
	screen:SetPaintedManually(true)
	screen.Paint = function(_, w, h) self:PaintScreen(w, h) end
	screen.PaintOver = function(_, w, h) self:PaintScreenOver(w, h) end

	self.Home = vgui.Create("MRPPhoneHome", screen)
	self.AppLayer = vgui.Create("Panel", screen)
	self.AppLayer.Paint = nil
	self.AppLayer:SetMouseInputEnabled(true)

	self.Lock = vgui.Create("MRPPhoneLock", screen)
	self.Banner = vgui.Create("MRPPhoneBanner", screen)
	self.Shade = vgui.Create("MRPPhoneShade", screen)

	 
	self.StatusHit = vgui.Create("Panel", screen)
	self.StatusHit:SetCursor("hand")
	self.StatusHit.Paint = nil
	self.StatusHit.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end
		if self.Shade.open then self.Shade:Close() else self.Shade:Open() end
	end

	 
	self.HomeHit = vgui.Create("Panel", screen)
	self.HomeHit:SetCursor("hand")
	self.HomeHit.Paint = nil
	self.HomeHit.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end
		OS.GoHome()
	end

	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self:SetMouseInputEnabled(false)
	self:SetVisible(false)
end

function ROOT:PerformLayout()
	local g = geometry()
	self.g = g

	local sw, sh = g.sw, g.sh

	self.Screen:SetPos(g.sx, g.sy)
	self.Screen:SetSize(sw, sh)

	for _, c in ipairs({ self.Home, self.AppLayer, self.Lock, self.Shade }) do
		c:SetPos(0, 0)
		c:SetSize(sw, sh)
	end

	self.Banner:SetPos(0, 0)
	self.Banner:SetSize(sw, P.S(T.StatusBar) + P.NotifHeight(sw) + P.S(12))

	self.StatusHit:SetPos(0, 0)
	self.StatusHit:SetSize(sw, P.S(T.StatusBar))
	self.HomeHit:SetSize(sw * 0.5, P.S(T.HomeBar))
	self.HomeHit:SetPos(sw * 0.25, sh - P.S(T.HomeBar))

	 
	 
	 
	if self.fitW and (self.fitW ~= sw or self.fitH ~= sh) and OS.QueueRefit then OS.QueueRefit() end
	self.fitW, self.fitH = sw, sh

	 
	self.Home:SetZPos(1)
	self.AppLayer:SetZPos(2)
	self.Lock:SetZPos(3)
	self.Shade:SetZPos(4)
	self.Banner:SetZPos(5)
	self.StatusHit:SetZPos(6)
	self.HomeHit:SetZPos(7)
end

function ROOT:Think()
	local g = geometry()
	if self:GetWide() ~= g.w or self:GetTall() ~= g.h then
		self:SetSize(g.w, g.h)
		self:InvalidateLayout()
	end

	 
	 
	local target = OS.state == "hidden" and 0 or OS.state == "peek" and (OS.KeepAwake() and 2 or 1) or 2
	local p = P.Spring(self.pos, target, T.Spring)

	local x = ScrW() - g.phoneW - MRP.S(T.Margin) - g.pad
	self:SetPos(math.floor(x), math.floor(yFor(p, g)))

	 
	 
	local v = self.pos.v
	P.Spring(self.tilt, math.Clamp(v * 9, -26, 26), T.SpringSoft)
	P.Spring(self.yaw, math.Clamp(-v * 4, -12, 12), T.SpringSoft)

	






	if not P.HasModel() then
		self.steady = true
	else
		local moving = math.abs(v) > 0.12 or math.abs(self.tilt.x) > 1.2 or math.abs(self.yaw.x) > 1.2

		if moving then
			self.calm = 0
			self.steady = false
		elseif not self.steady then
			self.calm = (self.calm or 0) + FrameTime()
			if self.calm > 0.12 and math.abs(self.tilt.x) < 0.4 and math.abs(self.yaw.x) < 0.4 then
				self.steady = true
			end
		end
	end

	if target == 0 and p < 0.01 then self:SetVisible(false) end

	 
	 
	 
	local wantApps = OS.app ~= nil
	if self.AppLayer:IsVisible() ~= wantApps then self.AppLayer:SetVisible(wantApps) end

	 
	if OS.state == "active" and OS.locked and self.steady then OS.Unlock() end

	 
	 
	if OS.state == "peek" and not OS.locked and not OS.KeepAwake() then OS.locked = true end

	 
	 
	 
	 
	 
	if OS.locked and not self.Lock:IsVisible() then self.Lock:SetVisible(true) end

	 
	if self.toast and RealTime() > self.toast.until_ then self.toast.closing = true end
end






function ROOT:DrawModel(g)
	local mdl = P.HandModel()
	if not mdl then return false end

	local x, y = self:LocalToScreen(0, 0)
	local base = EyePos()

	mdl:SetPos(base)
	mdl:SetAngles(Angle(self.tilt.x, self.yaw.x, 0))
	mdl:SetupBones()
	mdl.MRPCaseColor = P.CaseColor(P.Prefs.frame, P.Prefs.accent)

	 
	if not self.steady then
		local rt, mat = P.ScreenRT("hand", 512, 1024)
		P.RenderLock(rt, g.sw, g.sh, { wall = P.Wall(), url = P.OwnWallURL() })
		mdl:SetSubMaterial(M.screen, "!" .. mat:GetName())
	end

	 
	 
	local hw, hh = g.w / 2 / g.s, g.h / 2 / g.s

	cam.Start({
		type = "3D", x = x, y = y, w = g.w, h = g.h,
		origin = base - Vector(60, 0, 0), angles = Angle(0, 0, 0),
		znear = 1, zfar = 200,
		ortho = { left = -hw, right = hw, top = -hh, bottom = hh },
	})
		render.ClearDepth()
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(base)
		render.ResetModelLighting(0.3, 0.3, 0.32)
		render.SetModelLighting(BOX_BACK, 0.95, 0.95, 1)
		render.SetModelLighting(BOX_TOP, 1, 1, 1)
		render.SetModelLighting(BOX_LEFT, 0.55, 0.55, 0.6)
		render.SetModelLighting(BOX_RIGHT, 0.55, 0.55, 0.6)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)

		mdl:DrawModel()

		render.SuppressEngineLighting(false)
	cam.End3D()

	return true
end

function ROOT:Paint(w, h)
	local g = self.g or geometry()

	if self:DrawModel(g) then
		self.drawnFrame = false
		return
	end

	 
	self.drawnFrame = true

	local frame = P.Frame()
	local col, accent = frameColor()
	local x, y, fw, fh = g.pad, g.pad, g.phoneW, g.phoneH

	if accent then
		Draw.GradientRounded(x, y, fw, fh, g.fr, accent.grad)
	else
		Draw.RoundedBox(x, y, fw, fh, g.fr, col)
	end

	Draw.Outline(x, y, fw, fh, g.fr, MRP.S(1.5), frame.edge or MRP.Alpha(color_white, 60))
	Draw.RoundedBox(x + (g.sx - g.pad) * 0.35, y + (g.sy - g.pad) * 0.35, fw - (g.sx - g.pad) * 0.7, fh - (g.sy - g.pad) * 0.7,
		g.fr * 0.9, T.ScreenEdge)
end

















local lockRT, lockMat, lockKey
local lockState = { next = 0 }

local function lockTexture(w, h)
	local key = w .. "x" .. h
	if lockKey == key then return lockRT, lockMat end

	local name = "mrp_phone_lockrest_" .. key
	lockRT = GetRenderTargetEx(name, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   
	lockMat = CreateMaterial(name, "UnlitGeneric", {
		["$basetexture"] = lockRT:GetName(),
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$ignorez"] = 1,
	})
	lockKey = key
	lockState.next = 0

	return lockRT, lockMat
end

 
function ROOT:LockAtRest()
	if not (P.CacheCvar and P.CacheCvar:GetBool()) then return false end
	if not OS.LockCovers() then return false end
	if self.toast or self.Banner.current or self.Shade.open or self.Shade:IsVisible() then return false end
	if OS.app and OS.app.dir == -1 then return false end

	return not (MRP.Draw.InMask and MRP.Draw.InMask())
end

 
local function lockChanged(st)
	local wall, url = P.Wall(), P.OwnWallURL()
	local first = P.Notifs[1]
	local hint = OS.IsFocused()
	local unread, count = P.Unread(), #P.Notifs

	if st.wall == wall and st.url == url and st.first == first and st.hint == hint
		and st.unread == unread and st.count == count
		and st.notifs == P.Prefs.lockNotifs and st.serial == P.PrefsSerial then
		return false
	end

	st.wall, st.url, st.first, st.hint = wall, url, first, hint
	st.unread, st.count = unread, count
	st.notifs, st.serial = P.Prefs.lockNotifs, P.PrefsSerial

	return true
end

function ROOT:PaintLockCached(g)
	local sw, sh = g.sw, g.sh
	local rt, mat = lockTexture(sw, sh)
	local now = RealTime()

	if lockChanged(lockState) or now >= lockState.next then
		lockState.next = now + (P.Wall().animated and 1 / 30 or 1)

		local alpha = surface.GetAlphaMultiplier()
		surface.SetAlphaMultiplier(1)
		local clip = DisableClipping(true)

		render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			 
			 
			render.OverrideAlphaWriteEnable(true, false)
			self.Lock:Paint(sw, sh)
			self:PaintScreenOver(sw, sh)

			 
			 
			render.OverrideAlphaWriteEnable(true, true)
			render.OverrideBlend(true, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD)
			draw.NoTexture()
			surface.SetDrawColor(0, 0, 0, 255)
			local r = g.sr
			fillet(r, r, 0, 0, r, 180, 0, 0, sw, sh)
			fillet(sw - r, r, sw, 0, r, 270, 0, 0, sw, sh)
			fillet(sw - r, sh - r, sw, sh, r, 0, 0, 0, sw, sh)
			fillet(r, sh - r, 0, sh, r, 90, 0, 0, sw, sh)
			render.OverrideBlend(false)
			render.OverrideAlphaWriteEnable(false)
		cam.End2D()
		render.PopRenderTarget()

		DisableClipping(clip)
		surface.SetAlphaMultiplier(alpha)
	end

	P.Blit(mat, g.sx, g.sy, sw, sh, 0, 0, 1, 1)
end

function ROOT:PaintOver(w, h)
	local g = self.g or geometry()

	 
	if not self.steady then return end

	if self:LockAtRest() then
		self:PaintLockCached(g)
	else
		lockState.next = 0

		 
		 
		render.UpdateScreenEffectTexture()

		self.Screen:PaintManual()

		local ox, oy = self:LocalToScreen(0, 0)
		corners(g.sx, g.sy, g.sw, g.sh, g.sr, ox, oy)
	end

	 
	local iw, ih = 0.78 * g.s, 0.25 * g.s
	local iy = g.pad + (M.outer.z - 2.756) * g.s
	 
	Draw.RoundedBox((w - iw) / 2, iy, iw, ih, ih / 2, color_black)
	Draw.Circle((w + iw) / 2 - ih / 2 - P.S(2), iy + ih / 2, ih * 0.22, MRP.Brand.Ink)
end

 
 
 

function ROOT:PaintScreen(w, h)
	 
	if OS.LockCovers() then return end

	P.DrawWall(0, 0, w, h, P.Wall(), P.OwnWallURL())
	Draw.Box(0, 0, w, h, T.Scrim)
end

 
local function barColor()
	local app = OS.app
	if app and app.e > 0.6 and not OS.locked then return MRP.Color.Text end
	if IsValid(OS.root) and OS.root.Shade.open then return MRP.Color.Text end
	return T.OnWall
end

function ROOT:PaintScreenOver(w, h)
	local col = barColor()
	local bar = P.S(T.StatusBar)
	local pad = P.S(20)
	local cy = P.S(9) + P.S(21) / 2

	 
	if not OS.locked then
		Draw.Text(clock(), MRP.Font.SmallStrong, pad, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local bx = w - pad
	local bw, bh = P.S(22), P.S(11)
	bx = bx - bw
	Draw.Outline(bx, cy - bh / 2, bw, bh, P.S(3), MRP.S(1.2), MRP.Alpha(col, 160))
	Draw.RoundedBox(bx + P.S(2), cy - bh / 2 + P.S(2), bw - P.S(4), bh - P.S(4), P.S(2), col)
	Draw.RoundedBox(bx + bw + P.S(1), cy - P.S(2), P.S(2), P.S(4), P.S(1), MRP.Alpha(col, 160))

	bx = bx - P.S(8)
	for i = 4, 1, -1 do
		local sh = P.S(3) + i * P.S(2)
		bx = bx - P.S(4)
		Draw.RoundedBox(bx, cy + P.S(6) - sh, P.S(3), sh, P.S(1), col)
		bx = bx - P.S(1.5)
	end

	 
	if P.Unread() > 0 and not self.Shade.open then
		Draw.Circle(bx - P.S(9), cy, P.S(3.5), MRP.Color.Danger)
	end

	 
	local hw = w * 0.34
	Draw.RoundedBox((w - hw) / 2, h - P.S(T.HomeBar) / 2 - P.S(2.5), hw, P.S(5), P.S(3),
		MRP.Alpha(col, OS.locked and 200 or 230))

	 
	local toast = self.toast
	if toast then
		local t = P.Spring(toast.t, toast.closing and 0 or 1, T.Spring)

		if toast.closing and t < 0.02 then
			self.toast = nil
		else
			local font = P.F("sub")
			local tw = math.min(w - P.S(40), MRP.TextWidth(toast.text, font) + P.S(36))
			local th = P.S(36)
			local tx = (w - tw) / 2
			local ty = h - P.S(T.HomeBar) - th - P.S(10) + (1 - t) * P.S(30)

			 
			local tr = P.S(MRP.Radius.LG)
			surface.SetAlphaMultiplier(math.Clamp(t, 0, 1))
			Draw.RoundedBox(tx, ty, tw, th, tr, MRP.Color.Elevated)
			Draw.Outline(tx, ty, tw, th, tr, MRP.S(1), MRP.Color.BorderSoft)

			local dot = toast.kind == "danger" and MRP.Color.Danger or toast.kind == "warning" and MRP.Color.Warning
				or toast.kind == "success" and MRP.Color.Success or P.Accent().col
			Draw.Circle(tx + P.S(16), ty + th / 2, P.S(4), dot)
			Draw.Text(MRP.Truncate(toast.text, font, tw - P.S(36)), font, tx + P.S(26), ty + th / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetAlphaMultiplier(1)
		end
	end
end

vgui.Register("MRPPhone", ROOT, "EditablePanel")

 
 
 

local LOCK = {}

function LOCK:Init()
	self.t = P.SpringAt(0)
	self:SetCursor("hand")
end

function LOCK:Think()
	local t = P.Spring(self.t, OS.locked and 0 or 1, T.Spring)
	local hidden = not OS.locked and t > 0.98

	if hidden == self:IsVisible() then self:SetVisible(not hidden) end
end

function LOCK:OnMousePressed(code)
	if code == MOUSE_LEFT then OS.Unlock() end
end

function LOCK:Paint(w, h)
	local t = self.t.x

	 
	 
	 
	 
	local cover = math.Clamp(1 - t * 1.25, 0, 1)
	if cover > 0 then
		surface.SetAlphaMultiplier(cover)
		P.DrawWall(0, 0, w, h, P.Wall(), P.OwnWallURL())
		Draw.Box(0, 0, w, h, T.Scrim)
		surface.SetAlphaMultiplier(1)
	end

	P.DrawLockScreen(w, h, {
		alpha = math.Clamp(1 - t * 1.6, 0, 1),
		oy = -h * 0.35 * t,
		notifs = P.Prefs.lockNotifs,
		hint = OS.IsFocused() and "Cliquez pour déverrouiller" or "Clic gauche : prendre en main",
	})
end

vgui.Register("MRPPhoneLock", LOCK, "Panel")

 
 
 
 
 
 
 
 

local function lerpRect(a, b, t)
	return a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.w + (b.w - a.w) * t, a.h + (b.h - a.h) * t
end

local function makeFrame(root, app, from, ref)
	local layer = root.AppLayer
	local sw, sh = layer:GetSize()

	local frame = vgui.Create("Panel", layer)
	local inner = vgui.Create("MRPPhoneApp", frame)
	inner:SetSize(sw, sh)

	local state = {
		id = app.id, app = app, frame = frame, inner = inner,
		from = from or { x = sw * 0.3, y = sh * 0.35, w = sw * 0.4, h = sw * 0.4 },
		full = { x = 0, y = 0, w = sw, h = sh },
		t0 = RealTime(), dur = T.AppOpen, dir = 1, e = 0,
	}

	frame.Think = function()
		local k = math.Clamp((RealTime() - state.t0) / state.dur, 0, 1)
		local e = state.dir == 1 and MRP.Ease.OutExpo(k) or 1 - MRP.Ease.OutCubic(k)
		state.e = e

		local x, y, w, h = lerpRect(state.from, state.full, e)
		frame:SetPos(math.floor(x), math.floor(y))
		frame:SetSize(math.max(1, math.ceil(w)), math.max(1, math.ceil(h)))
		inner:SetPos(-math.floor(x), -math.floor(y))

		if state.dir == -1 and k >= 1 then
			frame:Remove()
			if OS.app == state then OS.app = nil end
		end
	end

	frame.Paint = function(_, w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(T.ScreenRadius) * (1 - state.e), MRP.Color.Base)
	end

	 
	frame.PaintOver = function(_, w, h)
		local a = 1 - math.Clamp(state.e * 2.2, 0, 1)
		if a <= 0.01 then return end

		local s = math.min(w, h)
		surface.SetAlphaMultiplier(a)
		local accent = P.Prefs.icons == "accent" and P.Accent() or P.AccentOf(app.accent)
		Draw.GradientRounded(0, 0, w, h, s * P.ShapeRadius(), accent.grad)
		local is = math.min(s * 0.52, P.S(T.Icon) * 0.52)
		MRP.Icon(app.icon, (w - is) / 2, (h - is) / 2, is, accent.ink)
		surface.SetAlphaMultiplier(1)
	end

	frame:SetPos(state.from.x, state.from.y)
	frame:SetSize(state.from.w, state.from.h)
	inner.Ref = ref
	inner:Setup(app)

	return state
end

 
 
 
function OS.OpenApp(id, from, ref)
	local root = OS.Root()
	if not root then return end

	local app = P.Apps[id]
	local ok, why = P.CanUseApp(LocalPlayer(), id)

	if not app or not ok then
		MRP.Play("Warning")
		return OS.Toast(why == "vip" and "Réservé aux rangs VIP." or "Application indisponible.", "warning")
	end

	if root.Shade.open then root.Shade:Close() end
	OS.locked = false

	if OS.app then
		if OS.app.id == id and OS.app.dir == 1 then
			 
			if ref and IsValid(OS.app.inner) and OS.app.inner.OnRef then OS.app.inner:OnRef(ref) end
			return
		end
		if IsValid(OS.app.frame) then OS.app.frame:Remove() end
		OS.app = nil
	end

	if not from then
		local r = root.Home:RectOf(id)
		from = r and { x = r.x, y = r.y, w = r.w, h = r.h } or nil
	end

	root.AppLayer:SetVisible(true)
	OS.app = makeFrame(root, app, from, ref)
	P.MarkRead(id)
	P.Sfx("appOpen")

	hook.Run("MRP_Phone.AppOpened", id)
end

 
 
 
 
 
 
 
function OS.Refit()
	local root = OS.Root()
	if not root then return end

	local g = geometry()
	if root:GetWide() ~= g.w or root:GetTall() ~= g.h then root:SetSize(g.w, g.h) end
	root:InvalidateLayout(true)

	local st = OS.app
	if not st or st.dir ~= 1 or not IsValid(st.inner) then return end

	local sw, sh = root.AppLayer:GetSize()

	st.full = { x = 0, y = 0, w = sw, h = sh }
	st.inner:SetSize(sw, sh)
	st.inner:InvalidateLayout(true)

	if st.inner.Refit then st.inner:Refit() end
end

 
 
function OS.QueueRefit()
	if OS.refitQueued then return end
	OS.refitQueued = true

	timer.Simple(0, function()
		local ok, err = pcall(OS.Refit)
		OS.refitQueued = nil
		if not ok then ErrorNoHalt("mrp_phone: " .. tostring(err) .. "\n") end
	end)
end

 
function OS.CloseApp(instant)
	local st = OS.app
	if not st or st.dir == -1 then return end

	if instant or not IsValid(st.frame) then
		if IsValid(st.frame) then st.frame:Remove() end
		OS.app = nil
		return
	end

	local root = OS.Root()
	local r = root and root.Home:RectOf(st.id)
	local sw, sh = root.AppLayer:GetSize()

	 
	 
	local x, y, w, h = lerpRect(st.from, st.full, st.e)
	st.full = { x = x, y = y, w = w, h = h }
	st.from = r and { x = r.x, y = r.y, w = r.w, h = r.h } or { x = sw * 0.4, y = sh * 0.45, w = sw * 0.2, h = sw * 0.2 }

	 
	 
	st.t0 = RealTime()
	st.dur = T.AppClose
	st.dir = -1

	P.Sfx("appClose")
end

function OS.GoHome()
	local root = OS.Root()
	if not root then return end

	if root.Shade.open then return root.Shade:Close() end
	if OS.locked then return OS.Unlock() end
	if OS.app then return OS.CloseApp() end

	if root.Home.folder and not root.Home.folder.closing then return root.Home:CloseFolder() end
	if root.Home.edit then return root.Home:SetEdit(false) end

	 
	root.Home.page = 1
end

 
function OS.Back()
	local root = OS.Root()
	if not root then return false end

	if root.Shade.open then root.Shade:Close() return true end
	if root.Home.sheet then root.Home.sheet.closing = true return true end
	if root.Home.folder and not root.Home.folder.closing and not OS.app then root.Home:CloseFolder() return true end

	local st = OS.app
	if st and st.dir == 1 then
		if IsValid(st.inner) and st.inner:Pop() then return true end
		OS.CloseApp()
		return true
	end

	if root.Home.edit then root.Home:SetEdit(false) return true end

	return false
end

function OS.Unlock()
	if not OS.locked then return end
	OS.locked = false
	P.Sfx("unlock")
end

function OS.Toast(text, kind)
	local root = OS.Root()
	if not root then return end

	root.toast = { text = text, kind = kind or "info", t = P.SpringAt(0), until_ = RealTime() + 2.6 }
end

function OS.Banner(it)
	local root = OS.Root()
	if root then root.Banner:Push(it) end
end

 
 
 

local function ensureRoot()
	if IsValid(OS.root) then return OS.root end

	OS.root = vgui.Create("MRPPhone")
	local g = geometry()
	OS.root:SetSize(g.w, g.h)
	OS.root:SetPos(ScrW() - g.w, ScrH() + MRP.S(24))

	return OS.root
end

function OS.Show()
	if OS.state ~= "hidden" then return end

	local root = ensureRoot()
	root:SetVisible(true)
	root:SetMouseInputEnabled(false)

	OS.state = "peek"
	OS.locked = true

	P.Sfx("out")
end

function OS.Hide()
	if OS.state == "hidden" then return end

	local root = OS.Root()
	OS.state = "hidden"
	P.Sfx("in")

	if root then
		root:SetMouseInputEnabled(false)
		root:SetKeyboardInputEnabled(false)
		if root.Shade.open then root.Shade:Close() end
		if root.Home.edit then root.Home:SetEdit(false) end
	end

	 
	 
end

function OS.Focus()
	if OS.state == "hidden" then return end

	local root = ensureRoot()
	OS.state = "active"
	root:SetMouseInputEnabled(true)
	root:MoveToFront()
end

 
local function appAwake()
	local st = OS.app
	return st ~= nil and st.dir == 1 and st.app.keepAwake == true
end

 
 
local function videoAwake()
	local st = P.CallState
	return st ~= nil and st.phase == "on" and st.mine == true
end

function OS.KeepAwake()
	return appAwake() or videoAwake()
end

 
 
 
function OS.Primary()
	if OS.state ~= "peek" or not appAwake() then return false end

	local fn = OS.app.app.primary
	if fn then fn() end

	return true
end

function OS.Unfocus()
	if OS.state ~= "active" then return end

	local root = OS.Root()
	OS.state = "peek"

	 
	 
	if not OS.KeepAwake() then
		if not OS.locked then P.Sfx("lock") end
		OS.locked = true
	end

	if root then
		root:SetMouseInputEnabled(false)
		root:SetKeyboardInputEnabled(false)
		if IsValid(vgui.GetKeyboardFocus()) and vgui.GetKeyboardFocus():HasParent(root) then
			vgui.GetKeyboardFocus():KillFocus()
		end
	end
end

 
hook.Add("Think", "mrp_phone.OS", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	local holding = P.Enabled() and ply:Alive() and IsValid(wep) and wep:GetClass() == P.Class
		and not (MRP.Overlay and MRP.Overlay.Active())

	if holding and OS.state == "hidden" then
		OS.Show()
	elseif not holding and OS.state ~= "hidden" then
		OS.Hide()
	end
end)

 
 
 

 
hook.Add("GUIMousePressed", "mrp_phone.OS", function()
	if OS.IsFocused() then OS.Unfocus() end
end)

 
hook.Add("VGUIMousePressed", "mrp_phone.OS", function(panel, code)
	local root = OS.Root()
	if code ~= MOUSE_RIGHT or not root or not OS.IsFocused() then return end
	if panel == root or panel:HasParent(root) then OS.Unfocus() end
end)

 
hook.Add("OnPauseMenuShow", "mrp_phone.OS", function()
	if not OS.IsFocused() then return end

	if not OS.Back() then OS.Unfocus() end

	return false
end)

 
hook.Add("OnTextEntryGetFocus", "mrp_phone.OS", function(panel)
	local root = OS.Root()
	if root and panel:HasParent(root) then root:SetKeyboardInputEnabled(true) end
end)

hook.Add("OnTextEntryLoseFocus", "mrp_phone.OS", function(panel)
	local root = OS.Root()
	if root and panel:HasParent(root) then root:SetKeyboardInputEnabled(false) end
end)

 
hook.Add("OnScreenSizeChanged", "mrp_phone.OS", function()
	if IsValid(OS.root) then OS.root:InvalidateLayout(true) end
	OS.QueueRefit()
end)

 
 
local fitPrefs = { size = (P.Prefs or {}).size, text = (P.Prefs or {}).text }

hook.Add("MRP_Phone.PrefsChanged", "mrp_phone.OS.Refit", function(prefs)
	prefs = prefs or P.Prefs or {}
	if prefs.size == fitPrefs.size and prefs.text == fitPrefs.text then return end

	fitPrefs.size, fitPrefs.text = prefs.size, prefs.text
	OS.QueueRefit()
end)

 
if IsValid(OS.root) then
	OS.root:Remove()
	OS.root = nil
	OS.state = "hidden"
	OS.app = nil
end

