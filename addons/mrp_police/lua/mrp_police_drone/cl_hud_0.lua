-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/cl_hud.lua



























MRP_Drone = MRP_Drone or {}

local S = function(n) return MRP.S(n) end      
local SH = function(n) return MRP.SH(n) end    
local floor, clamp, max, min = math.floor, math.Clamp, math.max, math.min
local SetDrawColor, DrawRect = surface.SetDrawColor, surface.DrawRect

local NOISE = CreateMaterial("mrp_police_drone_noise", "UnlitGeneric", {
	["$basetexture"] = "effects/tvscreen_noise001a",
	["$translucent"] = 1,
	["$vertexalpha"] = 1,
	["$vertexcolor"] = 1,
})









local function sticker() return MRP.Sticker and MRP.Sticker.Key and MRP.Sticker end

local DIRS = { [0] = "N", [45] = "NE", [90] = "E", [135] = "SE", [180] = "S", [225] = "SO", [270] = "O", [315] = "NO" }

 
 
 

 
 
 
local function drawNoise(alpha)
	if alpha <= 0 then return end

	local u, v = math.Rand(0, 1), math.Rand(0, 1)
	local sw, sh = ScrW(), ScrH()

	surface.SetMaterial(NOISE)
	SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRectUV(0, 0, sw, sh, u, v, u + sw / 256, v + sh / 256)
end

 
 
 
local function drawTears(amount)
	if amount <= 0.02 then return end

	local sw, sh = ScrW(), ScrH()
	local n = floor(amount * 6)
	local col = MRP.Color.OverlayText

	for _ = 1, n do
		if math.random() < amount then
			local y = math.random(0, sh)
			local h = math.random(S(2), S(14))

			SetDrawColor(col.r, col.g, col.b, 18 + amount * 50)
			DrawRect(0, y, sw, h)
		end
	end
end

local function drawScanlines()
	local sw, sh = ScrW(), ScrH()
	local gap = max(2, floor(S(MRP.Feed.ScanlineGap)))
	local ink = MRP.Color.Cinema

	SetDrawColor(ink.r, ink.g, ink.b, MRP.Feed.ScanlineAlpha)

	for y = 0, sh, gap do
		DrawRect(0, y, sw, 1)
	end
end

 
 
local vignette, vignetteSerial

local function vignetteGrads()
	if vignette and vignetteSerial == MRP.ThemeSerial then return vignette end

	local ink = MRP.Color.Cinema
	local dark = Color(ink.r, ink.g, ink.b, MRP.Feed.VignetteAlpha)
	local clear = Color(ink.r, ink.g, ink.b, 0)

	vignette = { { col = dark, pos = 0 }, { col = clear, pos = 1 } }
	vignetteSerial = MRP.ThemeSerial

	return vignette
end

local function drawVignette()
	local sw, sh = ScrW(), ScrH()
	local grad = vignetteGrads()
	local vh = sh * MRP.Feed.VignetteSize
	local vw = sw * MRP.Feed.VignetteSize * 0.7

	MRP.Draw.GradientBox(0, 0, sw, vh, grad, 90)
	MRP.Draw.GradientBox(0, sh - vh, sw, vh, grad, 270)
	MRP.Draw.GradientBox(0, 0, vw, sh, grad, 0)
	MRP.Draw.GradientBox(sw - vw, 0, vw, sh, grad, 180)
end

local function drawBrackets(col)
	local sw, sh = ScrW(), ScrH()
	local inset = S(MRP.Feed.BracketInset)
	local len = S(MRP.Feed.Bracket)
	local t = max(1, floor(S(MRP.Stroke.Thin)))

	SetDrawColor(col.r, col.g, col.b, col.a)

	 
	DrawRect(inset, inset, len, t)
	DrawRect(inset, inset, t, len)
	DrawRect(sw - inset - len, inset, len, t)
	DrawRect(sw - inset - t, inset, t, len)
	DrawRect(inset, sh - inset - t, len, t)
	DrawRect(inset, sh - inset - len, t, len)
	DrawRect(sw - inset - len, sh - inset - t, len, t)
	DrawRect(sw - inset - t, sh - inset - len, t, len)
end

 
 
