-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/sh_crash.lua
 
 
 
 
 
 

if not ( MRP and MRP.Settings and MRP.Settings.Register ) then return end

local S = MRP.Settings

 
S.Addon( "mrp_glide", "Véhicules",
	"Les pompes à carburant et les bornes de recharge de la map, leurs prix, le calage du moteur au choc et les blessures d'une éjection.", "gauge" )

S.Section( "mrp_glide", "crash", "Calage au choc",
	"Un choc violent coupe le moteur : le conducteur attend un instant, puis le relance. "
	.. "Vaut pour tous les véhicules ; renverser un piéton ne fait rien caler." )

S.Register( "mrp_glide", {
	key = "crash_enabled", type = "bool", default = true,
	label = "Caler au choc",
	help = "Décoché, aucun choc ne coupe le moteur.",
} )

S.Register( "mrp_glide", {
	key = "crash_kmh", type = "number", default = 50,
	min = 10, max = 300, decimals = 0, suffix = " km/h",
	label = "Vitesse du choc",
	help = "Le véhicule cale s'il roulait au moins à cette vitesse et que le choc l'a vraiment "
		.. "arrêté : poteau, mur, autre véhicule, mauvaise réception. Frotter un mur ne suffit pas.",
} )

S.Register( "mrp_glide", {
	key = "crash_seconds", type = "number", default = 3,
	min = 1, max = 60, decimals = 0, suffix = " s",
	label = "Durée du calage",
	help = "Le moteur ne peut pas repartir avant ce délai ; ensuite le conducteur le relance "
		.. "lui-même (accélérer ou touche moteur).",
} )

S.Section( "mrp_glide", "eject", "Éjection",
	"Un occupant éjecté au choc (moto, ou voiture sans ceinture) roule au sol : "
	.. "chaque choc de son corps contre le sol ou un mur lui retire de la vie." )

S.Register( "mrp_glide", {
	key = "eject_damage_pct", type = "number", default = 35,
	min = 0, max = 300, decimals = 0, suffix = " %",
	label = "Blessures de l'éjection",
	help = "Part des chocs du corps reportée sur le joueur. À 35 %, une éjection coûte environ "
		.. "25 de vie vers 50 km/h, 60 vers 100 km/h, et devient souvent mortelle au-delà de 150 km/h. "
		.. "Un piéton renversé reste épargné.",
} )

