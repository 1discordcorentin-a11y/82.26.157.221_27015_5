-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/sh_config.lua












MRP_HUD = MRP_HUD or {}







MRP_HUD.Config = MRP_HUD.Config or {}

local defaults = {
	 
	 
	MarginX = 28,
	MarginY = 28,

	 
	 
	 
	Surface = true,

	 
	 
	 
	IdentityBlock = false,

	 
	 
	Hide = {
		["DarkRP_LocalPlayerHUD"] = true,
		["DarkRP_Hungermod"]      = true,
		["CHudHealth"]            = true,
		["CHudBattery"]           = true,
		["CHudSuitPower"]         = true,
		["CHudAmmo"]              = true,
		["CHudSecondaryAmmo"]     = true,

		 
		 
		["CHudZoom"]              = true,

		 
		 
		["DarkRP_VoiceChat"]      = true,
		["DarkRP_ChatReceivers"]  = true,

		 
		 
		["DarkRP_LockdownHUD"]    = true,

		 
		 
		 
		["TFA_HUDAmmo"]           = true,
		["TFA_HUDFallback"]       = true,
	},

	 
	 
	 
	TakeOverTFA = true,

	



	Voice = {
		Enabled = true,

		 
		HideDefault = true,

		 
		 
		HideOverhead = true,
	},

	




	Ammo = {
		Enabled = true,
		MarginX = 28,
		MarginY = 28,

		 
		Critical = 0.25,
	},

	 
	 
	 
	ShowLevel = true,

	 
	 
	 
	 
	 
	TakeOverLevelHUD = true,

	 
	 
	HideWhenDead = true,

	 
	CriticalHealth = 0.25,

	 
	 
	 
	ShowGunLicense = true,

	




	Votes = {
		Enabled = true,
		MarginX = 28,

		 
		 
		Top = 0.26,

		 
		 
		Linger = 0.8,
	},

	




	HideDoorOwners = true,
}

for key, value in pairs(defaults) do
	MRP_HUD.Config[key] = value
end


























