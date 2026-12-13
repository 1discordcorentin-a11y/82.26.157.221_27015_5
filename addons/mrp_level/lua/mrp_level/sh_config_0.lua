-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/sh_config.lua










































MRP_Level = MRP_Level or {}
MRP_Level.Version = "1.1.0"

MRP_Level.ManagePrivilege = "mrp_level_manage"

MRP_Level.SyncTop = "mrp_level.top"

MRP_Level.Config = {
	 
	MaxLevel = 100,

	 
	Ramp = { 200, 400, 600, 800, 1000 },

	 
	Base   = 1140,
	Growth = 1.019,

	 
	 
	Round = 10,

	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	RefLevel = 50,

	 
	 
	 
	MaxGrant = 20000,

	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	HourlyCap = 20000,

	 
	 
	 
	 
	SourceCap = {
		kill    = 600,
		active  = 1200,
		darkrp  = 2000,
		job     = 4000,
	},

	 
	 
	 
	 
	MaxBoost = 1.25,

	 
	 
	 
	 
	ActiveTick = 180,
	ActiveXP   = 40,

	 
	 
	 
	 
	IdleAfter = 150,

	 
	KillXP = 25,

	 
	 
	KillCooldown = 600,

	 
	 
	 
	FlushInterval = 20,

	 
	TopCount = 10,
}

 
 
 
 
 
 
 
 
 
 

MRP_Level.Sources = {
	active  = { label = "Présence active",   icon = "clock" },
	quest   = { label = "Quêtes",            icon = "star" },
	job     = { label = "Métier",            icon = "briefcase" },
	kill    = { label = "Combat",            icon = "target" },
	darkrp  = { label = "Actions RP",        icon = "license" },
	event   = { label = "Événements",        icon = "flag" },
	admin   = { label = "Ajustement staff",  icon = "shield" },
	pass    = { label = "Passe de saison",   icon = "sparkle" },
	autre   = { label = "Divers",            icon = "box" },
}

 
function MRP_Level.Source(v)
	return MRP_Level.Sources[v] and v or "autre"
end

 
function MRP_Level.Int(v, min, max, fallback)
	v = tonumber(v)

	if not v or v ~= v then return fallback or min or 0 end

	return math.Clamp(math.floor(v), min or 0, max or MRP_Level.Config.MaxGrant)
end

