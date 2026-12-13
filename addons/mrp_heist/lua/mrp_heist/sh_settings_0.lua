-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_settings.lua














MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_heist", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
local function recel(key, fallback)
	local Rc = MRP.Receleur
	local p = Rc and Rc.PrixDe and Rc.PrixDe(key)
	return p or fallback
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

 
 
 

function H.Enabled()        return setting("enabled", true) == true end
function H.MinPolice()      return int("min_police", 2, 0, 16) end
function H.MinRobbers()     return int("min_robbers", 2, 1, H.MaxRobbers) end
function H.TeamRadius()     return num("team_radius", 1200, 200, 4000) end
function H.Cooldown()       return int("cooldown", 2700, 0, 14400) end
function H.MaxDuration()    return int("max_duration", 1200, 300, 3600) end
function H.ResetDelay()     return int("reset_delay", 120, 20, 900) end
function H.WantedTime()     return int("wanted_time", 600, 60, 3600) end
function H.CameraRange()    return num("camera_range", 900, 200, 3000) end
function H.CameraFov()      return num("camera_fov", 70, 20, 170) end
function H.CameraJamLevel() return num("camera_jam_level", 0.5, 0.05, 1) end

function H.EntryTime()      return num("entry_time", 8, 1, 60) end
function H.BreakerTime()    return num("breaker_time", 3, 1, 30) end
function H.PowerOff()       return num("power_off", 40, 10, 300) end
function H.HackRounds()     return int("hack_rounds", 3, 1, 10) end
function H.DrillTime()      return num("drill_time", 150, 20, 900) end
 
 
function H.VaultInnerReach() return num("vault_inner_reach", 300, 0, 1500) end
function H.JamMin()         return num("jam_min", 25, 5, 300) end
function H.JamMax()         return math.max(H.JamMin(), num("jam_max", 45, 5, 300)) end
function H.DrillShock()     return int("drill_shock", 8, 0, 50) end
function H.SabotageTime()   return num("sabotage_time", 5, 1, 30) end
function H.SabotageLoss()   return num("sabotage_loss", 0.25, 0, 1) end
function H.LoadTime()       return num("load_time", 2, 1, 10) end
function H.SeizeTime()      return num("seize_time", 3, 1, 30) end

function H.CashBundles()    return int("cash_bundles", 18, 0, H.MaxRackItems) end
function H.CashValue()      return int("cash_value", 85000, 0, 1000000) end
function H.SeizeReward()    return int("seize_reward", 0, 0, 1000000) end  
function H.BagCapacity()    return int("bag_capacity", 8, 2, H.MaxBagWeight) end
 
 
function H.BankBagCapacity() return int("bank_bag_capacity", 3, 1, H.MaxBagWeight) end
function H.BagSlow()        return num("bag_slow", 0.65, 0.2, 1) end
 
function H.BagPrice()       return recel("heist_bag", 1000) end
function H.GuidePrice()     return recel("heist_guide", 500) end
function H.GoldEnabled()    return setting("gold_enabled", true) == true end
function H.GoldBarsMax()    return int("gold_bars_max", 2, 1, 12) end

 
function H.GoldBarValue()
	return math.max(1000, math.floor(num("gold_bar_value", 0.05, 0.001, 10) * 1000000))
end
function H.ShareRadius()    return num("share_radius", 900, 100, 4000) end
 
function H.GoldPrime()      return math.floor(num("gold_prime", 0.5, 0, 5) * 1000000) end
function H.DrillPrice()     return recel("heist_drill", 12000) end
function H.HackKitPrice()   return recel("heist_hackkit", 8000) end
function H.RequireHackKit() return setting("require_hackkit", true) == true end
function H.CrackerPrice()   return recel("heist_cracker", 6000) end
function H.RequireCracker() return setting("require_cracker", true) == true end
function H.CrackDigits()    return int("crack_digits", 4, 2, 8) end

 
 
 
function H.DoorGroup()      return tostring(setting("door_group", "Banque de Rockford")) end
function H.DoorRelock()     return num("door_relock", 8, 0, 120) end
function H.MaskArrestReveal() return setting("mask_arrest_reveal", true) == true end







