-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/cl_feed.lua




















local C = MRP_CCTV
local NET = C.Net
local S = MRP.Screen

 
 
 

local feeds = {}       
local slots = 0
local MAX_FEEDS = 6    

C.Rendering = false

local function feedKey(pos)
	return math.floor(pos.x) .. ":" .. math.floor(pos.y) .. ":" .. math.floor(pos.z)
end

local function newFeed()
	 
	 
	if slots >= MAX_FEEDS then
		local oldKey, oldest
		for key, f in pairs(feeds) do
			if not oldest or f.wanted < oldest.wanted then oldKey, oldest = key, f end
		end

		feeds[oldKey] = nil
		oldest.ready = false
		return oldest
	end

	slots = slots + 1

	 
	 
	 
	local name = ("mrp_cctv_feed_%dx%d_%d"):format(C.FeedW, C.FeedH, slots)
	local rt = GetRenderTargetEx(name, C.FeedW, C.FeedH, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   

	local mat = CreateMaterial(name, "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$model"] = 1,
	})

	return { rt = rt, mat = mat, wanted = 0, nextAt = 0, ready = false }
end

 
 
 
function C.WantFeed(pos, ang)
	local key = feedKey(pos)
	local f = feeds[key]

	if not f then
		f = newFeed()
		feeds[key] = f
	end

	f.pos, f.ang = pos, ang
	f.wanted = RealTime()

	return f.ready and f.mat or nil
end

 
hook.Add("ShouldDrawLocalPlayer", "mrp_cctv.feed", function()
	if C.Rendering then return true end
end)

local view = { x = 0, y = 0, w = C.FeedW, h = C.FeedH, fov = C.FOV, znear = 3,
	drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false }

hook.Add("PostRender", "mrp_cctv.feed", function()
	if C.Rendering then return end

	local now = RealTime()
	local pick

	 
	for _, f in pairs(feeds) do
		if now - f.wanted < 0.3 and f.nextAt <= now and (not pick or f.nextAt < pick.nextAt) then pick = f end
	end

	if not pick then return end

	 
	 
	if MRP.SecondViewFree and not MRP.SecondViewFree() then return end

	pick.nextAt = now + 1 / C.FPS()

	view.origin, view.angles = pick.pos, pick.ang

	C.Rendering = true
	render.PushRenderTarget(pick.rt)
		render.Clear(0, 0, 0, 255, true, true)
		local ok, err = pcall(render.RenderView, view)
	render.PopRenderTarget()
	C.Rendering = false
	if MRP.SecondViewTake then MRP.SecondViewTake() end

	if ok then
		pick.ready = true
	else
		ErrorNoHalt("[mrp_cctv] rendu : " .. tostring(err) .. "\n")
	end
end)

 
 
 

local NOISE = CreateMaterial("mrp_cctv_noise", "UnlitGeneric", {
	["$basetexture"] = "effects/tvscreen_noise001a",
	["$translucent"] = 1,
	["$vertexalpha"] = 1,
	["$vertexcolor"] = 1,
})

local function noise(W, H, alpha)
	local K = S.K()
	local u, v = math.Rand(0, 1), math.Rand(0, 1)

	surface.SetMaterial(NOISE)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRectUV(0, 0, W * K, H * K, u, v, u + W / 128, v + H / 128)
end

local function scanlines(W, H)
	local ink = MRP.Color.Cinema
	local col = Color(ink.r, ink.g, ink.b, MRP.Feed.ScanlineAlpha)
	local gap = MRP.Feed.ScanlineGap

	for y = 0, H, gap do S.Rect(0, y, W, 1, 0, col) end
end

local function clock()
	local T = MRP.Time
	if T and T.Clock and T.Hours then return T.Clock(T.Hours(), true) end

	return os.date("%H:%M:%S")
end

