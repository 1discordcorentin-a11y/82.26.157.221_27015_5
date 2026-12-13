-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/cl_hud.lua












local A = MRP_Armory







local function SH(n) return MRP.SH(n) end

local K_CODE = "armory.code"
local seenAt = setmetatable({}, { __mode = "k" })
local codeWas = false

local function stickerMarker(St, alert, sx, sy, dist)
	local d = SH(26)
	local now = RealTime()

	if not seenAt[alert] then seenAt[alert] = now end

	local age = now - seenAt[alert]
	local pushed = St.Push(sx, sy, 1 + 0.3 * St.Bounce(age, 0.35))

	St.Icon("shield", sx, sy, d, MRP.Color.Danger)
	St.Pop(pushed)

	St.Text(alert.text or "Armurerie", MRP.Font.HudStrong, sx, sy + d / 2 + SH(4), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	St.Text(("%d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText, sx, sy + d / 2 + SH(18),
		MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end

local function drawMarker(alert)
	local screen = (alert.pos + Vector(0, 0, 50)):ToScreen()
	if not screen.visible then return end

	local dist = LocalPlayer():GetPos():Distance(alert.pos)
	local size = MRP.SH(16)

	local St = MRP.Sticker
	if St and St.Key then return stickerMarker(St, alert, screen.x, screen.y, dist) end

	MRP.Icon("shield", screen.x - size / 2, screen.y - size / 2, size, MRP.Color.Danger)

	MRP.Draw.Text(alert.text or "Armurerie", MRP.Font.HudStrong, screen.x, screen.y + size / 2 + MRP.SH(1.5),
		MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(("%d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText, screen.x, screen.y + size / 2 + MRP.SH(15),
		MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end

local function drawAlertPill()
	local left = math.max(0, math.ceil(A.State().alertUntil - CurTime()))
	local text = ("CODE ROUGE  %s"):format(MRP.Clock(left))

	surface.SetFont(MRP.Font.HudStrong)
	local tw, th = surface.GetTextSize(text)

	local padX, padY = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local icon = MRP.SH(12)
	local gap = MRP.SH(MRP.Space.XS)
	local w, h = tw + icon + gap + padX * 2, th + padY * 2
	local x, y = (ScrW() - w) / 2, MRP.SH(MRP.Space.MD)

	local St = MRP.Sticker

	if St and St.Key then
		 
		local d = math.max(th, SH(24))
		local sw = d + SH(8) + tw
		local sx, cy = (ScrW() - sw) / 2, y + d / 2
		local age = St.Since(K_CODE)
		local pushed = St.Push(ScrW() / 2, cy, 1 + 0.25 * St.Bounce(age, 0.35),
			age < 0.45 and 8 * math.sin(age * 32) * (1 - age / 0.45) or 0)

		St.Icon("warning", sx + d / 2, cy, d, MRP.Color.Danger)
		St.Text(text, MRP.Font.HudStrong, sx + d + SH(8), cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	 
	 
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.Danger, 40))
	MRP.Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.Danger)
	MRP.Icon("warning", x + padX, y + (h - icon) / 2, icon, MRP.Color.Danger)
	MRP.Draw.Text(text, MRP.Font.HudStrong, x + padX + icon + gap, y + h / 2, MRP.Color.Danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function paint()
	if not A.Booted or not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or not A.IsPolice(ply) then return end

	local now = CurTime()

	for _, alert in ipairs(A.State().alerts or {}) do
		if (alert.untilT or 0) > now and alert.pos then drawMarker(alert) end
	end

	local code = A.AlertActive() and true or false
	if code and not codeWas and MRP.Sticker then MRP.Sticker.Mark(K_CODE) end
	codeWas = code

	if code then drawAlertPill() end
end

hook.Add("HUDPaint", "MRP_Armory.HUD", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paint) else paint() end
end)

