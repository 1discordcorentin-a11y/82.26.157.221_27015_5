-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/sh_jammer.lua













MRP_Drone = MRP_Drone or {}

MRP_Drone.JammerClass = "mrp_police_drone_jammer"
MRP_Drone.JammerModel = "models/props_lab/reciever01b.mdl"
MRP_Drone.JammerCommand = "buydronejammer"

 
 
 
MRP_Drone.Jammers = MRP_Drone.Jammers or {}

local function article()
	 
	for _, item in pairs(DarkRPEntities or {}) do
		if istable(item) and item.ent == MRP_Drone.JammerClass then return item end
	end
end

local function syncPrice()
	local item = article()
	if not item then return end

	item.price = MRP_Drone.JammerPrice()
	item.ultra = MRP_Drone.JammerUltra()
end

hook.Add("loadCustomDarkRPItems", "mrp_police_drone.jammer", function()
	if not DarkRP or not DarkRP.createEntity then return end
	if article() then return end

	DarkRP.createEntity("Brouilleur de drone", {
		ent = MRP_Drone.JammerClass,
		model = MRP_Drone.JammerModel,
		price = MRP_Drone.JammerPrice(),
		max = 1,
		cmd = MRP_Drone.JammerCommand,
		category = "Other",
		customCheck = function(ply) return MRP_Drone.CanBuyJammer(ply) end,
		ultra = MRP_Drone.JammerUltra(),  
		CustomCheckFailMsg = "Ce matériel ne se trouve pas dans votre milieu.",
		getPrice = function() return MRP_Drone.JammerPrice() end,
	})
end)

 
 
hook.Add("canBuyCustomEntity", "mrp_police_drone.jammer_ultra", function(ply, item)
	if not istable(item) or item.cmd ~= MRP_Drone.JammerCommand then return end
	if MRP_Drone.JammerUltraOK(ply) then return end

	return false, false, "Réservé à l'Ultra."
end)

hook.Add("MRP.SettingChanged", "mrp_police_drone.jammer", function(addon, key)
	if addon == "mrp_police_drone" and (key == "jammer_price" or key == "jammer_ultra") then syncPrice() end
end)

hook.Add("MRP.SettingsLoaded", "mrp_police_drone.jammer", syncPrice)
hook.Add("MRP.SettingsSynced", "mrp_police_drone.jammer", syncPrice)

