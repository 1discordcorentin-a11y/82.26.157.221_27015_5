-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/sh_curve.lua




















MRP_Level = MRP_Level or {}

local CFG = MRP_Level.Config

 
local NEED = {}

 
 
local CUM = {}

local function build()
	NEED, CUM = {}, {}

	local round = math.max(1, CFG.Round)
	local total = 0

	for L = 1, CFG.MaxLevel do
		CUM[L] = total

		if L >= CFG.MaxLevel then
			 
			NEED[L] = 0
		elseif CFG.Ramp[L] then
			NEED[L] = CFG.Ramp[L]
		else
			NEED[L] = math.Round(CFG.Base * (CFG.Growth ^ L) / round) * round
		end

		total = total + NEED[L]
	end

	 
	 
	MRP_Level.TotalXP = CUM[CFG.MaxLevel]
end

build()

 
 
 

 
 
 
function MRP_Level.Need(L)
	L = math.Clamp(math.floor(tonumber(L) or 1), 1, CFG.MaxLevel)

	return NEED[L] or 0
end

 
 
function MRP_Level.CumTo(L)
	L = math.Clamp(math.floor(tonumber(L) or 1), 1, CFG.MaxLevel)

	return CUM[L] or 0
end

 
 
 
 
function MRP_Level.LevelAt(xp)
	xp = math.max(0, math.floor(tonumber(xp) or 0))

	 
	local lo, hi = 1, CFG.MaxLevel

	while lo < hi do
		local mid = math.floor((lo + hi + 1) / 2)

		if CUM[mid] <= xp then lo = mid else hi = mid - 1 end
	end

	local need = NEED[lo] or 0

	return lo, xp - CUM[lo], need
end

 
 
 
function MRP_Level.Fraction(xp)
	local level, into, need = MRP_Level.LevelAt(xp)

	if level >= CFG.MaxLevel or need <= 0 then return 1 end

	return math.Clamp(into / need, 0, 1)
end

 
function MRP_Level.IsMax(xp)
	return MRP_Level.LevelAt(xp) >= CFG.MaxLevel
end

 
 
 
 
 
 
 
 
function MRP_Level.LevelScale(level)
	local ref = NEED[CFG.RefLevel] or 0

	if ref <= 0 then return 1 end

	local L = math.Clamp(math.floor(tonumber(level) or 1), 1, CFG.MaxLevel - 1)

	return (NEED[L] or ref) / ref
end

 
 
 
function MRP_Level.CapScale(level)
	return math.max(1, MRP_Level.LevelScale(level))
end

 
 
 
 
MRP_Level.Tiers = {
	{ tier = 1, from = 1,  label = "P1" },
	{ tier = 2, from = 15, label = "P2" },
	{ tier = 3, from = 40, label = "P3" },
	{ tier = 4, from = 75, label = "P4" },
}

function MRP_Level.TierOf(level)
	level = math.floor(tonumber(level) or 1)

	local found = MRP_Level.Tiers[1]

	for _, t in ipairs(MRP_Level.Tiers) do
		if level >= t.from then found = t end
	end

	return found.tier, found.label
end

