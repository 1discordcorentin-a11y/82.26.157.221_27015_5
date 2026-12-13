-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/cl_game.lua
























MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local game        
local flash = 0   
local shown = 0   
local last        







H.GameLooks = H.GameLooks or {}

function H.RegisterGameLook(kind, look)
	H.GameLooks[kind] = look
end

H.RegisterGameLook(H.GAME_KEYPAD, { label = "DIGICODE", title = "Cracker le digicode",  icon = "key",    grad = "Brand",   tint = "Accent", reel = true })
H.RegisterGameLook(H.GAME_HACK,   { label = "PIRATAGE", title = "Pirater le terminal",  icon = "shield", grad = "Brand",   tint = "Accent" })
H.RegisterGameLook(H.GAME_DRILL,  { label = "PERCEUSE", title = "Relancer la perceuse", icon = "tool",   grad = "Warning", tint = "Warning" })

local LOOK = H.GameLooks








local St = MRP.Sticker
local stick = false    

local function txt(str, font, x, y, col, ax, ay)
	if stick then return St.Text(str, font, x, y, col, ax, ay) end

	return MRP.Draw.Text(str, font, x, y, col, ax, ay)
end

 
local function cellBg(x, y, w, h, r, col, a, edge)
	MRP.Draw.RoundedBox(x, y, w, h, r, col)

	if stick then
		local b = MRP.SH(1)
		MRP.Draw.Outline(x - b, y - b, w + b * 2, h + b * 2, r + b, b,
			MRP.Alpha(edge or MRP.Brand.Paper, 255 * a))
	end
end






local function lookTint(look)
	if look.tint == "Accent" or look.tint == "Primary" or not MRP.Color[look.tint] then
		return MRP.Brand.Peach
	end

	return MRP.Color[look.tint]
end

net.Receive("mrp_heist.Game", function()
	local kind = net.ReadUInt(H.GAME_BITS)

	if kind == H.GAME_NONE then
		game = nil
		return
	end

	local previous = game

	game = {
		kind = kind,
		ent = net.ReadEntity(),
		start = net.ReadFloat(),
		speed = net.ReadFloat(),
		zone = net.ReadFloat(),
		width = net.ReadFloat(),
		step = net.ReadUInt(4),
		steps = net.ReadUInt(4),
		lockUntil = net.ReadFloat(),
		round = net.ReadUInt(4),
		rounds = net.ReadUInt(4),
		code = net.ReadString(),
	}

	if not previous or previous.step ~= game.step or game.lockUntil > CurTime() then
		flash = CurTime()
	end
end)

 
local function needle(g, t)
	return ((math.max(t, g.start) - g.start) * g.speed * 360) % 360
end

 
hook.Add("PlayerBindPress", "MRP_Heist.Game", function(_, bind, pressed)
	if not game or not pressed then return end
	if not string.find(bind, "+use", 1, true) then return end

	net.Start("mrp_heist.Press")
	net.SendToServer()

	 
	return true
end)

 

