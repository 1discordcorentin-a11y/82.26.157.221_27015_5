-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_main.lua





zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}

 

 
 

 

 
 
 
 

 


 



 
zclib.config.Currency = "$"

 
zclib.config.CurrencyInvert = true

 
 
zclib.config.AdminRanks = {
	[ "superadmin" ] = true
}

 
 

 
 
zgo2.config.Jobs = {}

zgo2.config.Jobs.Amateur = {}
if TEAM_ZGO2_AMATEUR then zgo2.config.Jobs.Amateur[TEAM_ZGO2_AMATEUR] = true end

zgo2.config.Jobs.Basic = {}
if TEAM_ZGO2_BASIC then zgo2.config.Jobs.Basic[TEAM_ZGO2_BASIC] = true end

zgo2.config.Jobs.Pro = {}
if TEAM_ZGO2_PRO then zgo2.config.Jobs.Pro[TEAM_ZGO2_PRO] = true end




zgo2.config.Damageable = {
	["zgo2_plant"] = 15,
	["zgo2_weedbranch"] = 5,
	["zgo2_weedblock"] = 10,
	["zgo2_jar"] = 10,
	["zgo2_pot"] = 15,

	["zgo2_crate"] = 25,
	["zgo2_soil"] = 15,
	["zgo2_motor"] = 15,
	["zgo2_logbook"] = 25,
	["zgo2_jarcrate"] = 25,
	["zgo2_fuel"] = 15,
	["zgo2_bulb"] = 15,
	["zgo2_battery"] = 15,
	["zgo2_seed"] = 15,
	["zgo2_palette"] = 50,
	["zgo2_clipper"] = 100,
	["zgo2_dryline"] = 50,
	["zgo2_generator"] = 100,
	["zgo2_tent"] = 100,
	["zgo2_rack"] = 50,
	["zgo2_pump"] = 50,
	["zgo2_watertank"] = 50,
	["zgo2_packer"] = 100,
	["zgo2_bong"] = 15,
	["zgo2_lamp"] = 35,
	["zgo2_doobytable"] = 35,
	["zgo2_splicer"] = 100,
	["zgo2_baggy"] = 6,
	["zgo2_joint_ent"] = 3,

	["zgo2_backmix"] = 3,
	["zgo2_edible"] = 3,
	["zgo2_mixer"] = 25,
	["zgo2_mixerbowl"] = 25,
	["zgo2_oven"] = 25,
	["zgo2_seedlibary"] = 25,
}




