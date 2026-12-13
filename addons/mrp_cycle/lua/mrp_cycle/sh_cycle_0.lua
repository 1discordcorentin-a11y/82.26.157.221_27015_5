-- oink.industries
-- lua source: addons/mrp_cycle/lua/mrp_cycle/sh_cycle.lua














MRP_Cycle = MRP_Cycle or {}

local C = MRP_Cycle

C.VarOn         = "mrp_cycle.on"            
C.VarAnchorReal = "mrp_cycle.anchor_real"   
C.VarAnchorTime = "mrp_cycle.anchor_time"   
C.VarSpeed      = "mrp_cycle.speed"         

 
 
 

 
 
 
function C.ParseTime(str, fallback)
	str = string.Trim(tostring(str or ""))

	local h, m, s = string.match(str, "^(%d+)[:hH](%d*):?(%d*)$")

	if h then
		h, m, s = tonumber(h), tonumber(m) or 0, tonumber(s) or 0

		if h > 24 or m > 59 or s > 59 then return fallback end

		return (h + m / 60 + s / 3600) % 24
	end

	local n = tonumber((string.gsub(str, ",", ".")))

	 
	if n and n == n and n >= 0 and n <= 24 then return n % 24 end

	return fallback
end

function C.FormatTime(hours)
	local total = math.floor((hours or C.GetTime()) * 60) % 1440

	return string.format("%02d:%02d", math.floor(total / 60), total % 60)
end

 
 
 

 
function C.Running()
	return GetGlobal2Bool(C.VarOn, false)
end

 
function C.GetSpeed()
	return GetGlobal2Float(C.VarSpeed, 0)
end

 
function C.GetTime()
	local anchorReal = GetGlobal2Float(C.VarAnchorReal, 0)
	local anchorTime = GetGlobal2Float(C.VarAnchorTime, 12)

	return (anchorTime + (CurTime() - anchorReal) * C.GetSpeed()) % 24
end

function C.GetTimeString() return C.FormatTime(C.GetTime()) end

 
 
 

 
function C.InRange(t, from, to)
	if from <= to then return t >= from and t < to end

	return t >= from or t < to
end

 
function C.IsNight(t)
	return not C.InRange(t or C.GetTime(), C.Sunrise(), C.Sunset())
end

 
local function hourDelta(a, b)
	return (b - a + 12) % 24 - 12
end
C.HourDelta = hourDelta

local function smooth(x)
	x = math.Clamp(x, 0, 1)

	return x * x * (3 - 2 * x)
end








function C.GetFactors(t)
	t = t or C.GetTime()

	local sr, ss = C.Sunrise(), C.Sunset()

	







	local isDay = C.InRange(t, sr, ss)
	local day

	if isDay then
		local sinceRise = (t - sr) % 24
		local untilSet = (ss - t) % 24

		day = math.min(smooth((sinceRise + 0.5) / 1.5), smooth((untilSet + 0.5) / 1.5))
	else
		local untilRise = (sr - t) % 24
		local sinceSet = (t - ss) % 24

		day = math.max(smooth((0.5 - untilRise) / 1.5), smooth((0.5 - sinceSet) / 1.5))
	end

	 
	local twilight = math.max(1 - math.abs(hourDelta(sr, t)), 1 - math.abs(hourDelta(ss, t)), 0)

	local sunProgress

	if isDay then
		local len = (ss - sr) % 24
		sunProgress = len > 0 and ((t - sr) % 24) / len or 0.5
	end

	return day, twilight, sunProgress
end

