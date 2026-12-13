-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/cl_annonce.lua














local M = MRP_Mairie

local HOLD = 9
local confetti = {}

local push

net.Receive("mrp_mairie.Annonce", function()
	local a = {
		titre = MRP.Net.ReadString(60),
		texte = MRP.Net.ReadString(M.Limits.Annonce + 40),
		fete = net.ReadBool(),
		son = MRP.Net.ReadString(96),
		hold = net.ReadUInt(6),    
	}

	push(a)
end)

local function lancerConfettis()
	confetti = {}

	local cols = { MRP.Brand.Peach, MRP.Brand.Coral, MRP.Color.Text }

	for i = 1, 90 do
		confetti[i] = {
			x = math.Rand(0, ScrW()), y = math.Rand(-ScrH() * 0.6, 0),
			vy = math.Rand(140, 320), vx = math.Rand(-40, 40),
			r = math.Rand(0, 360), vr = math.Rand(-240, 240),
			s = MRP.SH(math.Rand(5, 9)), col = cols[math.random(#cols)],
		}
	end
end

local function dessinerConfettis(dt)
	for _, c in ipairs(confetti) do
		c.y = c.y + c.vy * dt
		c.x = c.x + c.vx * dt
		c.r = c.r + c.vr * dt

		if c.y < ScrH() + 20 then
			draw.NoTexture()
			surface.SetDrawColor(c.col)
			surface.DrawTexturedRectRotated(c.x, c.y, c.s, c.s * 0.5, c.r)
		end
	end
end

local function layout(a)
	local w = math.min(ScrW() - MRP.SH(40), MRP.SH(420))
	local pad = MRP.SH(12)
	local box = MRP.SH(34)
	local tx = pad + box + MRP.SH(10)

	 
	if a.wrapW ~= w then
		a.lines = MRP.WrapText(a.texte, MRP.Font.HudText, w - tx - pad)
		while #a.lines > 3 do table.remove(a.lines) end
		a.wrapW = w
	end

	local lh = draw.GetFontHeight(MRP.Font.HudText)
	local h = math.max(box + pad * 2, pad * 2 + MRP.SH(14) + #a.lines * lh)

	return w, h, pad, box, tx, lh
end

local function size(card)
	local w, h = layout(card.data)
	return w, h
end








local function paintStickers(St, card, x, y, alpha)
	local current = card.data
	local _, _, pad, box, tx, lh = layout(current)
	local tone = current.fete and MRP.Brand.Peach or MRP.Brand.Coral

	local age = card.age or 99
	local icx, icy = x + pad + box / 2, y + pad + box / 2
	local wiggle = age < 0.5 and 14 * math.sin(age * 30) * (1 - age / 0.5) or 0
	local p = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.4) + 0.3 * (card.pop or 0), wiggle)

	St.Icon(current.fete and "star" or "flag", icx, icy, box, tone, alpha)

	St.Pop(p)

	if age < 0.55 and MRP.Vif and MRP.Vif.Burst then
		MRP.Vif.Burst(icx, icy, age / 0.55, box * 0.75, tone, 8)
	end

	St.Text(MRP.Upper(current.titre), MRP.Font.HudMicro, x + tx, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	for i, l in ipairs(current.lines) do
		St.Text(l, MRP.Font.HudText, x + tx, y + pad + MRP.SH(14) + (i - 1) * lh,
			MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function paint(card, x, y, _, h, alpha)
	 
	local St = MRP.Sticker

	if St and St.Icon and St.Text and St.Push then
		local screen = MRP.Draw.Screen

		if screen then return screen(paintStickers, St, card, x, y, alpha) end

		return paintStickers(St, card, x, y, alpha)
	end

	local current = card.data
	local w, _, pad, box, tx, lh = layout(current)
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 250 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha))

	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Small)

	local iy = y + pad
	MRP.Draw.GradientRounded(x + pad, iy, box, box, MRP.SH(MRP.Radius.MD), MRP.Grad.Brand)
	MRP.Icon(current.fete and "star" or "flag", x + pad + (box - MRP.SH(16)) * 0.5, iy + (box - MRP.SH(16)) * 0.5,
		MRP.SH(16), MRP.Color.OverlayInk)

	surface.SetAlphaMultiplier(1)

	draw.SimpleText(MRP.Upper(current.titre), MRP.Font.HudMicro, x + tx, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	for i, l in ipairs(current.lines) do
		draw.SimpleText(l, MRP.Font.HudText, x + tx, y + pad + MRP.SH(14) + (i - 1) * lh,
			MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function show(card)
	local current = card.data

	 
	if current.son ~= "" and string.match(current.son, "^modernlyrp/[%w_/]+%.wav$") then
		surface.PlaySound(current.son)
	else
		MRP.Play(current.fete and "Brand" or "Info", true)
	end

	if current.fete then
		lancerConfettis()
	end
end

local confettiUntil = 0

function push(a)
	if not MRP.Moment then return end

	MRP.Moment.Push({
		hold = (a.hold or 0) > 0 and a.hold or HOLD,
		data = a,
		size = size,
		paint = paint,
		show = function(card)
			show(card)
			if a.fete then confettiUntil = RealTime() + HOLD end
		end,
	})
end

 
local last = RealTime()

hook.Add("HUDPaint", "MRP_Mairie.Annonce", function()
	local now = RealTime()
	local dt = math.min(now - last, 0.1)
	last = now

	if now > confettiUntil then
		if #confetti > 0 then confetti = {} end
		return
	end

	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end

	dessinerConfettis(dt)
end)

