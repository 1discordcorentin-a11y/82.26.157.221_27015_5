-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_drive.lua





















MRP_Permis = MRP_Permis or {}

local CFG = MRP_Permis.Config

local session = nil       
local flash = { text = "", at = 0 }
local cue = { text = "", at = 0 }    

 
 
 

net.Receive("mrp_permis.DriveState", function()
	local data = MRP.Net.ReadTable(8000)

	if not istable(data) then return end

	 
	 
	local text = isstring(data.cue) and data.cue or ""

	if text ~= "" and (not session or session.index ~= data.index) then
		cue = { text = text, at = CurTime() }
	end

	session = data
	session.target = Vector(data.px or 0, data.py or 0, data.pz or 0)
end)

net.Receive("mrp_permis.DriveStart", function()
	flash = { text = "L'examen commence.", at = CurTime() }
end)

net.Receive("mrp_permis.DriveFault", function()
	local text = MRP.Net.ReadString(120)

	flash = { text = text, at = CurTime(), bad = true }
end)

net.Receive("mrp_permis.DriveEnd", function()
	local passed = net.ReadBool()
	local faults = net.ReadUInt(8)
	local why = MRP.Net.ReadString(120)

	session = nil

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(passed and "Permis obtenu" or "Conduite ajournée")
	frame:SetSubtitle(("%d faute(s)"):format(faults))
	frame:SetResponsiveSize(0.3, 0.3, 420, 280, 560, 380)
	frame:Open()

	local state = vgui.Create("MRPEmptyState", frame.Body)
	state:Dock(FILL)
	state:SetIcon(passed and "success" or "error")
	state:SetTitle(passed and "Vous avez le permis" or "Examen interrompu")
	state:SetDescription(passed
		and "Votre carte est dans vos armes : clic droit pour la consulter."
		or (why ~= "" and why or "Repassez l'épreuve quand vous serez prêt."))
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local SEGMENTS = 48

 
local function disc(radius)
	local poly = {}

	for i = 0, SEGMENTS do
		local a = (i / SEGMENTS) * math.pi * 2

		poly[#poly + 1] = { x = math.cos(a) * radius, y = math.sin(a) * radius }
	end

	return poly
end

 
local function drawRing(radius, thickness, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)

	local step = (math.pi * 2) / SEGMENTS
	local inner = math.max(1, radius - thickness)

	for i = 0, SEGMENTS - 1 do
		local a1, a2 = i * step, (i + 1) * step
		local c1, s1 = math.cos(a1), math.sin(a1)
		local c2, s2 = math.cos(a2), math.sin(a2)

		surface.DrawPoly({
			{ x = c1 * inner, y = s1 * inner },
			{ x = c1 * radius, y = s1 * radius },
			{ x = c2 * radius, y = s2 * radius },
			{ x = c2 * inner, y = s2 * inner },
		})
	end
end

 
 
 
 
 
local function drawArch(radius, thickness, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)

	local steps = math.floor(SEGMENTS / 2)
	local step = math.pi / steps
	local inner = math.max(1, radius - thickness)

	for i = 0, steps - 1 do
		local a1, a2 = i * step, (i + 1) * step
		local c1, s1 = math.cos(a1), math.sin(a1)
		local c2, s2 = math.cos(a2), math.sin(a2)

		surface.DrawPoly({
			{ x = c1 * inner, y = -s1 * inner },
			{ x = c1 * radius, y = -s1 * radius },
			{ x = c2 * radius, y = -s2 * radius },
			{ x = c2 * inner, y = -s2 * inner },
		})
	end
end

 
 
 
 
 
local function drawArrow(radius, col)
	local len = radius * 0.78
	local wide = radius * 0.34
	local tail = -radius * 0.72
	local thick = wide * 0.44

	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)

	surface.DrawPoly({
		{ x = tail, y = -thick / 2 },
		{ x = len * 0.42, y = -thick / 2 },
		{ x = len * 0.42, y = thick / 2 },
		{ x = tail, y = thick / 2 },
	})

	surface.DrawPoly({
		{ x = len, y = 0 },
		{ x = len * 0.38, y = -wide },
		{ x = len * 0.38, y = wide },
	})
end

 
 
 
 
 
 
 
 
 
function MRP_Permis.DrawZone(pos, radius, col, fill, zoneAng, arch)
	zoneAng = zoneAng or Angle(0, 0, 0)

	 
	 
	local up = zoneAng:Up()
	local ground = pos + up * 2
	local thickness = math.max(2, radius * 0.05)

	 
	for _, roll in ipairs({ 90, -90 }) do
		local ang = Angle(zoneAng.p, zoneAng.y, zoneAng.r)

		ang:RotateAroundAxis(ang:Forward(), roll)

		cam.Start3D2D(ground, ang, 1)
			draw.NoTexture()

			if (fill or 0) > 0 then
				surface.SetDrawColor(col.r, col.g, col.b, fill)
				surface.DrawPoly(disc(radius))
			end

			drawRing(radius, thickness * 0.7, MRP.Alpha(col, (col.a or 255) * 0.55))
		cam.End3D2D()
	end

	if arch == false then return end

	 
	 
	 
	local archAng = zoneAng:Right():AngleEx(up)

	for _, flip in ipairs({ 0, 180 }) do
		local ang = Angle(archAng.p, archAng.y, archAng.r)

		if flip ~= 0 then ang:RotateAroundAxis(up, 180) end

		cam.Start3D2D(pos + up * 1, ang, 1)
			draw.NoTexture()

			drawArch(radius, thickness, col)
		cam.End3D2D()
	end
end

 
 
 
 
 
function MRP_Permis.DrawStopSign(pos, radius, zoneAng, alpha)
	zoneAng = zoneAng or Angle(0, 0, 0)

	local up = zoneAng:Up()
	local size = math.Clamp(radius * 0.32, 28, 90)    
	local center = pos + up * (radius + size * 1.25)
	local signAng = zoneAng:Right():AngleEx(up)

	 
	 
	local px = 40
	local scale = size / px
	local poly = {}

	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)

		poly[#poly + 1] = { x = math.cos(a) * px, y = math.sin(a) * px }
	end

	local red = MRP.Color.Danger
	local ink = MRP.Color.OverlayText

	for _, flip in ipairs({ 0, 180 }) do
		local ang = Angle(signAng.p, signAng.y, signAng.r)

		if flip ~= 0 then ang:RotateAroundAxis(up, 180) end

		cam.Start3D2D(center, ang, scale)
			draw.NoTexture()
			surface.SetDrawColor(red.r, red.g, red.b, alpha or 255)
			surface.DrawPoly(poly)

			draw.SimpleText("STOP", MRP.Font.HudTitle, 0, 0, MRP.Alpha(ink, alpha or 255),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

 
 
 
function MRP_Permis.DrawStart(pos, yaw, col, radius)
	radius = radius or 110

	local ang = Angle(0, yaw or 0, 0)

	MRP_Permis.DrawZone(pos, radius, col, 26, ang)

	for _, roll in ipairs({ 90, -90 }) do
		local flat = Angle(ang.p, ang.y, ang.r)

		flat:RotateAroundAxis(flat:Forward(), roll)

		cam.Start3D2D(pos + ang:Up() * 2, flat, 1)
			draw.NoTexture()

			drawArrow(radius, MRP.Alpha(col, (col.a or 255) * 0.9))
		cam.End3D2D()
	end
end

 
 
 










local function sticker() return MRP.Sticker and MRP.Sticker.Card and MRP.Sticker end

local function SH(n) return MRP.SH(n) end
local K_FAUTE = "permis.faute"
local fautesVues
local carte = {}

local function stickerHeader(St, w)
	local bw = SH(320)
	local x, y = w / 2 - bw / 2, SH(18)

	 
	local faults = session.faults or 0
	local max = session.max or 5
	local col = faults >= max - 1 and MRP.Color.Danger
		or (faults > 0 and MRP.Color.Warning or MRP.Color.OverlayText)

	if fautesVues and faults > fautesVues then St.Mark(K_FAUTE) end
	fautesVues = faults

	local num = ("%d/%d"):format(faults, max)
	local nw = math.max(MRP.TextWidth(num, MRP.Font.HudValue), MRP.TextWidth("fautes", MRP.Font.HudMicro))
	local gap = SH(12)

	local label = session.label ~= "" and session.label or (session.course or "")
	if isstring(session.cue) and session.cue ~= "" then label = session.cue end
	if session.stop then label = "STOP : arrêt complet dans la zone" end

	carte.icon = session.stop and "warning" or "license"
	carte.tone = session.stop and MRP.Color.Danger or MRP_Permis.TintColor(session.tint)
	carte.title = ("Zone %d sur %d - %d km/h"):format(session.index or 1, session.total or 1, session.limit or 50)
	carte.sub = label

	local ch = St.Card("mrp_permis.drive", x, y, bw - nw - gap, carte)

	local age = St.Since(K_FAUTE)
	local cx, cy = x + bw - nw / 2, y + ch / 2 - SH(6)
	local pushed = St.Push(cx, cy, 1 + 0.35 * St.Bounce(age, 0.35),
		age < 0.45 and 12 * math.sin(age * 32) * (1 - age / 0.45) or 0)

	St.Text(num, MRP.Font.HudValue, x + bw, cy, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	St.Pop(pushed)

	St.Text("fautes", MRP.Font.HudMicro, x + bw, cy + SH(14), MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

 
local function drawHeader(w)
	local St = sticker()
	if St then return stickerHeader(St, w) end

	local pad = MRP.SH(8)
	local bw, bh = MRP.SH(270), MRP.SH(47)
	local x, y = w / 2 - bw / 2, MRP.SH(18)
	local r = MRP.SH(MRP.Radius.MD)

	MRP.Draw.RoundedBox(x, y, bw, bh, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, bw, bh, r, MRP.SH(MRP.Stroke.Hair),
		MRP.Color.OverlayBorder)

	 
	 
	draw.SimpleText(("Zone %d sur %d - %d km/h"):format(session.index or 1, session.total or 1,
		session.limit or 50),
		MRP.Font.HudTitle, x + pad, y + pad, MRP.Color.OverlayText)

	local label = session.label ~= "" and session.label or (session.course or "")

	 
	if isstring(session.cue) and session.cue ~= "" then label = session.cue end

	if session.stop then label = "STOP : arrêt complet dans la zone" end

	draw.SimpleText(MRP.Truncate(label, MRP.Font.HudText, bw - pad * 2),
		MRP.Font.HudText, x + pad, y + bh - pad,
		session.stop and MRP.Color.Danger or MRP.Color.OverlaySoft, 0, 4)

	 
	local faults = session.faults or 0
	local max = session.max or 5
	local col = faults >= max - 1 and MRP.Color.Danger
		or (faults > 0 and MRP.Color.Warning or MRP.Color.OverlayText)

	draw.SimpleText(("%d/%d"):format(faults, max), MRP.Font.HudValue,
		x + bw - pad, y + bh / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	draw.SimpleText("fautes", MRP.Font.HudMicro, x + bw - pad, y + bh - pad * 0.6,
		MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end


 
 
 
 
 
 
 
local function drawMarker(ply, w, h)
	local target = session.target

	if not target then return end

	local screen = target:ToScreen()
	local dist = math.floor(ply:GetPos():Distance(target) * 0.01905)
	local col = MRP_Permis.TintColor(session.tint)

	if screen.visible and screen.x > 0 and screen.x < w and screen.y > 0 and screen.y < h then
		 
		if sticker() then
			MRP.Sticker.Text(("%d m"):format(dist), MRP.Font.HudStrong,
				screen.x, screen.y + MRP.SH(10), MRP.Alpha(MRP.Color.OverlayText, 210),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			return
		end

		draw.SimpleText(("%d m"):format(dist), MRP.Font.HudStrong,
			screen.x, screen.y + MRP.SH(10), MRP.Alpha(MRP.Color.OverlayText, 210),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

		return
	end

	 
	local dir = target - ply:EyePos()
	local right = dir:Dot(ply:EyeAngles():Right())
	local side = right > 0 and 1 or -1

	local x = side > 0 and w - MRP.SH(36) or MRP.SH(36)
	local y = h / 2
	local size = MRP.SH(13)

	if sticker() then
		 
		local St = MRP.Sticker
		local d = MRP.SH(32)

		St.Icon(side > 0 and "arrowright" or "arrowleft", x, y, d, col)
		St.Text(("%d m"):format(dist), MRP.Font.HudText, x, y + d / 2 + MRP.SH(5),
			MRP.Alpha(MRP.Color.OverlayText, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	surface.SetDrawColor(col.r, col.g, col.b, 220)
	draw.NoTexture()

	surface.DrawPoly({
		{ x = x + size * side, y = y },
		{ x = x - size * side, y = y - size },
		{ x = x - size * side, y = y + size },
	})

	draw.SimpleText(("%d m"):format(dist), MRP.Font.HudText, x, y + size + MRP.SH(4.5),
		MRP.Alpha(MRP.Color.OverlayText, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

 
 
 
 
 
 
local CUE_TIME = 4

local function drawCue(w)
	local age = CurTime() - (cue.at or 0)

	if age > CUE_TIME or cue.text == "" then return end

	local alpha = math.Clamp((CUE_TIME - age) / 0.6, 0, 1)
	local font = MRP.Font.HudValue
	local pad = MRP.SH(MRP.Space.MD)
	local bw = MRP.TextWidth(cue.text, font) + pad * 2
	local bh = MRP.SH(44)
	local x, y = w / 2 - bw / 2, MRP.SH(18 + 47 + 12)
	local r = MRP.SH(MRP.Radius.MD)
	local danger = session and session.stop

	local St = sticker()

	if St then
		 
		 
		local a = alpha
		local cy = y + bh / 2
		local tw = MRP.TextWidth(cue.text, font)
		local d = danger and MRP.SH(34) or 0
		local gap = danger and MRP.SH(10) or 0
		local tx = w / 2 - (d + gap + tw) / 2
		local pushed = St.Push(w / 2, cy, 1 + 0.25 * St.Bounce(age, 0.35))

		if danger then St.Icon("warning", tx + d / 2, cy, d, MRP.Color.Danger, a) end
		St.Text(cue.text, font, tx + d + gap, cy, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	MRP.Draw.RoundedBox(x, y, bw, bh, r, MRP.Alpha(MRP.Color.OverlayGlass,
		MRP.Color.OverlayGlass.a * alpha))
	MRP.Draw.Outline(x, y, bw, bh, r, MRP.SH(MRP.Stroke.Hair),
		MRP.Alpha(danger and MRP.Color.Danger or MRP.Color.OverlayBorder, 255 * alpha))

	draw.SimpleText(cue.text, font, w / 2, y + bh / 2,
		MRP.Alpha(danger and MRP.Color.Danger or MRP.Color.OverlayText, 255 * alpha),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawFlash(w, h)
	local age = CurTime() - (flash.at or 0)

	if age > 4 or flash.text == "" then return end

	local alpha = math.Clamp((4 - age) / 0.6, 0, 1) * 255
	local col = flash.bad and MRP.Color.Danger or MRP.Color.Success

	local St = sticker()

	if St then
		 
		local a = alpha / 255
		local font = MRP.Font.HudTitle
		local tw = MRP.TextWidth(flash.text, font)
		local d = MRP.SH(30)
		local gap = MRP.SH(8)
		local cy = h * 0.68
		local tx = w / 2 - (d + gap + tw) / 2
		local wig = flash.bad and age < 0.45 and 8 * math.sin(age * 32) * (1 - age / 0.45) or 0
		local pushed = St.Push(w / 2, cy, 1 + 0.3 * St.Bounce(age, 0.35), wig)

		St.Icon(flash.bad and "warning" or "check", tx + d / 2, cy, d, col, a)
		St.Text(flash.text, font, tx + d + gap, cy, MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	draw.SimpleText(flash.text, MRP.Font.HudTitle, w / 2, h * 0.68,
		MRP.Alpha(col, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 
 
 
 
hook.Add("PostDrawTranslucentRenderables", "MRP_Permis.Zone", function(_, sky)
	if sky or not session or not session.target then return end
	if (session.radius or 0) <= 0 then return end

	local pulse = 0.5 + math.abs(math.sin(CurTime() * 1.6)) * 0.5
	local col = MRP_Permis.TintColor(session.tint)

	local ang = Angle(session.pitch or 0, session.yaw or 0, session.roll or 0)

	if session.stop then col = MRP.Color.Danger end

	MRP_Permis.DrawZone(session.target, session.radius,
		MRP.Alpha(col, 90 + 120 * pulse), 26, ang)

	if session.stop then MRP_Permis.DrawStopSign(session.target, session.radius, ang, 255) end
end)

local function paint()
	if not session then fautesVues = nil return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	local w, h = ScrW(), ScrH()

	drawHeader(w)
	drawMarker(ply, w, h)
	drawFlash(w, h)
	drawCue(w)
end

hook.Add("HUDPaint", "MRP_Permis.Drive", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paint) else paint() end
end)

 
 
 

concommand.Add("mrp_permis_abandon", function()
	if not session then
		return MRP.Notify("Vous n'êtes pas en épreuve de conduite.", "info")
	end

	MRP.Confirm("Abandonner l'examen ?",
		"L'épreuve sera comptée comme un échec et le véhicule retiré.", function()
		net.Start("mrp_permis.DriveQuit")
		net.SendToServer()
	end)
end)