zgo2.config.ShopSpawnLimit = {
	["zgo2_seedlibary"] = 1,
	["zgo2_seed"] = 5,
	["zgo2_pot"] = 12,
	["zgo2_rack"] = 6,
	["zgo2_watertank"] = 6,
	["zgo2_tent"] = 6,
	["zgo2_lamp"] = 6,
	["zgo2_generator"] = 2,
	["zgo2_soil"] = 3,
	["zgo2_jarcrate"] = 3,
	["zgo2_dryline"] = 2,
	["zgo2_clipper"] = 2,
	["zgo2_packer"] = 2,
	["zgo2_palette"] = 6,
	["zgo2_motor"] = 2,
	["zgo2_jar"] = 12,
	["zgo2_crate"] = 6,
	["zgo2_logbook"] = 1,
	["zgo2_pump"] = 2,
	["zgo2_battery"] = 3,
	["zgo2_fuel"] = 3,
	["zgo2_bulb"] = 3,
	["zgo2_splicer"] = 1,
	["zgo2_doobytable"] = 1,
	["zgo2_mixer"] = 5,
	["zgo2_oven"] = 5,
	["zgo2_backmix"] = 8,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                        




zgo2.config.UoM = "g"




zgo2.config.SelectedLanguage = "en"





zgo2.config.CollisionFix = false




if GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.PocketBlacklist then
	GAMEMODE.Config.PocketBlacklist[ "zgo2_npc" ] = true
	GAMEMODE.Config.PocketBlacklist[ "zgo2_npc_export" ] = true
	GAMEMODE.Config.PocketBlacklist[ "zgo2_plant" ] = true
	for k, v in pairs(zgo2.util.ClassList) do
		GAMEMODE.Config.PocketBlacklist[ k ] = true
	end
end




zgo2.config.RenderTargetSize = 512







zgo2.config.WeedPriceMultiplicator = 1




zgo2.config.Shop = {
	 
	 
	 
	Refund = 50,

	 
	PlaceOnEntity = false,
}




zgo2.config.Plant = {

	 
	proximity_check = true,

	 
	overheat_dist = 80,

	 
	overheat_time = 5,

	 
	 
	tent_weed_penalty = 0.5,  

	 
	 
	heat_water_penalty = 1.5,  

	 
	grow_time = {min = 30 , max = 2400},  

	 
	water_need = {min = 1000 , max = 5000},

	 
	weed_amount = {min = 100 , max = 5000},

	 
	 
	branch_count = 3,


	 
	thc_bonus_time = 300,

	 
	thc_bonus_boost = 10,

	 
	spawnlimit_weedbranch = 12,

	 
	spawnlimit_jar = 10,
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	 
	spawnlimit_weedblock = 10,

	 
	spawnlimit_baggy = 5,
}




zgo2.config.Pot = {
	 
	RequiereRack = false,

	 
	TiltCheck = true,

	 
	 
	SpawnLimitOverwrite = {
	}
}




zgo2.config.Battery = {
	 
	Power = 300,
}




zgo2.config.Bulb = {
	 
	Lifetime = {min = 1000,max = 1200},
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                        




zgo2.config.Watertank = {
	 
	UseAmount = 200,
}




zgo2.config.Cable = {
	 
	Distance = 700,

	 
	AlwaysRender = false,
}




zgo2.config.Pump = {

	 
	PotLimit = 12,

	 
	TransferRate = 25,

	 
	PowerUsage = 1,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                        




zgo2.config.Generator = {

	 
	FuelPerCan = 500,

	 
	TransferRate = 25,
}




zgo2.config.Dryline = {

	 
	BranchLimit = 50,

	 
	Distance = 1000,

	 
	CostPerUnit = 15,  

	 
	DryTime = 60,

	 
	WorldOnly = false,
}




zgo2.config.Jar = {

	 
	Capacity = 1000,  
}




zgo2.config.Clipper = {

	 
	Limit = 25,

	 
	PowerUsage = 1,
}




zgo2.config.Packer = {

	 
	Capacity = 5000,
}




zgo2.config.Palette = {

	 
	Limit = 24,
}




zgo2.config.Seedbox = {
	 
	Count = 10,
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	 
	 
	Cost = 200,  
}




zgo2.config.Bong = {
	 
	Use = 5,
}




zgo2.config.HighEffect = {

	 
	Duration = 10,

	 
	 
	MaxDuration = 60,

	 
	Babble = true,
}




zgo2.config.NPC = {

	 
	QuickSell = {
		 
		 
		 
		Rate = 75,

		 
		 
		Amount = 50000,

		 
		 
		Cooldown = 600,
	},

	 
	Export = {
		 
		 
		Location = -1,

		 
		Time = 120,

		 
		OwnerCheck = true,

		 
		ReduceTimeOnArrival = true
	},

	 
	 
	jobs = {}
}
table.Merge(zgo2.config.NPC.jobs,zgo2.config.Jobs.Amateur)
table.Merge(zgo2.config.NPC.jobs,zgo2.config.Jobs.Basic)
table.Merge(zgo2.config.NPC.jobs,zgo2.config.Jobs.Pro)





zgo2.config.Marketplace = {

	 
	DisableMules = false,

	 
	Sell = {
		 
		Enabled = true,

		 
		 
		Interval = 600,

		 
		 
		 
		Min = 70,
		Max = 130,
	},

	 
	TransferLimit = {
		["Default"] = 3,  
	},

	 
	TravelDuration = 0.75,

	Save = {

		 
		Enabled = true,

		 
		LifeTime = 2678400,
	},

	 
	Contracts = {

		 
		Enabled = true,

		 
		Limit = 3,

		 
		 
		SigningFee = 10,

		 
		Interval = 300,

		 
		 
		Time = {min = 300, max = 600},

		 
		 
		Profit = {min = 20,max = 50}  
	}
}




zgo2.config.DoobyTable = {
     
    Capacity = 100,

     
    WeedPerJoint = 50,

	 
	ColoredJoints = true
}




zgo2.config.Splicer = {
     
	 
	




    SplicingCostPerPlant = 80,

	 
	 
	SpliceTime = 60,

	 
	 
	Cooldown = 1800,

	 
	 
	 
	LifeTime = {
		["default"] = 86400,  
		["Ultra"] = 259200,  
		["superadmin"] = 604800,  
	}
}




zgo2.config.Sniffer = {
     
    distance = 1000,

     
    duration = 3,

     
    interval = 1,
}




zgo2.config.Baggy = {
	 
	Capacity = 300
}




zgo2.config.Backpack = {

	 
	DropOnDeath = true,

	 
	DespawnTime = 120,

	 
	SlotCount = 24,

	 
	DrawModel = true,

	 
	 
	Allowed = {
		 
	},

	 
	Blocked = {
		"edit_sky",
	},

	Save = {

		 
		Enabled = true,

		 
		LifeTime = 2678400,
	},
}




zgo2.config.SeedLibary = {

	 
	InactivityReset = true,

	 
	LifeTime = 5260000,
}