H.Access = H.Access or {}

local function accessSetting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_heist_access", key)

	if value == nil then return fallback end

	return value
end

function H.Access.OpenTime()
	local value = tonumber(accessSetting("open_time", 10))

	if not value or value ~= value then return 10 end

	return math.Clamp(value, 2, 600)
end

 
 
function H.Access.VaultReach()
	local value = tonumber(accessSetting("vault_reach", 300))

	if not value or value ~= value then return 300 end

	return math.Clamp(value, 0, 2000)
end

function H.Access.SiteGroup(site)
	return string.Trim(tostring(accessSetting("group_" .. tostring(site), "") or ""))
end

function H.Access.SiteCrackable(site)
	return accessSetting("crack_" .. tostring(site), false) == true
end







function H.IsRobberJob(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end

	return not (ply.isCP and ply:isCP())
end

 
function H.CountsAsPolice(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "police") end

	return ply.isCP ~= nil and ply:isCP()
end

 
 
function H.IsPolice(ply)
	return IsValid(ply) and ply:IsPlayer() and ply.isCP ~= nil and ply:isCP()
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_heist", "Braquage de banque",
	"Les étapes du braquage, leurs durées, et ce que rapporte le coffre.", "bank")

local function register(def) MRP.Settings.Register("mrp_heist", def) end

 
 
MRP.Settings.PoseButton("mrp_heist",
	"Disjoncteur, terminal, porte du coffre, étagères, caméras (au plafond) et le receleur se posent, "
		.. "se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Chaque point est enregistré pour cette carte. "
		.. "Requis : un digicode du site Banque, disjoncteur, terminal, porte du coffre et une étagère. "
		.. "Les digicodes et leurs portes se posent dans l'onglet « Portes à digicode ».")

register({
	key = "door_group", type = "choice", default = "Banque de Rockford", maxlen = 64,
	choices = function() return MRP.Settings.DoorGroupChoices(false) end,
	label = "Groupe des portes de la banque",
	help = "Groupe de portes DarkRP donné aux portes liées à un digicode de la banque : seuls ses métiers "
		.. "(le Banquier) en ont la clé.",
})

register({
	key = "door_relock", type = "number", default = 8, min = 0, max = 120, decimals = 0, suffix = " s",
	label = "Reverrouillage des portes à digicode",
	help = "Hors braquage, une porte liée à un digicode (banque, casino, mairie, dépôt) déverrouillée à la clé "
		.. "ou au crochet se referme et se reverrouille seule après ce délai. 0 : jamais.",
})

local function admin(action)
	net.Start("mrp_heist.Admin")
	MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

register({
	key = "admin_status", type = "action",
	label = "État du braquage",
	help = "Phase en cours, temps restant, braqueurs, recharge, et ce qui manque à la pose.",
	button = "Voir l'état", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() admin("status") end or nil,
})

register({
	key = "admin_reset", type = "action",
	label = "Interrompre et remettre en état",
	help = "Pour débloquer un braquage coincé : il s'arrête, le butin en circulation ne vaut plus rien, "
		.. "les portes se referment, les caméras sont réparées et la recharge effacée.",
	button = "Remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre la banque à zéro ?",
			"Le braquage en cours s'arrête, la banque est remise en état et la recharge effacée.",
			function() admin("reset") end,
			{ confirmLabel = "Remettre à zéro", variant = "danger" })
	end or nil,
})

local function seconds(key, default, min, max, label, help)
	register({
		key = key, type = "number", default = default,
		min = min, max = max, decimals = 0, suffix = " s",
		label = label, help = help,
	})
end

 
register({
	key = "enabled", type = "bool", default = true,
	label = "Braquage possible",
	help = "Décoché, l'entrée de service ne répond plus. Un braquage en cours va à son terme.",
})

register({
	key = "min_police", type = "number", default = 2, min = 0, max = 16, decimals = 0,
	label = "Policiers en ligne au minimum",
})

