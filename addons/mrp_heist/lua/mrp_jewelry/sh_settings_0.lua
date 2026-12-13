-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_jewelry/sh_settings.lua


















MRP_Jewelry = MRP_Jewelry or {}

local J = MRP_Jewelry
local H = MRP_Heist

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_jewelry", key)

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

 
 
 

function J.Enabled()          return setting("enabled", true) == true end
function J.MinPolice()        return int("min_police", 1, 0, 16) end
function J.MinRobbers()       return int("min_robbers", 1, 1, J.MaxRobbers) end
function J.Cooldown()         return int("cooldown", 1800, 0, 14400) end
function J.MaxDuration()      return int("max_duration", 600, 120, 1800) end
function J.ResetDelay()       return int("reset_delay", 90, 20, 900) end
function J.WantedTime()       return int("wanted_time", 420, 60, 3600) end
function J.ZonePad()          return num("zone_pad", 160, 32, 1000) end

 
 
function J.OpenRange()
	local raw = setting("open_hours", "9h-20h")
	local from, to

	if MRP.Time and MRP.Time.ParseRange and isstring(raw) then from, to = MRP.Time.ParseRange(raw) end

	return from or 9, to or 20
end

 
 
function J.ShuttersFollowHours() return setting("shutters_hours", true) == true end

function J.IsOpen()
	if not (MRP.Time and MRP.Time.IsOpenNow) then return true end

	local from, to = J.OpenRange()

	return MRP.Time.IsOpenNow(from, to) == true
end

 
function J.ClerkGrace()       return num("clerk_grace", 4, 1, 30) end
function J.NeighborDelay()    return num("neighbor_delay", 45, 5, 300) end
 
 
function J.AlertDeadline()    return num("alert_deadline", 60, 0, 600) end
function J.CameraRange()      return num("camera_range", 900, 200, 3000) end
function J.CameraFov()        return num("camera_fov", 70, 20, 170) end
function J.CameraDetect()     return num("camera_detect", 1.4, 0.2, 10) end

 
 
function J.SafeOpenMode()
	local mode = setting("safe_open", "clerk")

	return (mode == "start" or mode == "never") and mode or "clerk"
end
 
