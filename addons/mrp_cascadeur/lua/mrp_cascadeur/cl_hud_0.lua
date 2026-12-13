-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/cl_hud.lua


















local B = MRP_Cascadeur

local function S(n) return MRP.S(n) end

local function dec(v)
	return (string.format("%.1f", tonumber(v) or 0):gsub("%.", ","))
end

local function plural(n, word)
	return ("%d %s%s"):format(n, word, n > 1 and "s" or "")
end

 
 
local function hudText(str, font, x, y, col, ax, ay)
	if MRP.Sticker then return MRP.Sticker.Text(str, font, x, y, col, ax, ay) end
	return draw.SimpleText(str, font, x, y, col, ax, ay)
end

 
local function pop(age, strength)
	if age < 0 or age > 0.6 then return 1 end
	return 1 + strength * math.exp(-age * 9) * math.cos(age * 26)
end

 
 
 

local HOLD, FADE, EVENT_LIFE = 5.5, 0.6, 1.1

 
local EVENTS = {
	[1] = { text = "Rebond",                   col = "OverlaySoft", pop = 0.12 },
	[2] = { text = "Fracture !",               col = "Danger",      pop = 0.32 },
	[3] = { text = "+1 tonneau",               col = "OverlayText", pop = 0.22 },
	[4] = { text = "Repris par une voiture !", col = "Warning",     pop = 0.45 },
	[5] = { text = "Écrasé !",                 col = "Danger",      pop = 0.4 },
}

local ticket

local function startTicket(kind)
	local now = RealTime()
	ticket = { t0 = now, kind = kind, shown = 0, popAt = now, pop = 0.5, events = {}, lastFlight = now }
end

local addBurst

net.Receive("mrp_cascadeur.Event", function()
	local id = net.ReadUInt(3)
	if addBurst then addBurst(id) end

	local def = EVENTS[id]
	if not def or not ticket or ticket.result then return end

	local now = RealTime()
	ticket.popAt, ticket.pop = now, def.pop
	table.insert(ticket.events, { def = def, t0 = now, dx = math.Rand(-1, 1) })
	if #ticket.events > 6 then table.remove(ticket.events, 1) end
end)

net.Receive("mrp_cascadeur.Result", function()
	local t = MRP.Net.ReadTable(4000)
	if not istable(t) then return end

	if not ticket or ticket.result then startTicket(t.kind) end
	local now = RealTime()
	ticket.result, ticket.resultAt = t, now
	ticket.popAt, ticket.pop = now, 0.5
	MRP.Play("Brand", true)

	 
	B.DizzyUntil = now + 2.4
	surface.PlaySound("modernlyrp/fraude/etourdi_01.ogg")
end)