register({
	key = "min_robbers", type = "number", default = 2, min = 1, max = H.MaxRobbers, decimals = 0,
	label = "Braqueurs au minimum",
	help = "Comptés autour de l'entrée de service au moment de la forcer.",
})

register({
	key = "team_radius", type = "number", default = 1200, min = 200, max = 4000, decimals = 0,
	suffix = " u",
	label = "Rayon de l'équipe",
	help = "Les braqueurs dans ce rayon autour de l'entrée font partie du coup dès l'alarme.",
})

seconds("cooldown", 2700, 0, 14400, "Recharge après un braquage",
	"Compte à partir de la fin, réussie ou non. Survit à un redémarrage.")
seconds("max_duration", 1200, 300, 3600, "Durée maximale d'un braquage",
	"Passé ce délai, la marchandise est tracée et le braquage échoue.")
seconds("reset_delay", 120, 20, 900, "Délai avant remise en état",
	"Les portes se referment après ce délai, si personne n'est dans leur passage.")
seconds("wanted_time", 600, 60, 3600, "Durée de l'avis de recherche")

 
seconds("entry_time", 8, 1, 60, "Forcer l'entrée de service")
seconds("breaker_time", 3, 1, 30, "Couper le disjoncteur")
seconds("power_off", 40, 10, 300, "Durée de la coupure",
	"Le secours relance le courant ensuite : il faut recouper.")
register({
	key = "hack_rounds", type = "number", default = 3, min = 1, max = 10, decimals = 0,
	label = "Manches de piratage",
	help = "Chaque manche : trois anneaux à verrouiller, courant coupé. Plusieurs " ..
		"braqueurs peuvent pirater en même temps.",
})
seconds("drill_time", 150, 20, 900, "Perçage de la porte du coffre")
seconds("jam_min", 25, 5, 300, "Enrayage : au plus tôt")
seconds("jam_max", 45, 5, 300, "Enrayage : au plus tard")
register({
	key = "drill_shock", type = "number", default = 8, min = 0, max = 50, decimals = 0,
	suffix = " PV",
	label = "Décharge de la perceuse",
	help = "Ce que coûte un raté en relançant la perceuse enrayée.",
})
seconds("sabotage_time", 5, 1, 30, "Saboter la perceuse (police)")

register({
	key = "vault_inner_reach", type = "number", default = 300, min = 0, max = 1500, decimals = 0,
	suffix = " u",
	label = "Portes de la salle des coffres",
	help = "Quand la porte du coffre s'ouvre, les portes à digicode de la banque à moins de cette " ..
		"distance de la porte du coffre ou d'une étagère, au même étage, s'ouvrent aussi, jusqu'à la remise en état : " ..
		"l'équipe arrive aux étagères sans recracker. 0 = elles restent fermées (il faut cracker " ..
		"leur digicode).",
})

register({
	key = "sabotage_loss", type = "number", default = 0.25, min = 0, max = 1, decimals = 2,
	label = "Perçage perdu au sabotage",
	help = "Fraction du perçage perdue quand la police sabote la perceuse.",
})

seconds("load_time", 2, 1, 10, "Mettre un lingot ou une liasse dans le sac")
seconds("seize_time", 3, 1, 30, "Saisir un sac au sol (police)")

 
register({
	key = "cash_bundles", type = "number", default = 18, min = 0, max = H.MaxRackItems,
	decimals = 0,
	label = "Liasses dans le coffre",
})

register({
	key = "cash_value", type = "number", default = 85000, min = 0, max = 1000000,
	decimals = 0, suffix = " $",
	label = "Valeur d'une liasse",
})

register({
	key = "seize_reward", type = "number", default = 0, min = 0, max = 1000000,  
	decimals = 0, suffix = " $",
	label = "Prime de saisie",
	help = "Versée au policier pour chaque sac saisi, au sol ou sur un braqueur arrêté. " ..
		"0 par défaut : la saisie détruit le butin, elle ne paie pas (ECONOMIE.md §4).",
})

register({
	key = "require_hackkit", type = "bool", default = true,
	label = "Boîtier exigé pour pirater",
	help = "Décoché, le terminal se pirate les mains vides.",
})

