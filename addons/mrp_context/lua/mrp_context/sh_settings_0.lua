-- oink.industries
-- lua source: addons/mrp_context/lua/mrp_context/sh_settings.lua











MRP_Context = MRP_Context or {}

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_context", key)

	if value == nil then return fallback end

	return value
end

 
function MRP_Context.Enabled()
	return setting("enabled", true) == true
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_context", "Menu contextuel",
	"Ce que la touche {touche:+menu_context} ouvre, et ce qu'on y trouve.", "menu")

MRP.Settings.Register("mrp_context", {
	key = "enabled",
	type = "bool",
	default = true,
	label = "Remplacer le menu contextuel du jeu",
	help = "Éteint, la touche {touche:+menu_context} rouvre le menu du sandbox et ses propriétés " ..
		"d'entité. Le changement prend effet à la prochaine ouverture, sans " ..
		"rien recharger.",
})

MRP.Settings.Register("mrp_context", {
	key = "edit",
	type = "action",
	label = "Entrées du menu",
	help = "Une entrée par ligne : intitulé, icône, action et rangs qui la " ..
		"voient. Même fenêtre que la commande mrp_context_editor.",
	button = "Ouvrir l'éditeur",
	icon = "edit",
	variant = "primary",
	onClick = CLIENT and function() MRP_Context.OpenEditor() end or nil,
})

