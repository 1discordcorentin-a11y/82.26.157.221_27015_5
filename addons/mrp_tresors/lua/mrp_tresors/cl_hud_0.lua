-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/cl_hud.lua















local B = MRP_Tresors
local Fx = MRP.Fx

local function S(n) return MRP.S(n) end

 
local BAG_Y = 104

local shown = 0

local function nearestSite(ply)
	local best, bestD, inside
	local p = ply:GetPos()
	for _, s in ipairs(B.SiteList) do
		local dx, dy = p.x - s.pos.x, p.y - s.pos.y
		local d = math.sqrt(dx * dx + dy * dy)
		if d <= s.radius then inside = s end
		local edge = math.max(0, d - s.radius)
		if not bestD or edge < bestD then best, bestD = s, edge end
	end
	return best, bestD, inside
end

 
local function nearestMark(ply)
	local best, bestD
	local p = ply:GetPos()
	for _, m in pairs(B.Marks or {}) do
		if not m.foundT and not m.goneT then
			local d = m.g.pos:DistToSqr(p)
			if d < 200 * 200 and (not bestD or d < bestD) then best, bestD = m, d end
		end
	end
	return best
end

local function rarityColor(r)
	return (MRP.Color.Rarity and MRP.Color.Rarity[r]) or MRP.Color.OverlayText
end

 
 
 

local DEPTHS = { "Surface", "Mi-profondeur", "Profond" }