register({
	key = "require_cracker", type = "bool", default = true,
	label = "Cracker exigé pour forcer l'entrée",
	help = "Coché : l'entrée se force au mini-jeu du cracker. Décoché : en tenant {touche:+use}, sans matériel.",
})

register({
	key = "crack_digits", type = "number", default = 4, min = 2, max = 8, decimals = 0,
	label = "Chiffres du digicode",
	help = "Un chiffre par étape du mini-jeu du cracker, de plus en plus vite.",
})

 
register({
	key = "camera_range", type = "number", default = 900, min = 200, max = 3000, decimals = 0,
	suffix = " u",
	label = "Portée des caméras",
	help = "Au-delà, une caméra de la banque ne reconnaît plus un visage. Sans caméra posée, " ..
		"la banque reconnaît tout braqueur à visage découvert.",
})

register({
	key = "camera_fov", type = "number", default = 70, min = 20, max = 170, decimals = 0,
	suffix = "°",
	label = "Champ des caméras",
	help = "Ouverture totale du cône de vision, devant la caméra.",
})

register({
	key = "camera_jam_level", type = "number", default = 0.5, min = 0.05, max = 1, decimals = 2,
	label = "Brouillage qui aveugle une caméra",
	help = "Intensité du brouilleur de drone (mrp_police_drone) au point de la caméra, de 0 à 1, " ..
		"à partir de laquelle elle ne voit plus rien.",
})

 
register({
	key = "mask_arrest_reveal", type = "bool", default = true,
	label = "L'arrestation démasque",
	help = "Coché : un joueur masqué (cagoule, masque, bandana de la boutique d'accessoires) " ..
		"arrêté se voit retirer son masque, et le policier qui l'arrête apprend son nom (mrp_id).",
})

 
register({
	key = "gold_enabled", type = "bool", default = true,
	label = "Prélever le Gold des joueurs en ligne",
	help = "À l'ouverture du coffre, une part du coffre Gold de chaque joueur en ligne " ..
		"(hors braqueurs) devient des lingots. La part et les plafonds sont fixés " ..
		"par la base de mrp_gold, pas ici.",
})

register({
	key = "gold_bar_value", type = "number", default = 0.05, min = 0.001, max = 10, decimals = 3,
	suffix = " G",
	label = "Gold par lingot",
	help = "Le butin est découpé en lingots de cette valeur, arrondi au lingot supérieur.",
})

register({
	key = "gold_bars_max", type = "number", default = 2, min = 1, max = 12, decimals = 0,
	label = "Lingots au plus",
	help = "Au-delà, chaque lingot vaut davantage. Les lingots non revendus retournent aux victimes.",
})

register({
	key = "gold_prime", type = "number", default = 0.5, min = 0, max = 5, decimals = 2,
	suffix = " G",
	label = "Prime de la banque, par braqueur",
	help = "Gold créé par le serveur, versé en poche à chaque braqueur qui a touché une part d'une revente, " ..
		"quand le braquage réussit. 0 : pas de prime. La base de mrp_gold la plafonne à 1 G par joueur et " ..
		"par jour (deux primes), 10 G par jour pour le serveur.",
})

 
register({
	key = "bag_capacity", type = "number", default = 8, min = 2, max = H.MaxBagWeight, decimals = 0,
	label = "Contenance d'un sac (bijouterie, casino)",
	help = "Une liasse compte 1, un lingot 2 : l'or est lourd.",
})


register({
	key = "bank_bag_capacity", type = "number", default = 3, min = 1, max = H.MaxBagWeight, decimals = 0,
	label = "Contenance d'un sac (banque)",
	help = "Une liasse compte 1, un lingot 3 : un lingot remplit un sac à lui seul. À 3, la banque se vide en plusieurs sacs : il faut s'y mettre à plusieurs, ou faire des allers-retours.",
})
register({
	key = "bag_slow", type = "number", default = 0.65, min = 0.2, max = 1, decimals = 2,
	label = "Allure, sac plein",
	help = "Fraction de la vitesse normale quand le sac est plein ; elle glisse avec le chargement.",
})

