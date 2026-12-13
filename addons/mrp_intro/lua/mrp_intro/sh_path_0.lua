-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/sh_path.lua










































MRP_Intro = MRP_Intro or {}

 
 
 
local Path = MRP_Intro.Path or {}
MRP_Intro.Path = Path

local sqrt, cos, sin, pi = math.sqrt, math.cos, math.sin, math.pi
local Clamp = math.Clamp
local AngleDifference = math.AngleDifference

 
 
local SAMPLES = 24

 
 
 
local STILL = 4

 
 
 

Path.Ease = {
	 
	 
	smooth = function(t) return 0.5 - 0.5 * cos(pi * t) end,
	linear = function(t) return t end,
	["in"] = function(t) return 1 - cos(t * pi / 2) end,
	out    = function(t) return sin(t * pi / 2) end,
}

 
 
 

 
 
 
 
 
 
 
local function unwrap(keys, index)
	local out = { keys[1][index] }

	for i = 2, #keys do
		out[i] = out[i - 1] + AngleDifference(keys[i][index], keys[i - 1][index])
	end

	return out
end

 
local function mirror(a, b)
	return { 2 * a[1] - b[1], 2 * a[2] - b[2], 2 * a[3] - b[3] }
end

local function dist(a, b)
	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]

	return sqrt(dx * dx + dy * dy + dz * dz)
end

 
 
 
local function centripetal(p0, p1, p2, p3, u)
	 
	 
	local t0 = 0
	local t1 = t0 + math.max(sqrt(dist(p0, p1)), 1e-3)
	local t2 = t1 + math.max(sqrt(dist(p1, p2)), 1e-3)
	local t3 = t2 + math.max(sqrt(dist(p2, p3)), 1e-3)

	local t = t1 + (t2 - t1) * u

	local out = {}

	for c = 1, 3 do
		local a1 = ((t1 - t) * p0[c] + (t - t0) * p1[c]) / (t1 - t0)
		local a2 = ((t2 - t) * p1[c] + (t - t1) * p2[c]) / (t2 - t1)
		local a3 = ((t3 - t) * p2[c] + (t - t2) * p3[c]) / (t3 - t2)

		local b1 = ((t2 - t) * a1 + (t - t0) * a2) / (t2 - t0)
		local b2 = ((t3 - t) * a2 + (t - t1) * a3) / (t3 - t1)

		out[c] = ((t2 - t) * b1 + (t - t1) * b2) / (t2 - t1)
	end

	return out
end

 
local function uniform(v0, v1, v2, v3, u)
	local u2, u3 = u * u, u * u * u

	return 0.5 * ((2 * v1) + (-v0 + v2) * u
		+ (2 * v0 - 5 * v1 + 4 * v2 - v3) * u2
		+ (-v0 + 3 * v1 - 3 * v2 + v3) * u3)
end

 
 
 
 
