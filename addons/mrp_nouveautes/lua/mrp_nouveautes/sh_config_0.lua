-- oink.industries
-- lua source: addons/mrp_nouveautes/lua/mrp_nouveautes/sh_config.lua







MRP_News = MRP_News or {}

MRP_News.SyncKey = "mrp_nouveautes.journal"
MRP_News.Priv = "mrp_nouveautes_edit"            
MRP_News.PrivApprove = "mrp_nouveautes_approve"   

MRP_News.Net = {
	Seen   = "mrp_nouveautes.Seen",     
	Admin  = "mrp_nouveautes.Admin",    
	Staff  = "mrp_nouveautes.Staff",    
}

 
MRP_News.Categories = MRP_News.Categories or {}
table.Empty(MRP_News.Categories)

for _, c in ipairs({
	{ id = "nouveaute", label = "Nouveauté", icon = "sparkle",  badge = "brand",   order = 1 },
	{ id = "evenement", label = "Événement", icon = "calendar", badge = "info",    order = 2 },
	{ id = "prix",      label = "Prix",      icon = "gold",     badge = "warning", order = 3 },
	{ id = "correctif", label = "Correctif", icon = "tool",     badge = "success", order = 4 },
}) do
	MRP_News.Categories[#MRP_News.Categories + 1] = c
end

MRP_News.CategoryById = MRP_News.CategoryById or {}
table.Empty(MRP_News.CategoryById)

for _, c in ipairs(MRP_News.Categories) do MRP_News.CategoryById[c.id] = c end

 
function MRP_News.Category(id)
	return MRP_News.CategoryById[id] or MRP_News.CategoryById.nouveaute
end

 
MRP_News.MaxText = 280
MRP_News.MaxURL = 300
MRP_News.MaxEntries = 400    

 
function MRP_News.CleanURL(url)
	if not isstring(url) then return nil end

	url = string.Trim(url)

	if url == "" or #url > MRP_News.MaxURL then return nil end
	if not string.match(url, "^https?://[%w%-%.]+[%w]/?[%w%-%._~:/%?#%[%]@!%$&'%(%)%*%+,;=%%]*$") then return nil end

	return url
end

 
function MRP_News.CleanText(text, max)
	if not isstring(text) then return "" end

	text = string.gsub(text, "[%c]", " ")
	text = string.Trim(string.gsub(text, "%s+", " "))

	return MRP.Cut and MRP.Cut(text, max or MRP_News.MaxText) or string.sub(text, 1, max or MRP_News.MaxText)
end

 
 
 
 
 
 
 
 

local function lastSunday(year, month)
	 
	local t = os.time({ year = year, month = month + 1, day = 1, hour = 12 }) - 86400
	local wday = tonumber(os.date("!%w", t))    

	return t - wday * 86400
end

local DST = {}

local function dstBounds(year)
	if DST[year] then return DST[year][1], DST[year][2] end

	 
	 
	 
	local utc = os.date("!*t")
	utc.isdst = nil

	local skew = os.time() - os.time(utc)
	local a = lastSunday(year, 3) - 12 * 3600 + 3600 + skew
	local b = lastSunday(year, 10) - 12 * 3600 + 3600 + skew

	DST[year] = { a, b }

	return a, b
end

 
function MRP_News.ParisOffset(t)
	local year = tonumber(os.date("!%Y", t))
	local a, b = dstBounds(year)

	return (t >= a and t < b) and 7200 or 3600
end

 
function MRP_News.Day(t)
	return os.date("!%Y-%m-%d", t + MRP_News.ParisOffset(t))
end

local WEEKDAYS = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet",
	"août", "septembre", "octobre", "novembre", "décembre" }

 
function MRP_News.DayLabel(t)
	local p = t + MRP_News.ParisOffset(t)
	local d = os.date("!*t", p)

	return ("%s %d %s"):format(WEEKDAYS[d.wday], d.day, MONTHS[d.month])
end

 
function MRP_News.ShortDate(t)
	return os.date("!%d/%m", t + MRP_News.ParisOffset(t))
end

