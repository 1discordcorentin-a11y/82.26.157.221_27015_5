-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_coffre.lua







local M = MRP_Miner

MRP.Settings.Register(M.SettingsID, {
	key = "trunk", type = "bool", default = true,
	label = "Le sac de mineur se charge dans un coffre de véhicule",
	help = "Onglet « Sac » du coffre : tout le minerai part en un lot, qui revient au sac de mineur quand on le sort.",
})

MRP.Settings.Register(M.SettingsID, {
	key = "trunk_lot", type = "number", default = 200, min = 0, max = 5000,
	label = "Coffre de véhicule : pièces de minerai par place",
	help = "Un chargement complète d'abord le lot déjà dans le coffre, puis prend une place de plus. 0 : sans limite.",
})

 
function M.TrunkLot()
	local v = tonumber(MRP.Settings.Get(M.SettingsID, "trunk_lot"))
	if not v or v ~= v then return 200 end
	return math.floor(math.Clamp(v, 0, 5000))
end