function J.SafeCount()        return int("safe_count", 2, 0, J.MaxPerCase or 12) end
function J.LockRequired()     return setting("lock_required", true) == true end
function J.LockClasses()
	local raw = setting("lock_classes", "dsr_lockpick,lockpick")
	local out = {}

	if isstring(raw) then
		for _, part in ipairs(string.Explode(",", raw)) do
			local class = string.lower(string.Trim(part))
			if class ~= "" then out[#out + 1] = class end
		end
	end

	return out
end
function J.AlarmNeedsKit()    return setting("alarm_needs_kit", true) == true end
function J.JamLevel()         return num("jam_level", 0.5, 0.05, 1) end
function J.DyeChance()        return num("dye_chance", 0.25, 0, 1) end
function J.DyeLoss()          return num("dye_loss", 0.35, 0, 1) end
function J.DyeTime()          return int("dye_time", 300, 30, 1800) end
function J.HackRounds()       return int("hack_rounds", 2, 1, 6) end

 
function J.CaseCount(tier)
	if tier == "prestige" then return 1 end

	return int(tier == "fine" and "fine_count" or "case_count", tier == "fine" and 3 or 5, 1, J.MaxPerCase)
end

function J.PieceValue(tier)
	if tier == "prestige" then return int("prestige_value", 8000, 0, 2000000) end  
	if tier == "fine" then return int("fine_value", 1500, 0, 500000) end  

	return int("case_value", 500, 0, 500000)  
end

function J.GrabTime()         return num("grab_time", 1.2, 0.3, 10) end
 
function J.BagCapacity()      return int("bag_capacity", 8, 1, H.MaxBagWeight or 30) end

 
function J.MarketRef()        return int("market_ref", 25000, 10000, 5000000) end  
function J.MarketHalfLife()   return int("market_half_life", 3600, 300, 86400) end
function J.MarketFloor()      return num("market_floor", 0.45, 0.1, 1) end
function J.SeizeReward()      return int("seize_reward", 0, 0, 1000000) end  

 
function J.CutterPrice()      return recel("jewelry_cutter", 4000) end
function J.CrowbarPrice()     return recel("jewelry_crowbar", 900) end

 
function J.InsuranceShare()   return num("insurance_share", 0, 0, 1) end  
function J.ShieldBonus()      return int("shield_bonus", 1000, 0, 1000000) end  

 
 
 
 
function J.IsRobberJob(ply)
	if J.IsJeweler(ply) then return false end

	return H.IsRobberJob(ply)
end

 
function J.IsPolice(ply)
	return H.IsPolice(ply)
end

 
function J.IsJeweler(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local team = RPExtraTeams and RPExtraTeams[ply:Team()]

	return team ~= nil and team.mrpJeweler == true
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_jewelry", "Braquage de bijouterie",
	"Horaires, sécurité, vitrines et revente de la bijouterie.", "sparkle")

local function register(def) MRP.Settings.Register("mrp_jewelry", def) end

 
 
MRP.Settings.PoseButton("mrp_jewelry",
	"Vitrines, bijoutier ou bijoutière, boîtier d'alarme, caméras (au plafond) et bouton d'alarme se posent, "
		.. "se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Chaque point est enregistré pour cette carte. "
		.. "Une vitrine, le vendeur et le boîtier sont requis. Les rideaux métalliques de la carte et leur bouton "
		.. "se marquent aussi dans l'éditeur de pose (« Rideau de la bijouterie »). La porte de service a un digicode, "
		.. "posé dans l'onglet « Portes à digicode » (site Bijouterie) : il se cracke comme à la banque.")

register({
	key = "admin_status", type = "action",
	label = "État du braquage",
	help = "Boutique ouverte ou fermée, alarme, braquage en cours (temps restant, braqueurs, sacs), "
		.. "recharge, cours du receleur, et ce qui manque à la pose.",
	button = "Voir l'état", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() if MRP_Jewelry.AdminRequest then MRP_Jewelry.AdminRequest("status") end end or nil,
})

register({
	key = "admin_reset", type = "action",
	label = "Interrompre et remettre en état",
	help = "Pour débloquer un braquage coincé : il s'arrête, les vitrines sont regarnies, les caméras réparées, "
		.. "les portes refermées et la recharge effacée.",
	button = "Remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre la bijouterie à zéro ?",
			"Le braquage en cours s'arrête, la boutique est remise en état et la recharge effacée.",
			function() if MRP_Jewelry.AdminRequest then MRP_Jewelry.AdminRequest("reset") end end,
			{ confirmLabel = "Remettre à zéro", variant = "danger" })
	end or nil,
})

local function seconds(key, default, min, max, label, help, decimals)
	register({
		key = key, type = "number", default = default,
		min = min, max = max, decimals = decimals or 0, suffix = " s",
		label = label, help = help,
	})
end

local function money(key, default, max, label, help)
	register({
		key = key, type = "number", default = default, min = 0, max = max,
		decimals = 0, suffix = " $", label = label, help = help,
	})
end

 
register({
	key = "enabled", type = "bool", default = true,
	label = "Braquage possible",
	help = "Décoché, la bijouterie ne se braque plus. Un braquage en cours va à son terme.",
})

register({
	key = "open_hours", type = "text", default = "9h-20h", maxlen = 20,
	label = "Heures d'ouverture",
	help = "Heure du jeu. Ouverte : on braque à la brutale, le vendeur au comptoir. " ..
		"Fermée : l'alarme est armée, on entre par le digicode de service, au cracker.",
})

register({
	key = "shutters_hours", type = "bool", default = true,
	label = "Boutique aux heures d'ouverture",
	help = "Coché, à l'ouverture les rideaux métalliques marqués (éditeur de pose, « Rideau de la bijouterie ») "
		.. "montent et les portes à digicode de la bijouterie se déverrouillent ; à la fermeture, les rideaux "
		.. "descendent et ces portes se verrouillent (il faut alors cracker le digicode). Entre deux, le bouton "
		.. "des rideaux marche comme avant ; pendant un braquage, ils descendent dès que la police est prévenue.",
})

register({
	key = "admin_shutters_up", type = "action",
	label = "Remonter les rideaux",
	help = "Tout de suite, hors braquage. Les heures d'ouverture reprennent la main au prochain changement.",
	button = "Remonter", icon = "arrowup", variant = "secondary",
	onClick = CLIENT and function() if MRP_Jewelry.AdminRequest then MRP_Jewelry.AdminRequest("rideaux_up") end end or nil,
})

