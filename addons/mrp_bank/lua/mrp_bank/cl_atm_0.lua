-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_atm.lua





















local UI = MRP_Bank.UI
local ATM_OK, ATM_EMPTY, ATM_BROKEN, ATM_HACKING, ATM_LOCKED = 0, 1, 2, 3, 4

local CW, CH = MRP_Bank.CanvasW, MRP_Bank.CanvasH
local KW, KH = MRP_Bank.KeypadW, MRP_Bank.KeypadH

local DRAW_DIST = 900     
local FULL_DIST = 420     

local Ov = UI.Col

local LED = Material("sprites/light_glow02_add")

 
 
 

local function idleScreen(ent, near)
	UI.Rect(0, 0, CW, CH, 0, Ov("Bg"))

	 
	 
	 
	UI.Rect(0, 0, CW, 6, 0, MRP.Color.Primary)

	local K = UI.K()
	local size = 160

	 
	MRP.Logo.DrawMark((CW / 2 - MRP.Logo.MarkWidth(size) / 2) * K, (CH / 2 - 40 - size / 2) * K, size * K, nil, MRP.IsDark())

	if not near then return end

	local status = ent:GetStatus()
	local user = ent:GetUser()

	if IsValid(user) then
		UI.Text("Opération en cours", MRP.Font.H2, CW / 2, CH - 170, Ov("Text"), TEXT_ALIGN_CENTER)
		UI.Text("Merci de patienter à distance.", MRP.Font.Body, CW / 2, CH - 120, Ov("Soft"), TEXT_ALIGN_CENTER)
		return
	end

	UI.Text("Banque", MRP.Font.H1, CW / 2, CH - 190, Ov("Text"), TEXT_ALIGN_CENTER)

	if status == ATM_EMPTY then
		UI.Text("Retraits indisponibles : dépôts et virements acceptés.", MRP.Font.Body, CW / 2, CH - 130, MRP.Color.Warning, TEXT_ALIGN_CENTER)
	else
		local a = 150 + 105 * math.abs(math.sin(RealTime() * 2))
		UI.Text("Appuyez sur {touche:+use} pour insérer votre carte", MRP.Font.BodyLarge, CW / 2, CH - 130, MRP.Alpha(Ov("Text"), a), TEXT_ALIGN_CENTER)
	end

	UI.Text((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), MRP.Font.Small, CW - 30, 30, Ov("Muted"), TEXT_ALIGN_RIGHT)
end

local function brokenScreen(ent)
	UI.Rect(0, 0, CW, CH, 0, MRP.Color.Cinema)
	UI.Rect(0, 0, CW, 6, 0, MRP.Color.Danger)
	UI.Icon("warning", CW / 2 - 40, CH / 2 - 140, 80, MRP.Color.Danger)
	UI.Text("Hors service", MRP.Font.H1, CW / 2, CH / 2, Ov("Text"), TEXT_ALIGN_CENTER)

	local left = math.max(0, ent:GetStatusUntil() - CurTime())

	UI.Text(left > 0 and ("Réouverture dans " .. MRP.FormatDuration(math.ceil(left))) or "Réouverture imminente",
		MRP.Font.Body, CW / 2, CH / 2 + 56, Ov("Soft"), TEXT_ALIGN_CENTER)
end

local function lockedScreen()
	UI.Rect(0, 0, CW, CH, 0, Ov("Bg"))
	UI.Icon("lock", CW / 2 - 40, CH / 2 - 140, 80, Ov("Soft"))
	UI.Text("Fermé", MRP.Font.H1, CW / 2, CH / 2, Ov("Text"), TEXT_ALIGN_CENTER)
	UI.Text("Ce distributeur a été fermé par la banque.", MRP.Font.Body, CW / 2, CH / 2 + 56, Ov("Soft"), TEXT_ALIGN_CENTER)