function Path.Prepare(shot)
	if shot._path then return shot._path end

	local keys = shot.keys or {}
	local n = #keys

	local pts = {}

	for i = 1, n do pts[i] = { keys[i][1], keys[i][2], keys[i][3] } end

	local prep = {
		n = n,
		pts = pts,
		pitch = unwrap(keys, 4),
		yaw = unwrap(keys, 5),
		roll = unwrap(keys, 6),
		fov = {},
		ease = Path.Ease[shot.ease] or Path.Ease.smooth,
	}

	for i = 1, n do prep.fov[i] = keys[i][7] or 70 end

	if n >= 2 then
		prep.first = mirror(pts[1], pts[2])
		prep.last = mirror(pts[n], pts[n - 1])
	end

	 
	 
	local lengths = { 0 }
	local total = 0

	if n >= 2 then
		local previous = pts[1]

		for seg = 1, n - 1 do
			for step = 1, SAMPLES do
				local point = Path.PointAt(prep, seg, step / SAMPLES)

				total = total + dist(previous, point)
				lengths[#lengths + 1] = total
				previous = point
			end
		end
	end

	prep.lengths = lengths
	prep.total = total

	shot._path = prep

	return prep
end

 
 
function Path.PointAt(prep, seg, u)
	local pts = prep.pts

	local p0 = pts[seg - 1] or prep.first
	local p1 = pts[seg]
	local p2 = pts[seg + 1]
	local p3 = pts[seg + 2] or prep.last

	return centripetal(p0, p1, p2, p3, u)
end

 
 
 
local function paramAtLength(prep, fraction)
	local segments = prep.n - 1

	 
	if prep.total < STILL then
		local g = Clamp(fraction, 0, 1) * segments

		local seg = math.min(math.floor(g) + 1, segments)

		return seg, g - (seg - 1)
	end

	local target = Clamp(fraction, 0, 1) * prep.total
	local lengths = prep.lengths

	local lo, hi = 1, #lengths

	while hi - lo > 1 do
		local mid = math.floor((lo + hi) / 2)

		if lengths[mid] < target then lo = mid else hi = mid end
	end

	local span = lengths[hi] - lengths[lo]
	local within = span > 0 and (target - lengths[lo]) / span or 0

	 
	local g = ((lo - 1) + within) / SAMPLES

	local seg = math.min(math.floor(g) + 1, segments)

	return seg, g - (seg - 1)
end

 
 
local LOOK = 0.15

 
 
local SLOPE = 0.45

 
 
 
local BANK_WINDOW = 0.35

 
 
local BANK_GAIN = 0.25
local BANK_MAX = 28

 
local function sample(shot, prep, progress)
	local seg, u = paramAtLength(prep, prep.ease(Clamp(progress, 0, 1)))

	return Path.PointAt(prep, seg, u), seg, u
end

 
 
 
 
 
 
 
local function inside(progress, d)
	local lo = Clamp(progress, 0, 1) - d
	local hi = Clamp(progress, 0, 1) + d

	if lo < 0 then lo, hi = 0, math.min(hi - lo, 1) end
	if hi > 1 then lo, hi = math.max(lo - (hi - 1), 0), 1 end

	return lo, hi
end

 
local function heading(shot, prep, progress, window)
	local lo, hi = inside(progress, (window or LOOK) / math.max(shot.duration or 1, 0.1))

	local a = sample(shot, prep, lo)
	local b = sample(shot, prep, hi)

	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
	local flat = sqrt(dx * dx + dy * dy)

	if flat < 0.01 then return nil end

	return math.deg(math.atan2(dy, dx)), -math.deg(math.atan2(dz, flat))
end

 
 
 
local function yawAt(shot, prep, progress)
	if shot.follow then
		local yaw = heading(shot, prep, progress)

		if yaw then return yaw end
	end

	local _, seg, u = sample(shot, prep, progress)
	local list = prep.yaw
	local v1, v2 = list[seg], list[seg + 1]

	return uniform(list[seg - 1] or (2 * v1 - v2), v1, v2, list[seg + 2] or (2 * v2 - v1), u)
end

 
 
 
function Path.Evaluate(shot, progress)
	local prep = Path.Prepare(shot)

	if prep.n == 0 then return 0, 0, 0, 0, 0, 0, 70 end

	if prep.n == 1 then
		local k = shot.keys[1]

		return k[1], k[2], k[3], k[4], k[5], k[6], k[7] or 70
	end

	progress = Clamp(progress, 0, 1)

	local pos, seg, u = sample(shot, prep, progress)

	local function scalar(list)
		local v1, v2 = list[seg], list[seg + 1]
		local v0 = list[seg - 1] or (2 * v1 - v2)
		local v3 = list[seg + 2] or (2 * v2 - v1)

		return uniform(v0, v1, v2, v3, u)
	end

	local pitch, yaw, roll = scalar(prep.pitch), scalar(prep.yaw), scalar(prep.roll)

	if shot.follow then
		yaw = heading(shot, prep, progress) or yaw

		local _, slope = heading(shot, prep, progress, SLOPE)

		pitch = pitch + (slope or 0)
	end

	 
	 
	local bank = shot.bank or 0

	 
	 
	if bank > 0 then
		local duration = math.max(shot.duration or 1, 0.1)
		local d = BANK_WINDOW / duration
		local lo, hi = math.max(progress - d, 0), math.min(progress + d, 1)
		local span = (hi - lo) * duration

		if span > 0 then
			local rate = AngleDifference(yawAt(shot, prep, hi), yawAt(shot, prep, lo)) / span

			roll = roll + Clamp(-rate * BANK_GAIN * bank, -BANK_MAX, BANK_MAX)
		end
	end

	return pos[1], pos[2], pos[3], pitch, yaw, roll,
		Clamp(scalar(prep.fov), MRP_Intro.Config.MinFov, MRP_Intro.Config.MaxFov)
end

 
 
 
 
 
 
function Path.CameraOf(shot, t)
	local duration = math.max(shot.duration or 1, 0.1)
	local progress = (t - (shot._start or 0)) / duration

	if progress >= 0 and progress <= 1 then
		local x, y, z, p, yaw, r, fov = Path.Evaluate(shot, progress)

		return Vector(x, y, z), Angle(p, yaw, r), fov
	end

	local edge = progress < 0 and 0 or 1
	local near = math.abs(edge - math.min(0.05 / duration, 0.5))

	local x, y, z, p, yaw, r, fov = Path.Evaluate(shot, edge)
	local nx, ny, nz = Path.Evaluate(shot, near)

	local k = (progress - edge) / (edge - near)

	return Vector(x + (x - nx) * k, y + (y - ny) * k, z + (z - nz) * k), Angle(p, yaw, r), fov
end

 
 
 

 
 
 
 
 
function Path.Timeline(shots)
	local clock = 0
	local skipAt = nil
	local holdEnd = nil
	local holding = true
	local tourCount, tourIndex = 0, 0

	for _, shot in ipairs(shots) do
		if shot.part == "tour" then tourCount = tourCount + 1 end
	end

	for index, shot in ipairs(shots) do
		if shot.part == "tour" then
			skipAt = skipAt or clock
			tourIndex = tourIndex + 1
			shot._step = tourIndex
			shot._steps = tourCount
		end

		shot._index = index
		shot._start = clock
		clock = clock + shot.duration
		shot._finish = clock

		 
		 
		holding = holding and shot.hold == true
		if holding then holdEnd = clock end
	end

	return {
		shots = shots,
		total = clock,
		 
		skipAt = skipAt or clock,
		holdEnd = holdEnd,
	}
end

 
 
 
 
 
 
 
 
 
function Path.FilmTime(timeline, start, resume, now)
	local hold = timeline.holdEnd

	if not hold or hold <= 0 then return now - start, false end

	if not resume or now < resume then return (now - start) % hold, true end

	return hold + (now - resume), false
end

 
function Path.ShotAt(timeline, t)
	local shots = timeline.shots

	if #shots == 0 then return nil, 0 end

	for _, shot in ipairs(shots) do
		if t < shot._finish then
			return shot, Clamp((t - shot._start) / shot.duration, 0, 1)
		end
	end

	return shots[#shots], 1
end

 
 
 
function Path.CameraAt(timeline, t)
	local shot, progress = Path.ShotAt(timeline, t)

	if not shot then return nil end

	local x, y, z, p, yaw, r, fov = Path.Evaluate(shot, progress)

	return Vector(x, y, z), Angle(p, yaw, r), fov, shot, progress
end