local function dial(cx, cy, r, s, here, scanning, now)
	local C = MRP.Color
	MRP.Draw.Circle(cx, cy, r, C.Overlay)
	for i = 1, 3 do
		MRP.Draw.Arc(cx, cy, r * i / 3, 1.5, 0, 360, ColorAlpha(C.OverlayText, 40))
	end

	 
	if scanning then
		local a = (now * 240) % 360
		MRP.Draw.Arc(cx, cy, r - 2, r - 4, a - 70, a, ColorAlpha(C.Accent, 40 + 120 * s))
		local rad = math.rad(a)
		MRP.Draw.Stroke(cx, cy, cx + math.cos(rad) * (r - 3), cy + math.sin(rad) * (r - 3), 2, C.Accent)
	end

	 
	local log = B.BeepLog
	local last = log[#log]
	local k = last and math.Clamp(1 - (now - last.t) / 0.35, 0, 1) or 0
	local core = r * (0.16 + 0.22 * (last and last.s or 0) * k)
	MRP.Draw.Circle(cx, cy, core, here and MRP.Brand.Coral or ColorAlpha(C.Accent, 120 + 135 * k))
	if here then
		local w = (now * 2.2) % 1
		MRP.Draw.Arc(cx, cy, r * (0.35 + 0.65 * w), 3, 0, 360, ColorAlpha(MRP.Brand.Coral, 255 * (1 - w)))
	end
end

 
 
local SPAN, STEPS = 3, 64

local function scope(x, y, w, h, now, here)
	local C = MRP.Color
	MRP.Draw.RoundedBox(x, y, w, h, S(6), C.Overlay)
	local mid = y + h / 2
	local log = B.BeepLog
	local px, py
	for i = 0, STEPS do
		local t = now - SPAN + SPAN * i / STEPS
		local v = 0
		for _, b in ipairs(log) do
			local age = t - b.t
			if age >= 0 and age < 0.45 then
				v = v + math.sin(age * 70) * math.exp(-age * 9) * (0.25 + 0.75 * b.s)
			end
		end
		v = math.Clamp(v, -1, 1)
		local nx, ny = x + w * i / STEPS, mid - v * (h / 2 - S(4))
		if px then
			MRP.Draw.Stroke(px, py, nx, ny, S(2), here and MRP.Brand.Coral or ColorAlpha(C.OverlayText, 200), false)
		end
		px, py = nx, ny
	end
end

local stickerPanel

local function drawPanel(ply, dt)
	local C = MRP.Color
	local s, st = B.LiveSignal()
	local now = RealTime()
	local scanning = B.LocalScanning()
	shown = shown + (s - shown) * math.min(1, dt * 10)
	local here = scanning and st.here and s > 0

	if stickerPanel and MRP.Sticker then return stickerPanel(ply, s, st, now, scanning, here) end

	local W, H = S(520), S(132)
	 
	local x, y = math.floor((ScrW() - W) / 2), ScrH() - S(BAG_Y) - S(10) - H

	 
	local pop = st.hereT and here and Fx.Pop(now - st.hereT, 0.12) or 1
	local cx, cy = x + W / 2, y + H / 2
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Scale(Vector(pop, pop, 1))
	m:Translate(Vector(-cx, -cy, 0))
	cam.PushModelMatrix(m, true)

	MRP.Draw.RoundedBox(x, y, W, H, S(14), C.OverlayBg)
	if here then MRP.Draw.Outline(x, y, W, H, S(14), S(2), ColorAlpha(MRP.Brand.Coral, 160 + 95 * math.abs(math.sin(now * 6)))) end

	local r = S(48)
	dial(x + S(18) + r, y + H / 2, r, shown, here, scanning, now)

	local lx = x + S(18) + r * 2 + S(20)
	local lw = x + W - S(18) - lx

	 
	local title, col
	if not scanning then
		title, col = "Tenez le clic pour balayer le sol", C.OverlaySoft
	elseif here then
		title, col = "Ça sonne en continu - creusez sur la marque", MRP.Brand.Coral
	elseif s > 0.005 then
		title = s > 0.5 and "Signal fort, vous chauffez" or s > 0.15 and "Signal moyen, approchez" or "Signal faible, quelque chose par là"
		col = C.OverlayText
	else
		title, col = "Rien à portée - continuez de balayer", C.OverlayMuted
	end
	draw.SimpleText(MRP.Upper(title), MRP.Font.HudMicro, lx, y + S(16), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	 
	scope(lx, y + S(38), lw, S(36), now, here)
	local gy, gh = y + S(84), S(10)
	MRP.Draw.RoundedBox(lx, gy, lw, gh, gh / 2, C.Overlay)
	if shown > 0.01 then
		MRP.Draw.GradientRounded(lx, gy, math.max(gh, lw * math.min(1, shown)), gh, gh / 2, MRP.Grad.Brand)
	end

	 
	local by = y + S(104)
	local depth = (scanning and s > 0.005) and st.depth or 0
	local bx = lx
	for i = 1, 3 do
		local label = DEPTHS[i]
		local tw = MRP.TextWidth(label, MRP.Font.HudMicro) + S(16)
		local on = depth == i
		MRP.Draw.RoundedBox(bx, by, tw, S(18), S(9), on and C.Accent or C.Overlay)
		draw.SimpleText(label, MRP.Font.HudMicro, bx + tw / 2, by + S(9), on and MRP.Brand.Ink or C.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		bx = bx + tw + S(6)
	end

	local mark = nearestMark(ply)
	if mark and mark.frac > 0 and mark.need and mark.need > 0 then
		local done = math.floor(mark.frac * mark.need + 0.01)
		local pr = S(5)
		local px = x + W - S(18) - pr
		for i = mark.need, 1, -1 do
			local fill = i <= done
			local hit = fill and mark.hitT and i == done and Fx.Pop(now - mark.hitT, 0.5) or 1
			MRP.Draw.Circle(px, by + S(9), pr * hit, fill and MRP.Brand.Coral or C.Overlay)
			px = px - pr * 2 - S(5)
		end
		draw.SimpleText("PELLETÉES", MRP.Font.HudMicro, px - S(2), by + S(9), C.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	cam.PopModelMatrix()
end

 
 
 

local ARROW

local function bagLine(ply, now)
	local C = MRP.Color
	local bag = B.BagState
	local n = #bag.items
	local full = n >= bag.max

	local site, edge, inside = nearestSite(ply)
	local text
	if full then
		text = "Sac plein - passez chez l'antiquaire"
	elseif inside then
		text = inside.name
	elseif site then
		text = ("%s à %d m"):format(site.name, math.ceil(edge * 0.01905))
	else
		text = "Aucun site de fouille ouvert"
	end
	if n > 0 and not full then text = ("Environ %s - %s"):format(MRP.Money(bag.value), text) end

	local font = MRP.Font.HudStrong
	local slot, gap = S(12), S(4)
	local slotsW = bag.max * (slot + gap) - gap
	local arrowW = (site and not inside and not full) and S(26) or 0
	local tw = MRP.TextWidth(text, font)
	local ph = S(34)
	local pw = S(16) + slotsW + S(14) + tw + arrowW + S(16)
	local x = math.floor((ScrW() - pw) / 2)
	local y = ScrH() - S(BAG_Y)

	MRP.Draw.RoundedBox(x, y, pw, ph, ph / 2, C.OverlayBg)

	 
	local sx = x + S(16)
	for i = 1, bag.max do
		local it = bag.items[i]
		local sc = (it and i == n and bag.popT) and Fx.Pop(now - bag.popT, 0.8) or 1
		local sz = slot * sc
		local col = it and rarityColor(it.find.rarete) or C.Overlay
		MRP.Draw.RoundedBox(sx + (slot - sz) / 2, y + (ph - sz) / 2, sz, sz, S(3), col)
		sx = sx + slot + gap
	end

	local tx = sx + S(10)
	draw.SimpleText(text, font, tx, y + ph / 2, full and C.Warning or C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	if arrowW > 0 then
		ARROW = ARROW or (MRP.Icons and MRP.Icons.arrowup)
		local to = site.pos - ply:GetPos()
		local yaw = math.NormalizeAngle(to:Angle().y - ply:EyeAngles().y)
		local ax, ay = tx + tw + S(8) + arrowW / 2, y + ph / 2
		if ARROW and not ARROW:IsError() then
			surface.SetMaterial(ARROW)
			surface.SetDrawColor(C.Accent)
			surface.DrawTexturedRectRotated(ax, ay, S(18), S(18), yaw)
		else
			local rad = math.rad(-yaw - 90)
			MRP.Draw.Stroke(ax, ay, ax + math.cos(rad) * S(9), ay + math.sin(rad) * S(9), S(3), C.Accent)
		end
	end
end

 
 
 
 
 
 
 
 
 

local SK_HERE = "mrp_tresors.here"
local wasHere = false








local function panelBox(x, y, w, h, here, now)
	local C = MRP.Color
	local r = S(MRP.Radius.MD)
	local b = math.max(1, math.Round(S(MRP.Stroke.Hair)))

	MRP.Draw.RoundedBox(x, y, w, h, r, C.OverlayGlass)

	local edge = here and MRP.Alpha(MRP.Brand.Coral, 160 + 95 * math.abs(math.sin(now * 6))) or C.OverlayTrack
	MRP.Draw.Outline(x, y, w, h, r, here and b * 2 or b, edge)
end

local function stickerDial(cx, cy, r, s, here, scanning, now)
	local St = MRP.Sticker
	local C = MRP.Color

	St.Circle(cx, cy, r, C.OverlayBg)
	for i = 1, 2 do
		MRP.Draw.Arc(cx, cy, r * i / 3, 1.5, 0, 360, MRP.Alpha(C.OverlayText, 40))
	end

	if scanning then
		local a = (now * 240) % 360
		MRP.Draw.Arc(cx, cy, r - 2, r - 4, a - 70, a, MRP.Alpha(C.Accent, 40 + 120 * s))
		local rad = math.rad(a)
		MRP.Draw.Stroke(cx, cy, cx + math.cos(rad) * (r - 3), cy + math.sin(rad) * (r - 3), 2, C.Accent)
	end

	local log = B.BeepLog
	local last = log[#log]
	local k = last and math.Clamp(1 - (now - last.t) / 0.35, 0, 1) or 0
	local core = r * (0.16 + 0.22 * (last and last.s or 0) * k)
	St.Circle(cx, cy, core, here and MRP.Brand.Coral or MRP.Alpha(C.Accent, 120 + 135 * k))
	if here then
		local w = (now * 2.2) % 1
		MRP.Draw.Arc(cx, cy, r * (0.35 + 0.65 * w), 3, 0, 360, MRP.Alpha(MRP.Brand.Coral, 255 * (1 - w)))
	end
end







local SCOPE_PAINT = Material("vgui/white")
local SX, SY = {}, {}
local VS = Vector()

local function scopeVertex(x, y, r, g, b, a)
	VS:SetUnpacked(x, y, 0)
	mesh.Position(VS)
	mesh.Color(r, g, b, a)
	mesh.AdvanceVertex()
end

local function scopeBand(x1, y1, x2, y2, half, r, g, b, a)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	local nx, ny = -dy / len * half, dx / len * half
	scopeVertex(x1 - nx, y1 - ny, r, g, b, a)
	scopeVertex(x2 - nx, y2 - ny, r, g, b, a)
	scopeVertex(x2 + nx, y2 + ny, r, g, b, a)
	scopeVertex(x1 + nx, y1 + ny, r, g, b, a)
end

local function stickerScope(x, y, w, h, now, here)
	local C = MRP.Color
	MRP.Sticker.Pill(x, y, w, h, C.OverlayBg)
	local mid = y + h / 2
	local log = B.BeepLog
	local inset = h / 2
	local sw = w - inset * 2
	for i = 0, STEPS do
		local t = now - SPAN + SPAN * i / STEPS
		local v = 0
		for _, b in ipairs(log) do
			local age = t - b.t
			if age >= 0 and age < 0.45 then
				v = v + math.sin(age * 70) * math.exp(-age * 9) * (0.25 + 0.75 * b.s)
			end
		end
		v = math.Clamp(v, -1, 1)
		SX[i], SY[i] = x + inset + sw * i / STEPS, mid - v * (h / 2 - S(5))
	end

	local col = here and MRP.Brand.Coral or MRP.Alpha(C.OverlayText, 200)
	local thick = S(2)

	if not (MRP.Draw.InScreen and MRP.Draw.InScreen() and MRP.Draw.IsSmooth) then
		for i = 1, STEPS do
			MRP.Draw.Stroke(SX[i - 1], SY[i - 1], SX[i], SY[i], thick, col, false)
		end
		return
	end

	 
	 
	local smooth = MRP.Draw.IsSmooth()
	local r, g, b = col.r, col.g, col.b
	local a = col.a * surface.GetAlphaMultiplier()
	local half = thick / 2
	local n = 0
	for i = 1, STEPS do
		local dx, dy = SX[i] - SX[i - 1], SY[i] - SY[i - 1]
		if dx * dx + dy * dy >= 0.0001 then n = n + (smooth and 2 or 1) end
	end
	if n == 0 then return end

	render.SetMaterial(SCOPE_PAINT)
	mesh.Begin(MATERIAL_QUADS, n)
	for i = 1, STEPS do
		local x1, y1, x2, y2 = SX[i - 1], SY[i - 1], SX[i], SY[i]
		local dx, dy = x2 - x1, y2 - y1
		if dx * dx + dy * dy >= 0.0001 then
			if smooth then scopeBand(x1, y1, x2, y2, half + 0.6, r, g, b, a * 0.45) end
			scopeBand(x1, y1, x2, y2, half, r, g, b, a)
		end
	end
	mesh.End()
end

stickerPanel = function(ply, s, st, now, scanning, here)
	local St = MRP.Sticker
	local C = MRP.Color

	if here and not wasHere then St.Mark(SK_HERE) end
	wasHere = here

	local W, H = S(520), S(132)
	local x, y = math.floor((ScrW() - W) / 2), ScrH() - S(BAG_Y) - S(10) - H

	panelBox(x, y, W, H, here, now)

	local r = S(48)
	local dcx, dcy = x + S(18) + r, y + H / 2
	local age = St.Since(SK_HERE)
	local p = St.Push(dcx, dcy, 1 + 0.18 * St.Bounce(age, 0.4), age < 0.45 and 10 * math.sin(age * 32) * (1 - age / 0.45) or 0)
	stickerDial(dcx, dcy, r, shown, here, scanning, now)
	St.Pop(p)

	local lx = x + S(18) + r * 2 + S(20)
	local lw = x + W - S(18) - lx

	local title, col
	if not scanning then
		title, col = "Tenez le clic pour balayer le sol", C.OverlaySoft
	elseif here then
		title, col = "Ça sonne en continu - creusez sur la marque", MRP.Brand.Coral
	elseif s > 0.005 then
		title = s > 0.5 and "Signal fort, vous chauffez" or s > 0.15 and "Signal moyen, approchez" or "Signal faible, quelque chose par là"
		col = C.OverlayText
	else
		title, col = "Rien à portée - continuez de balayer", C.OverlayMuted
	end
	St.Text(MRP.Upper(title), MRP.Font.HudMicro, lx, y + S(16), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	stickerScope(lx, y + S(38), lw, S(36), now, here)
	St.Bar(lx, y + S(82), lw, S(12), math.min(1, shown), here and MRP.Brand.Coral or C.Accent)

	local by = y + S(104)
	local depth = (scanning and s > 0.005) and st.depth or 0
	local bx = lx
	for i = 1, 3 do
		local label = DEPTHS[i]
		local tw = MRP.TextWidth(label, MRP.Font.HudMicro) + S(16)
		local on = depth == i
		St.Pill(bx, by, tw, S(18), on and C.Accent or C.OverlayBg)
		MRP.Draw.Text(label, MRP.Font.HudMicro, bx + tw / 2, by + S(9), on and St.InkOn(C.Accent) or C.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		bx = bx + tw + S(6)
	end

	local mark = nearestMark(ply)
	if mark and mark.frac > 0 and mark.need and mark.need > 0 then
		local done = math.floor(mark.frac * mark.need + 0.01)
		local pr = S(5)
		local px = x + W - S(18) - pr
		for i = mark.need, 1, -1 do
			local fill = i <= done
			local hit = fill and mark.hitT and i == done and Fx.Pop(now - mark.hitT, 0.5) or 1
			St.Circle(px, by + S(9), pr * hit, fill and MRP.Brand.Coral or C.OverlayBg)
			px = px - pr * 2 - S(5)
		end
		St.Text("PELLETÉES", MRP.Font.HudMicro, px - S(2), by + S(9), C.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local bagText = { key = nil, text = "" }

local function stickerBag(ply, now)
	local St = MRP.Sticker
	local C = MRP.Color
	local bag = B.BagState
	local n = #bag.items
	local full = n >= bag.max

	local site, edge, inside = nearestSite(ply)
	local m = site and math.ceil(edge * 0.01905) or -1

	 
	local k = bagText
	if k.n ~= n or k.full ~= full or k.inside ~= inside or k.site ~= site or k.m ~= m or k.value ~= bag.value then
		k.n, k.full, k.inside, k.site, k.m, k.value = n, full, inside, site, m, bag.value
		local text
		if full then
			text = "Sac plein - passez chez l'antiquaire"
		elseif inside then
			text = inside.name
		elseif site then
			text = ("%s à %d m"):format(site.name, m)
		else
			text = "Aucun site de fouille ouvert"
		end
		if n > 0 and not full then text = ("Environ %s - %s"):format(MRP.Money(bag.value), text) end
		k.text = text
	end
	local text = k.text

	local font = MRP.Font.HudStrong
	local slot, gap = S(14), S(5)
	local slotsW = bag.max * (slot + gap) - gap
	local arrowW = (site and not inside and not full) and S(30) or 0
	local tw = MRP.TextWidth(text, font)
	local ph = S(34)
	local pw = slotsW + S(12) + tw + arrowW
	local x = math.floor((ScrW() - pw) / 2)
	local y = ScrH() - S(BAG_Y)
	local cy = y + ph / 2

	panelBox(x - S(12), y, pw + S(24), ph, false, now)

	local sx = x
	for i = 1, bag.max do
		local it = bag.items[i]
		local sc = (it and i == n and bag.popT) and Fx.Pop(now - bag.popT, 0.8) or 1
		St.Circle(sx + slot / 2, cy, slot / 2 * sc, it and rarityColor(it.find.rarete) or C.OverlayBg)
		sx = sx + slot + gap
	end

	local tx = sx - gap + S(12)
	St.Text(text, font, tx, cy, full and C.Warning or C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if arrowW > 0 then
		ARROW = ARROW or (MRP.Icons and MRP.Icons.arrowup)
		local to = site.pos - ply:GetPos()
		local yaw = math.NormalizeAngle(to:Angle().y - ply:EyeAngles().y)
		local ax = tx + tw + S(10) + S(12)
		St.Circle(ax, cy, S(12), C.Accent)
		local ink = St.InkOn(C.Accent)
		if ARROW and not ARROW:IsError() then
			surface.SetMaterial(ARROW)
			surface.SetDrawColor(ink)
			surface.DrawTexturedRectRotated(ax, cy, S(15), S(15), yaw)
		else
			local rad = math.rad(-yaw - 90)
			MRP.Draw.Stroke(ax, cy, ax + math.cos(rad) * S(8), cy + math.sin(rad) * S(8), S(3), ink)
		end
	end
end

 
 
 

local lastFrame = RealTime()

hook.Add("HUDPaint", "MRP_Tresors.HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not B.IsHunter(ply) then return end

	local now = RealTime()
	local dt = math.min(now - lastFrame, 0.05)
	lastFrame = now

	if MRP.Sticker and MRP.Draw.Screen then
		if B.HoldingDetector(ply) then MRP.Draw.Screen(drawPanel, ply, dt) end
		MRP.Draw.Screen(stickerBag, ply, now)
		return
	end

	if B.HoldingDetector(ply) then drawPanel(ply, dt) end
	bagLine(ply, now)
end)

