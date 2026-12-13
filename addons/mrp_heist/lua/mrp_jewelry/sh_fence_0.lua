-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_jewelry/sh_fence.lua














MRP_Jewelry = MRP_Jewelry or {}

local J = MRP_Jewelry

MRP.Receleur = MRP.Receleur or {}
MRP.Receleur.Objets = MRP.Receleur.Objets or {}

local O = MRP.Receleur.Objets

O.jewelry_cutter = {
	label = "Coupe-verre",
	desc = "Découpe une vitrine sans un bruit. Indispensable pour la vitrine de prestige.",
	icon = "sparkle", rayon = "materiel", class = J.CutterClass,
	defaut = { prix = 4000, braqueur = true },
}

O.jewelry_crowbar = {
	label = "Marteau brise-vitre",
	desc = "Trois coups et la vitrine cède. Tout le quartier l'entend.",
	icon = "tool", rayon = "materiel", class = J.CrowbarClass,
	defaut = { prix = 900, braqueur = true },
}

