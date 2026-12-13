-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/sh_legacy.lua

































MRP_Level = MRP_Level or {}

 
 
 
 
 
 
 

MRP_Level.LegacyHooks = {
	 
	{ "HUDPaint",                 "manolis:MVLevels:HUDPaintA" },
	{ "F4MenuTabs",               "manolis:MVLevels:FFourMenuTabs" },
	{ "PlayerLevelChanged",       "manolis:MVLevels:PlayerLevelChangedA" },

	 
	 
	 
	{ "PlayerDeath",              "manolis:MVLevels:PlayerDeathBC" },
	{ "OnNPCKilled",              "manolis:MVLevels:OnNPCKilledBC" },
	{ "playerBoughtPistol",       "manolis:MVLevels:PistolBought" },
	{ "playerBoughtAmmo",         "manolis:MVLevels:AmmoBought" },
	{ "playerBoughtShipment",     "manolis:MVLevels:ShipmentBought" },
	{ "playerBoughtCustomEntity", "manolis:MVLevels:CEntityBought" },

	 
	 
	{ "canBuyPistol",             "manolis:MVLevels:PistolBuy" },
	{ "canBuyAmmo",               "manolis:MVLevels:AmmoBuy" },
	{ "canBuyShipment",           "manolis:MVLevels:ShipmentBuy" },
	{ "canBuyVehicle",            "manolis:MVLevels:VehiclesBuy" },
	{ "canBuyCustomEntity",       "manolis:MVLevels:CEntityBuy" },
	{ "playerCanChangeTeam",      "manolis:MVLevels:playerTeamChange" },

	 
	{ "PlayerInitialSpawn",       "manolis:MVLevels:PlayerSpawnB" },
	{ "DarkRPDBInitialized",      "manolis:MVLevels:DarkRPDBInitializedBB" },

	 
	{ "loadCustomDarkRPItems",    "manolis:MVLevels:CustomLoad" },
	{ "InitPostEntity",           "manolis:MVLevels:PostEntInit" },
	{ "OnReloaded",               "manolis:MVLevels:LuaReloadA" },
}

 
 
MRP_Level.LegacyTimer = "PlayXP"

 
 
 
MRP_Level.LegacyPrefix = "vrondakis_"

 
 
 

 
 
 
 
function MRP_Level.Disarm()
	local removed = 0
	local hooks = hook.GetTable()

	for _, entry in ipairs(MRP_Level.LegacyHooks) do
		local event, name = entry[1], entry[2]

		if hooks[event] and hooks[event][name] then
			hook.Remove(event, name)
			removed = removed + 1
		end
	end

	if timer.Exists(MRP_Level.LegacyTimer) then
		timer.Remove(MRP_Level.LegacyTimer)
		removed = removed + 1
	end

	 
	 
	if istable(LevelSystemConfiguration) then
		for _, key in ipairs({ "EnableBar", "BarText", "LevelText",
			"DisplayLevel", "GreenJobBars", "GreenAllBars", "KillModule",
			"TimerModule", "NPCXP", "BoughtXP" }) do
			LevelSystemConfiguration[key] = false
		end
	end

	removed = removed + MRP_Level.PurgeEntities()

	return removed
end

 
 
 
 
 
 
 

 
 
 
 
function MRP_Level.PurgeEntities()
	local catalog = DarkRPEntities

	if not istable(catalog) then return 0 end

	local prefix = MRP_Level.LegacyPrefix
	local removed = 0

	 
	 
	 
	for i = #catalog, 1, -1 do
		local def = catalog[i]

		if istable(def) and isstring(def.ent)
			and string.sub(def.ent, 1, #prefix) == prefix then
			table.remove(catalog, i)
			removed = removed + 1
		end
	end

	return removed
end

 
 
 

MRP_Level.Disarm()

hook.Add("InitPostEntity", "mrp_level.legacy", function()
	 
	 
	 
	MRP_Level.Disarm()
end)

hook.Add("OnReloaded", "mrp_level.legacy", function()
	MRP_Level.Disarm()
end)

 
 
 
timer.Create("mrp_level.legacy", 1, 0, function()
	local hooks = hook.GetTable()

	for _, entry in ipairs(MRP_Level.LegacyHooks) do
		if hooks[entry[1]] and hooks[entry[1]][entry[2]] then
			return MRP_Level.Disarm()
		end
	end

	if timer.Exists(MRP_Level.LegacyTimer) then MRP_Level.Disarm() end
end)

 
 
 














local function registerVars()
	if not (DarkRP and DarkRP.registerDarkRPVar) then return end
	DarkRP.registerDarkRPVar("level", net.WriteDouble, net.ReadDouble)
	DarkRP.registerDarkRPVar("xp", net.WriteDouble, net.ReadDouble)
end

hook.Remove("DarkRPFinishedLoading", "mrp_level.vars")
hook.Add("loadCustomDarkRPItems", "mrp_level.vars", registerVars)
if DarkRP and DarkRP.RegisteredDarkRPVars and DarkRP.RegisteredDarkRPVars.level then registerVars() end