local function drawDial(g, cx, cy, radius, a, locked, now, look)
	local thick = MRP.SH(7.5)

	 
	if stick then
		St.Circle(cx, cy, radius + MRP.SH(6), MRP.Color.OverlayBg, a)
	else
		MRP.Draw.Circle(cx, cy, radius + MRP.SH(6), MRP.Alpha(MRP.Color.OverlayRaise, 255 * a))
	end

	for deg = 0, 330, 30 do
		local r = math.rad(deg)
		local c, s = math.cos(r), math.sin(r)
		local r0, r1 = radius - thick - MRP.SH(7.5), radius - thick - MRP.SH(3)

		MRP.Draw.Stroke(cx + c * r0, cy + s * r0, cx + c * r1, cy + s * r1, MRP.SH(1.5),
			MRP.Alpha(MRP.Color.OverlayMuted, 160 * a), true)
	end

	MRP.Draw.Arc(cx, cy, radius, thick, 0, 360, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))

	 
	 
	 
	local half = g.width / 2
	local zoneCol = locked and MRP.Color.Danger or MRP.Color.Success

	MRP.Draw.Arc(cx, cy, radius + MRP.SH(1.5), thick + MRP.SH(3), g.zone - half, g.zone + half,
		MRP.Alpha(zoneCol, 255 * a))

	 
	 
	 
	local ang = needle(g, now)
	local dir = g.speed >= 0 and 1 or -1
	local tint = locked and MRP.Color.Danger or lookTint(look)

	if not locked then
		for i = 1, 6 do
			local a0 = ang - dir * i * 8
			local a1 = ang - dir * (i - 1) * 8

			MRP.Draw.Arc(cx, cy, radius, thick, math.min(a0, a1), math.max(a0, a1),
				MRP.Alpha(tint, (150 - i * 22) * a))
		end
	end

	local rad = math.rad(ang)
	local inner = radius + MRP.SH(3)

	MRP.Draw.Stroke(cx, cy, cx + math.cos(rad) * inner, cy + math.sin(rad) * inner, MRP.SH(3),
		MRP.Alpha(tint, 255 * a), true)
	MRP.Draw.Circle(cx, cy, MRP.SH(8), MRP.Alpha(MRP.Color.OverlayBg, 255 * a))
	MRP.Draw.Circle(cx, cy, MRP.SH(4.5), MRP.Alpha(tint, 255 * a))

	 
	local since = now - flash

	if since < 0.35 and not locked then
		local t = since / 0.35

		MRP.Draw.Arc(cx, cy, radius + MRP.SH(6) + MRP.SH(12) * t, MRP.SH(2) * (1 - t) + 1, 0, 360,
			MRP.Alpha(MRP.Color.Success, 230 * (1 - t) * a))
	end
end

 