register({
	key = "share_radius", type = "number", default = 900, min = 100, max = 4000, decimals = 0,
	suffix = " u",
	label = "Rayon du partage",
	help = "À la revente d'un sac, seuls les braqueurs à cette distance du receleur touchent leur part.",
})

 
 
 

MRP.Settings.Addon("mrp_heist_access", "Portes à digicode",
	"Les digicodes de la banque, du casino, de la mairie et du dépôt, et les portes qu'ils ouvrent.", "lock")

local function registerAccess(def) MRP.Settings.Register("mrp_heist_access", def) end

MRP.Settings.PoseButton("mrp_heist_access",
	"Les digicodes se posent au mur dans l'éditeur de pose ({touche:@mrp_pose}, « Digicode ») avec un site et un nom. "
		.. "Une porte de la carte se lie à un digicode (« Porte à digicode ») : verrouillée, elle s'ouvre par "
		.. "le cracker, la carte d'un convoyeur en mission sur ce site, ou le staff, puis se referme seule.")

registerAccess({
	key = "open_time", type = "number", default = 10, min = 2, max = 600, decimals = 0, suffix = " s",
	label = "Durée d'ouverture",
	help = "Une porte ouverte par la carte du convoyeur, le staff ou le cracker hors braquage se referme "
		.. "et se reverrouille après ce délai. Pendant un braquage, ses portes restent ouvertes jusqu'à la remise en état.",
})

registerAccess({
	key = "vault_reach", type = "number", default = 300, min = 0, max = 2000, decimals = 0, suffix = " u",
	label = "Porte du coffre à la carte",
	help = "La porte du coffre de la banque n'est pas une porte de la carte : un digicode de la banque posé à moins "
		.. "de cette distance l'ouvre aussi quand la carte d'un convoyeur y est acceptée, le temps de la durée "
		.. "d'ouverture (jamais pendant un braquage, ni au cracker). 0 : seule la carte présentée à la porte l'ouvre.",
})

for _, site in ipairs({ { "casino", "du casino" }, { "mairie", "de la mairie" }, { "depot", "du dépôt" } }) do
	registerAccess({
		key = "group_" .. site[1], type = "choice", default = "", maxlen = 64,
		choices = function() return MRP.Settings.DoorGroupChoices(true) end,
		label = "Groupe des portes " .. site[2],
		help = "Groupe de portes DarkRP donné aux portes liées à un digicode de ce site (Aucun : on n'y touche pas). "
			.. "Les portes de la banque prennent le groupe réglé dans « Braquage de banque ».",
	})
end

for _, site in ipairs({ { "mairie", "de la mairie" }, { "depot", "du dépôt" } }) do
	registerAccess({
		key = "crack_" .. site[1], type = "bool", default = false,
		label = "Cracker accepté aux digicodes " .. site[2],
		help = "Coché, un métier de braqueur peut cracker ces digicodes : leurs portes s'ouvrent le temps de la "
			.. "durée d'ouverture, sans braquage. La banque et le casino se crackent toujours (braquage).",
	})
end

local function accessAction(action)
	net.Start("mrp_heist.Access")
	MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

registerAccess({
	key = "access_status", type = "action",
	label = "Digicodes posés",
	help = "Chaque site, ses digicodes et leur nombre de portes.",
	button = "Voir", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() accessAction("status") end or nil,
})

registerAccess({
	key = "access_open", type = "action",
	label = "Ouvrir le digicode visé",
	help = "Visez un digicode ou une porte liée : ses portes s'ouvrent pour la durée d'ouverture.",
	button = "Ouvrir", icon = "key", variant = "secondary",
	onClick = CLIENT and function() accessAction("open") end or nil,
})

registerAccess({
	key = "access_close", type = "action",
	label = "Refermer le digicode visé",
	help = "Ses portes se ferment et se verrouillent tout de suite, même ouvertes par un braquage.",
	button = "Refermer", icon = "lock", variant = "secondary",
	onClick = CLIENT and function() accessAction("close") end or nil,
})

