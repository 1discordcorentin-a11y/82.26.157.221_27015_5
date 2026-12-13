-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/sh_config.lua














MRP_Emotes = MRP_Emotes or {}






MRP_Emotes.Config = MRP_Emotes.Config or {}

local defaults = {
	





	Key = KEY_NONE,

	






	StickyHold = 0.35,

	





	Cooldown = 0.8,

	
















	Idle = {
		stand      = "idle_all_01",
		walk       = "walk_all",
		run        = "run_all_01",
		crouch     = "cidle_all",
		crouchWalk = "cwalk_all",
		swim       = "swim_idle_all",
		swimming   = "swimming_all",

		 
		 
		air        = nil,

		 
		 
		 
		walkSpeed  = 10,
		runSpeed   = 200,
	},

	









	AttackGrace = 0.3,

	









	Flat = 8,

	 
	 
	Range = 2400,

	







	BreakOnAttack = true,
	BreakOnJump = true,
	BreakOnFall = true,

	





	BreakOnMove = false,

	








	ThirdPerson = true,
	CamDist = 96,      
	CamRight = 18,     
	CamUp = 8,
	CamTime = 0.3,     

	






	Leap = true,

	




	Privilege = nil,
}

for key, value in pairs(defaults) do
	MRP_Emotes.Config[key] = value
end








MRP_Emotes.Metrics = MRP_Emotes.Metrics or {}

local metrics = {
	Inner = 122,      
	Outer = 300,      
	Gap = 4,          
	Bulge = 14,       
	Dead = 46,        
	Tabs = 40,        
	Preview = 236,    
	Rise = 18,        
	Rarity = 4,       
}

for key, value in pairs(metrics) do
	MRP_Emotes.Metrics[key] = value
end















MRP_Emotes.Families = {
	{ id = "gestes", name = "Gestes", icon = "like",   cats = { "Gestes", "Signaux" } },
	{ id = "danses", name = "Danses", icon = "smiley", cats = { "Incontournables", "Soirée", "Show", "Cultes" } },
	{ id = "poses",  name = "Poses",  icon = "user",   cats = { "Attitude" } },
}

MRP_Emotes.FamilyByCat = {}

for _, family in ipairs(MRP_Emotes.Families) do
	for _, cat in ipairs(family.cats) do MRP_Emotes.FamilyByCat[cat] = family.id end
end

MRP_Emotes.Config.PageSize = 12       
MRP_Emotes.Config.MaxFavorites = 8
MRP_Emotes.Config.MaxRecent = 8









if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Addon("mrp_emotes", "Émotes",
		"Les poses que le joueur déclenche à la roue.", "smiley")

	Settings.Register("mrp_emotes", {
		key = "enabled", type = "bool", default = true,
		label = "Activer les émotes",
		help = "Décoché, la roue ne s'ouvre plus et les poses en cours sont relâchées",
	})

	Settings.Register("mrp_emotes", {
		key = "thirdperson", type = "bool", default = true,
		label = "Vue extérieure pendant l'émote",
		help = "Sans elle, celui qui joue l'émote est le seul à ne pas la voir",
	})

	Settings.Register("mrp_emotes", {
		key = "cooldown", type = "number", default = 0.8,
		min = 0, max = 5, decimals = 1, suffix = " s",
		label = "Délai entre deux émotes",
		help = "Ce qui empêche une émote sonore de devenir un bouton à bruit",
	})

	Settings.Register("mrp_emotes", {
		key = "breakattack", type = "bool", default = true,
		label = "Tirer interrompt l'émote",
		help = "On ne tire pas les mains en l'air",
	})

	






	Settings.Register("mrp_emotes", {
		key = "wheel", type = "action",
		label = "La roue des émotes",
		help = "Elle s'ouvre à la touche {touche:@emotes_wheel} (X par défaut) ; chaque joueur la change "
			.. "dans le menu {touche:gm_showspare2}, puis « Touches ».",
		button = "Ouvrir la roue", icon = "user", variant = "secondary",
		onClick = CLIENT and function() RunConsoleCommand("mrp_emotes") end or nil,
	})
end

 
 
 
 
 
 
function MRP_Emotes.Setting(key, fallback)
	if not (MRP and MRP.Settings) then return fallback end

	local v = MRP.Settings.Get("mrp_emotes", key)
	if v == nil then return fallback end

	return v
end

 
function MRP_Emotes.Enabled()
	return MRP_Emotes.Setting("enabled", true) ~= false
end

