-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_jobranks/sh_config.lua









local J = MRP_JobRanks

J.Privilege = "mrp_jobranks_echelles"

MRP.RegisterPrivilege(J.Privilege, "superadmin",
	"Grades : créer et modifier les échelles de grades des métiers")

if MRP.Settings then
	MRP.Settings.Addon("mrp_jobranks", "Grades",
		"Les échelles de grades des métiers : ajouter, retirer, ranger et régler les grades.", "star")

	MRP.Settings.Register("mrp_jobranks", {
		key = "echelles", type = "action",
		label = "Échelles de grades",
		help = "Un métier, une échelle : ses grades, le temps de service pour les atteindre, l'armure, "
			.. "qui promeut jusqu'où. Créer une échelle et y rattacher des métiers. Les changements valent tout de suite.",
		button = "Gérer les grades", icon = "star", variant = "primary",
		onClick = CLIENT and function() J.OuvrirEchelles() end or nil,
	})
end

