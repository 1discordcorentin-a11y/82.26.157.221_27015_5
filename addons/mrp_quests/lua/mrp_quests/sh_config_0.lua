-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_config.lua


















MRP_Quests = MRP_Quests or {}
MRP_Quests.Version = "2.3.0"

MRP_Quests.EditPrivilege  = "mrp_quests_edit"
MRP_Quests.GrantPrivilege = "mrp_quests_grant"

MRP_Quests.SyncDefs  = "mrp_quests.defs"
MRP_Quests.SyncZones = "mrp_quests.zones"

MRP_Quests.Config = {
	 
	 
	 
	 
	ResetHour = 5,

	 
	 
	DailyCount  = 3,
	WeeklyCount = 2,

	 
	 
	KeepDays = 14,

	 
	 
	MaxTitle  = 64,
	MaxDescr  = 200,
	MaxGoal   = 1000000,
	MaxDefs   = 400,
	MaxTiers  = 6,
	MaxZones  = 64,
	MaxFilters = 4,
	MaxJobs   = 32,

	 
	 
	 
	MaxSteps      = 6,
	MaxObjectives = 4,
	MaxInValues   = 8,      
	MaxExtras     = 4,      
	MaxTitleLen   = 32,     

	MinZoneRadius = 48,
	MaxZoneRadius = 3072,

	 
	 
	 
	 
	MaxMoney = 150000,
	MaxXP    = 50000,
	MaxItems = 4,

	 
	 
	 
	 
	MaxGold     = 20000,
	GoldStep    = 1000,

	 
	 
	 
	CycleMoneyCap = 750000,     
	CycleGoldCap  = 50000,      
	WeekGoldCap   = 200000,     

	 
	 
	 
	 
	 
	 
	MaxVault      = 50000,
	CycleVaultCap = 100000,

	 
	MaxBoostPct     = 50,
	MaxBoostMinutes = 240,

	 
	 
	StreakStep = 0.1,
	StreakMax  = 2.0,

	 
	 
	 
	 
	 
	StreakMaxXP = 1.5,

	 
	 
	 
	StreakGrace = 1,

	 
	 
	 
	FlushInterval = 20,

	 
	 
	ZoneTick = 1,
}

 
 
 
 
 
 
 

MRP_Quests.Kinds = {
	daily = {
		label = "Journalière",
		plural = "Quêtes journalières",
		icon = "calendar",
		cycles = true,
		tiers = false,
	},
	weekly = {
		label = "Hebdomadaire",
		plural = "Quêtes hebdomadaires",
		icon = "clock",
		cycles = true,
		tiers = false,
	},
	achievement = {
		label = "Succès",
		plural = "Succès",
		icon = "star",
		cycles = false,
		tiers = true,
	},
	 
	 
	 
	story = {
		label = "Ponctuelle",
		plural = "Quêtes ponctuelles",
		icon = "flag",
		cycles = false,
		tiers = false,
	},
	 
	 
	 
	 
	gang = {
		label = "Organisation",
		plural = "Quêtes d'organisation",
		icon = "users",
		cycles = true,
		tiers = false,
		shared = true,
		period = "weekly",
	},
}

MRP_Quests.KindOrder = { "daily", "weekly", "gang", "story", "achievement" }

 
function MRP_Quests.IsShared(kind)
	local def = MRP_Quests.Kinds[kind]

	return def ~= nil and def.shared == true
end

 
function MRP_Quests.Period(kind)
	if kind == "weekly" then return "weekly" end

	local def = MRP_Quests.Kinds[kind]

	return def and def.period or "daily"
end

 
 
 
 
 
 
 

MRP_Quests.Rarities = {
	common = { label = "Commun",  weight = 100 },
	rare   = { label = "Rare",    weight = 40 },
	epic   = { label = "Épique",  weight = 12 },
	legend = { label = "Légendaire", weight = 3 },
}

MRP_Quests.RarityOrder = { "common", "rare", "epic", "legend" }

 
 
 

MRP_Quests.State = {
	Running = 0,    
	Done    = 1,    
	Claimed = 2,    
}

 
 
 
 
 
 
 

local CFG = MRP_Quests.Config

 
function MRP_Quests.Int(v, min, max, fallback)
	v = tonumber(v)

	if not v or v ~= v then return fallback or min or 0 end

	return math.Clamp(math.floor(v), min or 0, max or CFG.MaxGoal)
end

 
function MRP_Quests.Kind(v)
	return MRP_Quests.Kinds[v] and v or "daily"
end

 
function MRP_Quests.Rarity(v)
	return MRP_Quests.Rarities[v] and v or "common"
end

 
function MRP_Quests.GoldUG(g)
	g = tonumber(g)

	if not g or g ~= g or g <= 0 then return 0 end

	local ug = math.floor(g * 1000000 / CFG.GoldStep + 0.5) * CFG.GoldStep

	return math.Clamp(ug, 0, CFG.MaxGold)
end

 
function MRP_Quests.GoldText(ug)
	local g = (tonumber(ug) or 0) / 1000000
	local txt = string.format("%.3f", g):gsub("0+$", ""):gsub("%.$", "")

	return (txt:gsub("%.", ",")) .. " G"
end

 
function MRP_Quests.HasCycles(kind)
	local def = MRP_Quests.Kinds[MRP_Quests.Kind(kind)]

	return def and def.cycles or false
end

