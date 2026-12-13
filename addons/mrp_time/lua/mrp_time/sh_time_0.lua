-- oink.industries
-- lua source: addons/mrp_time/lua/mrp_time/sh_time.lua

















MRP_Time = MRP_Time or {}

MRP = MRP or {}
MRP.Time = MRP.Time or {}

local T = MRP.Time

 
 
 
T.VarTime = "mrp_time"
T.VarRate = "mrp_time_rate"
















T.DawnStart = 4       
T.DawnEnd   = 6.5     
T.DuskStart = 17      
T.DuskEnd   = 19.5    

local DNC_BOUNDS = { 4, 6.5, 17, 19.5 }

 
function T.Cycle()
	local C = MRP_Cycle

	if C and isfunction(C.Running) and C.Running() then return C end
end

 
 
 
function T.Bounds()
	local C = T.Cycle()

	if C then
		local sr, ss = C.Sunrise(), C.Sunset()

		T.DawnStart, T.DawnEnd = sr, (sr + 1) % 24
		T.DuskStart, T.DuskEnd = (ss - 2) % 24, ss
	else
		T.DawnStart, T.DawnEnd, T.DuskStart, T.DuskEnd = unpack(DNC_BOUNDS)
	end

	return T.DawnStart, T.DawnEnd, T.DuskStart, T.DuskEnd
end

 
 
 

 
 
 
 
 
 
 
 
function T.Hours()
	local C = T.Cycle()
	if C then return C.GetTime() end

	local t = GetGlobalFloat(T.VarTime, -1)

	if t < 0 then return nil end

	return t
end

 
 
 
function T.Rate()
	local C = T.Cycle()
	if C then return C.GetSpeed() end

	return GetGlobalFloat(T.VarRate, 0)
end

 
function T.Available()
	return T.Hours() ~= nil
end

 
 
 

 
 
 
 
 
 
function T.Clock(hours, withSeconds)
	 
	 
	 
	 
	if not isnumber(hours) then hours = T.Hours() end
	if not hours then return nil end

	hours = hours % 24

	local h = math.floor(hours)
	local m = math.floor((hours - h) * 60)

	if not withSeconds then
		return string.format("%02d:%02d", h, m)
	end

	local s = math.floor(((hours - h) * 60 - m) * 60)

	return string.format("%02d:%02d:%02d", h, m, s)
end










 
function T.Period(hours)
	if not isnumber(hours) then hours = T.Hours() end
	if not hours then return nil end

	hours = hours % 24

	if T.IsNight(hours) then return "Nuit" end

	local dawn, _, duskStart = T.Bounds()

	 
	local since = (hours - dawn) % 24

	if since >= (duskStart - dawn) % 24 then return "Soir" end
	if since >= (12 - dawn) % 24 then return "Après-midi" end

	return "Matin"
end

 
function T.IsNight(hours)
	if not isnumber(hours) then hours = T.Hours() end
	if not hours then return false end

	hours = hours % 24

	local dawn, _, _, night = T.Bounds()

	 
	if dawn <= night then return hours < dawn or hours >= night end

	return hours >= night and hours < dawn
end

 
 
 
 
 
 
function T.Now(withSeconds)
	return T.Clock(nil, withSeconds) or os.date(withSeconds and "%H:%M:%S" or "%H:%M")
end

 
 
 
 
 
function T.HoursAgo(seconds)
	local now = T.Hours()
	if not now then return nil end

	return (now - (tonumber(seconds) or 0) * T.Rate()) % 24
end

 
 
 















 
 
 
function T.CleanHour(raw)
	local h = tonumber(raw)
	if not h then return nil end

	h = math.Clamp(h, 0, 24)

	return h >= 24 and 0 or h
end

 
 
 
 
 
 
 
function T.CleanRange(from, to)
	from, to = T.CleanHour(from), T.CleanHour(to)

	if from == nil or to == nil then return nil, nil end

	return from, to
end

 
 
 
 
 
 
 
 
 
 
function T.IsOpenAt(from, to, hours)
	 
	if from == nil or to == nil then return true end

	 
	 
	if from == to then return true end

	 
	if not isnumber(hours) then return true end

	hours = hours % 24

	 
	if from < to then return hours >= from and hours < to end

	 
	 
	return hours >= from or hours < to
end

 
function T.IsOpenNow(from, to)
	return T.IsOpenAt(from, to, T.Hours())
end

 
 
 
function T.RangeLabel(from, to)
	if from == nil or to == nil or from == to then return nil end

	 
	 
	return T.Clock(from) .. " à " .. T.Clock(to)
end














 
local function parseHour(text)
	if not isstring(text) then return nil end

	text = string.gsub(string.lower(string.Trim(text)), "%s", "")

	if text == "" then return nil end

	local h, m = string.match(text, "^(%d+)[h:%.,](%d+)$")

	 
	 
	 
	if h and string.find(text, "[h:]") then
		return tonumber(h) + tonumber(m) / 60
	end

	h = string.match(text, "^(%d+)h$")
	if h then return tonumber(h) end

	return tonumber((string.gsub(text, ",", ".")))
end

 
 
 
 
 
 
function T.ParseRange(text)
	if not isstring(text) then return nil end

	text = string.Trim(text)
	if text == "" then return nil end

	





	local always = string.lower(string.gsub(text, "%s", ""))

	if always == "24/24" or always == "24h/24" or always == "24h/24h"
		or always == "toujours" or always == "permanent" or always == "24h"
	then
		return 0, 0
	end

	













	text = string.gsub(text, "\226\128[\147\148]", "-")    
	text = string.gsub(text, "\226\134\146", "-")          
	text = string.gsub(text, "%s+à%s+", "-")
	text = string.gsub(text, "%s+a%s+", "-")

	 
	 
	local a, b = string.match(text, "^(.-)%s*%-%s*(.+)$")

	










	if not a then
		a, b = string.match(text, "^(%S+)%s+(%S+)$")
	end

	if not a then return nil end

	local from, to = T.CleanRange(parseHour(a), parseHour(b))

	if from == nil then return nil end

	return from, to
end

 
 
 
 
 
function T.HoursUntilOpen(from, to, hours)
	if not isnumber(hours) then hours = T.Hours() end

	if T.IsOpenAt(from, to, hours) then return 0 end
	if not isnumber(hours) then return nil end

	return (from - hours) % 24
end