end

 
local function hackScreen(ent)
	local t = RealTime()

	UI.Rect(0, 0, CW, CH, 0, MRP.Color.Cinema)

	for i = 0, 18 do
		local y = (i * 37 + t * 180) % CH
		UI.Rect(0, y, CW, 2, 0, MRP.Alpha(MRP.Color.Danger, 25 + (i % 3) * 12))
	end

	local jitter = math.random() < 0.08 and math.random(-8, 8) or 0

	UI.Text("INTRUSION", MRP.Font.Display, CW / 2 + jitter, CH / 2 - 90, MRP.Color.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	local chars = "0123456789ABCDEF"
	local line = {}

	for i = 1, 28 do
		local k = math.floor(t * 12 + i * 7) % 16 + 1
		line[i] = chars:sub(k, k)
	end

	UI.Text(table.concat(line, " "), MRP.Font.Mono, CW / 2, CH / 2 - 20, MRP.Alpha(MRP.Color.Danger, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local since, untilT = ent:GetStatusSince(), ent:GetStatusUntil()
	local frac = untilT > since and math.Clamp((CurTime() - since) / (untilT - since), 0, 1) or 1

	UI.Rect(200, CH / 2 + 40, CW - 400, 16, MRP.Radius.Pill, MRP.Color.OverlayTrack)
	UI.Rect(200, CH / 2 + 40, (CW - 400) * frac, 16, MRP.Radius.Pill, MRP.Color.Danger)

	UI.Text(frac < 1 and "Accès non autorisé" or "Déchiffrement", MRP.Font.Body, CW / 2, CH / 2 + 90, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

 
 
 

 
local KEYS = {
	{ 1, 2, 3, 11 },
	{ 4, 5, 6, 10 },
	{ 7, 8, 9, 12 },
	{ nil, 0, nil, nil },
}

local KEY_LABEL = { [10] = "Corr.", [11] = "Annul.", [12] = "Valid." }
 
local function keyColor(key)
	if key == 10 then return MRP.Color.Warning end
	if key == 11 then return MRP.Color.Danger end
	if key == 12 then return MRP.Color.Success end

	return Ov("Raise")
end

local function keyPressed(key)
	local I = MRP_Bank.Interact

	if key <= 9 then
		UI.KeyDigit(tostring(key))
	elseif key == 10 then
		UI.KeyBack()
	elseif key == 11 then
		if UI.Focus then UI.SetValue(UI.Focus, "") end
	elseif key == 12 then
		if UI.Enter then UI.Enter() end
	end

	if I then I.PressKey(key) end
	if I then I.SyncEntry() end
end

 
 
 
 
local function drawKeypad(ent, interactive, pad, masked)
	local lights = MRP_Bank.KeyLights[ent]
	local now = CurTime()
	local physical = pad.physical

	local px, py = pad.pitchX or 88, pad.pitchY or 52
	local kw, kh = pad.keyW or 80, pad.keyH or 46

	if not physical then UI.Rect(0, 0, KW, KH, MRP.Radius.LG, Ov("Bg")) end

	 
	local any = lights and lights[15] and now - lights[15] < 0.2

	 
	if masked and lights and not any then
		for _, t in pairs(lights) do
			if now - t < 0.25 then any = true break end
		end
	end

	for r, row in ipairs(KEYS) do
		for c, key in pairs(row) do
			local x = (c - 1) * px
			local y = (r - 1) * py

			local lit = not masked and lights and lights[key] and now - lights[key] < 0.25
			local hover = interactive and not masked and UI.Hover(x, y, kw, kh)

			if physical then
				if lit then
					UI.Rect(x, y, kw, kh, MRP.Radius.MD, MRP.Alpha(MRP.Color.Primary, 150))
				elseif hover then
					UI.Rect(x, y, kw, kh, MRP.Radius.MD, MRP.Alpha(MRP.Color.White, 45))
					UI.Outline(x, y, kw, kh, MRP.Radius.MD, MRP.Stroke.Medium, MRP.Color.Primary)
				elseif any then
					UI.Rect(x, y, kw, kh, MRP.Radius.MD, MRP.Alpha(MRP.Color.White, 25))
				end
			else
				local base = keyColor(key)
				local col = lit and MRP.Lighten(base, 0.45) or hover and MRP.Lighten(base, 0.2) or any and MRP.Lighten(base, 0.1) or base

				UI.Rect(x, y, kw, kh, MRP.Radius.SM, col)

				if lit then UI.Rect(x, y, kw, kh, MRP.Radius.SM, MRP.Alpha(MRP.Color.White, 60)) end

				UI.Text(KEY_LABEL[key] or tostring(key), key and key >= 10 and MRP.Font.Micro or MRP.Font.H3,
					x + kw / 2, y + kh / 2, Ov("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			if interactive and UI.Pressed(x, y, kw, kh) then keyPressed(key) end
		end
	end
end

 
local function drawCardLed(ent, def, inUse)
	if not def.card then return end

	local pulse = inUse and 1 or 0.35 + 0.35 * math.sin(RealTime() * 2.5 + ent:EntIndex())

	render.SetMaterial(LED)
	render.DrawSprite(MRP_Bank.ModelPoint(ent, def.card), 5, 3, MRP.Alpha(MRP.Color.Success, 255 * pulse))
end

 
 
 

local function surfaceOf(ent, surf, canvasW)
	local origin, ang, _, right, down, normal = MRP_Bank.Surface(ent, surf, canvasW)

	 
	origin = origin + normal * 0.05

	return origin, ang, right, down, normal
end

function MRP_Bank.DrawATM(ent)
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())

	if dist > DRAW_DIST * DRAW_DIST then return end

	local def = MRP_Bank.ModelDef(ent:GetModel())
	local mine = MRP_Bank.Interact and MRP_Bank.Interact.Machine() == ent and MRP_Bank.Interact.Active()
	local state = MRP_Bank.State

	local sOrigin, sAng, sRight, sDown, sNormal = surfaceOf(ent, def.screen, CW)

	 
	if (eye - sOrigin):Dot(sNormal) <= 0 then return end

	local kOrigin, kAng, kRight, kDown = surfaceOf(ent, def.keypad, KW)

	 
	local scx, scy, kcx, kcy

	if mine then
		scx, scy = UI.CursorOn(sOrigin, sRight, sDown, def.screen.width, CW, CH)
		kcx, kcy = UI.CursorOn(kOrigin, kRight, kDown, def.keypad.width, KW, KH)

		if scx and (scx < 0 or scx > CW or scy < 0 or scy > CH) then scx, scy = nil, nil end
		if kcx and (kcx < 0 or kcx > KW or kcy < 0 or kcy > KH) then kcx, kcy = nil, nil end

		 
		MRP_Bank.CursorOnKeypad = kcx ~= nil
	end

	local masked = MRP.Streamer and MRP.Streamer()

	 
	 
	local click = mine and MRP_Bank.PendingClick == true
	if mine then MRP_Bank.PendingClick = false end

	 
	cam.Start3D2D(sOrigin, sAng, UI.Scale(def.screen.width, CW))
		UI.Begin(scx, scy)
		UI.Click = click and scx ~= nil

		local status = ent:GetStatus()

		if mine and state then
			UI.DrawSession(state)
		elseif status == ATM_HACKING then
			hackScreen(ent)
		elseif status == ATM_BROKEN then
			brokenScreen(ent)
		elseif status == ATM_LOCKED then
			lockedScreen()
		else
			idleScreen(ent, dist < FULL_DIST * FULL_DIST)
		end

		UI.Click = false
	cam.End3D2D()

	 
	if dist < FULL_DIST * FULL_DIST then
		cam.Start3D2D(kOrigin, kAng, UI.Scale(def.keypad.width, KW))
			UI.Begin(kcx, kcy)
			UI.Click = click and kcx ~= nil
			drawKeypad(ent, mine and kcx ~= nil, def.keypad, masked)
			UI.Click = false
		cam.End3D2D()
	end

	if dist < FULL_DIST * FULL_DIST then drawCardLed(ent, def, IsValid(ent:GetUser())) end

	 
	if mine and MRP_Bank.CashShown and RealTime() - MRP_Bank.CashShown < 1.2 and def.cash then
		local t = (RealTime() - MRP_Bank.CashShown) / 1.2
		local pos = MRP_Bank.ModelPoint(ent, def.cash) + ent:GetForward() * (2 + 5 * math.min(1, t * 2))

		render.SetColorMaterial()
		render.DrawBox(pos, ent:GetAngles(), Vector(-2.5, -4, -0.4), Vector(2.5, 4, 0.4), MRP.Alpha(MRP.Color.Money, 255 * (1 - t)))
	end
end

function MRP_Bank.CashAnim()
	MRP_Bank.CashShown = RealTime()
	surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
end

 
 
 







local function paintAlertSticker(a, x, y, d)
	local St = MRP.Sticker
	local S = MRP.SH
	local now = RealTime()

	if not a.shownAt then a.shownAt = now end

	local age = now - a.shownAt
	local alpha = math.Clamp(age * 6, 0, 1)
	local ds = S(28)

	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4), wiggle)

	St.Icon("warning", x, y, ds, MRP.Color.Danger, alpha)

	St.Pop(pushed)

	if a.shownD ~= d then
		a.shownD = d
		a.shownTxt = d .. " m"
	end

	local font = MRP.Font.HudStrong
	local ph = S(18)
	local pw = MRP.TextWidth(a.shownTxt, font) + S(8) * 2
	local py = y + ds / 2 + S(6)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg, alpha)
	MRP.Draw.Text(a.shownTxt, font, math.Round(x), math.Round(py + ph / 2),
		MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	St.Text("Distributeur attaqué", MRP.Font.HudText, x, py + ph + S(3), MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Bank.Alert", function()
	local alerts = MRP_Bank.Alerts
	if #alerts == 0 then return end

	local now = CurTime()

	for i = #alerts, 1, -1 do
		local a = alerts[i]

		if a.untilT < now then
			table.remove(alerts, i)
		else
			local s = a.pos:ToScreen()

			if s.visible then
				 
				local S = MRP.SH
				local d = math.floor(LocalPlayer():GetPos():Distance(a.pos) * 0.0254)

				 
				if MRP.Sticker and MRP.Draw.Screen then
					MRP.Draw.Screen(paintAlertSticker, a, s.x, s.y, d)
				else
					local pulse = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 3))

					MRP.Draw.Circle(s.x, s.y, S(12) * pulse, MRP.Alpha(MRP.Color.Danger, 200))
					MRP.Icon("warning", s.x - S(10), s.y - S(10), S(20), MRP.Color.OverlayText)
					MRP.Draw.TextShadow(("Distributeur attaqué, %d m"):format(d), MRP.Font.HudStrong, s.x, s.y + S(22), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end)