local function statsLine(r, ply)
	local parts
	if r then
		parts = { (r.speed or 0) .. " km/h", dec(r.height) .. " m de haut", dec(r.dist) .. " m" }
		if (r.flips or 0) > 0 then parts[#parts + 1] = plural(r.flips, "tonneau") end
		if (r.fractures or 0) > 0 then parts[#parts + 1] = plural(r.fractures, "fracture") end
	else
		parts = {
			math.floor(ply:GetNW2Float("mrpCascadeV", 0)) .. " km/h",
			dec(ply:GetNW2Float("mrpCascadeH", 0)) .. " m de haut",
			dec(ply:GetNW2Float("mrpCascadeD", 0)) .. " m",
		}
		local f, x = ply:GetNW2Int("mrpCascadeF", 0), ply:GetNW2Int("mrpCascadeX", 0)
		if f > 0 then parts[#parts + 1] = plural(f, "tonneau") end
		if x > 0 then parts[#parts + 1] = plural(x, "fracture") end
	end
	return table.concat(parts, " - ")
end

local function footLine(r)
	local parts = {}
	if (r.wit or 0) == 0 then
		parts[1] = "Aucun témoin"
	else
		parts[1] = plural(r.wit, "témoin")
	end
	if r.driver then parts[#parts + 1] = "chauffeur : " .. r.driver end
	if (r.injury or 0) > 0 then parts[#parts + 1] = "−" .. r.injury .. " PV" end
	parts[#parts + 1] = ("à déclarer sous %d min"):format(r.expire or 15)
	return table.concat(parts, " - ")
end

local function drawTicket(ply, now, dt)
	local tk = ticket
	local r = tk.result
	local a

	if r then
		local ra = now - tk.resultAt
		if ra > HOLD + FADE then
			ticket = nil
			return
		end
		a = math.Clamp((HOLD + FADE - ra) / FADE, 0, 1)
	else
		a = math.Clamp((now - tk.t0) * 6, 0, 1)
	end

	 
	local target = r and (r.est or 0) or ply:GetNW2Int("mrpCascadeEst", 0)
	tk.shown = tk.shown + (target - tk.shown) * math.min(1, dt * 8)
	if math.abs(target - tk.shown) < 1 then tk.shown = target end

	local cx, cy = ScrW() / 2, ScrH() * 0.24

	surface.SetAlphaMultiplier(a)

	local kind = B.Kinds[r and r.kind or tk.kind]
	local title = r and ("Sinistre - " .. (kind and kind.short or "accident")) or (kind and kind.name or "Accident")
	hudText(MRP.Upper(title), MRP.Font.HudTitle, cx, cy - S(50), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local scale = pop(now - tk.t0, 0.5) * pop(now - tk.popAt, tk.pop)
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Scale(Vector(scale, scale, 1))
	m:Translate(Vector(-cx, -cy, 0))
	cam.PushModelMatrix(m, true)
		MRP.Draw.TextGradient(MRP.Money(math.floor(tk.shown)), MRP.FontCustom(72, "extrabold"), cx, cy, MRP.Grad.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.PopModelMatrix()

	hudText(statsLine(r, ply), MRP.Font.HudStrong, cx, cy + S(42), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if r then
		hudText(footLine(r), MRP.Font.HudMicro, cx, cy + S(62), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	 
	for i = #tk.events, 1, -1 do
		local ev = tk.events[i]
		local e = now - ev.t0
		if e > EVENT_LIFE then
			table.remove(tk.events, i)
		else
			surface.SetAlphaMultiplier(a * (1 - e / EVENT_LIFE))
			local col = MRP.Color[ev.def.col] or MRP.Color.OverlayText
			hudText(MRP.Upper(ev.def.text), MRP.Font.HudValue,
				cx + ev.dx * S(170), cy - S(40) - e * S(80) * pop(e, 0.3), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	surface.SetAlphaMultiplier(1)
end

 
 
 

local SK_COVERED = "mrp_cascadeur.covered"
local covered = { on = true, n = 0 }

local function stickerCovered(text, col, font, tw, on)
	local St = MRP.Sticker
	local d = MRP.SH(26)
	local gap = MRP.SH(8)
	local x = math.floor((ScrW() - (d + gap + tw)) / 2)
	local cy = ScrH() - S(150) + S(17)
	local age = St.Since(SK_COVERED)

	local p = St.Push(x + d / 2, cy, 1 + 0.35 * St.Bounce(age, 0.35), age < 0.4 and 12 * math.sin(age * 30) * (1 - age / 0.4) or 0)
	St.Icon("shield", x + d / 2, cy, d, on and MRP.Color.Primary or MRP.Color.OverlayBg)
	St.Pop(p)

	St.Text(text, font, x + d + gap, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawCovered(ply)
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= B.CarnetClass then return end

	local left = ply:GetNW2Float("mrpCascadeNext", 0) - CurTime()
	local text, col
	if left > 0 then
		text, col = ("Prochain accident dans %d s"):format(math.ceil(left)), MRP.Color.OverlayMuted
	else
		text, col = "Assuré : chocs et chutes deviennent des sinistres", MRP.Color.OverlayText
	end

	local n = ply:GetNW2Int("mrpCascadeClaims", 0)
	if n > 0 then text = text .. (", %d sinistre%s à déclarer"):format(n, n > 1 and "s" or "") end

	local font = MRP.Font.HudStrong
	local tw = MRP.TextWidth(text, font)

	 
	 
	 
	if MRP.Sticker and MRP.Draw.Screen then
		local on = left <= 0
		if (on and not covered.on) or n > covered.n then MRP.Sticker.Mark(SK_COVERED) end
		covered.on, covered.n = on, n
		MRP.Draw.Screen(stickerCovered, text, col, font, tw, on)
		return
	end

	local ph = S(34)
	local pw = tw + S(MRP.Space.LG) * 2
	local x, y = math.floor((ScrW() - pw) / 2), ScrH() - S(150)

	MRP.Draw.RoundedBox(x, y, pw, ph, ph / 2, MRP.Color.OverlayBg)
	draw.SimpleText(text, font, x + pw / 2, y + ph / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local lastFrame = RealTime()

hook.Add("HUDPaint", "MRP_Cascadeur.HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local now = RealTime()
	local dt = math.min(now - lastFrame, 0.05)
	lastFrame = now

	if B.FlightRagdoll(ply) then
		if not ticket or ticket.result then startTicket(ply:GetNW2String("mrpCascadeKind", "")) end
		ticket.lastFlight = now
	elseif ticket and not ticket.result and now - ticket.lastFlight > 2 then
		 
		ticket = nil
	end

	if ticket then
		drawTicket(ply, now, dt)
		return
	end

	if ply:Alive() and B.IsStuntman(ply) then drawCovered(ply) end
end)

 
 
 

local COUNT, HOLD, FADE = 1.4, 4.6, 0.6
local SND_COUNT = "modernlyrp/heist/cash_count_01.ogg"
local SND_DONE = "gmodtower/misc/money.ogg"

local pay, bills

net.Receive("mrp_cascadeur.Paid", function()
	local t = MRP.Net.ReadTable(4000)
	if not istable(t) or not tonumber(t.amount) then return end

	pay = { amount = math.max(0, math.floor(t.amount)), n = tonumber(t.n) or 1, refused = tonumber(t.refused) or 0,
		line = isstring(t.line) and t.line or "", warn = t.warn == true, t0 = RealTime(), done = false }
	bills = {}

	surface.PlaySound(SND_COUNT)
end)


 
local function bump(t, strength)
	if t < 0 or t > 0.6 then return 1 end
	return 1 + strength * math.exp(-t * 9) * math.cos(t * 26)
end

local function rain(cx, cy)
	for i = 1, 22 do
		local a = math.rad(math.random(200, 340))
		local sp = math.Rand(S(260), S(620))
		bills[i] = {
			x = cx + math.Rand(-S(60), S(60)), y = cy,
			vx = math.cos(a) * sp, vy = math.sin(a) * sp,
			rot = math.random(0, 359), vr = math.Rand(-360, 360),
			w = S(math.random(46, 60)),
		}
	end
end

local function drawBills(dt, a)
	if not bills or #bills == 0 then return end
	local g = S(1400)

	draw.NoTexture()
	for _, b in ipairs(bills) do
		b.vy = b.vy + g * dt
		b.vx = b.vx * (1 - dt * 0.8)
		b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
		b.rot = b.rot + b.vr * dt

		local h = b.w * 0.5
		 
		local w = b.w * math.abs(math.cos(math.rad(b.rot * 1.7)))

		surface.SetDrawColor(MRP.Color.Money.r, MRP.Color.Money.g, MRP.Color.Money.b, 255 * a)
		surface.DrawTexturedRectRotated(b.x, b.y, math.max(w, 2), h, b.rot)
		surface.SetDrawColor(MRP.Color.OverlayInk.r, MRP.Color.OverlayInk.g, MRP.Color.OverlayInk.b, 90 * a)
		surface.DrawTexturedRectRotated(b.x, b.y, math.max(w * 0.3, 1), h * 0.5, b.rot)
	end
end

local last = RealTime()

hook.Add("HUDPaint", "MRP_Cascadeur.Payout", function()
	local now = RealTime()
	local dt = math.min(now - last, 0.05)
	last = now

	if not pay then return end

	local age = now - pay.t0
	if age > HOLD + FADE then
		pay, bills = nil, nil
		return
	end

	local a = math.Clamp(math.min(age * 6, (HOLD + FADE - age) / FADE), 0, 1)
	local cx, cy = ScrW() / 2, ScrH() * 0.36

	 
	local k = math.Clamp(age / COUNT, 0, 1)
	local shown = math.floor(pay.amount * (1 - (1 - k) ^ 3))

	if k >= 1 and not pay.done then
		pay.done = true
		surface.PlaySound(SND_DONE)
		rain(cx, cy)
	end

	drawBills(dt, a)

	surface.SetAlphaMultiplier(a)

	hudText(MRP.Upper(pay.n > 1 and ("%d sinistres indemnisés"):format(pay.n) or "Sinistre indemnisé"),
		MRP.Font.HudTitle, cx, cy - S(84), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	local scale = bump(age, 0.55) * (pay.done and bump(age - COUNT, 0.3) or 1)
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Scale(Vector(scale, scale, 1))
	m:Translate(Vector(-cx, -cy, 0))

	cam.PushModelMatrix(m, true)
		MRP.Draw.TextGradient("+" .. MRP.Money(shown), MRP.FontCustom(104, "extrabold"), cx, cy, MRP.Grad.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.PopModelMatrix()

	if pay.line ~= "" then
		hudText(pay.line, MRP.Font.HudText, cx, cy + S(74), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local foot = {}
	if pay.refused > 0 then foot[#foot + 1] = ("%d dossier%s refusé%s"):format(pay.refused, pay.refused > 1 and "s" or "", pay.refused > 1 and "s" or "") end
	if pay.warn then foot[#foot + 1] = "Le service fraude vous a à l'œil" end
	if #foot > 0 then
		hudText(table.concat(foot, " - "), MRP.Font.HudMicro, cx, cy + S(102), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(1)
end)

 
 
 
 
 
 
 
 

local SHAKE = { [2] = 6, [4] = 9, [5] = 11 }

local flashAt = 0

addBurst = function(id)
	if SHAKE[id] and B.Shake then B.Shake(SHAKE[id], 0.35) end
	if id == 5 then flashAt = RealTime() end
end

local function drawDizzy(now)
	local left = (B.DizzyUntil or 0) - now
	if left <= 0 then return end

	local a = math.Clamp(left / 0.5, 0, 1)
	local cx, cy = ScrW() / 2, ScrH() * 0.4
	surface.SetAlphaMultiplier(a)
	for i = 0, 2 do
		local ang = now * 4 + i * math.pi * 2 / 3
		 
		local depth = (math.sin(ang) + 1) / 2
		local size = S(18 + 12 * depth)
		MRP.Icon("star", cx + math.cos(ang) * S(90) - size / 2, cy + math.sin(ang) * S(24) - size / 2, size, MRP.Color.Warning)
	end
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "MRP_Cascadeur.Comic", function()
	local now = RealTime()

	 
	local f = now - flashAt
	if f < 0.09 then
		local p = MRP.Brand and MRP.Brand.Paper or MRP.Color.OverlayText
		surface.SetDrawColor(p.r, p.g, p.b, 90 * (1 - f / 0.09))
		surface.DrawRect(0, 0, ScrW(), ScrH())
	end

	drawDizzy(now)
end)

