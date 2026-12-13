-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_paint.lua









local Draw = MRP.Draw

 
local function onSurface()
	return MRP_HUD.Config.Surface
end

 
 
function MRP_HUD.Text(str, font, x, y, col, alignX, alignY)
	if onSurface() then
		return Draw.Text(str, font, x, y, col, alignX, alignY)
	end

	return Draw.TextShadow(str, font, x, y, col, alignX, alignY, MRP.SH(1))
end

 
 
 
function MRP_HUD.Icon(name, x, y, size, col)
	if not onSurface() then
		local off = MRP.SH(1)

		MRP.Icon(name, x + off, y + off, size, MRP.Alpha(MRP.Color.Black, col.a * 0.62))
	end

	MRP.Icon(name, x, y, size, col)
end

 
 
 
 
 
 
 
function MRP_HUD.Gauge(owner, key, x, y, w, h, frac, grad, alpha)
	local r = h / 2

	 
	 
	 
	Draw.RoundedBox(x, y, w, h, r,
		MRP.Fade(onSurface() and MRP.Color.OverlayTrack or MRP.Color.OverlayGlass, alpha))

	local shown = MRP.Motion(owner, key, math.Clamp(frac or 0, 0, 1), MRP.Speed.Base)
	local filled = w * shown

	if filled <= 1 then return shown end

	 
	 
	if IsColor(grad) then
		Draw.RoundedBox(x, y, filled, h, r, MRP.Fade(grad, alpha))
		return shown
	end

	 
	 
	Draw.MaskStart()
		Draw.RoundedBox(x, y, filled, h, r, color_white)
	Draw.MaskContent()
		Draw.PaintGradient(x, y, w, h, grad, 0)
	Draw.MaskEnd()

	return shown
end















local FLOAT_DUR  = 1.1     
local FLOAT_RISE = 30      
local FLOAT_MERGE = 0.55   

 
local KICK = 0.3

local floats = {}

 
 
 
 
 
 
 
function MRP_HUD.Push(key, amount)
	if not amount or amount == 0 then return end

	local f = floats[key]
	local now = CurTime()

	if f and (now - f.born) < FLOAT_DUR * FLOAT_MERGE
		and (f.amount > 0) == (amount > 0) then

		f.amount = f.amount + amount
		f.born = now

		return
	end

	floats[key] = { amount = amount, born = now }
end

 
function MRP_HUD.DeltaMoney(n)
	return (n > 0 and "+ " or "- ") .. MRP.Money(math.abs(n))
end

function MRP_HUD.DeltaNumber(n)
	return (n > 0 and "+" or "-") .. MRP.Number(math.abs(n))
end

 
 
 
 
 
 
 
function MRP_HUD.DrawFloat(key, x, y, font, fmt, alignX, alpha)
	local f = floats[key]
	if not f then return end

	local t = (CurTime() - f.born) / FLOAT_DUR

	if t >= 1 then
		floats[key] = nil
		return
	end

	local eased = MRP.Ease.OutCubic(t)

	 
	 
	local vis = t < 0.3 and 1 or (1 - (t - 0.3) / 0.7)

	local col = f.amount > 0 and MRP.Color.Success or MRP.Color.Danger

	MRP_HUD.TextScaled(fmt(f.amount), font, x,
		y - MRP.SH(FLOAT_RISE) * (1 - eased),
		MRP.Fade(col, vis * (alpha or 1)),
		alignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM,
		1 + 0.18 * (1 - eased))
end

 
 
function MRP_HUD.Bump(owner, key)
	MRP.MotionSet(owner, key .. ".kick", 1)
end

 
 
 
function MRP_HUD.Kick(owner, key)
	return 1 + KICK * MRP.Motion(owner, key .. ".kick", 0, MRP.Speed.Snap)
end

 
 
 
 
 
 
function MRP_HUD.TextScaled(str, font, x, y, col, alignX, alignY, scale)
	if not scale or math.abs(scale - 1) < 0.005 then
		return MRP_HUD.Text(str, font, x, y, col, alignX, alignY)
	end

	local m = Matrix()

	m:Translate(Vector(x, y, 0))
	m:Scale(Vector(scale, scale, 1))
	m:Translate(Vector(-x, -y, 0))

	cam.PushModelMatrix(m)
		MRP_HUD.Text(str, font, x, y, col, alignX, alignY)
	cam.PopModelMatrix()
