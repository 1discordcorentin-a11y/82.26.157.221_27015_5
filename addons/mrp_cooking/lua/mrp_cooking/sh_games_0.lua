-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_games.lua








local C = MRP_Cooking

C.Game = C.Game or {}
local G = C.Game

 
 
 






function G.IdealCuts(n)
	local out = {}
	for i = 1, n do out[i] = i / (n + 1) end
	return out
end

 
 
 
 
function G.CutQuality(positions, n)
	if n <= 0 then return 0 end

	local list = {}
	for _, p in ipairs(positions) do
		if p > 0.02 and p < 0.98 then list[#list + 1] = p end
	end
	if #list == 0 then return 0 end

	table.sort(list)

	local widths, prev = {}, 0
	for _, p in ipairs(list) do
		widths[#widths + 1] = p - prev
		prev = p
	end
	widths[#widths + 1] = 1 - prev

	local ideal = 1 / (n + 1)
	local sum = 0
	for _, w in ipairs(widths) do sum = sum + (w - ideal) ^ 2 end
	local spread = math.sqrt(sum / #widths) / ideal

	local regularity = math.Clamp(1 - spread * 0.9, 0, 1)
	local count = math.Clamp(1 - math.abs(#list - n) / n * 0.8, 0, 1)

	return math.Clamp(regularity * 0.75 + count * 0.25, 0, 1) * (#list >= n * 0.5 and 1 or 0.5)
end

 
 
 

G.PullLow, G.PullHigh = 0.85, 1.1

 
function G.SideScore(d)
	if d >= C.Burn then return 0 end
	if d < G.PullLow then return math.Clamp((d - 0.4) / (G.PullLow - 0.4), 0, 1) end
	if d <= G.PullHigh then return 1 end
	return math.Clamp(1 - (d - G.PullHigh) / (C.Burn - G.PullHigh), 0, 1)
end

 
function G.CookQuality(a, b)
	local sa, sb = G.SideScore(a), G.SideScore(b)
	return math.min(sa, sb) * 0.5 + (sa + sb) * 0.25
end

 
function G.Cooked(a, b)
	return a >= 0.6 and b >= 0.6
end

 
function G.CookSkin(a, b)
	local hi, avg = math.max(a, b), (a + b) / 2
	if hi >= C.Burn then return 2 end
	if avg >= 0.55 then return 1 end
	return 0
end

 
function G.CookState(d)
	if d >= C.Burn then return "Brûlé", "Danger" end
	if d > G.PullHigh then return "Ça attache", "Warning" end
	if d >= G.PullLow then return "À point", "Success" end
	if d >= 0.5 then return "Presque", "Info" end
	return "Cru", "TextMuted"
end

 
 
 






G.StirRelief = 0.45         
G.StickMax = 1.5

function G.StirQuality(cook, stick)
	local lost = math.Clamp((stick - 0.6) / 0.8, 0, 1) * 0.7
	return G.SideScore(cook) * (1 - lost)
end

 
 
 









G.RollStart = 0.34
G.RollGain = 0.22
G.RollReady = 0.6           

function G.RollNew()
	local s = {}
	for i = 1, C.RollSectors do s[i] = G.RollStart end
	return s
end

function G.RollApply(s, a, len)
	len = math.Clamp(len, 0, 1.2)
	local n = #s
	for i = 1, n do
		local theta = (i - 1) / n * math.pi * 2
		local w = math.cos(theta - a) ^ 2
		w = w * w * w
		local gain = G.RollGain * len * w
		if s[i] >= 1 then gain = gain * 0.5 end
		s[i] = math.min(s[i] + gain, 1.6)
	end
	return s
end

 
function G.RollRadius(s, a)
	local n = #s
	if n == 0 then return 1 end
	local f = (a / (math.pi * 2)) % 1 * n
	local i = math.floor(f)
	local k = f - i
	return Lerp(k, s[i % n + 1], s[(i + 1) % n + 1])
end

 
function G.RollQuality(s)
	local n, sum = #s, 0
	if n == 0 then return 0 end
	for _, v in ipairs(s) do sum = sum + v end
	local mean = sum / n
	local var = 0
	for _, v in ipairs(s) do var = var + (v - mean) ^ 2 end
	local sd = math.sqrt(var / n)

	local round = math.Clamp(1 - (sd / math.max(mean, 0.01)) * 3, 0, 1)
	local size = math.Clamp(1 - math.abs(mean - 1) * 1.6, 0, 1)
	return math.Clamp(round * 0.6 + size * 0.4, 0, 1)
end

function G.RollMin(s)
	local m = math.huge
	for _, v in ipairs(s) do m = math.min(m, v) end
	return m
end

 
 
 
 
 
function G.RollEncode(s, refused)
	local out = {}
	for i, v in ipairs(s) do
		local q = math.floor(v * 40 + 0.5)
		if refused and v < G.RollReady and q / 40 >= G.RollReady then q = q - 1 end
		out[i] = string.char(48 + math.Clamp(q, 0, 70))
	end
	return table.concat(out)
end

function G.RollDecode(str)
	local s = {}
	for i = 1, #str do s[i] = (string.byte(str, i) - 48) / 40 end
	return s
end

 
 
 









G.PourRadius = 0.17

local function cellCenter(i, j)
	local g = C.SauceGrid
	return -1 + (i - 0.5) * 2 / g, -1 + (j - 0.5) * 2 / g
end

G.SauceCellCenter = cellCenter

 
function G.SauceZones(shape)
	local g, zones = C.SauceGrid, {}
	for j = 1, g do
		for i = 1, g do
			local x, y = cellCenter(i, j)
			local r = math.sqrt(x * x + y * y)
			local edge = G.RollRadius(shape, math.atan2(y, x))
			zones[(j - 1) * g + i] = r > edge * 0.98 and 0 or (r > edge * 0.82 and 1 or 2)
		end
	end
	return zones
end

 
function G.SauceCells(points)
	local g, cells = C.SauceGrid, {}
	local r2 = G.PourRadius * G.PourRadius
	for _, p in ipairs(points) do
		for j = 1, g do
			for i = 1, g do
				local x, y = cellCenter(i, j)
				if (x - p.x) ^ 2 + (y - p.y) ^ 2 <= r2 then cells[(j - 1) * g + i] = true end
			end
		end
	end
	return cells
end

 
function G.SauceQuality(shape, points)
	if #points == 0 then return 0 end

	local zones = G.SauceZones(shape)
	local cells = G.SauceCells(points)
	local core, coreHit, rim, rimHit = 0, 0, 0, 0

	for k, z in ipairs(zones) do
		if z == 2 then
			core = core + 1
			if cells[k] then coreHit = coreHit + 1 end
		elseif z == 1 then
			rim = rim + 1
			if cells[k] then rimHit = rimHit + 1 end
		end
	end

	local spill = 0
	for _, p in ipairs(points) do
		local r = math.sqrt(p.x * p.x + p.y * p.y)
		if r > G.RollRadius(shape, math.atan2(p.y, p.x)) then spill = spill + 1 end
	end

	local cov = core > 0 and coreHit / core or 0
	local rimShare = rim > 0 and rimHit / rim or 0
	return math.Clamp(cov * 1.1 - rimShare * 0.35 - (spill / #points) * 0.8, 0, 1)
end

 
function G.SauceEncode(shape, points)
	local zones = G.SauceZones(shape)
	local cells = G.SauceCells(points)
	local out, n = {}, C.SauceGrid * C.SauceGrid
	for k = 1, n, 4 do
		local v = 0
		for b = 0, 3 do
			if cells[k + b] and (zones[k + b] or 0) > 0 then v = v + 2 ^ b end
		end
		out[#out + 1] = string.format("%x", v)
	end
	return table.concat(out)
end

function G.SauceDecode(str)
	local cells = {}
	for c = 1, #str do
		local v = tonumber(str:sub(c, c), 16) or 0
		for b = 0, 3 do
			if math.floor(v / 2 ^ b) % 2 == 1 then cells[(c - 1) * 4 + b + 1] = true end
		end
	end
	return cells
end

 
 
 

G.BakeRate = 1 / 30         

 
 
 

function G.Stars(q)
	if q < 0.25 then return 0 end
	if q < 0.55 then return 1 end
	if q < 0.8 then return 2 end
	return 3
end

function G.EnergyShare(stars)
	return 0.4 + 0.2 * math.Clamp(stars, 0, 3)
end

function G.RewardShare(stars)
	return ({ [0] = 0.25, 0.6, 0.85, 1 })[math.Clamp(stars, 0, 3)]
end

 
function G.StarText(stars)
	if stars <= 0 then return "raté" end
	return stars .. "/3"
end

