-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_config.lua










MRP_Weapons.Config = {
	 
	 
	 
	StripDefaults = true,

	 
	 
	 
	 
	KillClientPersist = true,

	 
	 
	Gate = true,

	 
	 
	 
	HideTFAMenu = true,

	 
	 
	RevalidateOnEquip = true,

	 
	 
	 
	AlwaysAllowed = {},

	 
	 
	 
	 
	StripDefaultShipments = true,

	 
	Rate = {
		Set = 0.2,       
		Request = 0.15,  
	},

	 
	MaxClassLength = 96,   
	MaxAttLength = 96,     
	MaxPendingWeapons = 32,  
}

 
 
MRP_Weapons.SwitchKeys = {
	StripDefaults = "tech_nue",
	KillClientPersist = "tech_memoire",
	Gate = "tech_coffret",
	HideTFAMenu = "tech_menu_tfa",
	RevalidateOnEquip = "tech_revalider",
}

 
 
function MRP_Weapons.On(name)
	local key = MRP_Weapons.SwitchKeys[name]
	local v = key and MRP.Settings and MRP.Settings.Get("mrp_weapons", key)

	if v == nil then return MRP_Weapons.Config[name] ~= false end

	return v ~= false
end

local offered

 
function MRP_Weapons.Offered(att)
	if MRP_Weapons.Config.AlwaysAllowed[att] then return true end

	if not offered then
		offered = {}
		local rows = MRP.Settings and MRP.Settings.Get("mrp_weapons", "acc_offerts")

		if istable(rows) then
			for _, row in ipairs(rows) do
				if isstring(row.key) and row.actif ~= false then offered[row.key] = true end
			end
		end
	end

	return offered[att] == true
end

hook.Add("MRP.SettingChanged", "mrp_weapons.Offerts", function(addon, key)
	if addon == "mrp_weapons" and (key == nil or key == "acc_offerts") then offered = nil end
end)
hook.Add("MRP.SettingsSynced", "mrp_weapons.Offerts", function() offered = nil end)
hook.Add("MRP.SettingsLoaded", "mrp_weapons.Offerts", function() offered = nil end)

