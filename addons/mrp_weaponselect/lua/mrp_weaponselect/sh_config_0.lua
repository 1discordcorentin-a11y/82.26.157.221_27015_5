-- oink.industries
-- lua source: addons/mrp_weaponselect/lua/mrp_weaponselect/sh_config.lua












MRP_WeaponSelect = MRP_WeaponSelect or {}






MRP_WeaponSelect.Config = MRP_WeaponSelect.Config or {}

local defaults = {
	 
	 
	 
	Slots = 6,

	 
	 
	Anchor = "topcenter",

	




	 
	MarginX = 27,
	MarginY = 27,

	








	Timeout = 1.4,

	 
	 
	FastHold = 0.9,

	 
	ShowAmmo = true,

	









	Sounds = {
		Move   = "Player.WeaponSelectionMoveSlot",
		Select = "Player.WeaponSelected",
		Deny   = "Player.DenyWeaponSelection",
		Close  = "Player.WeaponSelectionClose",
	},

	























	Icons = {
		




		{ icon = "inventory", class = { "mrp_inventory" } },
		{ icon = "combat",    class = { "mrp_combat_poings" } },
		{ icon = "fist",      class = { "mrp_combat_main" } },
		{ icon = "mobile",    class = { "mrp_phone" } },

		 
		{ icon = "medkit", class = { "med_kit", "medkit", "defib", "bandage" } },

		 
		 
		{ icon = "grenade", class = { "nade", "grenade", "frag", "molotov", "c4" } },

		 
		{ icon = "melee", class = { "knife", "stick", "melee", "bash",
			"crowbar", "machete", "baseball" } },

		 
		 
		{ icon = "tool", class = { "gmod_tool", "toolgun", "physgun",
			"physcannon", "camera", "welder", "checker" } },

		 
		{ icon = "key", class = { "keys", "lockpick", "keypad", "door_ram", "cuff" } },

		 
		{ icon = "bag", class = { "pocket", "inventory" } },

		 
		{ icon = "wallet", class = { "atm_card", "keycard" } },

		 
		{ icon = "fist", class = { "fists", "hands", "knuckle" } },

		





		{ icon = "weapon", ammo = true },
	},

	





	DefaultIcon = "tool",

	 
	Hide = {
		["CHudWeaponSelection"] = true,
	},

	





	GuardPhysgun = true,
}

for key, value in pairs(defaults) do
	MRP_WeaponSelect.Config[key] = value
end














MRP_WeaponSelect.Metrics = MRP_WeaponSelect.Metrics or {}

local metrics = {
	Tile    = 43,     
	Open    = 216,    
	Item    = 36,     
	Gap     = 6,      
	ItemGap = 4,      
	Rise    = 10,     
	Slide   = 7,      
	Nudge   = 4,      
	Icon    = 17,     
}

for key, value in pairs(metrics) do
	MRP_WeaponSelect.Metrics[key] = value
end









if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Addon("mrp_weaponselect", "Sélecteur d'armes",
		"La rangée d'emplacements qui s'ouvre à la molette.", "weapon")

	Settings.Register("mrp_weaponselect", {
		key = "enabled", type = "bool", default = true,
		label = "Utiliser le sélecteur ModernlyRP",
		help = "Décoché, le sélecteur d'origine de Garry's Mod revient",
	})

	Settings.Register("mrp_weaponselect", {
		key = "anchor", type = "choice", default = "topcenter",
		choices = {
			{ value = "topcenter", label = "En haut au centre (classique)" },
			{ value = "topleft",   label = "En haut à gauche" },
			{ value = "topright",  label = "En haut à droite" },
		},
		label = "Position à l'écran",
		help = "Le classique est en haut au centre ; le déplacer change une habitude",
	})

	Settings.Register("mrp_weaponselect", {
		key = "show_ammo", type = "bool", default = true,
		label = "Afficher les munitions",
		help = "Chargeur et réserve, à droite de chaque arme",
	})

	Settings.Register("mrp_weaponselect", {
		key = "timeout", type = "number", default = 1.4,
		min = 0.6, max = 3, decimals = 1, suffix = " s",
		label = "Fermeture automatique",
		help = "Sans geste pendant ce délai, la rangée se retire, sans changer d'arme",
	})

	Settings.Register("mrp_weaponselect", {
		key = "sounds", type = "bool", default = true,
		label = "Jouer les sons du sélecteur",
		help = "Ceux du jeu : déplacement, validation, refus",
	})

	









	Settings.Register("mrp_weaponselect", {
		key = "names", type = "pairlist", default = {},
		maxrows = 96, maxkey = 64, maxlen = 32, lowerkey = true,
		allowfree = true,
		label = "Renommer des armes",
		help = "Le nom affiché dans le sélecteur, à la place de celui que l'arme se donne",
		valuelabel = "Nom affiché, ex. Fusil d'assaut",
		keylabel = "… ou saisir une classe (weapon_pistol), puis Entrée",
		addlabel = "Ajouter une arme…",
		emptylabel = "Toutes les armes connues sont déjà listées",
		options = CLIENT and function()
			return MRP_WeaponSelect.Catalog and MRP_WeaponSelect.Catalog() or {}
		end or nil,
	})
end

