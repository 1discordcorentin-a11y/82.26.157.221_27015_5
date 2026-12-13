-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/sh_config.lua














MRP_Inventory = MRP_Inventory or {}

MRP_Inventory.TrunkSyncKey = "mrp_inventory.trunk"
MRP_Inventory.LoadoutSyncKey = "mrp_inventory.trunkloadout"
MRP_Inventory.Privilege = "mrp_inventory_manage"

MRP_Inventory.Config = {
	 
	 
	MaxSlots = 64,
	MaxRules = 200,

	 
	MaxName  = 48,
	MaxClass = 64,
	MaxModel = 160,

	 
	 
	FallbackModel = "models/props_junk/cardboard_box001a.mdl",

	 
	 
	 
	 
	MaxBankSlots = 128,

	 
	 
	 
	MaxBanks = 16,

	 
	 
	BankModel = "models/modernlyrp/mairie/coffre_fort.mdl",
	BankModelSecours = "models/props_c17/lockers001a.mdl",
	BankTitle = "Banque",

	 
	 
	MaxTrunkSlots = 64,

	 
	 
	 
	MaxTrunkRules = 60,

	 
	 
	 
	MaxLoadouts = 40,
	MaxLoadoutItems = 8,
	MaxLoadoutJobs = 12,

	 
	 
	 
	DefaultViewModel  = "",
	DefaultWorldModel = "",
}

local CFG = MRP_Inventory.Config

 
 
 
 
 
 
 
 
 
 
 
 

 
MRP_Inventory.HardBlock = {
	["mrp_inventory"]     = true,
	["mrp_inventory_bank"] = true,   
	["mrp_inventory_staff"] = true,  
	["gmod_tool"]         = true,
	["gmod_camera"]       = true,
	["weapon_physgun"]    = true,
	["weapon_physcannon"] = true,
	["keys"]              = true,
	["pocket"]            = true,
	["weaponchecker"]     = true,
	["gmod_hands"]        = true,
	["spawned_weapon"]    = true,    
	["spawned_shipment"]  = true,
	["spawned_money"]     = true,
	["spawned_ammo"]      = true,

	 
	 
	["dsr_keys"]           = true,   
	["mrp_phone"]          = true,   
	["mrp_combat_main"]    = true,   
	["mrp_combat_poings"]  = true,   
	["mrp_identite_carte"] = true,   
	["mrp_bank_atm_card"]  = true,   
	["mrp_property_tool"]  = true,   

	 
	["mrp_dc_serveur"]     = true,   
	["mrp_dc_galerie"]     = true,

	 
	 
	 
	 
	["mrp_police_menotte"] = true,   
	["weapon_r_restrained"] = true,  
	["tbfy_surrendered"]   = true,   
	["mrp_medic_down"]     = true,   
	["gas_weapon_hands"]   = true,   
}

 
 
 
MRP_Inventory.HardPatterns = {
	"money",
	"printer",
	"shipment",
	"ammo",
	"cash",
	"atm",
	 
	 
	"bitminer",
	 
	 
	"_base",
}

 
 
 
 
function MRP_Inventory.HardBlocked(class)
	if not isstring(class) or class == "" then return true end

	class = string.lower(class)

	if MRP_Inventory.HardBlock[class] then return true end

	for _, pattern in ipairs(MRP_Inventory.HardPatterns) do
		if string.find(class, pattern, 1, true) then return true end
	end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Inventory.DefaultWeaponsRefused = {
	{ key = "weapon_fists",                value = "Poings" },
	{ key = "arrest_stick",                value = "Matraque d'arrestation" },
	{ key = "unarrest_stick",              value = "Matraque de libération" },
	{ key = "stunstick",                   value = "Matraque" },
	{ key = "door_ram",                    value = "Bélier" },
	{ key = "lockpick",                    value = "Crochet" },
	{ key = "mrp_alcootest",               value = "Alcootest (police)" },
	{ key = "mrp_balisage",                value = "Balisage (police)" },
	{ key = "mrp_permis_carte",            value = "Carte du permis" },
	{ key = "mrp_construction_inspecteur", value = "Inspection des fading doors (poste admin)" },
	{ key = "glide_instant_repair",        value = "Réparation instantanée (poste admin)" },
	{ key = "weapon_mrp_talkie",           value = "Talkie-walkie" },
}

MRP_Inventory.DefaultEntitiesAllowed = {
	{ key = "spawned_food", value = "Nourriture" },
}

 
 
 

 
function MRP_Inventory.CleanText(text, max)
	if not isstring(text) then return "" end

	text = string.gsub(text, "[%c]", " ")
	text = string.Trim(text)

	return string.sub(text, 1, max or CFG.MaxName)
end

 
function MRP_Inventory.CleanClass(class)
	if not isstring(class) then return "" end

	class = string.lower(string.Trim(class))
	class = string.gsub(class, "[^%w_%-]", "")

	return string.sub(class, 1, CFG.MaxClass)
end

 
 
 
 
 
 
 
function MRP_Inventory.CleanModel(model, allowEmpty)
	local fallback = allowEmpty and "" or CFG.FallbackModel

	if not isstring(model) then return fallback end

	model = string.lower(string.Trim(model))

	if model == "" then return fallback end

	if not string.match(model, "^models/[%w_%-/%.]+%.mdl$") then
		return fallback
	end

	return string.sub(model, 1, CFG.MaxModel)
end

