-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/sh_season.lua














MRP_Pass = MRP_Pass or {}

local CFG = MRP_Pass.Config

local WEEK = 7 * 86400

MRP_Pass.ClockOffset = MRP_Pass.ClockOffset or 0

 
function MRP_Pass.Now()
	return os.time() + (CLIENT and MRP_Pass.ClockOffset or 0)
end

 
function MRP_Pass.SeasonLength()
	return CFG.SeasonWeeks * WEEK
end

 
function MRP_Pass.Origin()
	return CFG.Origin
end

 
 
 
function MRP_Pass.SeasonAt(t)
	t = t or MRP_Pass.Now()

	local origin, len = MRP_Pass.Origin(), MRP_Pass.SeasonLength()

	if t < origin then return 0, origin - len, origin end

	local n = math.floor((t - origin) / len) + 1
	local start = origin + (n - 1) * len

	return n, start, start + len
end

 
function MRP_Pass.SeasonBounds(n)
	local origin, len = MRP_Pass.Origin(), MRP_Pass.SeasonLength()
	local start = origin + (n - 1) * len

	return start, start + len
end

 
function MRP_Pass.Season()
	return (MRP_Pass.SeasonAt())
end

 
 
 
function MRP_Pass.WeeksOpen(t)
	t = t or MRP_Pass.Now()

	local n, start = MRP_Pass.SeasonAt(t)

	if n < 1 then return 0 end

	return math.Clamp(math.floor((t - start) / WEEK) + 1, 1, CFG.SeasonWeeks)
end

 
function MRP_Pass.TimeLeft(t)
	t = t or MRP_Pass.Now()

	local _, _, finish = MRP_Pass.SeasonAt(t)

	return math.max(0, finish - t)
end

 
function MRP_Pass.InExtendWindow(t)
	return MRP_Pass.Season() >= 1 and MRP_Pass.TimeLeft(t) <= CFG.ExtendWindow
end

 
function MRP_Pass.Remaining(seconds)
	seconds = math.max(0, math.floor(seconds or 0))

	local d = math.floor(seconds / 86400)
	local h = math.floor((seconds % 86400) / 3600)
	local m = math.floor((seconds % 3600) / 60)

	if d > 0 then return h > 0 and ("%d j %d h"):format(d, h) or ("%d j"):format(d) end
	if h > 0 then return ("%d h %02d min"):format(h, m) end

	return ("%d min"):format(math.max(m, 1))
end

 
 
function MRP_Pass.Date(t)
	return os.date("%d/%m à %H h %M", t)
end

