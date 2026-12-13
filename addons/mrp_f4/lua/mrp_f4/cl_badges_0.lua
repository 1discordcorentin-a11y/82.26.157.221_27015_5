-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_badges.lua





















local B = MRP_F4.Badges

local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min
local SetDrawColor, DrawPoly, NoTexture = surface.SetDrawColor, surface.DrawPoly, draw.NoTexture

 
 
 

 
 
 
local bufs = {}

local function buf(n)
	local b = bufs[n]

	if not b then
		b = {}
		for i = 1, n do b[i] = { x = 0, y = 0 } end
		bufs[n] = b
	end

	return b
end

local function fillPoly(b, col)
	local n, area = #b, 0

	for i = 1, n do
		local p, q = b[i], b[i % n + 1]
		area = area + (p.x * q.y - q.x * p.y)
	end

	if area < 0 then
		for i = 1, math.floor(n / 2) do
			local p, q = b[i], b[n - i + 1]
			p.x, q.x = q.x, p.x
			p.y, q.y = q.y, p.y
		end
	end

	 
	 
	 
	NoTexture()
	SetDrawColor(col.r, col.g, col.b, col.a)
	DrawPoly(b)
end

local function tri(ax, ay, bx, by, cx, cy, col)
	local b = buf(3)
	b[1].x, b[1].y = ax, ay
	b[2].x, b[2].y = bx, by
	b[3].x, b[3].y = cx, cy
	fillPoly(b, col)
end

local function quad(ax, ay, bx, by, cx, cy, dx, dy, col)
	local b = buf(4)
	b[1].x, b[1].y = ax, ay
	b[2].x, b[2].y = bx, by
	b[3].x, b[3].y = cx, cy
	b[4].x, b[4].y = dx, dy
	fillPoly(b, col)
end

 
local function burst(cx, cy, rx, ry, n, spike, phase, col)
	local ring = buf(n * 2)
	local step = pi / n

	for i = 1, n * 2 do
		local a = phase + (i - 1) * step
		ring[i].x, ring[i].y = cx + cos(a) * rx, cy + sin(a) * ry
	end

	fillPoly(ring, col)

	 
	for i = 1, n do
		local a0 = phase + (2 * i - 2) * step
		local a1 = a0 + step
		local a2 = a1 + step

		tri(cx + cos(a0) * rx, cy + sin(a0) * ry,
			cx + cos(a1) * (rx + spike), cy + sin(a1) * (ry + spike),
			cx + cos(a2) * rx, cy + sin(a2) * ry, col)
	end
end

local function darker(col, k)
	return Color(col.r * k, col.g * k, col.b * k, col.a)
end

 
 
 

local MAT, VEC, ANG = Matrix(), Vector(), Angle()

 
 
local function push(px, py, ang, scale)
	MAT:Identity()
	VEC:SetUnpacked(px, py, 0)
	MAT:Translate(VEC)
	ANG:SetUnpacked(0, ang, 0)
	MAT:Rotate(ANG)
	VEC:SetUnpacked(scale, scale, 1)
	MAT:Scale(VEC)
	VEC:SetUnpacked(-px, -py, 0)
	MAT:Translate(VEC)

	cam.PushModelMatrix(MAT, true)
end

 
 
 
 
 
 
 

local S = MRP.S
local STYLE = {}

local function inkOf(badge, T) return badge.light and T.Ink or T.Paper end

 
 
local function burstRx(st, text, font)
	local ry = S(st.ry)
	local half = S(MRP.FontSize and MRP.FontSize.Sticker or 13) * 0.36
	local k = 1 / math.sqrt(math.max(0.2, 1 - (half / ry) ^ 2))

	return MRP.TextWidth(text, font) / 2 * k + S(st.padX)
end

