-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/cl_charts.lua

























MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

GC.Charts = GC.Charts or {}

local Charts = GC.Charts
local Draw = MRP.Draw

local function S(n) return MRP.S(n) end

local function fr(n, d) return (string.gsub(string.format("%." .. (d or 0) .. "f", n), "%.", ",")) end

 
 
 

local function pad() return S(MRP.Space.SM) end

 
 
 
function Charts.Frame(w, h, title, legend, ctx)
	local r = S(MRP.Radius.LG)

	Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)

	local p = pad()
	local top = p

	if title then
		Draw.Text(title, MRP.Font.SmallStrong, p, p, MRP.Color.TextSoft)
		top = top + S(26)
	end

	 
	if legend then
		local x = w - p

		for i = #legend, 1, -1 do
			local item = legend[i]
			local tw = MRP.TextWidth(item[1], MRP.Font.Caption)

			Draw.Text(item[1], MRP.Font.Caption, x, p + S(2), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
			x = x - tw - S(6)

			local ly = p + S(11)
			if item[3] then
				Draw.Stroke(x - S(18), ly, x - S(12), ly, S(2), item[2])
				Draw.Stroke(x - S(7), ly, x - S(1), ly, S(2), item[2])
			else
				Draw.Stroke(x - S(18), ly, x - S(1), ly, S(3), item[2])
			end

			x = x - S(18) - S(MRP.Space.SM)
		end
	end

	 
	if ctx then
		Draw.Text("Glissez les points ronds pour régler", MRP.Font.Micro, w - p, h - p - S(12),
			MRP.Color.TextDisabled, TEXT_ALIGN_RIGHT)
	end

	local left = p + S(46)
	local bottom = S(24)

	return left, top, w - left - p, h - top - bottom - p
end

 
local function ranges(ctx, name, compute)
	if ctx and ctx.freeze and ctx.freeze[name] then return unpack(ctx.freeze[name]) end

	local r = { compute() }
	if ctx then ctx.ranges = ctx.ranges or {}; ctx.ranges[name] = r end

	return unpack(r)
end

 
local function mapper(x, y, w, h, xMin, xMax, yMin, yMax)
	local m = {}

	function m.px(v) return x + (v - xMin) / math.max(xMax - xMin, 1e-6) * w end
	function m.py(v) return y + h - (v - yMin) / math.max(yMax - yMin, 1e-6) * h end
	function m.vx(px) return xMin + math.Clamp((px - x) / math.max(w, 1), 0, 1) * (xMax - xMin) end
	function m.vy(py) return yMin + math.Clamp((y + h - py) / math.max(h, 1), 0, 1) * (yMax - yMin) end

	return m
end

 
local function niceStep(range, count)
	local raw = range / math.max(count, 1)
	local mag = 10 ^ math.floor(math.log10(math.max(raw, 1e-6)))
	local norm = raw / mag

	local step = norm < 1.5 and 1 or norm < 3.5 and 2 or norm < 7.5 and 5 or 10

	return step * mag
end

function Charts.Axes(x, y, w, h, xMin, xMax, yMin, yMax, xFmt, yFmt)
	local grid = MRP.Color.BorderSoft
	local label = MRP.Color.TextMuted
	local font = MRP.Font.Micro

	local xs = niceStep(xMax - xMin, 6)
	local v = math.ceil(xMin / xs) * xs

	while v <= xMax + 1e-6 do
		local px = x + (v - xMin) / math.max(xMax - xMin, 1e-6) * w

		Draw.Box(px, y, 1, h, grid)
		Draw.Text(xFmt and xFmt(v) or tostring(v), font, px, y + h + S(4), label, TEXT_ALIGN_CENTER)
		v = v + xs
	end

	local ys = niceStep(yMax - yMin, 4)
	v = math.ceil(yMin / ys) * ys

	while v <= yMax + 1e-6 do
		local py = y + h - (v - yMin) / math.max(yMax - yMin, 1e-6) * h

		Draw.Box(x, py, w, 1, grid)
		Draw.Text(yFmt and yFmt(v) or tostring(v), font, x - S(6), py, label, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		v = v + ys
	end
end

 
function Charts.Line(points, x, y, w, h, xMin, xMax, yMin, yMax, col, thick, dashed)
	local function px(p)
		return x + (p[1] - xMin) / math.max(xMax - xMin, 1e-6) * w,
			y + h - (math.Clamp(p[2], yMin, yMax) - yMin) / math.max(yMax - yMin, 1e-6) * h
	end

	for i = 2, #points do
		if not dashed or i % 2 == 0 then
			local x1, y1 = px(points[i - 1])
			local x2, y2 = px(points[i])

			Draw.Stroke(x1, y1, x2, y2, thick or S(2), col, true)
		end
	end
end

local function kmh(v) return tostring(math.Round(v)) end
local function thousands(v) return v >= 1000 and (math.Round(v / 1000, 1) .. "k") or tostring(math.Round(v)) end
local function rpmText(v) return MRP.Number(math.Round(v, -1)) .. " tr/min" end

 
 
 

 
 
 
 
 
function Charts.Handle(ctx, id, px, py, axis, set, label)
	if not ctx then return end

	ctx.handles[#ctx.handles + 1] = { id = id, x = px, y = py, axis = axis, set = set, label = label }

	local active = ctx.drag == id or ctx.hover == id
	local r = active and S(9) or S(7)

	Draw.Circle(px, py, r + S(2), MRP.Color.Surface)
	Draw.Circle(px, py, r, MRP.Color.Paper)
	Draw.Circle(px, py, r - S(3), MRP.Color.Primary)

	if active and label then
		ctx.tip = { x = px, y = py, text = label() }
	end
end

 
function Charts.Finish(ctx, w, h)
	local tip = ctx and ctx.tip
	if not tip or not tip.text then return end

	local font = MRP.Font.Caption
	local tw = MRP.TextWidth(tip.text, font)
	local bw, bh = tw + S(16), S(26)
	local bx = math.Clamp(tip.x + S(14), S(4), w - bw - S(4))
	local by = math.Clamp(tip.y - bh - S(10), S(4), h - bh - S(4))

	Draw.RoundedBox(bx, by, bw, bh, S(MRP.Radius.SM), MRP.Color.Text)
	Draw.Text(tip.text, font, bx + S(8), by + bh / 2, MRP.Color.TextInverse, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	ctx.tip = nil
end

 
 
 

function Charts.Engine(spec, origin, w, h, ctx)
	local x, y, cw, ch = Charts.Frame(w, h, "Couple et puissance selon le régime", {
		{ "Couple", MRP.Color.Text },
		{ "Puissance", MRP.Color.Primary },
		{ "Origine", MRP.Color.TextDisabled, true },
	}, ctx)

	local curve, peak = GC.EngineCurve(spec, 48)
	local oCurve, oPeak = GC.EngineCurve(origin, 48)

	 
	local xMin, xMax, yMax = ranges(ctx, "engine", function()
		return 0, math.max(spec.v.maxRPM, origin.v.maxRPM) * 1.2,
			math.max(peak.torque, oPeak.torque, 1) * 1.35
	end)

	local m = mapper(x, y, cw, ch, xMin, xMax, 0, yMax)

	Charts.Axes(x, y, cw, ch, xMin, xMax, 0, yMax, thousands, thousands)

	local function series(c, field, scale)
		local pts = {}
		for _, p in ipairs(c) do pts[#pts + 1] = { p.rpm, p[field] * (scale or 1) } end
		return pts
	end

	 
	 
	local pScale = math.max(peak.torque, 1)

	Charts.Line(series(oCurve, "torque"), x, y, cw, ch, xMin, xMax, 0, yMax, MRP.Color.TextDisabled, S(2), true)
	Charts.Line(series(curve, "powerRel", pScale), x, y, cw, ch, xMin, xMax, 0, yMax, MRP.Color.Primary, S(3))
	Charts.Line(series(curve, "torque"), x, y, cw, ch, xMin, xMax, 0, yMax, MRP.Color.Text, S(3))

	 
	local rx = m.px(spec.v.maxRPM)
	Draw.Box(rx - 1, y, S(2), ch, MRP.Alpha(MRP.Color.Danger, 160))
	Draw.Text("rupteur", MRP.Font.Micro, rx - S(4), y + S(2), MRP.Color.Danger, TEXT_ALIGN_RIGHT)

	Draw.Text(("Puissance maximale à %s"):format(rpmText(peak.powerRpm)),
		MRP.Font.Caption, x + S(6), y + S(4), MRP.Color.TextSoft)

	 
	Charts.Handle(ctx, "eng-low", m.px(spec.v.minRPM), m.py(spec.v.minTorque), "xy", function(mx, my)
		ctx.set("minRPM", math.min(m.vx(mx), spec.v.maxRPM - 500))
		ctx.set("minTorque", m.vy(my))
	end, function()
		return ("Ralenti %s · couple %s"):format(rpmText(spec.v.minRPM), MRP.Number(math.Round(spec.v.minTorque)))
	end)

	Charts.Handle(ctx, "eng-high", m.px(spec.v.maxRPM), m.py(spec.v.maxTorque), "xy", function(mx, my)
		ctx.set("maxRPM", math.max(m.vx(mx), spec.v.minRPM + 500))
		ctx.set("maxTorque", m.vy(my))
	end, function()
		return ("Rupteur %s · couple %s"):format(rpmText(spec.v.maxRPM), MRP.Number(math.Round(spec.v.maxTorque)))
	end)
end

 
 
 

 
 
 
 
function Charts.Shift(spec, origin, w, h, ctx)
	local x, y, cw, ch = Charts.Frame(w, h, "Régime selon la vitesse, à pleine charge", {
		{ "Passages", MRP.Color.Text },
		{ "Rétrogradages", MRP.Color.Warning, true },
		{ "Origine", MRP.Color.TextDisabled, true },
	}, ctx)

	if spec.maxGear < 1 then return end

	local _, radius = GC.Drive(spec)
	local up, down = GC.ShiftPoints(spec)
	local minR, maxR = spec.v.minRPM, spec.v.maxRPM
	local limit = (spec.v.limitFwd or 0) > 0 and spec.v.limitFwd or nil

	local xMax, yMax = ranges(ctx, "shift", function()
		local vTop = GC.ToKmh(GC.SpeedAt(spec, spec.maxGear, maxR, radius))
		return math.max(vTop * 1.1, 30), maxR * 1.25
	end)

	local m = mapper(x, y, cw, ch, 0, xMax, 0, yMax)

	Charts.Axes(x, y, cw, ch, 0, xMax, 0, yMax, kmh, thousands)

	local function speedAt(g, rpm) return GC.ToKmh(GC.SpeedAt(spec, g, rpm, radius)) end

	 
	if origin and origin.maxGear > 0 then
		local _, oRadius = GC.Drive(origin)
		local oUp = GC.ShiftPoints(origin)
		local prev = 0

		for g = 1, origin.maxGear do
			local top = oUp[g] or origin.v.maxRPM
			local v1 = GC.ToKmh(GC.SpeedAt(origin, g, top, oRadius))
			local pts = { { prev, GC.RPMAt(origin, g, GC.FromKmh(prev), oRadius) }, { v1, top } }

			Charts.Line(pts, x, y, cw, ch, 0, xMax, 0, yMax, MRP.Color.TextDisabled, S(2), false)
			prev = v1
		end
	end

	 
	Draw.Box(x, m.py(maxR), cw, 1, MRP.Alpha(MRP.Color.Danger, 150))
	Draw.Box(x, m.py(minR), cw, 1, MRP.Alpha(MRP.Color.TextMuted, 90))

	local prev = 0
	local tops = {}

	for g = 1, spec.maxGear do
		local top = up[g] or maxR
		local v1 = speedAt(g, top)
		local col = MRP.Color.Text

		 
		Charts.Line({ { 0, 0 }, { speedAt(g, maxR), maxR } }, x, y, cw, ch, 0, xMax, 0, yMax,
			MRP.Alpha(MRP.Color.TextMuted, 50), S(1))

		 
		local rpm0 = GC.RPMAt(spec, g, GC.FromKmh(prev), radius)
		Charts.Line({ { prev, rpm0 }, { v1, top } }, x, y, cw, ch, 0, xMax, 0, yMax, col, S(3))

		 
		if g < spec.maxGear then
			local after = GC.RPMAt(spec, g + 1, GC.FromKmh(v1), radius)
			Charts.Line({ { v1, top }, { v1, after } }, x, y, cw, ch, 0, xMax, 0, yMax, MRP.Alpha(col, 120), S(2))
		end

		local lx = math.min(m.px(v1), x + cw)
		Draw.Text(tostring(g), MRP.Font.Caption, lx + S(10), m.py(math.min(top, yMax)) - S(16), col)

		tops[g] = v1
		prev = v1
	end

	 
	Charts.Handle(ctx, "redline", x + cw - S(10), m.py(maxR), "y", function(_, my)
		ctx.set("maxRPM", math.max(m.vy(my), minR + 500))
	end, function() return "Rupteur " .. rpmText(maxR) end)

	 
	for g = 1, spec.maxGear - 1 do
		if up[g] then
			Charts.Handle(ctx, "up-" .. g, m.px(tops[g]), m.py(up[g]), "y", function(_, my)
				ctx.setShift("up", g, m.vy(my))
			end, function()
				return ("%d → %d à %s · %d km/h"):format(g, g + 1, rpmText(up[g]), math.Round(tops[g]))
			end)
		end

		local d = down[g + 1]
		if d then
			local vd = speedAt(g + 1, d)

			Charts.Handle(ctx, "down-" .. (g + 1), m.px(vd), m.py(d), "y", function(_, my)
				ctx.setShift("down", g + 1, m.vy(my))
			end, function()
				return ("%d → %d sous %s · %d km/h"):format(g + 1, g, rpmText(d), math.Round(vd))
			end)
		end
	end

	 
	 
	local lx = limit and m.px(math.min(limit, xMax)) or (x + cw)

	if limit then
		Draw.Box(lx - 1, y, S(2), ch, MRP.Alpha(MRP.Color.Info, 170))
		Draw.Text(("limiteur %d"):format(limit), MRP.Font.Micro, lx - S(4), y + ch - S(16), MRP.Color.Info, TEXT_ALIGN_RIGHT)
	end

	Charts.Handle(ctx, "limit", lx, y + S(10), "x", function(mx)
		local v = m.vx(mx)
		ctx.set("limitFwd", v >= xMax * 0.98 and 0 or v)
	end, function()
		return limit and ("Limiteur %d km/h (tout à droite : aucun)"):format(limit) or "Limiteur : aucun (tirez vers la gauche)"
	end)
end

 
 
 

function Charts.Grip(spec, origin, w, h, ctx)
	local x, y, cw, ch = Charts.Frame(w, h, "Adhérence latérale selon l'angle de glisse", {
		{ "Réglage", MRP.Color.Text },
		{ "Origine", MRP.Color.TextDisabled, true },
	}, ctx)

	local yMax = ranges(ctx, "grip", function()
		return math.max(spec.v.sideTractionMax, spec.v.sideTractionMin,
			origin.v.sideTractionMax, origin.v.sideTractionMin, 1) * 1.4
	end)

	local m = mapper(x, y, cw, ch, 0, 90, 0, yMax)

	Charts.Axes(x, y, cw, ch, 0, 90, 0, yMax, function(v) return v .. "°" end, thousands)

	local function series(s)
		local pts = {}
		for a = 0, 90, 2 do pts[#pts + 1] = { a, GC.SideGrip(s, a) } end
		return pts
	end

	Charts.Line(series(origin), x, y, cw, ch, 0, 90, 0, yMax, MRP.Color.TextDisabled, S(2), true)
	Charts.Line(series(spec), x, y, cw, ch, 0, 90, 0, yMax, MRP.Color.Text, S(3))

	local ang = spec.v.sideTractionMaxAng or 0

	Charts.Handle(ctx, "grip-peak", m.px(ang), m.py(spec.v.sideTractionMax), "xy", function(mx, my)
		ctx.set("sideTractionMaxAng", m.vx(mx))
		ctx.set("sideTractionMax", m.vy(my))
	end, function()
		return ("Grip maximal %s jusqu'à %d°"):format(MRP.Number(math.Round(spec.v.sideTractionMax)), math.Round(ang))
	end)

	Charts.Handle(ctx, "grip-slide", m.px(90) - S(10), m.py(spec.v.sideTractionMin), "y", function(_, my)
		ctx.set("sideTractionMin", m.vy(my))
	end, function()
		return "Grip en glisse " .. MRP.Number(math.Round(spec.v.sideTractionMin))
	end)
end

 
 
 

 
 
 
 
 
 
 
 
local FALLBACK = {
	DefaultGrip = 0.9,
	FORCE_TO_ACCEL = 600 / 9,
	FALLBACK_WHEELBASE = 110,
	AERO_REF_SPEED = 200 / GC.KMH_PER_UPS,
	AERO_MAX_FACTOR = 1.5,
}

function FALLBACK.Limit(speed, maxAngle, wheelbase, latAccel)
	if speed < 1 or latAccel <= 0 then return maxAngle end
	return math.min(maxAngle, math.deg(math.atan(wheelbase * latAccel / (speed * speed))))
end

function FALLBACK.Wheelbase(wheels)
	local fx, fn, rx, rn = 0, 0, 0, 0
	for _, w in ipairs(wheels) do
		if w.steer then fx, fn = fx + w.x, fn + 1 else rx, rn = rx + w.x, rn + 1 end
	end
	if fn < 1 or rn < 1 then return FALLBACK.FALLBACK_WHEELBASE end
	local l = math.abs(fx / fn - rx / rn)
	return l > 10 and l or FALLBACK.FALLBACK_WHEELBASE
end

function FALLBACK.LateralCapacity(sideTractionSum, mass)
	return sideTractionSum * FALLBACK.FORCE_TO_ACCEL / math.max(mass, 1)
end

function FALLBACK.AeroGrip(downforce, speed)
	if not downforce or downforce <= 0 then return 1 end
	local x = speed / FALLBACK.AERO_REF_SPEED
	return 1 + downforce * math.min(x * x, FALLBACK.AERO_MAX_FACTOR)
end

local function law()
	local D = Glide and Glide.MRP_Direction
	if D and D.Limit and D.AeroGrip then return D end
	return FALLBACK
end

local function steerLaw(s)
	local D = law()
	local v = s.v
	local wheels, n = {}, 0

	for _, w in ipairs(s.wheels or {}) do
		wheels[#wheels + 1] = { x = w.x or 0, steer = w.front }
		n = n + 1
	end

	local capacity = D.LateralCapacity(n * (v.sideTractionMax or 2000), v.chassisMass or 1000)

	return D.Wheelbase(wheels), capacity
end

 
local function targetAccel(s, speed)
	local D = law()
	local _, capacity = steerLaw(s)
	local grip = s.v.steerGrip or D.DefaultGrip

	return capacity * grip * D.AeroGrip(s.v.downforce or 0, speed)
end

local function steerAt(s, kmhValue)
	local speed = GC.FromKmh(kmhValue)
	local wheelbase = steerLaw(s)

	return law().Limit(speed, s.v.maxSteerAngle or 35, wheelbase, targetAccel(s, speed))
end

 
 
local function radiusAt(s, kmhValue)
	local speed = GC.FromKmh(kmhValue)
	local wheelbase = steerLaw(s)
	local angle = math.max(steerAt(s, kmhValue), 0.05)

	return wheelbase / math.tan(math.rad(angle)) * GC.M_PER_UNIT
end

GC.SteerAt, GC.TurnRadiusAt = steerAt, radiusAt

 
 
local GRIP_HANDLE_KMH = 60
local AERO_HANDLE_KMH = 180

 
local function setGripFor(ctx, s, kmhValue, accel)
	local D = law()
	local _, capacity = steerLaw(s)
	local aero = D.AeroGrip(s.v.downforce or 0, GC.FromKmh(kmhValue))

	ctx.set("steerGrip", accel / math.max(capacity * aero, 1))
end

 
local function setAeroFor(ctx, s, kmhValue, accel)
	local D = law()
	local _, capacity = steerLaw(s)
	local base = capacity * (s.v.steerGrip or D.DefaultGrip)
	local x = GC.FromKmh(kmhValue) / D.AERO_REF_SPEED

	ctx.set("downforce", math.max(accel / math.max(base, 1) - 1, 0) / math.max(math.min(x * x, D.AERO_MAX_FACTOR), 0.01))
end

function Charts.Steering(spec, origin, w, h, ctx)
	local x, y, cw, ch = Charts.Frame(w, h, "Braquage disponible selon la vitesse (touche enfoncée)", {
		{ "Réglage", MRP.Color.Text },
		{ "Origine", MRP.Color.TextDisabled, true },
	}, ctx)

	local xMax, yMax = ranges(ctx, "steer", function()
		return 220, math.max(spec.v.maxSteerAngle, origin.v.maxSteerAngle) * 1.35
	end)

	local m = mapper(x, y, cw, ch, 0, xMax, 0, yMax)

	Charts.Axes(x, y, cw, ch, 0, xMax, 0, yMax, kmh, function(v) return v .. "°" end)

	local function series(s)
		local pts = {}
		for i = 0, 80 do
			local k = xMax * i / 80
			pts[#pts + 1] = { k, steerAt(s, k) }
		end
		return pts
	end

	Charts.Line(series(origin), x, y, cw, ch, 0, xMax, 0, yMax, MRP.Color.TextDisabled, S(2), true)
	Charts.Line(series(spec), x, y, cw, ch, 0, xMax, 0, yMax, MRP.Color.Text, S(3))

	local maxA = spec.v.maxSteerAngle

	Charts.Handle(ctx, "steer-max", m.px(0) + S(10), m.py(maxA), "y", function(_, my)
		ctx.set("maxSteerAngle", m.vy(my))
	end, function() return ("Braquage à l'arrêt %d°"):format(math.Round(maxA)) end)

	 
	 
	local at = steerAt(spec, GRIP_HANDLE_KMH)

	Charts.Handle(ctx, "steer-grip", m.px(GRIP_HANDLE_KMH), m.py(at), "y", function(_, my)
		local wheelbase = steerLaw(spec)
		local speed = GC.FromKmh(GRIP_HANDLE_KMH)
		local angle = math.Clamp(m.vy(my), 0.1, math.max(maxA - 0.1, 0.2))

		setGripFor(ctx, spec, GRIP_HANDLE_KMH, math.tan(math.rad(angle)) * speed * speed / math.max(wheelbase, 1))
	end, function()
		return ("%d km/h : %s° - force du virage %d %%"):format(GRIP_HANDLE_KMH, fr(at, 1),
			math.Round((spec.v.steerGrip or law().DefaultGrip) * 100))
	end)
end

function Charts.SteeringRadius(spec, origin, w, h, ctx)
	local x, y, cw, ch = Charts.Frame(w, h, "Rayon du virage à fond selon la vitesse (plus bas = tourne plus serré)", {
		{ "Réglage", MRP.Color.Text },
		{ "Origine", MRP.Color.TextDisabled, true },
	}, ctx)

	local xMax, yMax = ranges(ctx, "radius", function()
		return 220, math.min(math.max(radiusAt(origin, 200), radiusAt(spec, 200), 60) * 1.15, 600)
	end)

	local m = mapper(x, y, cw, ch, 0, xMax, 0, yMax)

	Charts.Axes(x, y, cw, ch, 0, xMax, 0, yMax, kmh, function(v) return v .. " m" end)

	local function series(s)
		local pts = {}
		for i = 0, 80 do
			local k = xMax * i / 80
			pts[#pts + 1] = { k, math.min(radiusAt(s, k), yMax) }
		end
		return pts
	end

	Charts.Line(series(origin), x, y, cw, ch, 0, xMax, 0, yMax, MRP.Color.TextDisabled, S(2), true)
	Charts.Line(series(spec), x, y, cw, ch, 0, xMax, 0, yMax, MRP.Color.Text, S(3))

	 
	local marks = {}
	for _, k in ipairs({ 50, 100, 150, 200 }) do
		marks[#marks + 1] = ("%d km/h : %d m"):format(k, math.Round(radiusAt(spec, k)))
	end
	Draw.Text(table.concat(marks, "  ·  "), MRP.Font.Small, x + S(8), y + S(4), MRP.Color.TextSoft)

	 
	local rGrip = math.min(radiusAt(spec, GRIP_HANDLE_KMH), yMax)

	Charts.Handle(ctx, "radius-grip", m.px(GRIP_HANDLE_KMH), m.py(rGrip), "y", function(_, my)
		local speed = GC.FromKmh(GRIP_HANDLE_KMH)
		local r = math.max(m.vy(my), 2) / GC.M_PER_UNIT

		setGripFor(ctx, spec, GRIP_HANDLE_KMH, speed * speed / r)
	end, function()
		return ("%d km/h : %d m - force du virage %d %%"):format(GRIP_HANDLE_KMH, math.Round(radiusAt(spec, GRIP_HANDLE_KMH)),
			math.Round((spec.v.steerGrip or law().DefaultGrip) * 100))
	end)

	 
	 
	local rAero = math.min(radiusAt(spec, AERO_HANDLE_KMH), yMax)

	Charts.Handle(ctx, "radius-aero", m.px(AERO_HANDLE_KMH), m.py(rAero), "y", function(_, my)
		local speed = GC.FromKmh(AERO_HANDLE_KMH)
		local r = math.max(m.vy(my), 5) / GC.M_PER_UNIT

		setAeroFor(ctx, spec, AERO_HANDLE_KMH, speed * speed / r)
	end, function()
		return ("%d km/h : %d m - appui %d %%"):format(AERO_HANDLE_KMH, math.Round(radiusAt(spec, AERO_HANDLE_KMH)),
			math.Round((spec.v.downforce or 0) * 100))
	end)
end

 
 
 

 
 
 
 
function Charts.Gauge(x, y, w, h, title, value, origin, vMin, vMax, zones, fmt, ctx, id, onDrag)
	Draw.Text(title, MRP.Font.SmallStrong, x, y, MRP.Color.TextSoft)

	local text = fmt and fmt(value) or tostring(value)
	Draw.Text(text, MRP.Font.H3, x + w, y - S(6), MRP.Color.Text, TEXT_ALIGN_RIGHT)

	local by = y + S(34)
	local bh = S(10)

	local from = vMin
	local current

	for _, z in ipairs(zones) do
		local x1 = x + (math.max(from, vMin) - vMin) / (vMax - vMin) * w
		local x2 = x + (math.min(z.to, vMax) - vMin) / (vMax - vMin) * w

		Draw.Box(x1, by, math.max(x2 - x1 - S(2), 1), bh, MRP.Alpha(z.col, 90))
		Draw.Text(z.label, MRP.Font.Micro, (x1 + x2) / 2, by + bh + S(4), MRP.Color.TextMuted, TEXT_ALIGN_CENTER)

		if not current and value <= z.to then current = z end
		from = z.to
	end

	current = current or zones[#zones]

	if origin then
		local ox = x + (math.Clamp(origin, vMin, vMax) - vMin) / (vMax - vMin) * w
		Draw.Box(ox - 1, by - S(5), S(2), bh + S(10), MRP.Color.TextDisabled)
	end

	local vx = x + (math.Clamp(value, vMin, vMax) - vMin) / (vMax - vMin) * w

	if ctx and onDrag then
		Charts.Handle(ctx, id, vx, by + bh / 2, "x", function(mx)
			onDrag(vMin + math.Clamp((mx - x) / w, 0, 1) * (vMax - vMin))
		end, function() return title .. " : " .. text end)
	else
		Draw.Circle(vx, by + bh / 2, S(9), MRP.Color.Base)
		Draw.Circle(vx, by + bh / 2, S(7), current.col)
	end

	return current
end

 
 
 

Charts.SagZones = {
	{ to = 0.1, label = "très sèche", col = MRP.Color.Warning },
	{ to = 0.6, label = "dans la course", col = MRP.Color.Success },
	{ to = 0.85, label = "basse", col = MRP.Color.Warning },
	{ to = 1.2, label = "talonne", col = MRP.Color.Danger },
}

Charts.FreqZones = {
	{ to = 1.0, label = "très souple", col = MRP.Color.Info },
	{ to = 1.5, label = "confort", col = MRP.Color.Success },
	{ to = 2.0, label = "route", col = MRP.Color.Success },
	{ to = 2.6, label = "sport", col = MRP.Color.Warning },
	{ to = 4.0, label = "piste", col = MRP.Color.Danger },
}

Charts.ZetaZones = {
	{ to = 0.18, label = "rebondit", col = MRP.Color.Danger },
	{ to = 0.3, label = "souple", col = MRP.Color.Warning },
	{ to = 0.55, label = "routier", col = MRP.Color.Success },
	{ to = 0.85, label = "ferme", col = MRP.Color.Warning },
	{ to = 1.4, label = "figé", col = MRP.Color.Danger },
}

function Charts.Suspension(spec, origin, w, h, ctx)
	local _, y = Charts.Frame(w, h, "Ce que la suspension donne, par roue moyenne", nil, ctx)

	local s, o = GC.Suspension(spec), GC.Suspension(origin)
	local gx = pad()
	local gap = S(MRP.Space.XL)
	local col = (w - gx * 2 - gap * 2) / 3

	local v = spec.v
	local n = math.max(#spec.wheels, 1)
	local mass = v.chassisMass or 1000
	local mw = mass / n

	 
	 
	Charts.Gauge(gx, y + S(4), col, 0, "Enfoncement à l'arrêt", s.sagPct, o.sagPct, 0, 1.2,
		Charts.SagZones, function(val) return fr(val * 100) .. " %" end, ctx, "susp-sag", function(sag)
			sag = math.max(sag, 0.02)
			ctx.set("springStrength", GC.STATIC_LOAD * mass / (n * sag * math.max(v.suspensionLength, 0.1)))
		end)

	Charts.Gauge(gx + col + gap, y + S(4), col, 0, "Fréquence propre", s.freq, o.freq, 0.5, 4,
		Charts.FreqZones, function(val) return fr(val, 2) .. " Hz" end, ctx, "susp-freq", function(f)
			local omega = 2 * math.pi * f
			ctx.set("springStrength", omega * omega * mw / GC.FORCE_TO_ACCEL)
		end)

	Charts.Gauge(gx + (col + gap) * 2, y + S(4), col, 0, "Amortissement", s.zeta, o.zeta, 0, 1.4,
		Charts.ZetaZones, function(val) return "ζ " .. fr(val, 2) end, ctx, "susp-zeta", function(z)
			ctx.set("springDamper", z * 2 * math.sqrt(math.max(v.springStrength, 1) * GC.FORCE_TO_ACCEL * mw))
		end)

	Draw.Text(("Enfoncement %s u sur %s u de course · la caisse oscille %s fois par seconde après une bosse"):format(
		fr(s.sag, 1), fr(v.suspensionLength, 1), fr(s.freq, 1)),
		MRP.Font.Caption, pad(), h - pad() - S(32), MRP.Color.TextMuted)
end

 
 
 

function Charts.Brakes(spec, origin, w, h, ctx)
	local _, y, cw = Charts.Frame(w, h, "Force de freinage par roue, face à l'adhérence du pneu", nil, ctx)

	local v = spec.v
	local bias = v.brakeBias or 0.5
	local tb = v.forwardTractionBias or 0
	local frontMul, rearMul = 1 + math.Clamp(tb, -1, 0), 1 - math.Clamp(tb, 0, 1)
	local caps = { front = v.forwardTractionMax * frontMul, rear = v.forwardTractionMax * rearMul }
	local force = { front = bias * v.brakePower, rear = (1 - bias) * v.brakePower }

	local scale = ranges(ctx, "brakes", function()
		return math.max(caps.front, caps.rear, force.front, force.rear, 1) * 1.5
	end)

	local x = pad() + S(80)
	local bw = cw + S(46) - S(80)

	local function toForce(mx) return math.Clamp((mx - x) / bw, 0, 1) * scale end

	 
	 
	local function setAxle(axle, f)
		local other = axle == "front" and force.rear or force.front
		local total = math.max(f + other, 1)
		local share = math.Clamp((axle == "front" and f or other) / total, 0.2, 0.8)

		ctx.set("brakePower", total)
		ctx.set("brakeBias", share)
	end

	local rows = {
		{ key = "front", label = "Avant" },
		{ key = "rear", label = "Arrière" },
	}

	for i, row in ipairs(rows) do
		local ry = y + (i - 1) * S(44) + S(4)
		local f, cap = force[row.key], caps[row.key]
		local locks = f > cap

		Draw.Text(row.label, MRP.Font.SmallStrong, pad(), ry + S(4), MRP.Color.TextSoft)

		Draw.RoundedBox(x, ry, bw, S(22), S(4), MRP.Color.ControlBg)
		Draw.RoundedBox(x, ry, math.max(bw * math.min(f / scale, 1), 1), S(22), S(4),
			locks and MRP.Color.Danger or MRP.Color.Text)

		local cx = x + bw * math.min(cap / scale, 1)
		Draw.Box(cx - 1, ry - S(4), S(2), S(30), MRP.Color.Warning)

		Draw.Text(locks and "bloque : la roue glisse avant la fin de la pédale" or "freine sans bloquer",
			MRP.Font.Caption, x + S(8), ry + S(24), locks and MRP.Color.Danger or MRP.Color.TextMuted)

		Charts.Handle(ctx, "brake-" .. row.key, x + bw * math.min(f / scale, 1), ry + S(11), "x", function(mx)
			setAxle(row.key, toForce(mx))
		end, function()
			return ("%s : %s par roue (%d %% du freinage)"):format(row.label, MRP.Number(math.Round(f)),
				math.Round((row.key == "front" and bias or 1 - bias) * 100))
		end)

		 
		 
		Charts.Handle(ctx, "cap-" .. row.key, cx, ry - S(6), "x", function(mx)
			local mul = row.key == "front" and frontMul or rearMul
			ctx.set("forwardTractionMax", toForce(mx) / math.max(mul, 0.05))
		end, function()
			return "Adhérence du pneu " .. MRP.Number(math.Round(cap))
		end)
	end

	Draw.Text("Trait jaune : l'adhérence du pneu. Une barre qui le dépasse bloque la roue.",
		MRP.Font.Caption, pad(), h - pad() - S(32), MRP.Color.TextMuted)
end

 
 
 

function Charts.Drive(spec, origin, w, h, ctx)
	local _, y, cw = Charts.Frame(w, h, "Répartition du couple", nil, ctx)

	local front = 0.5 + (spec.v.powerDistribution or 0) * 0.5
	local oFront = 0.5 + (origin.v.powerDistribution or 0) * 0.5

	local x = pad()
	local bw = cw + S(46)
	local by = y + S(10)
	local bh = S(26)

	Draw.RoundedBox(x, by, bw, bh, S(6), MRP.Color.ControlBg)
	Draw.RoundedBox(x, by, math.max(bw * front, 1), bh, S(6), MRP.Color.Text)

	Draw.Text(("Avant %d %%"):format(math.Round(front * 100)), MRP.Font.SmallStrong, x + S(10), by + bh / 2,
		MRP.Color.TextInverse, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Draw.Text(("Arrière %d %%"):format(math.Round((1 - front) * 100)), MRP.Font.SmallStrong, x + bw - S(10), by + bh / 2,
		MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local ox = x + bw * oFront
	Draw.Box(ox - 1, by - S(5), S(2), bh + S(10), MRP.Color.Primary)

	local kind = front >= 0.95 and "Traction" or front <= 0.05 and "Propulsion"
		or front > 0.6 and "Intégrale à dominante avant" or front < 0.4 and "Intégrale à dominante arrière"
		or "Intégrale équilibrée"

	Draw.Text(kind .. " · repère corail : origine", MRP.Font.Caption, x, by + bh + S(8), MRP.Color.TextMuted)

	Charts.Handle(ctx, "drive", x + bw * front, by + bh / 2, "x", function(mx)
		ctx.set("powerDistribution", math.Clamp((mx - x) / bw, 0, 1) * 2 - 1)
	end, function()
		return ("Avant %d %% · arrière %d %%"):format(math.Round(front * 100), math.Round((1 - front) * 100))
	end)
end