local function label(text, x, y, col, ax, ay)
	return MRP.Draw.TextShadow(MRP.Upper(text), MRP.Font.HudMicro, x, y, col, ax, ay)
end

 
 
 
local function gauge(x, y, w, h, frac, col)
	local St = sticker()

	if St then
		local sh = max(h * 2, SH(8))
		return St.Bar(x, y + (h - sh) / 2, w, sh, frac, col)
	end

	local r = h / 2

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayTrack)

	local fw = floor(w * clamp(frac, 0, 1))

	if fw > 0 then
		MRP.Draw.RoundedBox(x, y, max(fw, 2), h, min(r, max(fw, 2) / 2), col)
	end
end

 
local function toneColor(frac)
	if frac <= 0.15 then return MRP.Color.Danger end
	if frac <= 0.35 then return MRP.Color.Warning end
	return MRP.Color.OverlayText
end

 
 
 

local keyCache, keyCacheAt = {}, 0

local function keyFor(bind)
	 
	 
	if RealTime() - keyCacheAt > 2 then
		keyCache = {}
		keyCacheAt = RealTime()
	end

	local k = keyCache[bind]

	if k == nil then
		k = MRP.Keys.Bind(bind)
		keyCache[bind] = k
	end

	return k or nil
end

 
 
local function keycap(key, text, x, y, measure)
	local pad = SH(MRP.Space.XS)
	local capH = SH(19)

	surface.SetFont(MRP.Font.HudMicro)
	local kw = surface.GetTextSize(MRP.Upper(key))
	surface.SetFont(MRP.Font.HudText)
	local tw = surface.GetTextSize(text)

	local St = sticker()

	if St then
		local kname = MRP.Upper(key)
		local capW2 = MRP.TextWidth(kname, MRP.Font.HudStrong) + SH(6) * 2

		if measure then return capW2 + pad + tw end

		St.Key(kname, x, y + capH / 2, false)
		St.Text(text, MRP.Font.HudText, x + capW2 + pad, y + capH / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return capW2 + pad + tw
	end

	local capW = max(capH, kw + pad * 2)
	local total = capW + pad + tw

	if measure then return total end

	MRP.Draw.RoundedBox(x, y, capW, capH, SH(MRP.Radius.XS), MRP.Color.OverlayRaise)
	MRP.Draw.Outline(x, y, capW, capH, SH(MRP.Radius.XS), SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(MRP.Upper(key), MRP.Font.HudMicro, x + capW / 2, y + capH / 2, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.TextShadow(text, MRP.Font.HudText, x + capW + pad, y + capH / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return total
end

local function hintRow(list, cx, y)
	local gap = SH(MRP.Space.MD)
	local items, total = {}, 0

	for _, h in ipairs(list) do
		local key = keyFor(h[1])

		if key then
			local w = keycap(key, h[2], 0, 0, true)
			items[#items + 1] = { key, h[2], w }
			total = total + w + (#items > 1 and gap or 0)
		end
	end

	local x = cx - total / 2

	for _, it in ipairs(items) do
		keycap(it[1], it[2], x, y)
		x = x + it[3] + gap
	end
end

 
 
 

local FEED_HINTS = {
	{ "+forward", "Avancer" },
	{ "+back", "Reculer" },
	{ "+jump", "Sauter" },
	{ "+speed", "Pousser" },
	{ "+attack", "Signaler" },
	{ "+attack2", "Zoom" },
	{ "+reload", "Vision nocturne" },
	{ "+use", "Quitter" },
}

local function drawHeader(drone, x, y)
	 
	local on = (RealTime() % MRP.Feed.RecBlink) < MRP.Feed.RecBlink * 0.6
	local dot = SH(9)

	if on then
		MRP.Draw.RoundedBox(x, y + SH(2), dot, dot, dot / 2, MRP.Color.Danger)
	end

	local lx = x + dot + SH(MRP.Space.XS)
	label("REC", lx, y, MRP.Color.OverlayText)

	local id = ("Unité drone D-%02d"):format(drone:EntIndex() % 100)
	label(id, lx + MRP.TextWidth("REC", MRP.Font.HudMicro) + SH(MRP.Space.SM), y, MRP.Color.OverlaySoft)

	local clock = (MRP.Time and MRP.Time.Clock and MRP.Time.Hours) and MRP.Time.Clock(MRP.Time.Hours(), true) or os.date("%H:%M:%S")
	MRP.Draw.TextShadow(clock, MRP.Font.HudStrong, x, y + SH(19), MRP.Color.OverlayText)
	MRP.Draw.TextShadow(os.date("%d/%m/%Y"), MRP.Font.HudText, x, y + SH(37), MRP.Color.OverlayMuted)
end

local function drawCompass(yaw, cx, y)
	local w = SH(415)
	local pxPerDeg = w / 120
	local bearing = (90 - yaw) % 360
	local col = MRP.Color.OverlayText
	local soft = MRP.Color.OverlaySoft

	 
	local first = math.ceil((bearing - 60) / 15) * 15

	for deg = first, bearing + 60, 15 do
		local diff = deg - bearing
		local x = cx + diff * pxPerDeg
		local a = 1 - math.abs(diff) / 60
		local norm = deg % 360
		local name = DIRS[norm]

		SetDrawColor(soft.r, soft.g, soft.b, 220 * a)
		DrawRect(floor(x), y, 1, name and SH(9) or SH(5))

		if name then
			local c = norm == 0 and MRP.Brand.Peach or col
			draw.SimpleText(name, MRP.Font.HudStrong, x, y + SH(12), ColorAlpha(c, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end

	 
	local m = SH(4.5)
	local accent = MRP.Brand.Peach
	SetDrawColor(accent.r, accent.g, accent.b, 255)
	DrawRect(cx - 1, y - m, 2, SH(15) + m)

	MRP.Draw.TextShadow(("%03d°"):format(floor(bearing + 0.5) % 360), MRP.Font.HudStrong, cx, y + SH(30), col, TEXT_ALIGN_CENTER)
end

local function drawSignal(drone, rx, y)
	local sig = drone:GetSignal()
	local bars = 5
	local bw, gap = SH(5), SH(3)
	local lit = (sig <= MRP_Drone.SignalLost) and 0 or math.ceil(sig * bars)
	local tone = toneColor(sig)
	local x0 = rx - bars * (bw + gap) + gap

	for i = 1, bars do
		local h = SH(4.5) + (i - 1) * SH(3)
		local x = x0 + (i - 1) * (bw + gap)
		local c = i <= lit and tone or MRP.Color.OverlayTrack

		MRP.Draw.RoundedBox(x, y + SH(16) - h, bw, h, min(SH(MRP.Radius.XS), bw / 2), c)
	end

	label("Signal", x0 - SH(MRP.Space.XS), y, MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
	MRP.Draw.TextShadow(("%d %%"):format(floor(sig * 100 + 0.5)), MRP.Font.HudStrong, rx, y + SH(21), MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)

	local lat = drone:GetLatency()

	if sig > MRP_Drone.SignalLost then
		MRP.Draw.TextShadow(("latence %d ms"):format(floor(lat * 1000)), MRP.Font.HudText, rx, y + SH(37), MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	end
end

 
 
 
 
local function drawJam(drone, rx, y)
	local jam = drone:GetJam()
	if jam <= 0 then return 0 end

	local w = SH(133)

	label("Interférences", rx - w, y, MRP.Color.Danger)
	MRP.Draw.TextShadow(("%d %%"):format(floor(jam * 100 + 0.5)), MRP.Font.HudText, rx, y, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
	gauge(rx - w, y + SH(16), w, SH(6), jam, MRP.Color.Danger)

	return SH(30)
end

local function drawBattery(drone, rx, y)
	local w = SH(133)
	local bat = drone:GetBattery()

	label("Batterie", rx - w, y, MRP.Color.OverlaySoft)
	MRP.Draw.TextShadow(("%d %%"):format(floor(bat * 100 + 0.5)), MRP.Font.HudText, rx, y, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
	gauge(rx - w, y + SH(16), w, SH(6), bat, toneColor(bat))

	local hp = drone:GetDroneHealth() / max(1, MRP_Drone.MaxHealth())

	label("Intégrité", rx - w, y + SH(30), MRP.Color.OverlaySoft)
	MRP.Draw.TextShadow(("%d %%"):format(floor(clamp(hp, 0, 1) * 100 + 0.5)), MRP.Font.HudText, rx, y + SH(30), MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
	gauge(rx - w, y + SH(46), w, SH(6), hp, toneColor(hp))
end

local function drawTelemetry(drone, x, y)
	local ply = LocalPlayer()
	local kmh = drone:GetVelocity():Length2D() * MRP_Drone.UnitToMeter * 3.6
	local dist = ply:EyePos():Distance(drone:GetPos()) * MRP_Drone.UnitToMeter
	local pitch = -MRP_Drone.CamAngles(ply:EyeAngles()).p

	local rows = {
		{ "Vitesse", ("%4.1f km/h"):format(kmh) },
		{ "Opérateur", ("%4d m"):format(floor(dist + 0.5)) },
		{ "Tourelle", ("%+3d°"):format(floor(pitch + 0.5)) },
	}

	local step = SH(18)

	for i, r in ipairs(rows) do
		local ry = y + (i - 1) * step
		label(r[1], x, ry + SH(2), MRP.Color.OverlayMuted)
		MRP.Draw.TextShadow(r[2], MRP.Font.HudStrong, x + SH(87), ry, MRP.Color.OverlayText)
	end
end

local function drawModes(rx, y)
	local View = MRP_Drone.View
	local zoom = ({ "×1", "×1,7", "×3" })[View.Zoom] or "×1"

	label(View.Night and "Vision nocturne" or "Vision jour", rx, y, View.Night and MRP.Color.Success or MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
	label("Zoom " .. zoom, rx, y + SH(18), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
end

 
 
 
 
local function drawReticle(drone, cx, cy)
	local ply = LocalPlayer()
	local origin = MRP_Drone.CamPos(drone)
	local dir = MRP_Drone.CamAngles(ply:EyeAngles()):Forward()

	local tr = util.TraceLine({
		start = origin,
		endpos = origin + dir * MRP_Drone.MarkRange(),
		filter = { drone, ply },
		mask = MASK_SHOT,
	})

	local onJammer = IsValid(tr.Entity) and tr.Entity:GetClass() == MRP_Drone.JammerClass
	local onTarget = onJammer or (IsValid(tr.Entity) and tr.Entity:IsPlayer())
	local col = onJammer and MRP.Color.Danger or onTarget and MRP.Brand.Peach or MRP.Color.OverlayText
	local r = S(MRP.Feed.Reticle) * (onTarget and 0.8 or 1)
	local gap = S(5)
	local t = max(1, floor(S(MRP.Stroke.Thin)))

	SetDrawColor(col.r, col.g, col.b, 230)
	DrawRect(cx - r, cy - t / 2, r - gap, t)
	DrawRect(cx + gap, cy - t / 2, r - gap, t)
	DrawRect(cx - t / 2, cy - r, t, r - gap)
	DrawRect(cx - t / 2, cy + gap, t, r - gap)

	if onTarget then
		MRP.Draw.Arc(cx, cy, r * 1.9, t, 0, 360, ColorAlpha(col, 200))
		label(onJammer and "Brouilleur" or "Individu", cx, cy + r * 2.2, col, TEXT_ALIGN_CENTER)
	end

	if tr.Hit and not tr.HitSky then
		local m = tr.HitPos:Distance(origin) * MRP_Drone.UnitToMeter
		MRP.Draw.TextShadow(("%.1f m"):format(m), MRP.Font.HudText, cx + r + S(10), cy + S(8), MRP.Color.OverlaySoft)
	end
end

 
 
local K_BANNER = "drone.banner"
local bannerWas

local function stickerBanner(St, title, sub, col, cx, cy)
	if title ~= bannerWas then St.Mark(K_BANNER) bannerWas = title end

	local d = SH(34)
	local up = MRP.Upper(title)
	local tw = MRP.TextWidth(up, MRP.Font.HudTitle)
	local gap = SH(10)
	local x = cx - (d + gap + tw) / 2
	local ty = cy - (sub and SH(12) or 0)

	local age = St.Since(K_BANNER)
	local pushed = St.Push(cx, ty, 1 + 0.25 * St.Bounce(age, 0.35),
		age < 0.45 and 8 * math.sin(age * 32) * (1 - age / 0.45) or 0)

	St.Icon("warning", x + d / 2, ty, d, col)
	St.Text(up, MRP.Font.HudTitle, x + d + gap, ty, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	St.Pop(pushed)

	if sub then
		St.Text(sub, MRP.Font.HudText, cx, ty + d / 2 + SH(8), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
	end
end

local function drawBanner(title, sub, col, cx, cy)
	local St = sticker()
	if St then return stickerBanner(St, title, sub, col, cx, cy) end

	local w = SH(340)
	local h = sub and SH(68) or SH(46)
	local x, y = cx - w / 2, cy - h / 2
	local r = SH(MRP.Radius.MD)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, SH(MRP.Stroke.Hair), ColorAlpha(col, 120))

	MRP.Draw.TextShadow(MRP.Upper(title), MRP.Font.HudTitle, cx, y + SH(MRP.Space.SM), col, TEXT_ALIGN_CENTER)

	if sub then
		MRP.Draw.Text(sub, MRP.Font.HudText, cx, y + SH(41), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local function drawFeed(drone)
	local sw, sh = ScrW(), ScrH()
	local cx, cy = sw / 2, sh / 2
	local sig = drone:GetSignal()
	local state = drone:GetState()
	local lost = state == MRP_Drone.STATE_LOST
	local empty = state == MRP_Drone.STATE_EMPTY
	local feed = MRP.Feed

	local jam = drone:GetJam()

	 
	 
	 
	local loss = lost and 1 or (1 - clamp((sig - MRP_Drone.SignalLost) / (1 - MRP_Drone.SignalLost), 0, 1)) ^ 2
	loss = max(loss, jam * 0.75)
	local since = RealTime() - MRP_Drone.View.EnterAt
	local boot = since < feed.Transition and (1 - since / feed.Transition) or 0

	drawNoise(Lerp(max(loss, boot), feed.NoiseMin, feed.NoiseMax))
	drawTears(max((sig < MRP_Drone.SignalWeak or jam > 0) and loss or 0, boot))
	drawScanlines()
	drawVignette()

	if empty then
		SetDrawColor(MRP.Color.Cinema.r, MRP.Color.Cinema.g, MRP.Color.Cinema.b, 235)
		DrawRect(0, 0, sw, sh)
	end

	drawBrackets(ColorAlpha(MRP.Color.OverlayText, 150))

	local inset = S(feed.BracketInset) + SH(MRP.Space.MD)

	drawHeader(drone, inset, inset)
	drawCompass(MRP_Drone.CamAngles(LocalPlayer():EyeAngles()).y, cx, inset)
	drawSignal(drone, sw - inset, inset)
	drawBattery(drone, sw - inset, inset + SH(68))
	drawJam(drone, sw - inset, inset + SH(68) + SH(62))
	drawTelemetry(drone, inset, sh - inset - SH(18) * 3 - SH(30))
	drawModes(sw - inset, sh - inset - SH(18) * 2 - SH(30))

	if not lost and not empty then
		drawReticle(drone, cx, cy)
	end

	hintRow(FEED_HINTS, cx, sh - inset - SH(19))

	 
	if not empty and not lost then bannerWas = nil end

	if empty then
		drawBanner("Batterie épuisée", "Le drone s'est arrêté. Allez le récupérer à pied.", MRP.Color.Warning, cx, cy)
	elseif lost then
		local left = math.ceil(max(0, MRP_Drone.LostTimeout() - (CurTime() - drone:GetLostSince())))

		if jam >= 0.5 then
			drawBanner("Liaison brouillée", ("Un brouilleur émet à proximité. Coupure dans %d s."):format(left), MRP.Color.Danger, cx, cy)
		else
			drawBanner("Signal perdu", ("Rapprochez-vous ou attendez. Coupure dans %d s."):format(left), MRP.Color.Danger, cx, cy)
		end
	elseif jam > 0 then
		if (RealTime() % 0.8) < 0.55 then
			label("Brouillage détecté", cx, cy - SH(89), MRP.Color.Danger, TEXT_ALIGN_CENTER)
		end
	elseif sig < MRP_Drone.SignalWeak then
		if (RealTime() % 1) < 0.7 then
			label("Signal faible", cx, cy - SH(89), MRP.Color.Warning, TEXT_ALIGN_CENTER)
		end
	elseif drone:GetBattery() < 0.15 then
		label("Batterie faible", cx, cy - SH(89), MRP.Color.Warning, TEXT_ALIGN_CENTER)
	end

	if boot > 0 then
		label("Connexion au drone…", cx, cy + SH(59), ColorAlpha(MRP.Color.OverlayText, 255 * boot), TEXT_ALIGN_CENTER)
	end
end

hook.Add("HUDPaint", "mrp_police_drone.feed", function()
	local View = MRP_Drone.View
	if not View then return end

	local drone = View.Drone

	if drone and IsValid(drone) then
		if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(drawFeed, drone) else drawFeed(drone) end
		return
	end

	 
	 
	local since = RealTime() - (View.ExitAt or 0)

	if since < MRP.Feed.Transition then
		drawNoise(MRP.Feed.NoiseMax * (1 - since / MRP.Feed.Transition))
	end
end)

 
 
 

local STOW_REACH = 96

local satchelCard = {}

local function stickerSatchel(St, x, y, w, status, frac)
	local d = satchelCard
	d.icon, d.tone = "camera", MRP.Color.Info or MRP.Brand.Coral
	d.title, d.sub = status, ("Drone d'intervention - batterie %d %%"):format(floor(frac * 100 + 0.5))
	d.frac, d.fracCol = frac, toneColor(frac)

	return St.Card("mrp_police_drone.satchel", x, y, w, d)
end

local function paintSatchel(wep)
	local ply = LocalPlayer()
	if not IsValid(ply) or MRP_Drone.GetPiloted(ply) then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local sw, sh = ScrW(), ScrH()
	local w, h = SH(326), SH(87)
	local x, y = sw / 2 - w / 2, sh - h - SH(111)
	local pad = SH(MRP.Space.SM)
	local r = SH(MRP.Radius.LG)

	local St = sticker()

	if not (St and St.Card) then
		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
		MRP.Draw.Outline(x, y, w, h, r, SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
		MRP.Draw.Text(MRP.Upper("Drone d'intervention"), MRP.Font.HudMicro, x + pad, y + pad, MRP.Brand.Peach)
	end

	local drone = MRP_Drone.GetDeployed(ply)
	local status, frac, hints

	if drone then
		local dist = ply:GetPos():Distance(drone:GetPos())
		local sig = drone:GetSignal()

		status = ("Déployé à %d m, signal %d %%"):format(floor(dist * MRP_Drone.UnitToMeter + 0.5), floor(sig * 100 + 0.5))
		frac = drone:GetBattery()
		hints = { { "+attack", "Reprendre le flux" } }

		if dist <= STOW_REACH then
			hints[2] = { "+attack2", "Ramasser" }
		end
	else
		local cd = ply:GetNW2Float(MRP_Drone.NW_COOLDOWN, 0) - CurTime()
		frac = ply:GetNW2Float(MRP_Drone.NW_BATTERY, 1)

		if cd > 0 then
			status = ("Remplacement dans %s"):format(MRP.FormatDuration(math.ceil(cd)))
			hints = {}
		else
			status = frac < 1 and "Rangé, en charge" or "Rangé, prêt"
			hints = { { "+attack", "Lancer" } }
		end
	end

	if St and St.Card then
		 
		 
		local ch = stickerSatchel(St, x, y, w, status, frac)
		hintRow(hints, sw / 2, y + ch + SH(MRP.Space.SM))
		return
	end

	MRP.Draw.Text(status, MRP.Font.HudTitle, x + pad, y + pad + SH(16), MRP.Color.OverlayText)
	MRP.Draw.Text(("%d %%"):format(floor(frac * 100 + 0.5)), MRP.Font.HudText, x + w - pad, y + pad + SH(19), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
	gauge(x + pad, y + pad + SH(40), w - pad * 2, SH(4.5), frac, toneColor(frac))

	hintRow(hints, sw / 2, y + h + SH(MRP.Space.XS))
end

function MRP_Drone.DrawSatchel(wep)
	if MRP.Draw and MRP.Draw.Screen then return MRP.Draw.Screen(paintSatchel, wep) end
	return paintSatchel(wep)
end