local function drawReel(g, x, y, w, cellH, a, locked, now)
	local steps = math.max(1, g.steps)
	local gap = MRP.SH(4.5)
	local cellW = math.min(MRP.SH(38.5), (w - gap * (steps - 1)) / steps)
	local total = cellW * steps + gap * (steps - 1)
	local x0 = x + (w - total) / 2
	local r = MRP.SH(MRP.Radius.MD)
	local font = MRP.Font.HudNumber
	local target = math.floor(g.zone / 36) % 10

	for i = 1, steps do
		local cx = x0 + (i - 1) * (cellW + gap)

		if i < g.step then
			 
			cellBg(cx, y, cellW, cellH, r, MRP.Alpha(MRP.Color.OverlayRaise, 255 * a), a, stick and MRP.Color.Success or nil)
			MRP.Draw.RoundedBox(cx, y, cellW, cellH, r, MRP.Alpha(MRP.Color.Success, 40 * a))
			MRP.Draw.Text(g.code:sub(i, i), font, cx + cellW / 2, y + cellH / 2,
				MRP.Alpha(MRP.Color.Success, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		elseif i == g.step then
			 
			 
			 
			 
			 
			local v = needle(g, now) / 36
			local base = math.floor(v)
			local hot = not locked and base % 10 == target

			 
			MRP.Draw.RoundedBox(cx, y, cellW, cellH, r, MRP.Alpha(stick and MRP.Color.OverlayBg or MRP.Color.OverlayRaise, 255 * a))

			local step = cellH * 0.5

			for k = -1, 1 do
				local d = (base + k) % 10
				local offset = (v - 0.5) - (base + k)    
				local dy = y + cellH / 2 - offset * step
				local alpha = math.Clamp(1 - math.abs(offset) * 0.85, 0, 1)

				if alpha > 0.02 then
					local col = locked and MRP.Color.Danger
						or (d == target and MRP.Color.Success or MRP.Color.OverlayText)

					MRP.Draw.Text(tostring(d), font, cx + cellW / 2, dy, MRP.Alpha(col, 255 * alpha * a),
						TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end

			 
			 
			local edge = locked and MRP.Color.Danger or (hot and MRP.Color.Success or MRP.Brand.Peach)

			MRP.Draw.Outline(cx, y, cellW, cellH, r, MRP.SH(MRP.Stroke.Thin), MRP.Alpha(edge, 255 * a))

			 
			local chip = MRP.SH(18)
			local chipY = y - chip - MRP.SH(4.5)

			if stick then
				St.Circle(cx + cellW / 2, chipY + chip / 2, chip / 2, MRP.Color.Success, a)
			else
				MRP.Draw.RoundedBox(cx + cellW / 2 - chip / 2, chipY, chip, chip, chip / 2,
					MRP.Alpha(MRP.Color.Success, 235 * a))
			end
			MRP.Draw.Text(tostring(target), MRP.Font.HudStrong, cx + cellW / 2, chipY + chip / 2,
				MRP.Alpha(MRP.Color.OverlayInk, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			cellBg(cx, y, cellW, cellH, r, MRP.Alpha(MRP.Color.OverlayRaise, 150 * a), a * 0.5)
			MRP.Draw.Text("•", font, cx + cellW / 2, y + cellH / 2,
				MRP.Alpha(MRP.Color.OverlayMuted, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	 
	local since = now - flash

	if since < 0.35 and not locked and g.step > 1 then
		local t = since / 0.35
		local cx = x0 + (g.step - 2) * (cellW + gap)
		local grow = MRP.SH(6) * t

		MRP.Draw.Outline(cx - grow, y - grow, cellW + grow * 2, cellH + grow * 2, r + grow, MRP.SH(MRP.Stroke.Thin),
			MRP.Alpha(MRP.Color.Success, 230 * (1 - t) * a))
	end
end

 

local function paintGame()
	if game and not IsValid(game.ent) then game = nil end

	shown = MRP.Approach(shown, game and 1 or 0, MRP.Speed.Fast)
	if game then last = game end

	local g = last
	if not g or shown < 0.01 then return end

	local a = shown
	local look = LOOK[g.kind] or LOOK[H.GAME_HACK]
	local now = CurTime()
	local locked = now < g.lockUntil
	local keypad = look.reel == true

	local pad = MRP.SH(MRP.Space.SM)
	local accent = MRP.SH(3)
	local w = MRP.SH(keypad and 267 or 237)
	local headH = MRP.SH(19)
	local titleH = MRP.LineHeight("HudTitle", 1.25)
	local radius = MRP.SH(71)
	local cellH = MRP.SH(50)
	local bodyH = keypad and (MRP.SH(18) + MRP.SH(4.5) + cellH) or (radius * 2 + MRP.SH(15))
	local segH = (not keypad and g.steps > 1) and (MRP.SH(4) + MRP.SH(MRP.Space.SM)) or 0
	local footH = MRP.SH(22)

	local h = pad + headH + MRP.SH(8) + titleH + MRP.SH(MRP.Space.SM) + bodyH + segH
		+ MRP.SH(MRP.Space.SM) + footH + pad

	local x = (ScrW() - w) / 2
	local y = ScrH() / 2 - h / 2 + MRP.SH(30) + MRP.SH(12) * (1 - a)
	local r = MRP.SH(MRP.Radius.LG)
	local tint = lookTint(look)

	 
	local tx, iy

	if stick then
		 
		 
		tx, iy = x + pad, y + pad

		local d = headH + MRP.SH(8)
		local icx, icy = tx + headH / 2, iy + headH / 2
		local age = now - flash
		local wiggle = (age < 0.45 and not locked) and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
		local pushed = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

		St.Icon(look.icon, icx, icy, d, locked and MRP.Color.Danger or tint, a)

		St.Pop(pushed)

		txt(look.label, MRP.Font.HudMicro, tx + headH + MRP.SH(8), iy + headH / 2,
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		 
		if a > 0.6 then MRP.Draw.Shadow(x, y, w, h, r, MRP.Elevation.World) end

		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(MRP.Color.OverlayBg, 240 * a))
		MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, a))
		MRP.Draw.Clip(x, y, w, h, r, MRP.Draw.Box, x, y, accent, h, MRP.Alpha(tint, 255 * a))

		tx, iy = x + pad + accent, y + pad

		MRP.Draw.RoundedBox(tx, iy, headH, headH, MRP.SH(MRP.Radius.SM), MRP.Alpha(tint, 40 * a))
		MRP.Icon(look.icon, tx + MRP.SH(4), iy + MRP.SH(4), headH - MRP.SH(8), MRP.Alpha(tint, 255 * a))
		MRP.Draw.Text(look.label, MRP.Font.HudMicro, tx + headH + MRP.SH(4.5), iy + headH / 2,
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local counter

	if g.rounds > 0 then
		counter = ("Manche %d/%d"):format(g.round, g.rounds)
	elseif keypad then
		counter = ("Chiffre %d/%d"):format(math.min(g.step, g.steps), g.steps)
	elseif look.unit and g.steps > 1 then
		counter = ("%s %d/%d"):format(look.unit, math.min(g.step, g.steps), g.steps)
	end

	if counter then
		txt(counter, MRP.Font.HudMicro, x + w - pad, iy + headH / 2,
			MRP.Alpha(MRP.Color.OverlayMuted, 255 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local ty = iy + headH + MRP.SH(8)

	txt(look.title, MRP.Font.HudTitle, tx, ty + titleH / 2,
		MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local by = ty + titleH + MRP.SH(MRP.Space.SM)
	local innerX, innerW = tx, x + w - pad - tx

	if keypad then
		drawReel(g, innerX, by + MRP.SH(18) + MRP.SH(4.5), innerW, cellH, a, locked, now)
	else
		drawDial(g, innerX + innerW / 2, by + bodyH / 2, radius, a, locked, now, look)
	end

	 
	if segH > 0 then
		local sy = by + bodyH + MRP.SH(MRP.Space.SM)
		local gap = MRP.SH(4.5)
		local segW = (innerW - gap * (g.steps - 1)) / g.steps
		local barH = MRP.SH(4)

		for i = 1, g.steps do
			local sx = innerX + (i - 1) * (segW + gap)

			if stick then
				 
				St.Bar(sx, sy, segW, MRP.SH(8), i < g.step and 1 or (i == g.step and 0.5 or 0),
					i < g.step and MRP.Color.Success or tint, a)
			else
				MRP.Draw.RoundedBox(sx, sy, segW, barH, barH / 2, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))

				if i < g.step then
					MRP.Draw.RoundedBox(sx, sy, segW, barH, barH / 2, MRP.Alpha(MRP.Color.Success, 255 * a))
				elseif i == g.step then
					local breathe = 0.45 + 0.35 * (0.5 + 0.5 * math.sin(now * 2.4))
					MRP.Draw.RoundedBox(sx, sy, segW, barH, barH / 2, MRP.Alpha(tint, 255 * breathe * a))
				end
			end
		end
	end

	 
	 
	local fy = y + h - pad - footH
	local key = MRP.SH(19)
	local keyW = H.UI and H.UI.KeycapWidth and H.UI.KeycapWidth(key) or key
	local keyCx = tx + keyW / 2

	if H.UI and H.UI.Keycap then
		H.UI.Keycap(keyCx, fy + footH / 2, key, a, locked)
	end

	local textX = tx + keyW + MRP.SH(8)

	if locked then
		txt("Raté ! Reprise dans un instant", MRP.Font.HudStrong, textX, fy + footH / 2 - MRP.SH(4),
			MRP.Alpha(MRP.Color.Danger, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local left = math.Clamp((g.lockUntil - now) / 1.2, 0, 1)
		local barW = x + w - pad - textX
		local barY = fy + footH / 2 + MRP.SH(5)
		local barH = MRP.SH(2)

		if stick then
			St.Bar(textX, barY - MRP.SH(1), barW, MRP.SH(6), left, MRP.Color.Danger, a)
		else
			MRP.Draw.RoundedBox(textX, barY, barW, barH, barH / 2, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))
			MRP.Draw.RoundedBox(textX, barY, math.max(barH, barW * left), barH, barH / 2, MRP.Alpha(MRP.Color.Danger, 255 * a))
		end
	else
		local hint = keypad
			and ("Appuyez quand le %d passe au centre"):format(math.floor(g.zone / 36) % 10)
			or "Appuyez quand l'aiguille est dans la zone"

		txt(hint, MRP.Font.HudText, textX, fy + footH / 2,
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

hook.Add("HUDPaint", "MRP_Heist.Game", function()
	if not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	St = MRP.Sticker
	stick = St ~= nil and MRP.Draw.Screen ~= nil

	if stick then
		MRP.Draw.Screen(paintGame)
		stick = false
	else
		paintGame()
	end
end)

