-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/sh_config.lua







MRP_Perma = MRP_Perma or {}

MRP_Perma.Config = {
	 
	MaxPacks = 200,
	MaxItems = 6,         
	MaxAtts = 12,         
	MaxIDLength = 32,     
	MaxName = 48,         
	MaxClass = 64,        

	 
	JournalRows = 150,
	PlayerLogRows = 60,

	 
	 
	GiveDefaultAmmo = true,

	







	Forbidden = {
		weapon_physgun = true,
		gmod_tool = true,
		gmod_camera = true,
		keys = true,
		pocket = true,
		mrp_inventory = true,
		weaponchecker = true,
		arrest_stick = true,
		unarrest_stick = true,
		door_ram = true,
		stunstick = true,
		weapon_physcannon = true,
	},

	




	EngineWeapons = {
		weapon_357 = "Magnum .357",
		weapon_ar2 = "Fusil à impulsion AR2",
		weapon_bugbait = "Phéropode",
		weapon_crossbow = "Arbalète",
		weapon_crowbar = "Pied-de-biche",
		weapon_frag = "Grenade",
		weapon_pistol = "Pistolet 9 mm",
		weapon_rpg = "Lance-roquettes",
		weapon_shotgun = "Fusil à pompe",
		weapon_slam = "S.L.A.M",
		weapon_smg1 = "Pistolet-mitrailleur",
		weapon_stunstick = "Matraque électrique",
	},

	 
	Rate = {
		Read = 0.4,     
		Write = 0.8,    
	},
}

