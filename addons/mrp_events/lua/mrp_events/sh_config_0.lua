-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/sh_config.lua













MRP_Events = MRP_Events or {}

MRP_Events.Privilege = "mrp_events_manage"

MRP_Events.Config = {
	 
	 
	 
	MaxEvents  = 48,
	MaxEffects = 12,      
	MaxSpots   = 256,     
	MaxGroups  = 24,

	 
	MaxName  = 48,
	MaxDesc  = 200,
	MaxText  = 200,       
	MaxClass = 64,
	MaxModel = 160,
	MaxPath  = 160,       
	MaxGroup = 32,

	 
	MinInterval = 30,
	MaxInterval = 21600,      
	MaxJitter   = 3600,
	MaxLifetime = 7200,
	MaxLive     = 8,          
	MaxSearch   = 60,         
	MaxHealth   = 5000,

	 
	MaxMoney  = 10000000,
	MaxAmount = 999,
	MaxCount  = 10,           

	 
	 
	SpotClearance = 96,

	 
	 
	Tick = 1,

	 
	FallbackModel = "models/props_junk/wood_crate001a.mdl",
}

local CFG = MRP_Events.Config

 
 
 
 
 
 
 

MRP_Events.Moments = {
	{
		id = "spawn", label = "À l'apparition", icon = "sparkle",
		help = "Joué dès que l'entité est posée sur la map. Aucun joueur " ..
			"n'est concerné : c'est le moment des annonces.",
	},
	{
		id = "take", label = "À la récupération", icon = "check",
		help = "Joué pour le joueur qui l'emporte : celui qui a fini la " ..
			"fouille, porté le coup fatal, ou marché dessus.",
	},
	{
		id = "expire", label = "À la disparition", icon = "clock",
		help = "Joué quand l'entité s'efface sans que personne ne l'ait " ..
			"prise. C'est là que se pose ce qu'on laisse derrière soi.",
	},
}

MRP_Events.MomentByID = {}

for _, moment in ipairs(MRP_Events.Moments) do
	MRP_Events.MomentByID[moment.id] = moment
end

 
 
 

MRP_Events.Tones = { "default", "info", "success", "warning", "danger" }

MRP_Events.ToneLabels = {
	default = "Neutre", info = "Information", success = "Favorable",
	warning = "Avertissement", danger = "Danger",
}

 
function MRP_Events.ToneIndex(name)
	for index, tone in ipairs(MRP_Events.Tones) do
		if tone == name then return index - 1 end
	end

	return 0
end

function MRP_Events.ToneName(index)
	return MRP_Events.Tones[(tonumber(index) or 0) + 1] or "default"
end

 
 
 
 
 
 
 
 

MRP_Events.ClassDeny = {
	"^player$", "^worldspawn$", "^viewmodel$", "^predicted_viewmodel$",
	"^point_", "^logic_", "^env_", "^func_", "^trigger_", "^info_",
	"^ai_", "^game_", "^phys_", "^prop_vehicle", "^gmod_tool",
	"^weapon_physgun$", "^weapon_physcannon$", "^gmod_camera$",
	"^npc_", "^mrp_event_entity$",
}

 
 
 
 
 
 
 
 
 

MRP_Events.Defaults = {
	{
		name = "Coffre au trésor",
		desc = "Un coffre qui surgit quelque part, et qui ne reste pas.",
		icon = "wallet",
		model = "models/props_junk/wood_crate001a.mdl",
		title = "Coffre au trésor",
		subtitle = "Fouiller pour l'ouvrir",
		tone = "success",
		grp = "",
		interval = 1800, jitter = 600, lifetime = 300,
		maxlive = 1, minplayers = 2,
		hour_from = 0, hour_to = 0,
		use_enabled = true, use_time = 6,
		damage_enabled = false, health = 200,
		touch_enabled = false,
		enabled = true,
		effects = {
			{ on = "spawn", kind = "chat", scope = "all",
				text = "Un coffre au trésor vient d'apparaître quelque part ({lieu})." },
			{ on = "take", kind = "money", min = 2500, max = 7500 },
			{ on = "take", kind = "chat", scope = "all",
				text = "{joueur} a mis la main sur le coffre au trésor." },
			{ on = "expire", kind = "weapon", class = "weapon_pistol",
				model = "models/weapons/w_pistol.mdl", give = false },
			{ on = "expire", kind = "chat", scope = "all",
				text = "Le coffre au trésor s'est refermé. Il a laissé quelque chose." },
		},
	},
}