MRP_HUD.Config.Bars = {
	{ key = "hp",     source = "Health", icon = "heart",  grad = "Health", critical = true },
	 
	{ key = "armor",  source = "Armor",  icon = "shield", grad = "Armor", hideEmpty = true },
	{ key = "hunger", source = "Hunger", icon = "food",   grad = "Hunger" },

	 
	 
	 
	 
	{ key = "breath", source = "Breath", icon = "breath", grad = "Brand", critical = 0.3, quiet = true },
}

 
MRP_HUD.AirVar = "MRP_HUD.AirUntil"

 
 
 
 
 
 
 
 
 
 
 
function MRP_HUD.AddBar(def, position)
	if not def or not def.key then return end

	MRP_HUD.RemoveBar(def.key)

	table.insert(MRP_HUD.Config.Bars, position or (#MRP_HUD.Config.Bars + 1), def)
end

 
function MRP_HUD.RemoveBar(key)
	for i, def in ipairs(MRP_HUD.Config.Bars) do
		if def.key == key then
			table.remove(MRP_HUD.Config.Bars, i)
			return true
		end
	end

	return false
end













MRP_HUD.Providers = MRP_HUD.Providers or {}

 
 
 
 
function MRP_HUD.SetProvider(key, fn)
	MRP_HUD.Providers[key] = fn
end

function MRP_HUD.GetProvider(key)
	return MRP_HUD.Providers[key]
end














if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Addon("mrp_hud", "HUD", "Ce que le joueur voit à l'écran pendant qu'il joue.",
		"gauge")

	local function bool(key, label, help, default)
		Settings.Register("mrp_hud", {
			key = key, type = "bool", default = default ~= false,
			label = label, help = help,
		})
	end

	bool("show_logo", "Afficher le logo", "Le logo ModernlyRP en haut à gauche, en couleur")
	bool("show_vitals", "Afficher les jauges", "Vie, armure, et faim si le module est actif")
	bool("show_money", "Afficher les avoirs", "Liquide et banque, en bas à gauche")
	bool("show_ammo", "Afficher les munitions", "Le bloc en bas à droite, quand l'arme en consomme")
	bool("show_tool", "Aide des outils dans le HUD",
		"Outil en main : son nom et ses commandes en bas à droite, à la place du grand texte de GMod en haut à gauche")
	bool("show_voice", "Afficher l'indicateur de voix", "Quand le joueur appuie sur sa touche de parole")
	bool("voice_range_always", "Toujours afficher la portée de la voix",
		"Chuchoter, parler, crier : les trois icônes restent à l'écran, même sans parler", false)
	bool("show_level", "Afficher le niveau", "La pastille sur l'avatar, et sa progression")
	bool("show_license", "Afficher le permis de port d'arme", "Une pastille discrète après le métier")
	bool("show_vehicle", "Afficher le bloc de conduite",
		"En bas au centre, quand on est dans un véhicule : compte-tours, compteur, rapport, clignotants et carburant")
	bool("vehicle_keys", "Touches du véhicule au tableau de bord",
		"Sous les cadrans : moteur, phares, ceinture, frein à main et point mort, avec la touche de chacun, allumés quand c'est fait")
	











	local function glideVehicles()
		local out = {}

		for class, t in pairs(list.Get("GlideVehicles") or {}) do
			local name = istable(t) and isstring(t.Name) and t.Name ~= "" and t.Name or class
			local cat = istable(t) and isstring(t.Category) and t.Category ~= "" and (" - " .. t.Category) or ""

			out[#out + 1] = { value = string.lower(class), label = name .. cat }
		end

		table.SortByMember(out, "label", true)

		return out
	end

	local function col(key, label)
		return { key = key, label = label, type = "bool", default = true }
	end

	Settings.Register("mrp_hud", {
		key = "vehicle_dash", type = "rows", default = {}, maxrows = 160, maxkey = 64, lowerkey = true,
		label = "Tableau de bord par véhicule",
		help = "Un véhicule absent de la liste montre tout. Ajoutez-en un, puis décochez ce qu'il ne doit pas afficher. "
			.. "« Tableau de bord » décoché : rien du tout pour ce véhicule. « Carburant » retire la jauge et le voyant de réserve, "
			.. "mais le véhicule consomme quand même. Un véhicule qui ne consomme pas perd sa jauge de lui-même, sans ligne ici. "
			.. "Le compteur de vitesse reste toujours.",
		addlabel = "Ajouter un véhicule…",
		columns = {
			col("hud", "Tableau de bord"), col("rpm", "Compte-tours"), col("fuel", "Carburant"),
			col("seats", "Places"), col("keys", "Touches"), col("nitro", "Nitro"),
		},
		options = CLIENT and glideVehicles or nil,
	})

	Settings.Register("mrp_hud", {
		key = "vehicle_telltales", type = "rows", default = {}, maxrows = 160, maxkey = 64, lowerkey = true,
		label = "Voyants par véhicule",
		help = "La rangée d'icônes sous les cadrans. Un véhicule absent de la liste les montre tous ; décochez ceux qui "
			.. "n'ont pas de sens pour lui (pas de ceinture sur une moto, pas de phares sur un BMX).",
		addlabel = "Ajouter un véhicule…",
		columns = {
			col("signals", "Clignotants"), col("engine", "Moteur"), col("body", "Carrosserie"),
			col("tyre", "Pneus"), col("fire", "Feu moteur"), col("water", "Moteur noyé"),
			col("belt", "Ceinture"), col("handbrake", "Frein à main"), col("beam", "Phares"),
		},
		options = CLIENT and glideVehicles or nil,
	})

	bool("show_clock", "Afficher l'heure de jeu",
		"En haut au centre. Vient du cycle jour / nuit ; sans lui, rien ne s'affiche")
	bool("clock_period", "Indiquer le moment de la journée",
		"Matin, après-midi, soir ou nuit, à côté de l'heure")
	bool("show_place", "Afficher le lieu",
		"La rue et le quartier, à côté de l'heure. Vient de mrp_gps ; sans tracé, rien ne s'affiche")
	bool("aimed_street", "Rue visée (police)",
		"Sous l'heure, le nom de la rue que l'on regarde, même au loin : pour annoncer une direction à la radio")
	







	




	bool("death_screen", "Écran de mort",
		"À la mort, l'écran passe au noir et l'interface s'efface")

	Settings.Register("mrp_hud", {
		key = "death_fade", type = "number", default = 0,
		min = 0, max = 3, decimals = 1, suffix = " s",
		label = "Fondu au noir",
		help = "Durée de la transition. Zéro : le noir tombe d'un coup",
	})

	bool("death_mute_voice", "Couper la voix pendant la mort",
		"Un mort ne parle plus, et n'entend plus personne")

	bool("death_mute_sound", "Couper le son pendant la mort",
		"Tout, d'un coup : le « bip bip » cardiaque du moteur, l'ambiance, les tirs")

	bool("death_mute_chat", "Couper le tchat pendant la mort",
		"Les commandes (/, !, @) continuent de passer : on peut appeler un admin")

	bool("death_notice", "Afficher le kill feed du jeu",
		"La liste « qui a tué qui » du moteur, en haut à droite. Personne ne l'a en RP",
		false)

	




	bool("drown_enabled", "Noyade",
		"Sous l'eau, l'air s'épuise puis le joueur perd de la vie. La jauge de souffle l'accompagne")

	Settings.Register("mrp_hud", {
		key = "drown_air", type = "number", default = 10,
		min = 3, max = 60, decimals = 0, suffix = " s",
		label = "Durée d'apnée",
		help = "Temps passé la tête sous l'eau avant de commencer à se noyer",
	})

	Settings.Register("mrp_hud", {
		key = "drown_damage", type = "number", default = 5,
		min = 1, max = 50, decimals = 0, suffix = " PV",
		label = "Dégâts de noyade",
		help = "Perdus chaque seconde une fois l'air épuisé",
	})

	Settings.Register("mrp_hud", {
		key = "critical_health", type = "number", default = 25,
		min = 5, max = 50, decimals = 0, suffix = " %",
		label = "Seuil de vie critique",
		help = "En dessous, la jauge passe au rouge et bat",
	})

	




	bool("role_tag", "Afficher le rang du joueur",
		"Une étiquette colorée à côté du pseudo, pour mettre en avant le VIP")

	bool("vip_tag", "Étiquette VIP",
		"« VIP » en or à côté du pseudo des VIP, VIP de saison du passe compris. Un rang listé ci-dessous passe avant.")

	Settings.Register("mrp_hud", {
		key = "role_groups", type = "grouplist", default = {},
		maxrows = 16,
		label = "Rangs mis en avant",
		help = "Seuls les rangs listés ici s'affichent. Intitulé et couleur au choix.",
	})
end

