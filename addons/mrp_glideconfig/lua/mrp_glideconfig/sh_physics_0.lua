-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/sh_physics.lua


















MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

local Clamp = math.Clamp

 
 
 

 
 
function GC.NumKeys(t)
	local out = {}
	if not istable(t) then return out end

	for k, v in pairs(t) do
		local n = tonumber(k)
		if n then out[n] = tonumber(v) or v end
	end

	return out
end

 
function GC.ForwardGears(gears)
	local n = 0
	while gears[n + 1] do n = n + 1 end
	return n
end

 
 
 
 
function GC.Spec(origin, profile)
	local v = {}

	for key, value in pairs(origin.values or {}) do v[key] = value end

	if profile and profile.values then
		for key, value in pairs(profile.values) do v[key] = value end
	end

	local gears = GC.NumKeys(profile and profile.gears or origin.gears)

	return {
		v = v,
		gears = gears,
		maxGear = GC.ForwardGears(gears),
		up = GC.NumKeys(profile and profile.up),
		down = GC.NumKeys(profile and profile.down),
		wheels = origin.wheels or {},
		vtype = origin.vtype,
	}
end

 
 
 

 
 
function GC.Drive(spec)
	local front = 0.5 + (spec.v.powerDistribution or 0) * 0.5
	local nf, nr = 0, 0

	for _, w in ipairs(spec.wheels) do
		if w.front then nf = nf + 1 else nr = nr + 1 end
	end

	local factors, inv = {}, 0

	for i, w in ipairs(spec.wheels) do
		local df

		if w.front then
			df = nf > 0 and front / nf or 0
		else
			df = nr > 0 and (1 - front) / nr or 0
		end

		factors[i] = df
		inv = inv + df / math.max(w.r or 15, 1)
	end

	 
	local radius = inv > 0 and 1 / inv or 15

	return factors, radius
end

 
function GC.SpeedAt(spec, gear, rpm, radius)
	local ratio = spec.gears[gear]
	local diff = spec.v.differentialRatio or 1
	if not ratio or ratio <= 0 or diff <= 0 then return 0 end

	if not radius then radius = select(2, GC.Drive(spec)) end

	return rpm / (GC.RPM_PER_RADS * ratio * diff) * radius
end

 
function GC.RPMAt(spec, gear, ups, radius)
	local ratio = spec.gears[gear]
	local diff = spec.v.differentialRatio or 1
	if not ratio then return 0 end

	if not radius then radius = select(2, GC.Drive(spec)) end

	return ups / radius * GC.RPM_PER_RADS * ratio * diff
end

function GC.ToKmh(ups) return ups * GC.KMH_PER_UPS end
function GC.FromKmh(kmh) return kmh / GC.KMH_PER_UPS end

 
 
 

 
function GC.Torque(spec, rpm)
	local v = spec.v
	local minR, maxR = v.minRPM or 500, v.maxRPM or 6000
	local t = math.Remap(Clamp(rpm, minR, maxR), minR, maxR, v.minTorque or 0, v.maxTorque or 0)

	if v.turbo then t = t * (1 + (Clamp(rpm, minR, maxR) / maxR) * 0.3) end

	return t
end

 
 
