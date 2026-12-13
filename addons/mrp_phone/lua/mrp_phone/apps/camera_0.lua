-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/camera.lua



















local P = MRP_Phone

local app = P.RegisterApp("camera", {
	name = "Appareil photo",
	icon = "camera",
	accent = "graphite",
	order = 6,
	dock = true,
	desc = "Photos et selfies, galerie, fond d'écran.",
	keepAwake = true,
	immersive = true,
	rates = { shot = 1.2, selfie = 0.3 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/camera.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local DIR = "mrp_phone/photos"
local MAX_PHOTOS = 60

file.CreateDir("mrp_phone")
file.CreateDir(DIR)

P.Camera = P.Camera or { mode = "back", zoom = 1 }
local C = P.Camera

 
function P.Photos()
	local files = file.Find(DIR .. "/*.jpg", "DATA") or {}
	table.sort(files, function(a, b) return a > b end)
	return files
end

local mats = {}

 
function P.PhotoMaterial(name)
	if not isstring(name) or not string.match(name, "^[%w_]+%.jpg$") then return nil end
	if mats[name] ~= nil then return mats[name] or nil end
	if not file.Exists(DIR .. "/" .. name, "DATA") then return nil end

	local mat = Material("data/" .. DIR .. "/" .. name, "smooth")
	mats[name] = (mat and not mat:IsError()) and mat or false
	return mats[name] or nil
end

 
function P.ReadPhoto(name)
	if not isstring(name) or not string.match(name, "^[%w_]+%.jpg$") then return nil end
	return file.Read(DIR .. "/" .. name, "DATA")
end

function P.DeletePhoto(name)
	if not isstring(name) or not string.match(name, "^[%w_]+%.jpg$") then return end
	file.Delete(DIR .. "/" .. name)
	mats[name] = nil
	if cookie.GetString("mrp_phone_photowall", "") == name then cookie.Delete("mrp_phone_photowall") end
end

 
 
 

local VIEW_W, VIEW_H = 480, 960      
local SHOT_W, SHOT_H = 540, 960      
local FPS = 30
local SELFIE_FOV = 80                

 
 
 
 
function P.CamView(ply, mode, w, h, zoom)
	local eye, ang = ply:EyePos(), ply:EyeAngles()
	local fov = 72 / (zoom or 1)

	 
	 
	local wep = mode == "front" and ply.GetActiveWeapon and ply:GetActiveWeapon()
	if IsValid(wep) and wep.GetSelfie and wep:GetSelfie() then
		local _, _, lens, face = P.SelfieAnchor(ply)
		if lens then
			 
			local tr = util.TraceLine({ start = face, endpos = lens, filter = ply, mask = MASK_SOLID_BRUSHONLY })
			local origin = tr.Hit and (face + (lens - face) * math.max(tr.Fraction - 0.1, 0.2)) or lens

			local look = (face - origin):Angle()
			return { origin = origin, angles = Angle(look.p, look.y, 0), fov = SELFIE_FOV, x = 0, y = 0, w = w, h = h, subject = ply,
				znear = 1, drawviewmodel = false, drawhud = false, dopostprocess = true }
		end
	end

	if mode == "front" then
		 
		 
		 
		local dir = Angle(ang.p, ang.y, 0):Forward()
		local want = eye + dir * 22 + Vector(0, 0, 1)
		local tr = util.TraceLine({ start = eye, endpos = want, filter = ply, mask = MASK_SOLID_BRUSHONLY })
		local origin = tr.Hit and (tr.HitPos - dir * 4) or want

		local look = (eye - origin):Angle()
		return { origin = origin, angles = Angle(look.p, look.y, 0), fov = math.min(fov, 68), x = 0, y = 0, w = w, h = h, subject = ply,
			drawviewmodel = false, drawhud = false, dopostprocess = true }
	end

	 
	 
	 
	local dir = Angle(ang.p, ang.y, 0):Forward()
	local tr = util.TraceLine({ start = eye, endpos = eye + dir * 10, filter = ply, mask = MASK_SOLID_BRUSHONLY })
	local origin = eye + dir * math.max(tr.Fraction * 10 - 2, 0)

	return { origin = origin, angles = Angle(ang.p, ang.y, 0), fov = fov, x = 0, y = 0, w = w, h = h, subject = ply,
		drawviewmodel = false, drawhud = false, dopostprocess = true }
end

local function cameraView(w, h)
	return P.CamView(LocalPlayer(), C.mode, w, h, C.mode ~= "front" and C.zoom or 1)
end

 
local drawingSelf = false
hook.Add("ShouldDrawLocalPlayer", "mrp_phone.camera", function()
	if drawingSelf then return true end
end)

 
local function viewfinderLive()
	local OS = P.OS
	return OS and OS.app and OS.app.id == "camera" and OS.app.dir == 1 and OS.state ~= "hidden"
		and IsValid(OS.app.inner) and OS.app.inner:Depth() <= 1
end

local rendering = false
local nextFrame = 0

 
 
function P.RenderCam(rt, view, drawSelf)
	render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255, true, true)
		drawingSelf = drawSelf == true
		 
		P.CamSubject, view.subject = view.subject, nil    
		local ok, err = pcall(render.RenderView, view)
		P.CamSubject = nil
		drawingSelf = false
	render.PopRenderTarget()

	if not ok then ErrorNoHalt("[mrp_phone] camera : " .. tostring(err) .. "\n") end
end

local function renderInto(rt, view)
	P.RenderCam(rt, view, C.mode == "front")
end

local function takePhoto()
	local rt = P.ScreenRT("camshot", SHOT_W, SHOT_H)

	render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255, true, true)
		drawingSelf = C.mode == "front"
		local view = cameraView(SHOT_W, SHOT_H)
		P.CamSubject, view.subject = view.subject, nil
		local ok = pcall(render.RenderView, view)
		P.CamSubject = nil
		drawingSelf = false

		local data = ok and render.Capture({ format = "jpeg", quality = 90, x = 0, y = 0, w = SHOT_W, h = SHOT_H })
	render.PopRenderTarget()

	if not data or #data == 0 then
		return P.OS and P.OS.Toast("La photo n'a pas pu être prise.", "warning")
	end

	 
	local stamp, n = os.time(), 0
	local name
	repeat
		name = ("%d_%03d.jpg"):format(stamp, n)
		n = n + 1
	until not file.Exists(DIR .. "/" .. name, "DATA")

	file.Write(DIR .. "/" .. name, data)
	C.last = name

	 
	local all = P.Photos()
	for i = MAX_PHOTOS + 1, #all do P.DeletePhoto(all[i]) end

	hook.Run("MRP_Phone.PhotoTaken", name)
end

hook.Add("PostRender", "mrp_phone.camera", function()
	if rendering then return end

	local wantShot = C.shoot
	if not wantShot and not viewfinderLive() then return end

	rendering = true

	if wantShot then
		C.shoot = nil
		takePhoto()
		if MRP.SecondViewTake then MRP.SecondViewTake() end
	end

	 
	 
	local now = RealTime()
	if viewfinderLive() and now >= nextFrame and (not MRP.SecondViewFree or MRP.SecondViewFree()) then
		nextFrame = now + 1 / FPS
		local rt = P.ScreenRT("camview", VIEW_W, VIEW_H)
		renderInto(rt, cameraView(C.viewW or VIEW_W, VIEW_H))
		if MRP.SecondViewTake then MRP.SecondViewTake() end
	end

	rendering = false
end)

 
 
 
local selfieSent, selfieAt = nil, 0
hook.Add("Think", "mrp_phone.camera.selfie", function()
	local want = C.mode == "front" and viewfinderLive()
	if want == selfieSent and RealTime() - selfieAt < 1 then return end

	local wep = LocalPlayer():GetActiveWeapon()
	local holding = IsValid(wep) and wep:GetClass() == P.Class and wep.GetSelfie
	if not holding then selfieSent = nil return end

	local callCam = P.CallState and P.CallState.phase == "on" and P.CallState.mine and not P.CallState.mineBack
	if want == selfieSent and (wep:GetSelfie() == want or callCam) then return end

	selfieSent, selfieAt = want, RealTime()
	P.Request("camera", "selfie", { on = want })
end)

 
function P.CameraShoot()
	if (C.nextShot or 0) > RealTime() then return end
	C.nextShot = RealTime() + 0.6
	C.shoot = true
	C.flash = RealTime()
	P.Request("camera", "shot")
end

app.primary = P.CameraShoot

 
 
 

local VF = {}

function VF:Init()
	self:SetCursor("crosshair")

	local function button(icon, size, onClick)
		local b = vgui.Create("DButton", self)
		b:SetText("")
		b:SetSize(size, size)
		b.icon = icon
		b.DoClick = function() onClick(b) end
		b.Paint = function(pnl, w, h)
			local hov = MRP.Motion(pnl, "h", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
			Draw.Circle(w / 2, h / 2, w / 2, MRP.Alpha(T.Glass, T.Glass.a * (1 + hov)))
			local is = w * 0.46
			MRP.Icon(pnl.icon, (w - is) / 2, (h - is) / 2, is, T.OnWall)
		end
		return b
	end

	self.Flip = button("refresh", P.S(44), function()
		C.mode = C.mode == "front" and "back" or "front"
		C.zoom = 1
		MRP.Play("Tab")
	end)

	self.Gallery = vgui.Create("DButton", self)
	self.Gallery:SetText("")
	self.Gallery:SetSize(P.S(44), P.S(44))
	self.Gallery.DoClick = function()
		MRP.Play("Click")
		if self.OnGallery then self:OnGallery() end
	end
	self.Gallery.Paint = function(_, w, h)
		local mat = C.last and P.PhotoMaterial(C.last)
		Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.LG), T.Glass)
		if mat then
			Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.LG), T.OnWall)
			Draw.Image(mat, P.S(2), P.S(2), w - P.S(4), h - P.S(4), color_white)
		else
			local is = w * 0.46
			MRP.Icon("image", (w - is) / 2, (h - is) / 2, is, T.OnWallSoft)
		end
	end

	self.Shutter = vgui.Create("DButton", self)
	self.Shutter:SetText("")
	self.Shutter:SetSize(P.S(70), P.S(70))
	self.Shutter.DoClick = function() P.CameraShoot() end
	self.Shutter.Paint = function(pnl, w, h)
		local hov = MRP.Motion(pnl, "h", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local down = pnl:IsDown() and 1 or 0
		Draw.Circle(w / 2, h / 2, w / 2, T.OnWall)
		Draw.Circle(w / 2, h / 2, w / 2 - P.S(4), MRP.Color.Black)
		Draw.Circle(w / 2, h / 2, w / 2 - P.S(7) - down * P.S(3) + hov * P.S(1), T.OnWall)
	end
end

function VF:PerformLayout(w, h)
	local by = h - P.S(58) - P.S(T.HomeBar)
	self.Shutter:SetPos((w - self.Shutter:GetWide()) / 2, by - self.Shutter:GetTall() / 2)
	self.Gallery:SetPos(P.S(28), by - self.Gallery:GetTall() / 2)
	self.Flip:SetPos(w - P.S(28) - self.Flip:GetWide(), by - self.Flip:GetTall() / 2)

	 
	C.viewW = math.Clamp(math.floor(VIEW_H * w / math.max(h, 1)), 64, VIEW_W)
end

 
function VF:OnMouseWheeled(delta)
	if C.mode == "front" then return end
	C.zoom = math.Clamp((C.zoom or 1) + delta * 0.25, 1, 4)
	return true
end

function VF:Paint(w, h)
	local _, mat = P.ScreenRT("camview", VIEW_W, VIEW_H)
	local u1 = (C.viewW or VIEW_W) / VIEW_W

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, u1, 1)

	 
	Draw.GradientBox(0, 0, w, P.S(90), { angle = 90, { col = MRP.Alpha(MRP.Color.Black, 150), pos = 0 }, { col = MRP.Alpha(MRP.Color.Black, 0), pos = 1 } })
	Draw.GradientBox(0, h - P.S(150), w, P.S(150), { angle = 90, { col = MRP.Alpha(MRP.Color.Black, 0), pos = 0 }, { col = MRP.Alpha(MRP.Color.Black, 170), pos = 1 } })

	local top = P.S(T.StatusBar) + P.S(12)
	Draw.TextShadow(C.mode == "front" and "Selfie" or "Photo", P.F("title"), w / 2, top, T.OnWall, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	if C.mode ~= "front" and (C.zoom or 1) > 1 then
		Draw.TextShadow((("%.1fx"):format(C.zoom):gsub("%.", ",")), P.F("caption"), w / 2, top + P.S(24), P.Accent().col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	 
	if P.OS and P.OS.state == "peek" then
		Draw.TextShadow("Clic gauche : photo. Clic droit : reprendre.", P.F("caption"), w / 2, h - P.S(112) - P.S(T.HomeBar), T.OnWallSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		Draw.TextShadow("Clic droit : viser librement", P.F("caption"), w / 2, h - P.S(112) - P.S(T.HomeBar), T.OnWallSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function VF:PaintOver(w, h)
	 
	local k = C.flash and (RealTime() - C.flash) / 0.35 or 1
	if k < 1 then Draw.Box(0, 0, w, h, MRP.Alpha(T.OnWall, 230 * (1 - k))) end
end

vgui.Register("MRPPhoneViewfinder", VF, "Panel")

 
 
 

local function viewer(page, A, name, onGone)
	local img = page:Add("MRPPanel")
	img:SetTall(P.S(420))
	img.Paint = function(_, w, h)
		local mat = P.PhotoMaterial(name)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		if not mat then return end

		 
		local ratio = SHOT_W / SHOT_H
		local dh = h
		local dw = dh * ratio
		if dw > w then dw = w dh = w / ratio end
		Draw.Image(mat, (w - dw) / 2, (h - dh) / 2, dw, dh, color_white)
	end

	local g = page:Group()
	local stamp = tonumber(string.match(name, "^(%d+)_"))
	g:Row({ icon = "clock", accent = "graphite", title = "Prise", value = stamp and os.date("%d/%m %H:%M", stamp) or "" })

	local isWall = cookie.GetString("mrp_phone_photowall", "") == name
	local rowWall
	rowWall = g:Row({
		icon = "image", accent = "lilas",
		title = isWall and "Fond d'écran actuel" or "Utiliser en fond d'écran",
		locked = not P.VIP,
		onClick = function()
			if cookie.GetString("mrp_phone_photowall", "") == name then
				cookie.Delete("mrp_phone_photowall")
				rowWall:SetTitle("Utiliser en fond d'écran")
				P.OS.Toast("Fond d'écran retiré.", "info")
			else
				cookie.Set("mrp_phone_photowall", name)
				rowWall:SetTitle("Fond d'écran actuel")
				P.OS.Toast("Fond d'écran changé.", "success")
			end
		end,
	})

	g:Row({ icon = "trash", danger = true, title = "Supprimer", onClick = function()
		P.DeletePhoto(name)
		if C.last == name then C.last = P.Photos()[1] end
		P.OS.Toast("Photo supprimée.", "info")
		if onGone then onGone() end
		A:Pop()
	end })
end

 
local GRID = {}

function GRID:Init()
	self:SetCursor("hand")
	self.files = {}
end

function GRID:SetFiles(files)
	self.files = files
	self:InvalidateLayout(true)
end

function GRID:PerformLayout(w)
	local gap = P.S(4)
	local cell = (w - gap * 2) / 3
	local rows = math.ceil(#self.files / 3)
	local want = rows * (cell * 16 / 9) + math.max(0, rows - 1) * gap
	if math.abs(self:GetTall() - want) > 0.5 then self:SetTall(want) end
	self.cell, self.gap = cell, gap
end

function GRID:At(mx, my)
	if not self.cell then return end
	local ch = self.cell * 16 / 9
	local col = math.floor(mx / (self.cell + self.gap))
	local row = math.floor(my / (ch + self.gap))
	local i = row * 3 + col + 1
	return (col >= 0 and col < 3) and self.files[i] or nil
end

function GRID:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end
	local name = self:At(self:CursorPos())
	if name and self.OnPick then MRP.Play("Click") self:OnPick(name) end
end

function GRID:Paint(w)
	if not self.cell then return end
	local ch = self.cell * 16 / 9
	local mx, my = self:CursorPos()
	local hovered = self:IsHovered() and self:At(mx, my)

	for i, name in ipairs(self.files) do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		local x, y = col * (self.cell + self.gap), row * (ch + self.gap)
		local mat = P.PhotoMaterial(name)

		if mat then
			Draw.Image(mat, x, y, self.cell, ch, color_white)
		else
			Draw.Box(x, y, self.cell, ch, MRP.Color.Surface)
		end

		if hovered == name then Draw.Box(x, y, self.cell, ch, MRP.Alpha(T.OnWall, 40)) end
	end
end

vgui.Register("MRPPhonePhotoGrid", GRID, "Panel")

local function gallery(page, A)
	local files = P.Photos()

	if #files == 0 then
		return page:Add("MRPPhoneState"):Setup("empty", "Aucune photo pour l'instant.", "camera")
	end

	local grid = page:Add("MRPPhonePhotoGrid")
	grid:SetFiles(files)
	grid.OnPick = function(_, name)
		A:Push("Photo", function(pg) viewer(pg, A, name, function() if IsValid(grid) then grid:SetFiles(P.Photos()) end end) end)
	end

	local note = page:Add("MRPPanel")
	note:SetTall(P.S(44))
	note.Paint = function(_, w)
		local text = ("%d photo(s) sur ce téléphone, %d au plus : les plus anciennes partent."):format(#grid.files, MAX_PHOTOS)
		for i, l in ipairs(MRP.WrapText(text, P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

 
 
 

function app.build(page, A)
	C.last = C.last or P.Photos()[1]

	if IsValid(page.Scroll) then page.Scroll:SetVisible(false) end

	local vf = vgui.Create("MRPPhoneViewfinder", page)
	vf:Dock(FILL)
	vf.OnGallery = function() A:Push("Photos", gallery) end
end

