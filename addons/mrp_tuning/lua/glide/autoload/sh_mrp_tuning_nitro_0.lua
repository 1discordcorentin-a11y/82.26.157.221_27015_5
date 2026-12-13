-- oink.industries
-- lua source: addons/mrp_tuning/lua/glide/autoload/sh_mrp_tuning_nitro.lua












AddCSLuaFile()

local ACTION = "mrp_nitro"

local land = Glide.InputGroups and Glide.InputGroups["land_controls"]

 
if land and land[ACTION] == nil then
	Glide.AddInputAction("land_controls", ACTION, KEY_NONE)
end

if CLIENT and Glide.MRP_AddKeyAction then
	Glide.MRP_AddKeyAction({
		group = "land_controls",
		action = ACTION,
		label = "Nitro",
		section = "Véhicules",
		context = "vehicule",
		help = "Maintenir pour pousser. Réservée à l'Ultra : débloquée dans la Boutique, posée à l'atelier.",
		order = 20,
	})
end