end

 
 
 
function MRP_HUD.Opt(key, fallback)
	if not MRP.Settings then return fallback end

	local v = MRP.Settings.Get("mrp_hud", key)

	if v == nil then return fallback end

	return v
end

 
 
 
MRP.IconImage("breath", MRP.IconFile("breath", "breath_lungs.png"))
























 
 
 
 
local column = { frame = -1, cur = {}, last = {}, poolA = {}, poolB = {}, flip = false }

local function margin()
	return MRP.SH((MRP_HUD.Config and MRP_HUD.Config.MarginX) or 28)
end

 
function MRP_HUD.Right()
	return ScrW() - margin()
end

 
function MRP_HUD.ColumnTop()
	local gr = MRP_HUD.GradeRect

	if gr and gr.visible and gr.h > 0 then return gr.y + gr.h + MRP.SH(MRP.Space.SM) end

	return margin()
end

function MRP_HUD.Slot(id, order, w, h, reserve)
	local f = FrameNumber()

	if f ~= column.frame then
		local recycled = column.last

		for k in pairs(recycled) do recycled[k] = nil end

		column.last, column.cur, column.frame = column.cur, recycled, f
		column.flip = not column.flip
	end

	local pool = column.flip and column.poolA or column.poolB
	local e = pool[id]

	if not e then
		e = {}
		pool[id] = e
	end

	e.order, e.h = order, reserve or h
	column.cur[id] = e

	local y = MRP_HUD.ColumnTop()
	local gap = MRP.SH(MRP.Space.XS)

	for other, e in pairs(column.last) do
		if other ~= id and e.h > 0.5 and (e.order < order or e.order == order and other < id) then
			y = y + e.h + gap
		end
	end

	return math.Round(MRP_HUD.Right() - w), math.Round(y)
end

 
function MRP_HUD.ColumnBottom()
	local y, any = MRP_HUD.ColumnTop(), false
	local gr = MRP_HUD.GradeRect

	if gr and gr.visible and gr.h > 0 then any = true end

	 
	if column.frame >= FrameNumber() - 2 then
		for _, e in pairs(column.last) do
			if e.h > 0.5 then
				y = y + e.h + MRP.SH(MRP.Space.XS)
				any = true
			end
		end
	end

	return any and y or nil
end

 
hook.Add("MRP.NotifyTop", "MRP_HUD.Column", function()
	local b = MRP_HUD.ColumnBottom()

	if b then return b + MRP.SH(MRP.Space.XS) end
end)




















local events = MRP_HUD.Events or {}
MRP_HUD.Events = events

 
function MRP_HUD.Mark(key, kind)
	local e = events[key]

	if not e then
		e = {}
		events[key] = e
	end

	e.t, e.kind = RealTime(), kind
end

 
function MRP_HUD.Since(key)
	local e = events[key]

	if not e then return 99 end

	return RealTime() - e.t, e.kind
end

local HM, HV, HA = Matrix(), Vector(), Angle()

 
 
 
 
function MRP_HUD.PushAt(cx, cy, scale, ang, dx, dy)
	if not MRP.Vif then return false end

	scale, ang, dx, dy = scale or 1, ang or 0, dx or 0, dy or 0

	if math.abs(scale - 1) < 0.002 and math.abs(ang) < 0.05 and math.abs(dx) < 0.25 and math.abs(dy) < 0.25 then
		return false
	end

	HM:Identity()
	HV:SetUnpacked(cx + dx, cy + dy, 0)
	HM:Translate(HV)

	if ang ~= 0 then
		HA:SetUnpacked(0, ang, 0)
		HM:Rotate(HA)
	end

	HV:SetUnpacked(scale, scale, 1)
	HM:Scale(HV)
	HV:SetUnpacked(-cx, -cy, 0)
	HM:Translate(HV)

	cam.PushModelMatrix(HM, true)
	MRP_HUD.Depth = (MRP_HUD.Depth or 0) + 1

	return true
end

function MRP_HUD.PopAt(pushed)
	if pushed then
		cam.PopModelMatrix()
		MRP_HUD.Depth = (MRP_HUD.Depth or 1) - 1
	end
end

 
function MRP_HUD.Unwind(base)
	while (MRP_HUD.Depth or 0) > (base or 0) do
		cam.PopModelMatrix()
		MRP_HUD.Depth = MRP_HUD.Depth - 1
	end

	surface.SetAlphaMultiplier(1)
end

 
function MRP_HUD.Bounce(age, dur)
	if age >= dur then return 0 end

	local u = age / dur

	return math.sin(math.pi * u) * (1 - u)
