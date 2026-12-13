-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/sh_config.lua













MRP_NPCStore = MRP_NPCStore or {}

MRP_NPCStore.SyncKey = "mrp_npcstore.catalog"
MRP_NPCStore.Privilege = "mrp_npcstore_manage"

MRP_NPCStore.Config = {
	 
	 
	 
	MaxShops      = 16,
	MaxCategories = 24,
	MaxProducts   = 240,
	MaxJobs       = 24,

	 
	MaxName   = 48,
	MaxDesc   = 200,
	MaxClass  = 64,
	MaxModel  = 160,
	MaxPrice  = 10000000,
	MaxAmount = 9999,
	MaxStack  = 100,      
	MaxPerLimit = 64,     

	 
	MaxNPCs = 32,
	DefaultModel = "models/player/group01/male_07.mdl",
	DefaultTitle = "Épicerie",

	 
	 
	DefaultShopName = "Épicerie",
	DropDistance = { default = 42, min = 16, max = 160 },
	DropHeight   = { default = 46, min = 0, max = 128 },

	 
	 
	FallbackModel = "models/props_junk/cardboard_box001a.mdl",
}

local CFG = MRP_NPCStore.Config

 
 
 
 
 
 
 

MRP_NPCStore.Kinds = {
	{
		id = "food", label = "Nourriture", icon = "food",
		help = "Se pose au sol et se mange (spawned_food de DarkRP).",
		fields = { model = true, energy = true },
	},
	{
		id = "entity", label = "Entité", icon = "home",
		help = "Une entité déclarée sur le serveur : imprimante, radio, caisse…",
		fields = { class = true, model = true },
	},
	 
	 
	 
	 
	{
		id = "weapon", label = "Arme", icon = "shield",
		help = "Remise en main à l'achat, une à la fois.",
		fields = { class = true, model = true },
		 
		single = true,
	},
}

MRP_NPCStore.KindByID = {}

for _, kind in ipairs(MRP_NPCStore.Kinds) do
	MRP_NPCStore.KindByID[kind.id] = kind
end

 
 
 
 
 
 
 
 
MRP_NPCStore.ClassDeny = {
	"^player$", "^worldspawn$", "^viewmodel$", "^predicted_viewmodel$",
	"^point_", "^logic_", "^env_", "^func_", "^trigger_", "^info_",
	"^ai_", "^game_", "^phys_", "^prop_vehicle", "^gmod_tool",
	"^weapon_physgun$", "^weapon_physcannon$", "^gmod_camera$",
	"^npc_", "^mrp_npc_store$",
}

 
 
 
 
 
 
 

MRP_NPCStore.Defaults = {
	{
		name = "Alimentation", icon = "food",
		products = {
			{ name = "Banane", kind = "food", price = 25, energy = 10,
				model = "models/props/cs_italy/bananna.mdl",
				desc = "Simple, efficace, et ça ne se conserve pas." },
			{ name = "Régime de bananes", kind = "food", price = 60, energy = 20,
				model = "models/props/cs_italy/bananna_bunch.mdl" },
			{ name = "Pastèque", kind = "food", price = 55, energy = 20,
				model = "models/props_junk/watermelon01.mdl" },
			{ name = "Orange", kind = "food", price = 30, energy = 10,
				model = "models/props/cs_italy/orange.mdl" },
		},
	},
	{
		name = "Boissons", icon = "heart",
		products = {
			{ name = "Canette", kind = "food", price = 15, energy = 5,
				model = "models/props_junk/PopCan01a.mdl" },
			{ name = "Bouteille d'eau", kind = "food", price = 20, energy = 15,
				model = "models/props_junk/garbage_plasticbottle003a.mdl" },
			{ name = "Brique de lait", kind = "food", price = 35, energy = 20,
				model = "models/props_junk/garbage_milkcarton002a.mdl" },
		},
	},
	{
		name = "Divers", icon = "wallet",
		products = {
			{ name = "Bouteille en verre", kind = "food", price = 30, energy = 20,
				model = "models/props_junk/GlassBottle01a.mdl",
				desc = "Se boit, puis se jette. De préférence pas sur quelqu'un." },
			{ name = "Paquet de chips", kind = "food", price = 25, energy = 12,
				model = "models/props_junk/garbage_bag001a.mdl" },
		},
	},
}