register({
	key = "admin_shutters_down", type = "action",
	label = "Baisser les rideaux",
	help = "Tout de suite, hors braquage. Les heures d'ouverture reprennent la main au prochain changement.",
	button = "Baisser", icon = "arrowdown", variant = "secondary",
	onClick = CLIENT and function() if MRP_Jewelry.AdminRequest then MRP_Jewelry.AdminRequest("rideaux_dn") end end or nil,
})

register({
	key = "min_police", type = "number", default = 1, min = 0, max = 16, decimals = 0,
	label = "Policiers en ligne au minimum",
})

register({
	key = "min_robbers", type = "number", default = 1, min = 1, max = J.MaxRobbers, decimals = 0,
	label = "Braqueurs au minimum",
	help = "Comptés dans la boutique au moment où le braquage commence.",
})

seconds("cooldown", 1800, 0, 14400, "Recharge après un braquage",
	"Compte à partir de la fin, réussie ou non. Survit à un redémarrage.")
seconds("max_duration", 600, 120, 1800, "Durée maximale d'un braquage",
	"Passé ce délai, les bijoux sont signalés et ne se revendent plus.")
seconds("reset_delay", 90, 20, 900, "Délai avant de remplacer les vitrines")
seconds("wanted_time", 420, 60, 3600, "Durée de l'avis de recherche")

register({
	key = "zone_pad", type = "number", default = 160, min = 32, max = 1000, decimals = 0,
	suffix = " u",
	label = "Marge de la boutique",
	help = "La boutique est la boîte qui englobe tous les points posés, élargie de cette marge.",
})

 
seconds("clerk_grace", 4, 1, 30, "Vendeur lâché des yeux",
	"Passé ce délai sans qu'un braqueur le tienne en joue, le bijoutier ou la bijoutière donne l'alarme silencieuse.", 1)
seconds("neighbor_delay", 45, 5, 300, "Appel des voisins",
	"Après un coup de feu ou une vitrine brisée, alarme coupée ou pas, le quartier appelle la police.")
seconds("alert_deadline", 60, 0, 600, "Alerte au plus tard",
	"Même en douceur (alarme piratée, caméras brouillées ou abattues, personne pour appeler), la police " ..
	"est prévenue ce délai après le début du braquage, si rien ne l'a prévenue avant. Les braqueurs " ..
	"connaissent ce délai. 0 = jamais : un braquage parfait reste inconnu jusqu'à la fin.")

register({
	key = "safe_open", type = "choice", default = "clerk",
	choices = {
		{ value = "clerk", label = "Quand le vendeur est tenu en joue" },
		{ value = "start", label = "Dès le début du braquage" },
		{ value = "never", label = "Jamais" },
	},
	label = "Ouverture du coffre-fort",
	help = "Le coffre-fort (posé dans l'éditeur) s'ouvre pendant le braquage et le reste jusqu'à la remise en état. "
		.. "Ouvert, ses pièces se prennent une à une dans le sac, comme dans une vitrine.",
})

register({
	key = "safe_count", type = "number", default = 2, min = 0, max = J.MaxPerCase or 12, decimals = 0,
	label = "Pièces du coffre-fort",
	help = "Pièces fines (colliers, boucles, solitaires) rangées dans le coffre-fort, à la valeur d'une pièce fine. "
		.. "0 : il s'ouvre vide, décor seul.",
})

register({
	key = "camera_range", type = "number", default = 900, min = 200, max = 3000, decimals = 0,
	suffix = " u",
	label = "Portée des caméras",
})

register({
	key = "camera_fov", type = "number", default = 70, min = 20, max = 170, decimals = 0,
	suffix = " °",
	label = "Champ des caméras",
})

seconds("camera_detect", 1.4, 0.2, 10, "Temps pour être repéré",
	"Boutique fermée, alarme armée : ce qu'il faut rester dans le champ d'une caméra pour la déclencher.", 1)

 
 
 

register({
	key = "alarm_needs_kit", type = "bool", default = true,
	label = "Boîtier de piratage exigé",
	help = "Le boîtier d'alarme se pirate avec le boîtier de la banque (vendu par le receleur). " ..
		"Il grille à la fin.",
})

register({
	key = "hack_rounds", type = "number", default = 2, min = 1, max = 6, decimals = 0,
	label = "Manches pour désarmer l'alarme",
})