local function osd(ent, W, H)
	local pad = MRP.Device.CompactPad
	local text, soft = MRP.Color.OverlayText, MRP.Color.OverlaySoft

	 
	if (RealTime() % MRP.Feed.RecBlink) < MRP.Feed.RecBlink * 0.6 then
		S.Circle(pad + 5, pad + 8, 5, MRP.Color.Danger)
	end
	S.Text("REC", MRP.Font.Micro, pad + 15, pad + 8, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(clock(), MRP.Font.Micro, W - pad, pad + 8, text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	S.Text(S.Fit(ent:GetFeedLabel(), MRP.Font.SmallStrong, W * 0.6), MRP.Font.SmallStrong, pad, H - pad - 12, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(("CAM %d / %d"):format(ent:GetIndex(), ent:GetCount()), MRP.Font.Micro, pad, H - pad - 30, soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function centered(W, H, title, sub)
	S.Text(title, MRP.Font.H3, W / 2, H / 2 - 10, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if sub then
		S.Text(sub, MRP.Font.Small, W / 2, H / 2 + 18, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 
 
 
 
function C.DrawFeedCanvas(x, y, w, h, feed)
	local K = S.K()
	local text, soft = MRP.Color.OverlayText, MRP.Color.OverlaySoft

	local function snow(alpha)
		local u, v = math.Rand(0, 1), math.Rand(0, 1)
		surface.SetMaterial(NOISE)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.DrawTexturedRectUV(x * K, y * K, w * K, h * K, u, v, u + w / 128, v + h / 128)
	end

	local function title(a, b)
		S.Text(a, MRP.Font.H3, x + w / 2, y + h / 2 - 10, text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if b then S.Text(S.Fit(b, MRP.Font.Small, w - 16), MRP.Font.Small, x + w / 2, y + h / 2 + 18, soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end

	S.Rect(x, y, w, h, 0, MRP.Color.Cinema)

	if not feed or feed.state == C.FEED_NONE then
		title("Aucune caméra")
		return
	end

	if feed.state == C.FEED_JAMMED then
		snow(MRP.Feed.NoiseMax)
		title("Signal perdu", feed.label)
		return
	end

	if feed.state == C.FEED_BROKEN then
		snow(MRP.Feed.NoiseMax)
		title("Caméra détruite", feed.sub or feed.label)
		return
	end

	local mat = not C.Rendering and C.WantFeed(feed.pos, feed.ang)

	if mat then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x * K, y * K, w * K, h * K)
	end

	local ink = MRP.Color.Cinema
	local line = Color(ink.r, ink.g, ink.b, MRP.Feed.ScanlineAlpha)
	for ly = y, y + h - 1, MRP.Feed.ScanlineGap do S.Rect(x, ly, w, 1, 0, line) end

	snow(mat and MRP.Feed.NoiseMin or MRP.Feed.NoiseMax)

	local pad = MRP.Device.CompactPad
	if (RealTime() % MRP.Feed.RecBlink) < MRP.Feed.RecBlink * 0.6 then
		S.Circle(x + pad + 5, y + pad + 8, 5, MRP.Color.Danger)
	end
	S.Text("REC", MRP.Font.Micro, x + pad + 15, y + pad + 8, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(clock(), MRP.Font.Micro, x + w - pad, y + pad + 8, text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(feed.label or "", MRP.Font.SmallStrong, w * 0.7), MRP.Font.SmallStrong, x + pad, y + h - pad - 10, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 

local function send(action, ent, write)
	net.Start(NET.Act)
	MRP.Net.WriteString(action, 16)
	net.WriteEntity(ent)
	if write then write() end
	net.SendToServer()
end

function C.DrawMonitor(ent)
	local D = MRP.Device
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())

	if dist > D.DrawDist * D.DrawDist then return end

	local surf = C.MonitorSurface
	local o, ang, right, down, normal = S.Place(ent, surf)

	 
	if (eye - o):Dot(normal) <= 0 then return end

	local W = D.Compact
	local H = math.floor(W * surf.height / surf.width)
	local near = dist < D.FullDist * D.FullDist
	local live = dist < C.WatchNear * C.WatchNear
	local state = ent:GetFeedState()
	local mine = ent:Getowning_ent() == LocalPlayer()

	local cx, cy
	if near and mine and not C.Rendering then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	local tier = S.Resolution and S.Resolution(ent, o, right, surf.width, W) or 1

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		S.Rect(0, 0, W, H, 0, MRP.Color.Cinema)

		if state == C.FEED_NONE then
			centered(W, H, "Aucune caméra", mine and "Achetez-en une au F4, puis fixez-la au plafond." or nil)
		elseif state == C.FEED_JAMMED then
			noise(W, H, MRP.Feed.NoiseMax)
			centered(W, H, "Signal perdu", ent:GetFeedLabel())
		elseif state == C.FEED_BROKEN then
			 
			noise(W, H, MRP.Feed.NoiseMax)
			centered(W, H, "Caméra détruite", ent:GetFeedLabel())
			local pad = MRP.Device.CompactPad
			S.Text(("CAM %d / %d"):format(ent:GetIndex(), ent:GetCount()), MRP.Font.Micro, pad, H - pad - 12,
				MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		elseif not live or C.Rendering then
			 
			noise(W, H, MRP.Feed.NoiseMin * 3)
			osd(ent, W, H)
		else
			local mat = C.WantFeed(ent:GetFeedPos(), ent:GetFeedAng())

			if mat then
				local K = S.K()
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(0, 0, W * K, H * K)
			end

			scanlines(W, H)
			noise(W, H, mat and MRP.Feed.NoiseMin or MRP.Feed.NoiseMax)
			osd(ent, W, H)
		end

		 
		if near and mine and ent:GetCount() > 1 then
			local a = D.Arrow
			local y = H - D.CompactPad - a * 0.75

			if S.Arrow("prev", W - D.CompactPad - a * 2 - 6, y, a, a * 0.75, "left") then
				send("cycle", ent, function() net.WriteBool(false) end)
			end

			if S.Arrow("next", W - D.CompactPad - a, y, a, a * 0.75, "right") then
				send("cycle", ent, function() net.WriteBool(true) end)
			end
		end

		S.End()
	cam.End3D2D()
end

 
 
 
 
 
 
 

local function noise2D(w, h, alpha)
	local u, v = math.Rand(0, 1), math.Rand(0, 1)

	surface.SetMaterial(NOISE)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRectUV(0, 0, w, h, u, v, u + w / 256, v + h / 256)
end

 
 
function C.PaintFeed(w, h, feed, fonts)
	local Draw = MRP.Draw
	local text, soft = MRP.Color.OverlayText, MRP.Color.OverlaySoft

	Draw.Box(0, 0, w, h, MRP.Color.Cinema)

	if not feed or feed.state == C.FEED_NONE then
		Draw.Text("Aucune image", fonts.strong, w / 2, h / 2, soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	if feed.state == C.FEED_JAMMED or feed.state == C.FEED_BROKEN then
		noise2D(w, h, MRP.Feed.NoiseMax)
		local title = feed.state == C.FEED_BROKEN and "Caméra détruite" or "Signal perdu"
		Draw.TextShadow(title, fonts.big, w / 2, h / 2, text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		Draw.TextShadow(feed.label or "", fonts.small, w / 2, h / 2, soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	local mat = not C.Rendering and C.WantFeed(feed.pos, feed.ang)

	if mat then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, w, h)
	end

	local ink = MRP.Color.Cinema
	surface.SetDrawColor(ink.r, ink.g, ink.b, MRP.Feed.ScanlineAlpha)
	local gap = math.max(2, math.floor(MRP.S(MRP.Feed.ScanlineGap)))
	for y = 0, h, gap do surface.DrawRect(0, y, w, 1) end

	noise2D(w, h, mat and MRP.Feed.NoiseMin or MRP.Feed.NoiseMax)

	local pad = MRP.S(MRP.Space.SM)
	local dot = MRP.S(8)
	local sh = draw.GetFontHeight(fonts.small)

	if (RealTime() % MRP.Feed.RecBlink) < MRP.Feed.RecBlink * 0.6 then
		Draw.RoundedBox(pad, pad + (sh - dot) / 2, dot, dot, dot / 2, MRP.Color.Danger)
	end
	Draw.TextShadow("REC", fonts.small, pad + dot + MRP.S(4), pad, text)
	Draw.TextShadow(clock(), fonts.small, w - pad, pad, text, TEXT_ALIGN_RIGHT)

	Draw.TextShadow(feed.label or "", fonts.strong, pad, h - pad, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	if feed.count and feed.count > 0 then
		Draw.TextShadow(("CAM %d / %d"):format(feed.index or 1, feed.count), fonts.small, w - pad, h - pad, soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end
end