function GC.EngineCurve(spec, steps)
	steps = steps or 40

	local minR, maxR = spec.v.minRPM or 500, spec.v.maxRPM or 6000
	local out, peakP, peakT, peakPRpm, peakTRpm = {}, 0, 0, minR, minR

	for i = 0, steps do
		local rpm = minR + (maxR - minR) * i / steps
		local t = GC.Torque(spec, rpm)
		local p = t * rpm

		out[#out + 1] = { rpm = rpm, torque = t, power = p }

		if p > peakP then peakP, peakPRpm = p, rpm end
		if t > peakT then peakT, peakTRpm = t, rpm end
	end

	for _, pt in ipairs(out) do pt.powerRel = peakP > 0 and pt.power / peakP or 0 end

	return out, { torque = peakT, torqueRpm = peakTRpm, powerRpm = peakPRpm }
end

 
 
 

 
 
 
 
 
 
 
 
function GC.ShiftPoints(spec)
	local v = spec.v
	local minR, maxR = v.minRPM or 500, v.maxRPM or 6000
	local up, down = {}, {}
	local ceiling = maxR * 0.98

	for g = 1, spec.maxGear do
		if g < spec.maxGear then
			local u = v.customShift and spec.up[g] or nil
			up[g] = Clamp(u or maxR * 0.95, minR + 100, ceiling)
		end

		if g > 1 then
			local d = v.customShift and spec.down[g] or nil
			down[g] = Clamp(d or (minR + (maxR - minR) * 0.2), minR, ceiling)
		end
	end

	return up, down
end

 
 
 
function GC.SeedShift(spec)
	local saved = spec.v.customShift
	spec.v.customShift = false

	local up, down = GC.ShiftPoints(spec)

	spec.v.customShift = saved

	return up, down
end

 
 
 
function GC.ShiftIssues(spec)
	local up, down = GC.ShiftPoints(spec)
	local v = spec.v
	local minR, maxR = v.minRPM or 500, v.maxRPM or 6000
	local issues = {}

	local function add(g, level, text)
		issues[g] = issues[g] or {}
		table.insert(issues[g], { level = level, text = text })
	end

	for g = 1, spec.maxGear - 1 do
		local r1, r2 = spec.gears[g], spec.gears[g + 1]

		if r1 and r2 then
			if r2 >= r1 then
				add(g + 1, "danger", ("Rapport %d plus court que le %d : il n'allonge pas."):format(g + 1, g))
			end

			local after = up[g] * r2 / r1

			if after < minR then
				add(g, "warning", ("Après le passage, le moteur tombe à %d tr/min, sous le ralenti."):format(after))
			end

			if v.customShift and down[g + 1] and after <= down[g + 1] then
				add(g, "danger", ("Pompage : on arrive en %de à %d tr/min, sous son régime de rétrogradage (%d)."):format(
					g + 1, after, down[g + 1]))
			end

			if v.customShift and spec.up[g] and spec.up[g] > maxR * 0.98 then
				add(g, "warning", "Régime de passage au-delà du rupteur : ramené à 98 % du rupteur.")
			end
		end
	end

	for g = 2, spec.maxGear - 1 do
		if v.customShift and down[g] and up[g] and down[g] >= up[g] then
			add(g, "danger", "Rétrogradage au-dessus du passage supérieur : la boîte oscille.")
		end
	end

	return issues
end

 
 
 

 
 
 
 
 
 
 
 
 
function GC.Suspension(spec)
	local v = spec.v
	local n = math.max(#spec.wheels, 1)
	local m = v.chassisMass or 1000
	local k = math.max(v.springStrength or 500, 1)
	local d = v.springDamper or 0
	local len = math.max(v.suspensionLength or 10, 0.1)

	local mw = m / n
	local kReal = k * GC.FORCE_TO_ACCEL
	local sag = GC.STATIC_LOAD * m / (n * k)

	local omega = math.sqrt(kReal / mw)
	local zeta = d / (2 * math.sqrt(kReal * mw))

	return { sag = sag, sagPct = sag / len, freq = omega / (2 * math.pi), zeta = zeta }
end

 
 
 
function GC.SuspensionFor(spec, freq, zeta, maxSag)
	local v = spec.v
	local n = math.max(#spec.wheels, 1)
	local m = v.chassisMass or 1000
	local len = v.suspensionLength or 10
	local mw = m / n

	local omega = 2 * math.pi * freq
	local k = omega * omega * mw / GC.FORCE_TO_ACCEL

	 
	local kMin = GC.STATIC_LOAD * m / (n * (maxSag or 0.45) * len)
	k = math.max(k, kMin)

	local d = zeta * 2 * math.sqrt(k * GC.FORCE_TO_ACCEL * mw)

	local fs = GC.Fields
	return Clamp(math.Round(k / 10) * 10, fs.springStrength.min, fs.springStrength.max),
		Clamp(math.Round(d / 50) * 50, fs.springDamper.min, fs.springDamper.max)
end

 
 
 

local KMH100 = 100 / GC.KMH_PER_UPS

 
 
 
 
 
 
 
function GC.Simulate(spec, maxTime)
	maxTime = maxTime or 40

	local v = spec.v
	local factors, radius = GC.Drive(spec)
	local n = math.max(#spec.wheels, 1)
	local m = math.max(v.chassisMass or 1000, 1)
	local up = GC.ShiftPoints(spec)

	local bias = v.forwardTractionBias or 0
	local capFront = (v.forwardTractionMax or 2000) * (1 + Clamp(bias, -1, 0))
	local capRear = (v.forwardTractionMax or 2000) * (1 - Clamp(bias, 0, 1))

	local diff = v.differentialRatio or 1
	local eff = v.transmissionEfficiency or 0.8
	local minR, maxR = v.minRPM or 500, v.maxRPM or 6000
	local shiftDelay = (v.shiftTime or 0.3) * (v.fastShift and 0.5 or 1)
	local limit = (v.limitFwd or 0) > 0 and GC.FromKmh(v.limitFwd) or nil
	local fade = GC.FromKmh(8)

	local dt = 1 / 66
	local speed, t, gear = 0, 0, 1
	local clutch, throttle, cd = 1, 0, 0
	local res = { shifts = {}, vmax = 0, tVmax = 0 }
	local stall = 0

	while t < maxTime do
		t = t + dt

		local target = 1
		if cd > 0 then
			cd = cd - dt
			target = 0
		end

		throttle = math.Approach(throttle, target, dt * 4)

		 
		 
		local clutchTarget = cd > 0 and 1 or 0
		clutch = math.Approach(clutch, clutchTarget, dt * (gear < 2 and 6 or 2))

		local rpmTrans = GC.RPMAt(spec, gear, speed, radius)
		local rpm = Clamp(rpmTrans, minR, maxR)

		local torque = GC.Torque(spec, rpm) * (1 - clutch) * spec.gears[gear] * diff * eff * throttle
		if rpmTrans > maxR * 1.2 then torque = 0 end

		if limit then
			torque = torque * Clamp((limit - speed) / fade, 0, 1)
		end

		 
		local force = 0
		for i, w in ipairs(spec.wheels) do
			local cap = w.front and capFront or capRear
			force = force + math.min(torque * factors[i], cap)
		end

		force = force - n * 0.05 * speed

		local accel = force * GC.FORCE_TO_ACCEL / m
		speed = Clamp(speed + accel * dt, 0, GC.PHYS_MAX_SPEED)

		if speed > res.vmax + 0.01 then
			res.vmax = speed
			res.tVmax = t
			stall = 0
		else
			stall = stall + dt
		end

		if not res.t100 and speed >= KMH100 then res.t100 = t end

		 
		 
		if cd <= 0 and gear < spec.maxGear and up[gear] and rpmTrans >= up[gear] then
			gear = gear + 1
			cd = shiftDelay
			clutch = 1
			table.insert(res.shifts, { gear = gear, kmh = GC.ToKmh(speed), t = t })
		end

		 
		 
		if stall > 2 and t > 3 then break end
	end

	res.vmax = GC.ToKmh(res.vmax)
	res.gear = gear

	return res
end

 
 
 
 
 
 
 
 
 
 
function GC.Braking(spec, fromKmh)
	fromKmh = fromKmh or 100

	local v = spec.v
	local n = math.max(#spec.wheels, 1)
	local m = math.max(v.chassisMass or 1000, 1)
	local bias = v.brakeBias or 0.5
	local tb = v.forwardTractionBias or 0
	local power = v.brakePower or 2000
	local capFront = (v.forwardTractionMax or 2000) * (1 + Clamp(tb, -1, 0))
	local capRear = (v.forwardTractionMax or 2000) * (1 - Clamp(tb, 0, 1))

	local force, lockF, lockR = 0, false, false

	for _, w in ipairs(spec.wheels) do
		local share = w.front and bias or (1 - bias)
		local cap = w.front and capFront or capRear
		local bf = share * power

		if bf <= cap then
			force = force + bf * 1.5
		else
			force = force + cap + math.min(bf * 0.5, cap)
			if w.front then lockF = true else lockR = true end
		end
	end

	local speed = GC.FromKmh(fromKmh)
	local dt, dist, t = 1 / 66, 0, 0

	while speed > 0 and t < 30 do
		local decel = (force + n * 0.05 * speed) * GC.FORCE_TO_ACCEL / m
		local nextSpeed = math.max(0, speed - decel * dt)

		dist = dist + (speed + nextSpeed) * 0.5 * dt
		speed = nextSpeed
		t = t + dt
	end

	return { meters = dist * GC.M_PER_UNIT, seconds = t, lockFront = lockF, lockRear = lockR }
end

 
function GC.LateralG(spec)
	local v = spec.v
	local n = math.max(#spec.wheels, 1)
	local m = math.max(v.chassisMass or 1000, 1)

	return n * (v.sideTractionMax or 2000) * GC.FORCE_TO_ACCEL / m / 600
end

 
 
function GC.LaunchSlip(spec)
	local v = spec.v
	local factors = GC.Drive(spec)
	local diff = v.differentialRatio or 1
	local eff = v.transmissionEfficiency or 0.8
	local ratio = spec.gears[1] or 1
	local peak = select(2, GC.EngineCurve(spec, 20)).torque
	local bias = v.forwardTractionBias or 0
	local worst = 0

	for i, w in ipairs(spec.wheels) do
		local cap = (v.forwardTractionMax or 2000) *
			(w.front and (1 + Clamp(bias, -1, 0)) or (1 - Clamp(bias, 0, 1)))

		if cap > 0 then
			worst = math.max(worst, peak * ratio * diff * eff * factors[i] / cap)
		end
	end

	return worst
end

 
function GC.SideGrip(spec, angle)
	local v = spec.v
	local maxAng = (v.sideTractionMaxAng or 25) / 90
	local x = angle / 90

	if x < maxAng then return v.sideTractionMax or 2000 end

	local f = (x - maxAng) / math.max(1 - maxAng, 0.001)

	return (v.sideTractionMax or 2000) * (1 - f) + (v.sideTractionMin or 800) * f
end

 
 
function GC.Summary(spec)
	local sim = GC.Simulate(spec)
	local brake = GC.Braking(spec, 100)
	local susp = GC.Suspension(spec)
	local _, radius = GC.Drive(spec)

	local top = 0
	if spec.maxGear > 0 then
		top = GC.ToKmh(GC.SpeedAt(spec, spec.maxGear, (spec.v.maxRPM or 6000) * 1.2, radius))
	end

	return {
		t100 = sim.t100,
		vmax = sim.vmax,
		vmaxGear = sim.gear,
		topTheory = top,
		brake = brake,
		suspension = susp,
		lateral = GC.LateralG(spec),
		launch = GC.LaunchSlip(spec),
		sim = sim,
	}
end

