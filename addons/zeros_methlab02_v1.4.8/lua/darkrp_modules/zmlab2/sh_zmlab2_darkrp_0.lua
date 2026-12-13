-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/darkrp_modules/zmlab2/sh_zmlab2_darkrp.lua





TEAM_ZMLAB2_COOK = DarkRP.createJob("Meth Cook", {
	color = Color(0, 128, 255, 255),
	model = {"models/player/kleiner.mdl"},
	description = [[You manufacture of methamphetamine]],
	weapons = {},
	command = "zmlab2_MethCook",
	max = 4,
	salary = 0,
	admin = 0,
	vote = false,
	category = "Gangsters",
	hasLicense = false
})

DarkRP.createCategory{
	name = "MethCook",
	categorises = "entities",
	startExpanded = true,
	color = Color(0, 125, 255, 255),
	canSee = function(ply) return true end,
	sortOrder = 103
}

DarkRP.createEntity("Tent Kit", {
	ent = "zmlab2_tent",
	model = "models/zerochain/props_methlab/zmlab2_tentkit.mdl",
	price = 1000,
	max = 1,
	cmd = "buytent",
	allowTools = true,
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Equipment Crate", {
	ent = "zmlab2_equipment",
	model = "models/zerochain/props_methlab/zmlab2_chest.mdl",
	price = 1000,
	max = 1,
	cmd = "buyequipment",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

 
                                                                                                                                                                                                                                                                                                                                                                                                                                                        


















































































































































                                                                                                                                                                                                                                                                                                                                                                                                                                                        

