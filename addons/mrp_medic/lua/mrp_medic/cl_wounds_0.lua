-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_wounds.lua














local M = MRP_Medic
local NW = M.NW

 
 
local DOWN_OVERLAY = "mrp_medic.down"

local function hidden()
	if not MRP.Draw then return true end

	local O = MRP.Overlay
	if not (O and O.Active()) then return false end
	if not (O.Has and O.Has(DOWN_OVERLAY)) then return true end

	for _, name in ipairs(O.List()) do
		if name ~= DOWN_OVERLAY then return true end
	end

	return false
end

local function useKey()
	return MRP.Keys.Bind("+use")
end

M.FxEvents = M.FxEvents or {}








local function SH(n) return MRP.SH(n) end

local function sticker() return MRP.Sticker and MRP.Sticker.Key and MRP.Sticker end

 
local function stickerFrame(x, y, w, h, r)
	local b = SH(0.75)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x - b, y - b, w + b * 2, h + b * 2, r + b, b, MRP.Brand.Paper)
end

 
local function screen(fn)
	if MRP.Draw.Screen then return MRP.Draw.Screen(fn) end
	return fn()
end

 
 
 
 
 
 
 
 
 
 

 
 
 
local BODY = {
	tete = {
		{ ell = { 0, 0.072, 0.050, 0.066 } },
		{ cap = { 0, 0.115, 0.024, 0, 0.170, 0.026 } },
	},
	torse = {
		{ poly = { { -0.060, 0.168 }, { 0.060, 0.168 }, { 0.108, 0.192 }, { 0.112, 0.215 }, { 0.098, 0.285 },
			{ 0.076, 0.395 }, { -0.076, 0.395 }, { -0.098, 0.285 }, { -0.112, 0.215 }, { -0.108, 0.192 } } },
		{ poly = { { -0.076, 0.395 }, { 0.076, 0.395 }, { 0.094, 0.455 }, { 0.092, 0.505 }, { 0.050, 0.540 },
			{ -0.050, 0.540 }, { -0.092, 0.505 }, { -0.094, 0.455 } } },
	},
	bras_g = {
		{ cap = { 0.108, 0.210, 0.032, 0.136, 0.350, 0.025 } },
		{ cap = { 0.136, 0.350, 0.025, 0.152, 0.478, 0.018 } },
		{ cap = { 0.153, 0.492, 0.020, 0.160, 0.540, 0.015 } },
	},
	bras_d = {
		{ cap = { -0.108, 0.210, 0.032, -0.136, 0.350, 0.025 } },
		{ cap = { -0.136, 0.350, 0.025, -0.152, 0.478, 0.018 } },
		{ cap = { -0.153, 0.492, 0.020, -0.160, 0.540, 0.015 } },
	},
	jambe_g = {
		{ cap = { 0.048, 0.520, 0.048, 0.056, 0.720, 0.032 } },
		{ cap = { 0.056, 0.720, 0.032, 0.058, 0.930, 0.021 } },
		{ cap = { 0.058, 0.945, 0.020, 0.074, 0.982, 0.016 } },
	},
	jambe_d = {
		{ cap = { -0.048, 0.520, 0.048, -0.056, 0.720, 0.032 } },
		{ cap = { -0.056, 0.720, 0.032, -0.058, 0.930, 0.021 } },
		{ cap = { -0.058, 0.945, 0.020, -0.074, 0.982, 0.016 } },
	},
	 
	 
	traits = {
		{ cap = { -0.012, 0.188, 0.0035, -0.082, 0.196, 0.0035 } },
		{ cap = { 0.012, 0.188, 0.0035, 0.082, 0.196, 0.0035 } },
		{ cap = { 0, 0.215, 0.003, 0, 0.300, 0.003 } },
		{ cap = { -0.012, 0.300, 0.003, -0.072, 0.292, 0.003 } },
		{ cap = { 0.012, 0.300, 0.003, 0.072, 0.292, 0.003 } },
		{ ell = { 0, 0.420, 0.006, 0.008 } },
		{ cap = { -0.068, 0.478, 0.003, -0.012, 0.528, 0.003 } },
		{ cap = { 0.068, 0.478, 0.003, 0.012, 0.528, 0.003 } },
		{ cap = { -0.070, 0.712, 0.003, -0.044, 0.716, 0.003 } },
		{ cap = { 0.070, 0.712, 0.003, 0.044, 0.716, 0.003 } },
		{ cap = { -0.124, 0.346, 0.0025, -0.146, 0.352, 0.0025 } },
		{ cap = { 0.124, 0.346, 0.0025, 0.146, 0.352, 0.0025 } },
	},
}

local CELLS = { tete = 1, torse = 2, bras_g = 3, bras_d = 4, jambe_g = 5, jambe_d = 6, traits = 7 }
local NCELL = 8

 
local MARK = {
	tete = { 0.012, 0.064 }, torse = { 0.030, 0.300 }, bras_g = { 0.140, 0.395 },
	bras_d = { -0.140, 0.395 }, jambe_g = { 0.056, 0.640 }, jambe_d = { -0.056, 0.640 },
}