register({
	key = "jam_level", type = "number", default = 0.5, min = 0.05, max = 1, decimals = 2,
	label = "Brouillage qui aveugle une caméra",
	help = "Intensité du brouilleur de drone (mrp_police_drone) au point de la caméra, de 0 à 1, " ..
		"à partir de laquelle elle ne voit plus rien. 0,5 : à peu près la moitié de son rayon.",
})

 
register({
	key = "dye_chance", type = "number", default = 0.25, min = 0, max = 1, decimals = 2,
	label = "Sacs piégés",
	help = "Chance qu'un sac de bijoux reçoive une cartouche d'encre. Elle éclate quand " ..
		"le porteur quitte la boutique : il est taché, la police est prévenue.",
})

register({
	key = "dye_loss", type = "number", default = 0.35, min = 0, max = 1, decimals = 2,
	label = "Valeur perdue à l'encre",
	help = "Fraction de la valeur du sac perdue quand la cartouche éclate.",
})

seconds("dye_time", 300, 30, 1800, "Durée de la tache d'encre")

 
register({
	key = "case_count", type = "number", default = 5, min = 1, max = J.MaxPerCase, decimals = 0,
	label = "Pièces par vitrine",
	help = "Montres, bagues, bracelets. Chacune pèse 1 dans un sac.",
})

money("case_value", 500, 500000, "Valeur d'une pièce courante")  

register({
	key = "fine_count", type = "number", default = 3, min = 1, max = J.MaxPerCase, decimals = 0,
	label = "Pièces par vitrine fine",
	help = "Colliers (poids 2), boucles d'oreilles, pierres.",
})

money("fine_value", 1500, 500000, "Valeur d'une pièce fine")  
money("prestige_value", 8000, 2000000, "Valeur du Cœur de Rockford",  
	"La pièce unique de la vitrine de prestige. Elle pèse 4 dans un sac.")

seconds("grab_time", 1.2, 0.3, 10, "Prendre une pièce", nil, 1)

register({
	key = "bag_capacity", type = "number", default = 8, min = 1, max = H.MaxBagWeight or 30, decimals = 0,
	label = "Pièces par sac",
	help = "Ce que tient un sac à la bijouterie : un bijou pèse 1, un collier 2, le Cœur de Rockford 4. "
		.. "La banque et le casino ont les leurs.",
})

 
register({
	key = "market_ref", type = "number", default = 25000, min = 10000, max = 5000000, decimals = 0,  
	suffix = " $",
	label = "Saturation du receleur",
	help = "Plus il a racheté de bijoux récemment, moins il paie : à ce montant revendu, " ..
		"il ne paie plus que la moitié.",
})

seconds("market_half_life", 3600, 300, 86400, "Le marché se remet de moitié en",
	"Le temps qu'il faut pour que ce qui a été revendu pèse deux fois moins sur les prix.")

register({
	key = "market_floor", type = "number", default = 0.45, min = 0.1, max = 1, decimals = 2,
	label = "Prix plancher",
	help = "Fraction de la valeur en dessous de laquelle le receleur ne descend jamais.",
})

money("seize_reward", 0, 1000000, "Prime de saisie",  
	"Versée au policier pour chaque sac de bijoux saisi. 0 par défaut : la saisie ne paie pas (ECONOMIE.md §4).")

 
 

 
register({
	key = "insurance_share", type = "number", default = 0, min = 0, max = 1, decimals = 2,  
	label = "Assurance du bijoutier",
	help = "Part de la valeur de chaque sac saisi par la police, versée au bijoutier en service.",
})

money("shield_bonus", 1000, 1000000, "Prime d'alerte du bijoutier",  
	"Versée au bijoutier qui a donné l'alerte d'un braquage finalement déjoué.")







if MRP_Heist and MRP_Heist.RegisterPlacer then
	MRP_Heist.RegisterPlacer("jewelry", {
		title = "Bijouterie",
		privilege = "mrp_jewelry_manage",
		tab = "mrp_jewelry",
		kinds = J.Kinds, order = J.KindOrder, models = J.Models, required = J.RequiredKinds,
		classes = { mrp_jewelry_case = true, mrp_jewelry_point = true, mrp_jewelry_clerk = true },

		count = function(kind) return #J.PointsOf(kind) end,
		points = function(kind) return J.PointsOf(kind) end,
		add = function(kind, pos, ang, cb) J.AddPoint(kind, pos, ang, cb) end,
		update = function(id, pos, ang, cb) J.UpdatePoint(id, pos, ang, cb) end,
		remove = function(id, cb) J.RemovePoint(id, cb) end,
		pointOfEntity = function(ent) return J.PointOfEntity(ent) end,
	})
end