STYLE.eclat = {
	size = function(st, text, font)
		local e = S(st.spike + MRP.JobBadge.Border)
		return (burstRx(st, text, font) + e) * 2, (S(st.ry) + e) * 2
	end,
	motion = function(st, t)
		return st.tilt, 1 + st.pulse * sin(t * 2 * pi * st.pulseHz)
	end,
	draw = function(st, cx, cy, t, badge, font, T)
		local bd = S(T.Border)
		local phase = math.rad(t * st.spin)
		local rx, ry = burstRx(st, badge.text, font), S(st.ry)

		burst(cx, cy, rx + bd, ry + bd, st.spikes, S(st.spike) + bd * 0.6, phase, T.Paper)
		burst(cx, cy, rx, ry, st.spikes, S(st.spike), phase, badge.col)

		MRP.Draw.Text(badge.text, font, cx, cy, inkOf(badge, T), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
}

local function pillSize(st, text, font)
	local bd = S(MRP.JobBadge.Border)
	return MRP.TextWidth(text, font) + S(st.padX) * 2 + bd * 2, S(st.h) + bd * 2
end

STYLE.pastille = {
	size = pillSize,
	motion = function(st, t)
		return st.tilt + st.wobble * sin(t * 2 * pi * st.wobbleHz), 1
	end,
	draw = function(st, cx, cy, t, badge, font, T)
		local bd = S(T.Border)
		local w, h = MRP.TextWidth(badge.text, font) + S(st.padX) * 2, S(st.h)
		local x, y = cx - w / 2, cy - h / 2

		 
		local ox, oy = x + h / 2, cy
		local d = h / 2 + bd + S(st.lineGap)
		local stroke = S(st.lineW or 2.5)

		for j = 1, st.lines do
			local k = (j - (st.lines + 1) / 2)
			local a = pi + k * 0.55
			local len = S(st.lineLen) * (0.55 + 0.45 * sin(t * 6 + j * 1.7))

			MRP.Draw.Stroke(ox + cos(a) * d, oy + sin(a) * d,
				ox + cos(a) * (d + len), oy + sin(a) * (d + len), stroke, badge.col, true)
		end

		MRP.Draw.RoundedBox(x - bd, y - bd, w + bd * 2, h + bd * 2, (h + bd * 2) / 2, T.Paper)
		MRP.Draw.RoundedBox(x, y, w, h, h / 2, badge.col)
		MRP.Draw.Text(badge.text, font, cx, cy, inkOf(badge, T), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
}

STYLE.tampon = {
	size = pillSize,
	motion = function(st, t)
		local scale = 1

		 
		local p = (t % st.thumpEvery) / 0.22
		if p < 1 then scale = scale + st.thump * sin(p * pi) end

		return st.tilt, scale
	end,
	 
	slam = true,
	draw = function(st, cx, cy, t, badge, font, T)
		local bd = S(T.Border)
		local w, h = MRP.TextWidth(badge.text, font) + S(st.padX) * 2, S(st.h)
		local x, y = cx - w / 2, cy - h / 2
		local r = S(st.r)
		local inset = S(st.inset)
		local ink = inkOf(badge, T)

		MRP.Draw.RoundedBox(x - bd, y - bd, w + bd * 2, h + bd * 2, r + bd, T.Paper)
		MRP.Draw.RoundedBox(x, y, w, h, r, badge.col)
		MRP.Draw.Outline(x + inset, y + inset, w - inset * 2, h - inset * 2, max(1, r - inset / 2),
			S(1), MRP.Alpha(ink, 110))
		MRP.Draw.Text(badge.text, font, cx, cy, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
}

STYLE.banderole = {
	size = function(st, text, font)
		local bd = S(MRP.JobBadge.Border)
		return MRP.TextWidth(text, font) + S(st.padX) * 2 + S(st.tail) * 2 + bd * 2,
			S(st.h) + bd * 2 + S(st.flap) * 2 + S(3)
	end,
	motion = function(st)
		return st.tilt, 1
	end,
	draw = function(st, cx, cy, t, badge, font, T)
		local bd = S(T.Border)
		local w, h = MRP.TextWidth(badge.text, font) + S(st.padX) * 2, S(st.h)

		cy = cy + S(st.bob) * sin(t * 2 * pi * st.flapHz * 0.5)

		local x, y = cx - w / 2, cy - h / 2
		local tail, notch = S(st.tail), S(st.notch)
		local drop, tuck = S(3), S(3)
		local back = darker(badge.col, 0.78)

		 
		 
		for side = -1, 1, 2 do
			local f = S(st.flap) * sin(t * 2 * pi * st.flapHz + (side > 0 and pi or 0))
			local inner = side < 0 and x + tuck or x + w - tuck
			local outer = inner + side * (tail + tuck)
			local top, bot = y + drop + f, y + h + drop + f
			local mid = (top + bot) / 2

			quad(inner, y + drop, outer, top, outer - side * notch, mid, inner, mid, back)
			quad(inner, mid, outer - side * notch, mid, outer, bot, inner, y + h + drop, back)
		end

		MRP.Draw.RoundedBox(x - bd, y - bd, w + bd * 2, h + bd * 2, S(3) + bd, T.Paper)
		MRP.Draw.RoundedBox(x, y, w, h, S(3), badge.col)
		MRP.Draw.Text(badge.text, font, cx, cy, inkOf(badge, T), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
}

B.Styles = STYLE

 
 
 

local function outBack(x)
	if MRP.Ease and MRP.Ease.OutBack then return MRP.Ease.OutBack(x) end

	local c1 = 1.70158
	return 1 + (c1 + 1) * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function outCubic(x) return 1 - (1 - x) ^ 3 end

 
local function shown(card)
	if not card:IsVisible() then return false end

	local grid = card:GetParent()

	return not IsValid(grid) or grid:IsVisible()
end

 
 
 
 
function B.PaintOver(canvas, cards)
	local T = MRP.JobBadge
	if not T or not T.Styles or not cards then return end

	local now = RealTime()
	local ox, oy = canvas:LocalToScreen(0, 0)
	local font = MRP.Font.Sticker or MRP.Font.Label
	local filtered = false

	 
	if MRP.Vif and MRP.Vif.On() then
		for _, card in ipairs(cards) do
			local list = canvas:GetParent()
			local _, top = IsValid(list) and list:LocalToScreen(0, 0) or 0, 0
			if IsValid(list) then top = select(2, list:LocalToScreen(0, 0)) end

			 
			 
			if IsValid(card) and card.m_selected and shown(card) and select(2, card:LocalToScreen(0, 0)) >= top then
				local sx, sy = card:LocalToScreen(0, 0)
				local fx = MRP.VifStyle and MRP.VifStyle.Fx or {}

				card.m_vifSelAt = card.m_vifSelAt or now
				local size = (fx.CardSpark or 22) * MRP.Vif.Ease.pop(math.min(1, (now - card.m_vifSelAt) / 0.3))

				MRP.Vif.WithPanel(canvas, MRP.Draw.Spark, sx - ox, sy - oy, size)
			elseif IsValid(card) then
				card.m_vifSelAt = nil
			end
		end
	end

	for _, card in ipairs(cards) do
		local badge = IsValid(card) and shown(card) and B.Of(card.m_job) or nil
		local st = badge and T.Styles[badge.style]
		local style = badge and STYLE[badge.style]
		local id = badge and badge.id

		 
		if card.m_badgeId ~= id then
			card.m_badgeId = id
			card.m_badgeT0 = nil
		end

		if st and style then
			 
			 
			if not card.m_badgeT0 then
				local seq = canvas.m_badgeSeq or 0

				if not canvas.m_badgeSeqAt or now - canvas.m_badgeSeqAt > 0.25 then seq = 0 end

				card.m_badgeT0 = now + seq * T.Stagger
				canvas.m_badgeSeq, canvas.m_badgeSeqAt = seq + 1, now
			end

			local age = now - card.m_badgeT0
			local pop = math.Clamp(age / T.Pop, 0, 1)

			if age >= 0 then
				if not filtered then
					filtered = true
					render.PushFilterMag(TEXFILTER.ANISOTROPIC)
					render.PushFilterMin(TEXFILTER.ANISOTROPIC)
				end

				local bw, bh = style.size(st, badge.text, font)

				 
				local sx, sy = card:LocalToScreen(0, 0)
				local cx = sx - ox + card:GetWide() - bw / 2 + S(T.Out)
				local cy = sy - oy + S(T.Down)

				local hover = MRP.Motion(card, "badgeHover", card:IsHovered() and 1 or 0, MRP.Speed.Fast)
				local ang, scale = style.motion(st, now, age)
				local alpha = card.m_muted and T.Muted or 1

				if style.slam then
					scale = scale * (st.slam + (1 - st.slam) * outCubic(pop))
					alpha = alpha * pop
				else
					scale = scale * outBack(pop)
				end

				scale = scale * (1 + T.Hover * hover)
				ang = ang + hover * 4 * sin(now * 14)

				surface.SetAlphaMultiplier(alpha)
				push(ox + cx, oy + cy, ang, max(scale, 0.01))
					style.draw(st, cx, cy, now, badge, font, T)
				cam.PopModelMatrix()
				surface.SetAlphaMultiplier(1)
			end
		end
	end

	if filtered then
		render.PopFilterMin()
		render.PopFilterMag()
	end
end

 
 
 
 
 
function B.DrawAt(panel, badge, lx, ly, scale)
	local T = MRP.JobBadge
	local st = T and T.Styles and badge and T.Styles[badge.style]
	local style = badge and STYLE[badge.style]

	if not st or not style then return end

	local now = RealTime()
	local font = MRP.Font.Sticker or MRP.Font.Label
	local sx, sy = panel:LocalToScreen(0, 0)
	local ang, s = style.motion(st, now, 1)

	render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)

	local clipped = DisableClipping(true)

	push(sx + lx, sy + ly, ang, math.max(s * (scale or 1), 0.01))
		style.draw(st, lx, ly, now, badge, font, T)
	cam.PopModelMatrix()

	DisableClipping(clipped)

	render.PopFilterMin()
	render.PopFilterMag()
end

 
function B.SizeOf(badge)
	local T = MRP.JobBadge
	local st = T and T.Styles and T.Styles[badge.style]
	local style = STYLE[badge.style]

	if not st or not style then return 0, 0 end

	return style.size(st, badge.text, MRP.Font.Sticker or MRP.Font.Label)
end

