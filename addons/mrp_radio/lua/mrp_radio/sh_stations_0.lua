-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/sh_stations.lua
















local CFG = MRP_Radio.Config

MRP_Radio.SYNC = "mrp_radio.stations"

local function cleanURL(url)
	url = string.Trim(tostring(url or ""))
	if #url < 12 or #url > CFG.MaxURL then return nil end
	 
	if not url:match("^https?://[%w%-]+%.[%w%-%.]+") or url:find("[%s\"'<>\\]") then return nil end
	return url
end

local function cleanName(name)
	name = string.Trim(tostring(name or ""))
	name = MRP.CleanLine and MRP.CleanLine(name, CFG.MaxName) or string.sub(name, 1, CFG.MaxName)
	return name ~= "" and name or nil
end

 
function MRP_Radio.Clean(raw)
	local out, seen = {}, {}
	if not istable(raw) then return out end
	for _, r in ipairs(raw) do
		if #out >= CFG.MaxStations then break end
		local name, url = istable(r) and cleanName(r.name), istable(r) and cleanURL(r.url)
		if name and url and not seen[url] then
			seen[url] = true
			out[#out + 1] = { id = util.CRC(name .. "|" .. url), name = name, url = url }
		end
	end
	return out
end

local cache, cacheSrc

 
function MRP_Radio.Stations()
	local raw
	if SERVER then
		raw = MRP_Radio.Data
	elseif MRP.Sync and MRP.Sync.Get then
		raw = MRP.Sync.Get(MRP_Radio.SYNC)
	end
	raw = istable(raw) and #raw > 0 and raw or CFG.DefaultStations

	if not cache or raw ~= cacheSrc then
		cacheSrc = raw
		cache = MRP_Radio.Clean(raw)
	end
	return cache
end

 
function MRP_Radio.ByID(id)
	if not id or id == "" then return nil end
	for _, r in ipairs(MRP_Radio.Stations()) do
		if r.id == id then return r end
	end
end