local function arcPts(out, cx, cy, r, a0, a1, seg)
	for i = 0, seg do
		local a = a0 + (a1 - a0) * i / seg
		out[#out + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
end

 
local function shapePolys(sh, ox, oy, k)
	local out = {}

	if sh.ell then
		local e = sh.ell
		local seg = 48
		for i = 0, seg - 1 do
			local a = i / seg * math.pi * 2
			out[#out + 1] = { x = ox + (e[1] + math.cos(a) * e[3]) * k, y = oy + (e[2] + math.sin(a) * e[4]) * k }
		end
	elseif sh.poly then
		for _, p in ipairs(sh.poly) do out[#out + 1] = { x = ox + p[1] * k, y = oy + p[2] * k } end
	elseif sh.cap then
		local c = sh.cap
		local x1, y1, r1 = ox + c[1] * k, oy + c[2] * k, c[3] * k
		local x2, y2, r2 = ox + c[4] * k, oy + c[5] * k, c[6] * k
		local dx, dy = x2 - x1, y2 - y1
		local len = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
		local th = math.atan2(dy, dx)
		local phi = math.asin(math.Clamp((r1 - r2) / len, -0.99, 0.99))
		local half = math.pi / 2 + phi

		arcPts(out, x2, y2, r2, th - half, th + half, 16)
		arcPts(out, x1, y1, r1, th + half, th + 2 * math.pi - half, 16)
	end

	return out
end

local SIL = { h = 0 }

 
 
 
 
local RT_FLAGS = bit.bor(4, 8, 256, 512)

local function silTarget(name, w, h)
	local rt = GetRenderTargetEx(name, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, RT_FLAGS, 0, IMAGE_FORMAT_BGRA8888)
	local mat = CreateMaterial(name .. "_m", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1",
	})
	mat:SetTexture("$basetexture", rt)

	return rt, mat
end

local function begin(rt)
	render.PushRenderTarget(rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.ClearDepth()
	render.Clear(255, 255, 255, 0, true, true)
	cam.Start2D()
end

local function finish()
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

local function buildSilhouette(h)
	local cw = math.ceil(h * MRP.Medic.SilRatio)
	local ss = 4

	while ss > 1 and (cw * NCELL * ss > 4096 or h * ss > 4096) do ss = ss / 2 end

	local tag = ("mrp_medic_sil4_%dx%d"):format(cw, h)
	local chain = {}
	local s = ss

	while true do
		local rt, mat = silTarget(tag .. "_" .. s, cw * NCELL * s, h * s)
		chain[#chain + 1] = { rt = rt, mat = mat, s = s }
		if s <= 1 then break end
		s = s / 2
	end

	 
	local big = chain[1]
	local k = h * big.s

	begin(big.rt)
		draw.NoTexture()
		surface.SetDrawColor(255, 255, 255, 255)

		for zone, shapes in pairs(BODY) do
			local ox = ((CELLS[zone] - 1) + 0.5) * cw * big.s

			for _, sh in ipairs(shapes) do surface.DrawPoly(shapePolys(sh, ox, 0, k)) end
		end
	finish()

	 
	for i = 2, #chain do
		local from, to = chain[i - 1], chain[i]

		begin(to.rt)
			render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
			surface.SetMaterial(from.mat)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(0, 0, cw * NCELL * to.s, h * to.s)
			render.OverrideBlend(false)
		finish()
	end

	SIL.h, SIL.w, SIL.mat = h, cw, chain[#chain].mat
end

hook.Add("OnScreenSizeChanged", "MRP_Medic.Silhouette", function() SIL.h = 0 end)

local function zoneColors(ent)
	local out = {}
	local pulse = 150 + math.floor(105 * math.abs(math.sin(CurTime() * 4)))

	for _, w in ipairs(M.Wounds(ent)) do
		if not out[w.zone] or not w.done then
			out[w.zone] = w.done and MRP.Color.Success or MRP.Alpha(MRP.Color.Danger, pulse)
		end
	end

	return out
end

 
 
local function woundMark(kind, x, y, u, col)
	local t = MRP.SH(1.6)

	if kind == "balle" then
		MRP.Draw.Circle(x, y, u * 0.9, col)
		MRP.Draw.Circle(x, y, u * 0.4, MRP.Color.OverlayInk)
	elseif kind == "fracture" then
		MRP.Draw.Stroke(x - u * 1.2, y - u * 0.4, x - u * 0.3, y + u * 0.4, t, col)
		MRP.Draw.Stroke(x - u * 0.3, y + u * 0.4, x + u * 0.3, y - u * 0.4, t, col)
		MRP.Draw.Stroke(x + u * 0.3, y - u * 0.4, x + u * 1.2, y + u * 0.4, t, col)
	elseif kind == "brulure" then
		MRP.Draw.Arc(x, y, u * 1.1, t, 200, 340, col)
		MRP.Draw.Arc(x, y + u * 0.6, u * 0.6, t, 200, 340, col)
	elseif kind == "noyade" then
		MRP.Draw.Arc(x, y, u * 1.0, t, 0, 360, col)
	else
		MRP.Draw.Circle(x, y + u * 0.3, u * 0.7, col)
		MRP.Draw.Stroke(x, y - u * 0.9, x, y + u * 0.1, u * 0.7, col)
	end
end

 
 
 
function M.DrawSilhouette(ent, x, y, h)
	h = math.floor(h + 0.5)

	if SIL.h ~= h then buildSilhouette(h) end

	local col = zoneColors(ent)
	local base = MRP.Color.OverlayTrack
	local cw = SIL.w

	x, y = math.floor(x + 0.5), math.floor(y + 0.5)

	surface.SetMaterial(SIL.mat)

	for zone, cell in pairs(CELLS) do
		local c = zone == "traits" and MRP.Alpha(MRP.Color.OverlayInk, 110) or (col[zone] or base)
		local u0 = (cell - 1) / NCELL

		surface.SetDrawColor(c.r, c.g, c.b, c.a)
		surface.DrawTexturedRectUV(x, y, cw, h, u0, 0, u0 + 1 / NCELL, 1)
	end

	 
	local u = h * 0.022
	local cx = x + cw / 2

	for _, w in ipairs(M.Wounds(ent)) do
		local m = MARK[w.zone]

		if m and not w.done then woundMark(w.kind, cx + m[1] * h, y + m[2] * h, u, MRP.Color.OverlayText) end
	end

	return cw
end

 
 
function M.DrawWoundCard(ent, x, y, opts)
	opts = opts or {}

	local list = M.Wounds(ent)
	if #list == 0 and not opts.always then return 0, 0 end

	local font, strong = MRP.Font.HudText, MRP.Font.HudStrong
	local pad, gap = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local _, lh = MRP.TextSize("M", font)
	local silH = math.floor(MRP.SH(132))

	local textW = MRP.TextWidth(opts.title or "Blessures", strong)
	for _, wd in ipairs(list) do
		textW = math.max(textW, MRP.TextWidth(M.WoundKinds[wd.kind].label .. " (" .. string.lower(M.ZoneLabel[wd.zone]) .. ")", font),
			MRP.TextWidth(M.WoundAction(wd), font))
	end
	if #list == 0 then textW = math.max(textW, MRP.TextWidth("Aucune blessure visible", font)) end

	local silW = math.ceil(silH * MRP.Medic.SilRatio)
	local w = pad * 3 + silW + textW
	local h = math.max(silH, lh * (1 + #list * 2) + gap * (#list + 1)) + pad * 2
	local r = MRP.SH(MRP.Radius.MD)

	if opts.right then x = x - w end

	local St = not opts.world and sticker()
	local T = St and St.Text or MRP.Draw.Text

	if not St then
		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
		MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end

	M.DrawSilhouette(ent, x + pad, y + pad, silH)

	local tx, ty = x + pad * 2 + silW, y + pad

	T(opts.title or "Blessures", strong, tx, ty, MRP.Color.OverlayText)
	ty = ty + lh + gap

	if #list == 0 then
		T("Aucune blessure visible", font, tx, ty, MRP.Color.OverlayMuted)
	end

	for _, wd in ipairs(list) do
		local tone = wd.done and MRP.Color.Success or MRP.Color.Danger

		T(M.WoundKinds[wd.kind].label .. " (" .. string.lower(M.ZoneLabel[wd.zone]) .. ")", font, tx, ty, tone)
		ty = ty + lh
		T(wd.done and "Soignée" or M.WoundAction(wd), font, tx, ty, MRP.Color.OverlayMuted)
		ty = ty + lh + gap
	end

	return w, h
end

 
 
 

 
local function beat(p)
	if p < 0.10 then return math.sin(p / 0.10 * math.pi) * 0.12 end
	if p < 0.16 then return 0 end
	if p < 0.18 then return -0.18 end
	if p < 0.21 then return 1 end
	if p < 0.24 then return -0.35 end
	if p < 0.40 then return 0 end
	if p < 0.55 then return math.sin((p - 0.40) / 0.15 * math.pi) * 0.25 end
	return 0
end

local function wave(style, t, bpm)
	if style == "flat" then return 0 end

	if style == "chaos" then
		return (math.sin(t * 23) * 0.35 + math.sin(t * 37 + 1.3) * 0.25 + math.sin(t * 11 + 0.4) * 0.2)
	end

	local period = 60 / math.max(bpm or 70, 30)
	local p = (t % period) / period
	local amp = style == "weak" and 0.45 or 1

	return beat(p) * amp + (style == "weak" and math.sin(t * 19) * 0.06 or 0)
end

local function ecgShadow() return MRP.Alpha(MRP.Color.Black, 150) end

 
 
function M.DrawECG(x, y, w, h, style, bpm, col, shadow)
	local now = RealTime()
	local n = 64
	local span = 2.4
	local thick = MRP.SH(2)
	local mid = y + h / 2
	local px, py

	col = col or (style == "flat" and MRP.Color.Danger or MRP.Color.Success)

	for i = 0, n do
		local f = i / n
		local t = now - span + f * span
		local v = wave(style, t, bpm)
		local qx, qy = x + f * w, mid - v * h * 0.42

		if px then
			 
			if shadow then MRP.Draw.Stroke(px + shadow, py + shadow, qx + shadow, qy + shadow, thick, ecgShadow(), true) end
			MRP.Draw.Stroke(px, py, qx, qy, thick, col, true)
		end

		px, py = qx, qy
	end
end

 
local function styleOf(ent)
	local bpm, spo2, style = M.Vitals(ent)

	if CurTime() - (M.FxEvents.saved or -10) < 3 then return 82, 97, "ok" end

	return bpm, spo2, style
end

 
 
function M.DrawMonitor(ent, x, y, w, opts)
	opts = opts or {}

	local pad = MRP.SH(MRP.Space.SM)
	local font, num = MRP.Font.HudText, MRP.Font.HudStrong
	local _, lh = MRP.TextSize("M", font)
	local traceH = MRP.SH(opts.traceH or 48)
	local h = pad * 2 + traceH + MRP.SH(MRP.Space.XS) + lh
	local r = MRP.SH(MRP.Radius.MD)

	local St = not opts.world and sticker()

	if St then
		 
		 
		local bpm, spo2, style = styleOf(ent)

		M.DrawECG(x + pad, y + pad, w - pad * 2, traceH, style, bpm, nil, SH(1))

		local ty = y + pad + traceH + SH(MRP.Space.XS)
		local tone = style == "flat" and MRP.Color.Danger or (style == "ok" and MRP.Color.Success or MRP.Color.Warning)
		local d = math.max(lh, SH(20))
		local icy = ty + lh / 2
		local period = 60 / math.max(bpm or 70, 30)
		local ph = style == "flat" and 1 or ((RealTime() % period) / period)
		local pushed = St.Push(x + pad + d / 2, icy, 1 + 0.18 * St.Bounce(ph * period, math.min(0.25, period * 0.5)))

		St.Icon("heart", x + pad + d / 2, icy, d, tone)
		St.Pop(pushed)

		St.Text(tostring(bpm), num, x + pad + d + SH(6), icy, tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Text(("SpO₂ %d %%"):format(spo2), font, x + w / 2, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)

		local left = M.TimeLeftOf(ent)
		St.Text(MRP.Clock(left), num, x + w - pad, ty, left < 30 and MRP.Color.Danger or MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)

		return h
	end

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local bpm, spo2, style = styleOf(ent)

	M.DrawECG(x + pad, y + pad, w - pad * 2, traceH, style, bpm)

	local ty = y + pad + traceH + MRP.SH(MRP.Space.XS)
	local tone = style == "flat" and MRP.Color.Danger or (style == "ok" and MRP.Color.Success or MRP.Color.Warning)

	MRP.Draw.Text(("♥ %d"):format(bpm), num, x + pad, ty, tone)
	MRP.Draw.Text(("SpO₂ %d %%"):format(spo2), font, x + w / 2, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)

	local left = M.TimeLeftOf(ent)
	MRP.Draw.Text(MRP.Clock(left), num, x + w - pad, ty, left < 30 and MRP.Color.Danger or MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)

	return h
end

 
 
 

local tapsSeen = { v = 0, t = 0 }
local holdLocal = nil

local function bar(x, y, w, h)
	local St = sticker()
	if St then St.Pill(x, y, w, h, MRP.Color.OverlayBg) return end

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
end

local function cursorAt(x, y, w, h, f, good)
	local kw = MRP.SH(4)
	local kx = x + w * math.Clamp(f, 0, 1)

	MRP.Draw.RoundedBox(kx - kw / 2, y - MRP.SH(5), kw, h + MRP.SH(10), kw / 2,
		good and MRP.Color.Success or (sticker() and MRP.Brand.Paper or MRP.Color.OverlayText))
end

local DRAW = {}

DRAW.rythme = function(d, start, seed, hits, x, y, w, h, now)
	local n = d.beats
	local dot = MRP.SH(18)
	local gap = (w - dot * n) / math.max(n - 1, 1)

	for k = 0, n - 1 do
		local bt = start + (d.lead or 0.8) + k * d.period
		local dx = x + k * (dot + gap)
		local near = math.abs(now - bt)
		local col = k < hits and MRP.Color.Success or (near <= d.tol and MRP.Brand.Coral or MRP.Color.OverlayTrack)
		local grow = near <= d.tol and (1 - near / d.tol) * MRP.SH(6) or 0

		local St = sticker()

		if St then
			St.Circle(dx + dot / 2, y + h / 2, dot / 2 + grow, k < hits and col or (near <= d.tol and col or MRP.Color.OverlayBg))
		else
			MRP.Draw.Circle(dx + dot / 2, y + h / 2, dot / 2 + grow, col)
		end
	end
end

DRAW.taps = function(d, start, seed, hits, x, y, w, h, now, ply)
	local v = ply:GetNW2Float(NW.MGHold, 0)

	if v ~= tapsSeen.v then tapsSeen.v, tapsSeen.t = v, now end

	local shown = math.max(0, v - (now - tapsSeen.t) * d.decay)

	local St = sticker()

	if St then
		St.Bar(x, y, w, h, shown, MRP.Brand.Coral)
		return
	end

	bar(x, y, w, h)
	if shown > 0 then MRP.Draw.GradientRounded(x, y, math.max(h, w * shown), h, h / 2, MRP.Grad.Brand) end
end

DRAW.precision = function(d, start, seed, hits, x, y, w, h, now)
	local zone = M.GameZone(d, seed)
	local cursor = M.DefibCursor(start, d.period, now)

	bar(x, y, w, h)
	MRP.Draw.RoundedBox(x + w * (zone - d.zone / 2), y, w * d.zone, h, h / 2, MRP.Alpha(MRP.Color.Success, 170))
	cursorAt(x, y, w, h, cursor, math.abs(cursor - zone) <= d.zone / 2)
end

DRAW.points = function(d, start, seed, hits, x, y, w, h, now)
	local marks = M.GameMarks(d, seed)
	local px = M.GamePass(d, start, now)

	bar(x, y, w, h)

	for i, m in ipairs(marks) do
		local s = MRP.SH(10)
		MRP.Draw.RoundedBox(x + w * m - s / 2, y + (h - s) / 2, s, s, s / 2, i <= hits and MRP.Color.Success or MRP.Brand.Peach)
	end

	if px >= 0 and px <= 1.05 then cursorAt(x, y, w, h, px, false) end
end

DRAW.maintien = function(d, start, seed, hits, x, y, w, h, now, ply)
	 
	local down = ply:KeyDown(M.GameKey) and now >= start

	if down and not holdLocal then holdLocal = now end
	if not down then holdLocal = nil end

	local level = holdLocal and (now - holdLocal) / d.fill or 0

	bar(x, y, w, h)
	MRP.Draw.RoundedBox(x + w * d.lo, y, w * (d.hi - d.lo), h, h / 2, MRP.Alpha(MRP.Color.Success, 170))

	if level > 0 then
		local inZone = level >= d.lo and level <= d.hi
		MRP.Draw.RoundedBox(x, y, math.max(h, w * math.min(level, 1)), h, h / 2,
			inZone and MRP.Color.Success or (level > d.hi and MRP.Color.Danger or MRP.Color.OverlayText))
	end
end

local function hintLine(cx, y, list)
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)
	local total = 0

	for i, h in ipairs(list) do
		h.kw = MRP.TextWidth(h[1], keyFont)
		h.lw = MRP.TextWidth(h[2], font)
		total = total + h.kw + inner + h.lw + (i > 1 and gap or 0)
	end

	local x = cx - total / 2
	local St = sticker()

	if St then
		 
		local pad = SH(6) * 2
		x = x - #list * pad / 2
		local cy = y + SH(9)

		for i, h in ipairs(list) do
			if i > 1 then x = x + gap end
			St.Key(h[1], x, cy, false)
			x = x + h.kw + pad + inner
			St.Text(h[2], font, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + h.lw
		end

		return
	end

	for i, h in ipairs(list) do
		if i > 1 then x = x + gap end
		MRP.Draw.Text(h[1], keyFont, x, y, MRP.Brand.Peach)
		x = x + h.kw + inner
		MRP.Draw.Text(h[2], font, x, y, MRP.Color.OverlaySoft)
		x = x + h.lw
	end
end

 
 
 
 
 
 
 
 

local LC = { key = "" }

local function lcSync(kind, start, seed, step)
	local key = kind .. ":" .. start .. ":" .. seed .. ":" .. step
	if LC.key == key then return end

	LC.key = key
	LC.cx, LC.cy = 0.5, 0.5
	LC.dir, LC.acc, LC.counted = 0, 0, false
	LC.p, LC.simT = 0.3, start
	LC.bx, LC.by = M.BulletSpot(seed)
	LC.phase = 1
	LC.hold = nil
end

local function lcPressure(d, seed, start, now)
	local dt = now - (LC.simT or now)
	if dt <= 0 then return end

	LC.simT = now
	LC.p = math.Clamp(LC.p + M.PressureDrift(d, seed, now - start) * dt, 0, 1.2)
end

local function mouseGame(ply)
	local kind, _, start, seed, step = M.GameOf(ply)
	if not kind then return nil end

	local d = M.GameDef(kind, step)
	if not M.GameUsesMouse(d) then return nil end

	return d, kind, start, seed, step
end

 
hook.Add("InputMouseApply", "MRP_Medic.Games", function()
	local ply = LocalPlayer()
	if IsValid(ply) and mouseGame(ply) then return true end
end)

 
 
 
 
 
hook.Add("CreateMove", "MRP_Medic.Games", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local d, kind, start, seed, step = mouseGame(ply)
	if not d then return end

	lcSync(kind, start, seed, step)

	local now = CurTime()
	if now < start then return end

	 
	 
	 
	 
	if cmd:CommandNumber() == 0 then return end

	local mx, my = cmd:GetMouseX(), cmd:GetMouseY()
	if mx == 0 and my == 0 then return end

	LC.moved = RealTime()

	local ux, uy = mx / M.MouseSpan, my / M.MouseSpan
	local down = ply:KeyDown(M.GameKey)

	LC.cx = math.Clamp(LC.cx + ux, 0, 1)
	LC.cy = math.Clamp(LC.cy + uy, 0, 1)

	if d.mech == "pression" then
		lcPressure(d, seed, start, now)
		if down then LC.p = math.Clamp(LC.p + uy * d.gain, 0, 1.2) end
	elseif d.mech == "tourner" and down and ux ~= 0 then
		local sg = ux > 0 and 1 or -1
		if sg ~= LC.dir then LC.dir, LC.acc, LC.counted = sg, 0, false end
		LC.acc = LC.acc + math.abs(ux)
	end
end)

 
local function lcSettle(ply, start)
	if RealTime() - (LC.moved or 0) < 0.15 then return end

	local v = ply:GetNW2Vector(NW.MGCursor, vector_origin)
	if math.abs(v.z - start) > 0.001 then return end

	local k = math.min(FrameTime() * 8, 1)
	LC.cx = LC.cx + (v.x - LC.cx) * k
	LC.cy = LC.cy + (v.y - LC.cy) * k
end

 
local function drips(cx, cy, spread, fall, n, k, now, seed)
	if k <= 0 then return end

	local col = MRP.Medic.BloodFresh

	for i = 1, n do
		local ph = (now * (0.55 + M.SeedRand(seed, i) * 0.5) + i * 0.618) % 1
		local px = cx + (M.SeedRand(seed, i + 20) - 0.5) * spread
		local r = MRP.SH(3.2) * (1 - ph * 0.6) * (0.6 + k * 0.5)

		MRP.Draw.Circle(px, cy + ph * fall, r, MRP.Alpha(col, math.floor(230 * (1 - ph) * math.min(k * 1.4, 1))))
	end
end

 
local function gash(cx, cy, rx, ry)
	local Md = MRP.Medic

	MRP.Draw.RoundedBox(cx - rx * 1.25, cy - ry * 1.25, rx * 2.5, ry * 2.5, ry * 1.25, MRP.Alpha(Md.Blood, 150))
	MRP.Draw.RoundedBox(cx - rx, cy - ry, rx * 2, ry * 2, ry, Md.Blood)
	MRP.Draw.RoundedBox(cx - rx * 0.7, cy - ry * 0.55, rx * 1.4, ry * 1.1, ry * 0.55, Md.BloodDeep)
end

local function gauge(x, y, w, h, f, lo, hi, good)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	if lo then MRP.Draw.RoundedBox(x + w * lo, y, w * (hi - lo), h, h / 2, MRP.Alpha(MRP.Color.Success, 150)) end
	if f > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(h, w * math.min(f, 1)), h, h / 2, good and MRP.Color.Success or MRP.Color.OverlayText)
	end
end

local SCENE = {}

 
SCENE.tourner = function(d, S, ply, now, seed)
	local Md = MRP.Medic
	local hits = ply:GetNW2Int(NW.MGHits, 0)
	local part = LC.counted and 0 or math.min(LC.acc / d.swing, 1)
	local k = math.Clamp(1 - hits / d.turns, 0, 1)

	 
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.18, S.w, S.h * 0.64, S.h * 0.3, Md.Skin)
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.62, S.w, S.h * 0.2, S.h * 0.1, Md.SkinShade)
	gash(S.x + S.w * 0.68, S.y + S.h * 0.48, S.w * 0.07, S.h * 0.05)
	drips(S.x + S.w * 0.68, S.y + S.h * 0.52, S.w * 0.1, S.h * 0.42, 6, k, now, seed)

	local sx, sy = S.x + S.w * 0.36, S.y + S.h * 0.5
	local sw = S.w * 0.06 * (1 + math.min(hits, d.turns + 1) * 0.04)

	MRP.Draw.RoundedBox(sx - sw / 2, S.y + S.h * 0.14, sw, S.h * 0.72, sw / 2.5, Md.Strap)

	 
	local ang = (hits + part) * 180
	local len, th = S.h * 0.62, MRP.SH(9)
	local a = math.rad(ang + 90)
	local dx, dy = math.cos(a) * len / 2, math.sin(a) * len / 2 * 0.45

	MRP.Draw.Stroke(sx - dx, sy - dy, sx + dx, sy + dy, th, Md.SteelDark)
	MRP.Draw.Stroke(sx - dx * 0.9, sy - dy * 0.9, sx + dx * 0.9, sy + dy * 0.9, th * 0.45, Md.Steel)
	MRP.Draw.Circle(sx, sy, th * 0.9, Md.Strap)

	local over = d.over or 1
	local total = d.turns + over + 1
	local inZone = hits >= d.turns and hits <= d.turns + over
	gauge(S.gx, S.gy, S.gw, S.gh, (hits + 0.5) / total, d.turns / total, (d.turns + over + 0.99) / total, inZone)

	if inZone then return ("Serré : relâchez %s pour bloquer le garrot"):format(useKey()) end
	if not ply:KeyDown(M.GameKey) then return ("Maintenez %s, puis va-et-vient à la souris (%d / %d tours)"):format(useKey(), hits, d.turns) end

	return ("Va-et-vient à la souris pour tourner la tige : %d / %d"):format(math.min(hits, d.turns + over + 1), d.turns)
end

 
SCENE.pince = function(d, S, ply, now, seed)
	local Md = MRP.Medic
	local phase = ply:GetNW2Int(NW.MGPhase, 1)

	if phase ~= LC.phase then
		if phase == 1 and LC.phase == 2 then LC.bx, LC.by = LC.cx, LC.cy end
		LC.phase = phase
	end

	local function P(u, v) return S.x + u * S.w, S.y + v * S.h end

	MRP.Draw.RoundedBox(S.x, S.y, S.w, S.h, MRP.SH(MRP.Radius.MD), Md.Skin)
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.8, S.w, S.h * 0.2, MRP.SH(MRP.Radius.MD), Md.SkinShade)

	local ox, oy = M.BulletSpot(seed)
	local wx, wy = P(ox, oy)
	gash(wx, wy, S.w * 0.13, S.h * 0.17)
	drips(wx, wy + S.h * 0.12, S.w * 0.14, S.h * 0.5, 5, 1, now, seed)

	local bu, bv = LC.bx, LC.by
	if phase == 2 then bu, bv = LC.cx, LC.cy end

	local bx, by = P(bu, bv)
	local br = MRP.SH(7)

	 
	 
	local ddx, ddy = LC.cx - LC.bx, LC.cy - LC.by
	local onIt = phase == 1 and ddx * ddx + ddy * ddy <= d.radius * d.radius

	if phase == 1 then
		MRP.Draw.Arc(bx, by, S.w * d.radius, MRP.SH(onIt and 3 or 1.5), 0, 360,
			onIt and MRP.Color.Success or MRP.Alpha(MRP.Color.OverlayInk, 120))
	end

	MRP.Draw.Circle(bx, by, br, Md.Brass)
	MRP.Draw.Circle(bx - br * 0.3, by - br * 0.3, br * 0.35, Md.Bone)

	 
	local cx, cy = P(LC.cx, LC.cy)
	local open = phase == 1 and not ply:KeyDown(M.GameKey) and MRP.SH(9) or MRP.SH(2)
	local tx, ty = cx + MRP.SH(70), cy - MRP.SH(80)

	MRP.Draw.Stroke(tx, ty, cx - open, cy, MRP.SH(4), Md.SteelDark)
	MRP.Draw.Stroke(tx + MRP.SH(6), ty + MRP.SH(3), cx + open, cy + MRP.SH(2), MRP.SH(4), Md.Steel)
	 
	MRP.Draw.Circle(cx, cy, MRP.SH(2.5), onIt and MRP.Color.Success or MRP.Color.OverlayInk)

	if phase == 2 then
		gauge(S.gx, S.gy, S.gw, S.gh, ply:GetNW2Float(NW.MGHold, 0), nil, nil, true)
		return ("Gardez %s enfoncé et tirez la souris vers le bas, doucement"):format(useKey())
	end

	if onIt then return ("Pointe sur la balle : appuyez sur %s pour refermer la pince"):format(useKey()) end

	return ("Amenez la pointe de la pince sur la balle (souris), puis %s"):format(useKey())
end

 
SCENE.trace = function(d, S, ply, now, seed)
	local Md = MRP.Medic
	local hits = ply:GetNW2Int(NW.MGHits, 0)
	local marks = M.TraceMarks(d, seed)
	local cut = d.shape == "ligne"

	local function P(u, v) return S.x + u * S.w, S.y + v * S.h end

	MRP.Draw.RoundedBox(S.x, S.y, S.w, S.h, MRP.SH(MRP.Radius.MD), Md.Skin)
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.8, S.w, S.h * 0.2, MRP.SH(MRP.Radius.MD), Md.SkinShade)

	local ax, ay = P(marks[1].x, 0.5)
	local bx, by = P(marks[#marks].x, 0.5)

	if cut then
		 
		for i = 1, #marks - 1 do
			local x1, y1 = P(marks[i].x, marks[i].y)
			local x2, y2 = P(marks[i + 1].x, marks[i + 1].y)
			MRP.Draw.Stroke(x1, y1, x2, y2, MRP.SH(2), MRP.Alpha(Md.SkinLine, 200))
			if i < hits then MRP.Draw.Stroke(x1, y1, x2, y2, MRP.SH(5), Md.BloodFresh) end
		end
	else
		 
		MRP.Draw.Stroke(ax, ay, bx, by, S.h * 0.16, MRP.Alpha(Md.Blood, 140))
		MRP.Draw.Stroke(ax, ay, bx, by, S.h * 0.08, Md.Blood)
		MRP.Draw.Stroke(ax + S.w * 0.04, ay, bx - S.w * 0.04, by, S.h * 0.03, Md.BloodDeep)
		drips((ax + bx) / 2, ay + S.h * 0.05, S.w * 0.5, S.h * 0.35, 5, math.Clamp(1 - hits / #marks, 0, 1), now, seed)
	end

	 
	local thread = cut and Md.BloodFresh or Md.Thread
	for i = 2, hits do
		local x1, y1 = P(marks[i - 1].x, marks[i - 1].y)
		local x2, y2 = P(marks[i].x, marks[i].y)
		if not cut then MRP.Draw.Stroke(x1, y1, x2, y2, MRP.SH(2.5), thread) end
	end

	local cx, cy = P(LC.cx, LC.cy)

	if hits >= 1 and ply:KeyDown(M.GameKey) and not cut then
		local x1, y1 = P(marks[hits].x, marks[hits].y)
		MRP.Draw.Stroke(x1, y1, cx, cy, MRP.SH(2), MRP.Alpha(thread, 200))
	end

	for i, m in ipairs(marks) do
		local mx, my = P(m.x, m.y)
		local r = MRP.SH(5)

		if i <= hits then
			MRP.Draw.Circle(mx, my, r, MRP.Color.Success)
		elseif i == hits + 1 then
			MRP.Draw.Arc(mx, my, S.w * d.radius, MRP.SH(1.5), 0, 360, MRP.Alpha(MRP.Color.OverlayInk, 110))
			MRP.Draw.Circle(mx, my, r * (1.1 + 0.25 * math.abs(math.sin(now * 5))), MRP.Brand.Coral)
		else
			MRP.Draw.Circle(mx, my, r * 0.8, MRP.Alpha(MRP.Color.OverlayInk, 120))
		end
	end

	 
	if cut then
		MRP.Draw.Stroke(cx, cy, cx + MRP.SH(34), cy - MRP.SH(44), MRP.SH(3), Md.Steel)
		MRP.Draw.Stroke(cx + MRP.SH(26), cy - MRP.SH(34), cx + MRP.SH(60), cy - MRP.SH(80), MRP.SH(7), Md.SteelDark)
	else
		MRP.Draw.Arc(cx + MRP.SH(12), cy, MRP.SH(12), MRP.SH(3), 180, 330, Md.Steel)
	end

	gauge(S.gx, S.gy, S.gw, S.gh, hits / #marks, nil, nil, true)

	local verb = cut and "le scalpel" or "l'aiguille"
	if not ply:KeyDown(M.GameKey) then
		return ("Placez %s sur le point corail, maintenez %s et passez de point en point (%d / %d)"):format(verb, useKey(), hits, #marks)
	end

	return ("Suivez le trait jusqu'au point corail suivant : %d / %d"):format(hits, #marks)
end

 
SCENE.pression = function(d, S, ply, now, seed, start)
	local Md = MRP.Medic
	lcPressure(d, seed, start, now)

	local p = LC.p
	local prog = ply:GetNW2Float(NW.MGHold, 0)
	local inZone = p >= d.lo and p <= d.hi

	local sw = S.w * 0.84
	MRP.Draw.RoundedBox(S.x, S.y, sw, S.h, MRP.SH(MRP.Radius.MD), Md.Skin)
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.8, sw, S.h * 0.2, MRP.SH(MRP.Radius.MD), Md.SkinShade)

	local cx, cy = S.x + sw * 0.5, S.y + S.h * 0.46
	gash(cx, cy, sw * 0.12, S.h * 0.1)
	drips(cx, cy + S.h * 0.1, sw * 0.3, S.h * 0.4, 7, math.Clamp(1 - prog, 0, 1) * (inZone and 0.4 or 1), now, seed)

	 
	local press = math.Clamp(p, 0, 1)
	local gw, gh = sw * (0.42 - press * 0.06), S.h * (0.46 - press * 0.06)
	local gx, gy = cx - gw / 2, cy - gh / 2 + press * S.h * 0.04

	MRP.Draw.RoundedBox(gx, gy, gw, gh, MRP.SH(6), Md.Gauze)
	MRP.Draw.Circle(cx, cy + press * S.h * 0.04, gh * (0.12 + math.min(now - start, 6) * 0.03), MRP.Alpha(Md.BloodFresh, 160))

	 
	MRP.Draw.RoundedBox(cx - gw * 0.55, gy - gh * 0.25, gw * 1.1, gh * 0.5, gh * 0.25, Md.SkinShade)
	MRP.Draw.RoundedBox(cx - gw * 0.45, gy - gh * 0.12, gw * 0.9, gh * 0.4, gh * 0.2, Md.Skin)

	 
	local bw = MRP.SH(16)
	local bx, by, bh = S.x + S.w - bw - MRP.SH(10), S.y + MRP.SH(6), S.h - MRP.SH(12)
	MRP.Draw.RoundedBox(bx, by, bw, bh, bw / 2, MRP.Color.OverlayTrack)
	MRP.Draw.RoundedBox(bx, by + bh * (1 - d.hi), bw, bh * (d.hi - d.lo), bw / 2, MRP.Alpha(MRP.Color.Success, 150))

	local fh = math.max(bw, bh * math.min(p, 1))
	MRP.Draw.RoundedBox(bx, by + bh - fh, bw, fh, bw / 2,
		p > d.hi and MRP.Color.Danger or (inZone and MRP.Color.Success or MRP.Color.OverlayText))

	gauge(S.gx, S.gy, S.gw, S.gh, prog, nil, nil, true)

	if not ply:KeyDown(M.GameKey) then return ("Maintenez %s pour appuyer sur la compresse"):format(useKey()) end

	return inZone and "Tenez la pression dans le vert" or (p > d.hi and "Moins fort : remontez la souris" or "Plus fort : descendez la souris")
end

 
SCENE.aligner = function(d, S, ply, now, seed, start)
	local Md = MRP.Medic
	local off = M.BoneOffset(seed) + (LC.cy - 0.5)
	local aligned = math.abs(off) <= d.tol

	 
	 
	local down = ply:KeyDown(M.GameKey) and now >= start
	local srv = ply:GetNW2Float(NW.MGHold, 0)
	if down and srv >= start - 0.001 then LC.hold = srv end
	if not down then LC.hold = nil end

	local level = LC.hold and (now - LC.hold) / d.fill or 0
	local midY = S.y + S.h * 0.5
	local limbH = S.h * 0.5

	MRP.Draw.RoundedBox(S.x, midY - limbH / 2, S.w, limbH, limbH / 2, Md.Skin)
	MRP.Draw.RoundedBox(S.x, midY + limbH * 0.18, S.w, limbH * 0.32, limbH * 0.16, Md.SkinShade)

	 
	MRP.Draw.Stroke(S.x + S.w * 0.04, midY, S.x + S.w * 0.96, midY, MRP.SH(1.5), MRP.Alpha(MRP.Color.OverlayInk, 90))

	local bh = limbH * 0.32
	local shift = off * S.h * 0.9
	local boneTone = aligned and Md.Bone or Md.BoneShade

	MRP.Draw.RoundedBox(S.x + S.w * 0.06, midY - bh / 2, S.w * 0.42, bh, bh / 2, Md.Bone)
	MRP.Draw.RoundedBox(S.x + S.w * 0.52, midY - bh / 2 + shift, S.w * 0.42, bh, bh / 2, boneTone)

	if not aligned then
		gash(S.x + S.w * 0.5, midY + shift * 0.5, S.w * 0.035, S.h * 0.045)
	end

	 
	if LC.hold then
		local k = math.min(level, 1)
		local pw = S.w * 0.8 * k
		MRP.Draw.RoundedBox(S.x + S.w * 0.1, midY - limbH / 2 - MRP.SH(10), pw, MRP.SH(10), MRP.SH(3), Md.SteelDark)
		MRP.Draw.RoundedBox(S.x + S.w * 0.1, midY + limbH / 2, pw, MRP.SH(10), MRP.SH(3), Md.SteelDark)
	end

	local inZone = level >= d.lo and level <= d.hi
	gauge(S.gx, S.gy, S.gw, S.gh, level, d.lo, d.hi, inZone)

	if not aligned then return "Remettez l'os dans l'axe : souris vers le haut ou le bas" end
	if not LC.hold then return ("Os aligné : maintenez %s pour poser l'attelle"):format(useKey()) end

	return ("Relâchez %s quand la jauge est dans le vert"):format(useKey())
end

 
SCENE.rythme = function(d, S, ply, now, seed, start)
	local Md = MRP.Medic
	local hits = ply:GetNW2Int(NW.MGHits, 0)

	MRP.Draw.RoundedBox(S.x, S.y, S.w, S.h, MRP.SH(MRP.Radius.MD), Md.Skin)
	MRP.Draw.RoundedBox(S.x, S.y + S.h * 0.8, S.w, S.h * 0.2, MRP.SH(MRP.Radius.MD), Md.SkinShade)
	MRP.Draw.Stroke(S.x + S.w * 0.5, S.y + S.h * 0.08, S.x + S.w * 0.5, S.y + S.h * 0.75, MRP.SH(2), Md.SkinLine)

	 
	local _, dt = M.GameBeat(d, start, now)
	local push = math.max(0, 1 - math.abs(dt) / 0.18)
	local cx, cy = S.x + S.w * 0.5, S.y + S.h * (0.42 + push * 0.05)
	local hw, hh = S.w * (0.2 - push * 0.015), S.h * 0.3

	MRP.Draw.RoundedBox(cx - hw / 2, cy - hh / 2, hw, hh, hh * 0.3, Md.SkinShade)
	MRP.Draw.RoundedBox(cx - hw * 0.42, cy - hh * 0.4, hw * 0.84, hh * 0.7, hh * 0.25, Md.Skin)
	MRP.Draw.Stroke(cx - hw * 0.3, cy - hh * 0.05, cx + hw * 0.3, cy - hh * 0.05, MRP.SH(1.5), Md.SkinLine)

	M.DrawECG(S.x + S.w * 0.64, S.y + MRP.SH(8), S.w * 0.33, S.h * 0.22, hits > 0 and "weak" or "flat")

	DRAW.rythme(d, start, seed, hits, S.gx, S.gy - MRP.SH(4), S.gw, S.gh + MRP.SH(8), now)

	return ("Appuyez sur %s quand les mains descendent : %d / %d"):format(useKey(), hits, d.beats)
end

M.DrawScene = SCENE







local GAME_HINTS = {
	rythme   = { { bind = "+use", text = "Appuyer à chaque battement" } },
	tourner  = { { bind = "+use", text = "Maintenir" }, { keyText = "Souris", text = "Va-et-vient pour tourner" } },
	tournerOk = { { bind = "+use", text = "Relâcher pour bloquer" } },
	pince    = { { keyText = "Souris", text = "Viser la balle" }, { bind = "+use", text = "Refermer la pince" } },
	pinceTire = { { bind = "+use", text = "Garder enfoncé" }, { keyText = "Souris", text = "Tirer doucement vers le bas" } },
	trace    = { { bind = "+use", text = "Maintenir" }, { keyText = "Souris", text = "De point en point" } },
	pression = { { bind = "+use", text = "Maintenir" }, { keyText = "Souris", text = "Haut ou bas pour doser" } },
	aligner  = { { keyText = "Souris", text = "Haut ou bas pour aligner l'os" }, { bind = "+use", text = "Tenir, relâcher dans le vert" } },
}
local legacyHints = {}

 
function M.GameHints(ply)
	local kind, _, _, _, step = M.GameOf(ply)
	if not kind then return nil end

	local d = M.GameDef(kind, step)
	if not d then return nil end

	local m = d.mech

	if m == "tourner" then
		local hits = ply:GetNW2Int(NW.MGHits, 0)
		if hits >= d.turns and hits <= d.turns + (d.over or 1) then return GAME_HINTS.tournerOk end
	elseif m == "pince" and ply:GetNW2Int(NW.MGPhase, 1) == 2 then
		return GAME_HINTS.pinceTire
	end

	if GAME_HINTS[m] then return GAME_HINTS[m] end

	 
	local key = kind .. ":" .. (step or 1)
	legacyHints[key] = legacyHints[key] or { { bind = "+use", text = d.label or "Geste" } }
	return legacyHints[key]
end






local FAIL_SHOW = 1.6

 
local function failText(ply, now)
	local at = ply:GetNW2Float(NW.MGFail or "MRPMed.MGFail", 0)
	if at <= 0 or now - at > FAIL_SHOW then return nil end

	local why = ply:GetNW2String(NW.MGFailWhy or "MRPMed.MGFailWhy", "")
	return ("Raté : %s. On reprend."):format(why ~= "" and why or "essayez encore")
end

 
local function gameTitle(ply, kind, d, step, target)
	if kind == "bloc" then return ("Bloc %d/%d - %s"):format(step, #M.Bloc, d.label) end

	if IsValid(target) then
		local wd = M.Wounds(target)[ply:GetNW2Int(NW.MGWound, 0)]
		if wd then return M.WoundAction(wd) end
	end

	return d.label
end

local function drawTimer(target, x, y)
	if not IsValid(target) then return end

	local left = M.TimeLeftOf(target)
	local T = sticker() and MRP.Sticker.Text or MRP.Draw.Text
	T(("Patient : %s"):format(MRP.Clock(left)), MRP.Font.HudText, x, y,
		left < 30 and MRP.Color.Danger or MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
end

 
local function drawScene(ply, kind, d, target, start, seed, step, now)
	local Md = MRP.Medic
	local pad, gap = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local _, th = MRP.TextSize("M", MRP.Font.HudStrong)
	local _, lh = MRP.TextSize("M", MRP.Font.HudText)
	local sw, sh = MRP.SH(Md.SceneW), MRP.SH(Md.SceneH)
	local gh = MRP.SH(12)
	local fw = sw + pad * 2
	local goal = d.goal or ""
	local goalH = goal ~= "" and (lh + gap) or 0
	local fh = pad + th + gap + goalH + sh + gap * 2 + gh + gap + th + pad
	local fx = math.floor((ScrW() - fw) / 2)
	local fy = math.floor(ScrH() / 2 + MRP.SH(40))
	local r = MRP.SH(MRP.Radius.LG or MRP.Radius.MD)

	if kind == "bloc" and IsValid(target) then M.DrawMonitor(target, fx, fy - MRP.SH(118), fw) end

	 
	 
	if sticker() then
		stickerFrame(fx, fy, fw, fh, r)
	else
		MRP.Draw.RoundedBox(fx, fy, fw, fh, r, MRP.Color.OverlayGlass)
		MRP.Draw.Outline(fx, fy, fw, fh, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end

	MRP.Draw.Text(gameTitle(ply, kind, d, step, target), MRP.Font.HudStrong, fx + pad, fy + pad, MRP.Color.OverlayText)
	drawTimer(target, fx + fw - pad, fy + pad + (th - lh) / 2)

	if goal ~= "" then
		MRP.Draw.Text(goal, MRP.Font.HudText, fx + pad, fy + pad + th + gap, MRP.Color.OverlaySoft)
	end

	local S = { x = fx + pad, y = fy + pad + th + gap + goalH, w = sw, h = sh }
	S.gx, S.gy, S.gw, S.gh = S.x, S.y + sh + gap * 2, sw, gh

	lcSync(kind, start, seed, step)
	if M.GameUsesMouse(d) then lcSettle(ply, start) end

	local ok, status = pcall(SCENE[d.mech], d, S, ply, now, seed, start)
	if not ok then
		ErrorNoHalt("[mrp_medic] geste : " .. tostring(status) .. "\n")
		status = ""
	end

	if now < start then status = "Prêt…" end

	local missed = failText(ply, now)

	MRP.Draw.Text(missed or status or "", MRP.Font.HudStrong, fx + fw / 2, S.gy + gh + gap,
		missed and MRP.Color.Danger or MRP.Color.OverlayText, TEXT_ALIGN_CENTER)

	return fy + fh
end

function M.DrawGame(ply)
	local kind, target, start, seed, step = M.GameOf(ply)
	if not kind then return end

	local d = M.GameDef(kind, step)
	if not d then return end

	local now = CurTime()

	 
	M.FxEvents.inGameAt = RealTime()

	if SCENE[d.mech] then
		local bottom = drawScene(ply, kind, d, target, start, seed, step, now)
		hintLine(ScrW() / 2, bottom + MRP.SH(12), { { "S'éloigner", "pour abandonner le geste" } })
		return
	end

	 
	local hits = ply:GetNW2Int(NW.MGHits, 0)
	local w, h = MRP.SH(380), MRP.SH(16)
	local x = (ScrW() - w) / 2
	local y = ScrH() / 2 + MRP.SH(80)

	if kind == "bloc" and IsValid(target) then M.DrawMonitor(target, x, y - MRP.SH(190), w) end

	local T = sticker() and MRP.Sticker.Text or MRP.Draw.Text
	T(gameTitle(ply, kind, d, step, target), MRP.Font.HudStrong, x, y - MRP.SH(28), MRP.Color.OverlayText)
	drawTimer(target, x + w, y - MRP.SH(26))

	local fn = DRAW[d.mech]
	if fn then fn(d, start, seed, hits, x, y, w, h, now, ply) end

	local missed = failText(ply, now)
	local line = missed or d.goal

	if line then
		T(line, MRP.Font.HudText, x + w / 2, y + h + MRP.SH(18), missed and MRP.Color.Danger or MRP.Color.OverlaySoft,
			TEXT_ALIGN_CENTER)
	end

	 
	local list = { { "S'éloigner", "Abandonner" } }
	if not (MRP.Hints and MRP.Hints.ShowsSource and MRP.Hints.ShowsSource(M.HintsId)) then
		table.insert(list, 1, { useKey(), d.hint or "" })
	end

	hintLine(ScrW() / 2, y + h + MRP.SH(18) + MRP.SH(26), list)
end

local function paintGames()
	if hidden() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or M.IsDown(ply) then return end

	if M.GameOf(ply) then return M.DrawGame(ply) end

	 
	local since = CurTime() - (M.FxEvents.saved or -10)

	if since < 2.5 then
		local w = MRP.SH(320)
		local x, y = (ScrW() - w) / 2, ScrH() / 2 + MRP.SH(70)
		local pad = MRP.SH(MRP.Space.SM)
		local th = MRP.SH(48)

		if sticker() then
			M.DrawECG(x + pad, y + pad, w - pad * 2, th, "ok", 82, nil, SH(1))
			return
		end

		MRP.Draw.RoundedBox(x, y, w, th + pad * 2, MRP.SH(MRP.Radius.MD), MRP.Color.OverlayGlass)
		M.DrawECG(x + pad, y + pad, w - pad * 2, th, "ok", 82)
	end
end

hook.Add("HUDPaint", "MRP_Medic.Games", function() screen(paintGames) end)

 
 
 

local function aimedPatient(ply)
	local tr = ply:GetEyeTrace()
	if not tr.Hit or tr.HitPos:DistToSqr(ply:EyePos()) > 170 * 170 then return nil end

	local ent = tr.Entity
	if not IsValid(ent) then return nil end

	return M.CareTarget(ent)
end

local function paintSilhouette()
	if hidden() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or M.IsDown(ply) or ply:InVehicle() or M.GameOf(ply) or M.DefibOf(ply) then return end
	if not M.PeutSoigner(ply, "treat") then return end

	local target = aimedPatient(ply)
	if not IsValid(target) then return end

	local title = M.IsVictim(target) and target:GetNW2String(NW.VName, "Passant") or "Blessures"

	M.DrawWoundCard(target, ScrW() / 2 - MRP.SH(200), ScrH() / 2 - MRP.SH(60), { right = true, always = true, title = title })
end

hook.Add("HUDPaint", "MRP_Medic.Silhouette", function() screen(paintSilhouette) end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function stretcherMatrix(pos, ang)
	local m = Matrix()
	m:SetTranslation(pos)
	m:SetAngles(ang)
	return m
end

local function bodyBones(body)
	local st = body.mrpCarrySt
	if not IsValid(st) or not st.mrpPose or st.mrpPoseBody ~= body then return end

	local m = stretcherMatrix(st.mrpRP or st:GetPos(), st.mrpRA or st:GetAngles())

	for i, lm in pairs(st.mrpPose) do body:SetBoneMatrix(i, m * lm) end
end

local function capturePose(st, body)
	body:SetupBones()

	local inv = stretcherMatrix(st:GetPos(), st:GetAngles()):GetInverse()
	if not inv then return end

	local pose = {}
	for i = 0, body:GetBoneCount() - 1 do
		local bm = body:GetBoneMatrix(i)
		if bm then pose[i] = inv * bm end
	end

	st.mrpPose, st.mrpPoseBody = pose, body
	body.mrpCarrySt = body.mrpCarrySt or st

	if not body.mrpCarryCb then
		body.mrpCarryCb = body:AddCallback("BuildBonePositions", bodyBones)
	end

	body.mrpCarrySt = st
end

hook.Add("Think", "MRP_Medic.StretcherDraw", function()
	local now = CurTime()

	for _, st in MRP.EachOfClass(M.Config.Class.Stretcher) do
		if st:IsDormant() then continue end

		local patient = st.GetPatient and st:GetPatient()
		local medic = IsValid(patient) and patient:GetNW2Entity(NW.Carrier)
		local body = IsValid(patient) and M.BodyOf(patient)

		 
		if IsValid(medic) and medic:Alive() and not medic:IsDormant() then
			local filter = { medic, st, patient }
			if body then filter[#filter + 1] = body end

			local pos, ang = M.StretcherPose(st, medic, filter)
			st.mrpRP, st.mrpRA = pos, ang
			st:SetRenderOrigin(pos)
			st:SetRenderAngles(ang)
		elseif st.mrpRP then
			st.mrpRP, st.mrpRA = nil, nil
			st:SetRenderOrigin(nil)
			st:SetRenderAngles(nil)
		end

		 
		st.mrpBorn = st.mrpBorn or now

		if body and st.mrpPoseBody ~= body and now - st.mrpBorn > 0.6 then
			capturePose(st, body)
		end
	end
end)

 
 
local function seesMonitor(me, patient)
	if not M.IsMedic(me) then return false end

	local carrier = patient:GetNW2Entity(NW.Carrier)

	return not IsValid(carrier) or carrier == me
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Medic.Monitor", function(depth, sky)
	if depth or sky or not MRP.Draw then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local eye = EyePos()

	for _, st in MRP.EachOfClass(M.Config.Class.Stretcher) do
		local patient = st.GetPatient and st:GetPatient()
		local pos, sang = st.mrpRP or st:GetPos(), st.mrpRA or st:GetAngles()

		if IsValid(patient) and M.IsDown(patient) and seesMonitor(me, patient) and pos:DistToSqr(eye) < 500 * 500 then
			local mins, maxs = st:OBBMins(), st:OBBMaxs()
			local head = LocalToWorld(Vector((mins.x + maxs.x) / 2, maxs.y - 4, maxs.z + 22), angle_zero, pos, sang)
			local ang = (eye - head):Angle()

			 
			 
			ang = Angle(0, ang.y + 90, 90)

			local w = MRP.SH(300)

			cam.Start3D2D(head, ang, 18 / w)
				local ok, err = pcall(M.DrawMonitor, patient, -w / 2, -MRP.SH(100), w, { traceH = 40, world = true })
				if not ok then ErrorNoHalt("[mrp_medic] moniteur : " .. tostring(err) .. "\n") end
			cam.End3D2D()
		end
	end
end)

 
 
 

function M.PatientAboard(ply)
	if not IsValid(ply) or not ply:InVehicle() then return nil end

	local veh = M.VehicleOf(ply:GetVehicle())
	if not veh then return nil end

	for _, p in player.Iterator() do
		if p ~= ply and M.IsDown(p) and p:InVehicle() and M.VehicleOf(p:GetVehicle()) == veh then return p end
	end

	 
	local p = veh:GetNW2Entity(M.NW.AboardP or "MRPMed.AboardP")
	if IsValid(p) and p ~= ply and M.IsDown(p) then return p end

	return nil
end

local function paintAmbulance()
	if hidden() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or M.IsDown(ply) or M.GameOf(ply) then return end

	local patient = M.PatientAboard(ply)
	if not patient then return end

	local w = MRP.SH(300)
	local x, y = ScrW() - w - MRP.SH(24), MRP.SH(140)
	local h = M.DrawMonitor(patient, x, y, w)

	if M.IsMedic(ply) then
		local _, ch = M.DrawWoundCard(patient, x + w, y + h + MRP.SH(8), { right = true })

		if M.NextWound(patient) then
			local T = sticker() and MRP.Sticker.Text or MRP.Draw.Text
			T("Roue C : soigner à l'arrière", MRP.Font.HudText, x + w, y + h + ch + MRP.SH(14), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
		end
	end
end

hook.Add("HUDPaint", "MRP_Medic.Ambulance", function() screen(paintAmbulance) end)

 
 
 
 
 
 
 
 
 
 

local BONE = {
	tete = "ValveBiped.Bip01_Head1", torse = "ValveBiped.Bip01_Spine2",
	bras_g = "ValveBiped.Bip01_L_Forearm", bras_d = "ValveBiped.Bip01_R_Forearm",
	jambe_g = "ValveBiped.Bip01_L_Calf", jambe_d = "ValveBiped.Bip01_R_Calf",
}

local pools = {}        
local bloodMats = {}

local function bloodMat()
	if #bloodMats == 0 then
		for _ = 1, 4 do
			local path = util.DecalMaterial("Blood")
			if path and path ~= "" then
				local mat = Material(path)
				if mat and not mat:IsError() then bloodMats[#bloodMats + 1] = mat end
			end
		end
	end

	return bloodMats[math.random(math.max(#bloodMats, 1))]
end

 
local function bleedingWound(patient)
	for _, w in ipairs(M.Wounds(patient)) do
		local k = M.WoundKinds[w.kind]
		if not w.done and k and k.bleeds then return w end
	end
end

local function layer(body, size)
	local mat = bloodMat()
	if not mat then return end

	local pos = body:GetPos()
	local tr = util.TraceLine({ start = pos + Vector(0, 0, 12), endpos = pos - Vector(0, 0, 70), mask = MASK_SOLID_BRUSHONLY })
	if not tr.Hit then return end

	 
	local scale = mat:GetFloat("$decalscale")
	if not scale or scale <= 0 then scale = 1 end
	local tw = math.max(mat:Width(), 1) * scale
	local off = VectorRand() * size * 0.12
	off.z = 0

	util.DecalEx(mat, tr.Entity, tr.HitPos + off, tr.HitNormal, color_white, size / tw, size / tw)
end

local function drip(body, w)
	local bone = body:LookupBone(BONE[w.zone] or "")
	local pos = bone and body:GetBonePosition(bone) or body:GetPos()

	local fx = EffectData()
	fx:SetOrigin(pos)
	fx:SetNormal(Vector(0, 0, -1))
	fx:SetFlags(3)
	fx:SetScale(4)
	fx:SetColor(0)
	util.Effect("BloodImpact", fx, true, true)
end

local function patients(eye, range2, out)
	for _, p in player.Iterator() do
		local body = M.BodyOf(p)
		if IsValid(body) and body:GetPos():DistToSqr(eye) < range2 then out[body] = p end
	end

	for _, rag in ipairs(ents.FindInSphere(eye, MRP.Medic.PoolRange)) do
		if rag:GetClass() == "prop_ragdoll" and M.IsVictim(rag) then out[rag] = rag end
	end
end

local seen = {}

timer.Create("MRP_Medic.Blood", 0.25, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not MRP.Medic then return end

	local Md = MRP.Medic
	local now = CurTime()
	local eye = EyePos()

	for k in pairs(seen) do seen[k] = nil end
	patients(eye, Md.PoolRange * Md.PoolRange, seen)

	for body, patient in pairs(seen) do
		local w = bleedingWound(patient)
		local st = pools[body]

		if w and body:GetVelocity():LengthSqr() < 20 * 20 then
			if not st then
				st = { t0 = now, nextLayer = now, nextDrip = now + 0.5 }
				pools[body] = st
			end

			if now >= st.nextLayer then
				st.nextLayer = now + Md.PoolEvery
				local f = math.Clamp((now - st.t0) / Md.PoolGrow, 0, 1)
				layer(body, Md.PoolStart + (Md.PoolMax - Md.PoolStart) * f)
			end

			if now >= st.nextDrip and body:GetPos():DistToSqr(eye) < 900 * 900 then
				st.nextDrip = now + Md.DripEvery * math.Rand(0.7, 1.3)
				drip(body, w)
			end
		elseif st and body:GetVelocity():LengthSqr() >= 20 * 20 then
			 
			pools[body] = nil
		end
	end

	for body in pairs(pools) do
		if not IsValid(body) or not seen[body] then pools[body] = nil end
	end
end)