end

 
function MRP_HUD.Burst(cx, cy, age, dur, radius, col, n)
	if age >= dur or not (MRP.Vif and MRP.Vif.Burst) then return end

	MRP.Vif.Burst(cx, cy, age / dur, radius, col, n)
end






















local BANNER = { Height = 34, Icon = 22, Glyph = 14, Line = 1.5 }
local banners = {}
local bannerPaths = {}

 
 

function MRP_HUD.Banner(id, order, o, alpha)
	local st = banners[id]

	if not st then
		st = {}
		banners[id] = st
	end

	if alpha < 0.02 then st.at = nil end
	if not st.at then st.at = RealTime() end

	st.tickKey = st.tickKey or (id .. ".tick")    

	local fade = MRP.Fade
	local h     = MRP.S(BANNER.Height)
	local padX  = MRP.S(MRP.Space.SM)
	local box   = MRP.S(BANNER.Icon)
	local space = MRP.S(MRP.Space.SM)
	local accent = o.accent or MRP.Color.Primary

	local tw = MRP.TextWidth(o.title, MRP.Font.WorldTitle)
	local lw = o.line and MRP.TextWidth(o.line, MRP.Font.WorldText) or 0
	local hw = o.clock and MRP.TextWidth(o.clock, MRP.Font.WorldTitle) or 0

	local w = padX * 2 + box + space + tw + (o.line and (space + lw) or 0) + (o.clock and (space + hw) or 0)
	local ease = MRP.Ease.OutCubic(alpha)
	local x, y = MRP_HUD.Slot(id, order, w, h, h * ease)
	local vif = MRP.Vif ~= nil

	 
	if vif then
		x = x + (1 - ease) * MRP.S(26)
	else
		y = y - MRP.S(10) * (1 - ease)
	end

	 
	if o.seconds and o.seconds <= 10 and o.seconds ~= st.lastSec then
		st.lastSec = o.seconds
		if o.seconds > 0 then MRP_HUD.Mark(st.tickKey) end
	end

	local t = (RealTime() - st.at) / 0.34
	local pop = (vif and t < 1) and (0.82 + 0.18 * MRP.Vif.Ease.pop(t)) or 1
	local pushed = MRP_HUD.PushAt(x + w, y + h / 2, pop)

	local r = MRP.S(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))
	Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))

	if vif then
		local thick = MRP.S(BANNER.Line)
		bannerPaths[id] = Draw.ContourPath(w, h, r, thick / 2, bannerPaths[id])
		local p = bannerPaths[id]
		local edge = fade(accent, alpha)

		 
		Draw.Stroke(x + p.x0, y + p.top, x + p.x0, y + p.bottom, thick, edge, true)

		if o.frac then
			Draw.ContourStroke(p, x, y, p.total * (1 - math.Clamp(o.frac, 0, 1)), thick, edge)
		end
	end

	 
	 
	local bx, by = x + padX, y + (h - box) / 2

	if o.brand then
		surface.SetAlphaMultiplier(alpha)
		Draw.GradientRounded(bx, by, box, box, MRP.S(MRP.Radius.SM), MRP.Grad.Brand)
		surface.SetAlphaMultiplier(1)
	else
		local breath = o.urgent and (0.75 + 0.25 * math.sin(RealTime() * 4)) or 1
		Draw.RoundedBox(bx, by, box, box, MRP.S(MRP.Radius.SM), fade(accent, alpha * breath))
	end

	local glyph = MRP.S(BANNER.Glyph)
	MRP_HUD.Icon(o.icon, bx + (box - glyph) / 2, by + (box - glyph) / 2, glyph, fade(MRP.Color.OverlayInk, alpha))

	local tx = bx + box + space

	Draw.Text(o.title, MRP.Font.WorldTitle, tx, y + h / 2, fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if o.line then
		Draw.Text(o.line, MRP.Font.WorldText, tx + tw + space, y + h / 2, fade(MRP.Color.OverlayMuted, alpha),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if o.clock then
		local age = MRP_HUD.Since(st.tickKey)
		local kick = 1 + 0.3 * MRP_HUD.Bounce(age, 0.3)

		MRP_HUD.TextScaled(o.clock, MRP.Font.WorldTitle, x + w - padX, y + h / 2, fade(accent, alpha),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, kick)
	end

	MRP_HUD.PopAt(pushed)

	return x, y, w, h
end

