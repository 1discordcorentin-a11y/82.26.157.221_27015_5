-- oink.industries
-- lua source: addons/mrp_vendor/lua/mrp_vendor/sh_settings.lua






















MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}

local Vendor = MRP.Vendor
local CFG = Vendor.Config

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_vendor", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
 
 
local function fromDef(def, field, min, max)
	local rob = istable(def) and def.rob

	if not rob then return nil end

	local value = tonumber(rob[field])

	if not value or value ~= value then return nil end

	return math.Clamp(value, min, max)
end

local function robNum(def, field, key, fallback, min, max)
	return fromDef(def, field, min, max) or num(key, fallback, min, max)
end

 
 
 

function Vendor.RobEnabled()          return setting("rob_enabled", true) == true end
function Vendor.RobRadius()           return num("rob_radius", 220, 64, 1024) end
function Vendor.RobCooldown()         return num("rob_cooldown", 900, 0, 7200) end
function Vendor.RobGlobalCooldown()   return num("rob_global_cooldown", 300, 0, 7200) end
function Vendor.RobPlayerCooldown()   return num("rob_player_cooldown", 1200, 0, 7200) end
function Vendor.RobDisableTime()      return num("rob_disable_time", 300, 0, 3600) end
function Vendor.RobMinPolice()        return math.floor(num("rob_min_police", 1, 0, 64)) end
function Vendor.RobRequireWeapon()    return setting("rob_require_weapon", true) == true end
function Vendor.RobAnnounce()         return setting("rob_announce", false) == true end
function Vendor.RobWanted()           return setting("rob_wanted", true) == true end
function Vendor.RobWantedTime()       return num("rob_wanted_time", 300, 10, 3600) end
function Vendor.RobCancelOnLeave()    return setting("rob_cancel_on_leave", true) == true end

 
function Vendor.RobDuration(def)
	return robNum(def, "duration", "rob_duration", 60, 5, 900)
end

 
function Vendor.RobBags(def)
	return math.floor(robNum(def, "bags", "rob_bags", 5, 1, 20))
end

 
function Vendor.RobReward(def)
	local low = math.floor(robNum(def, "rewardMin", "rob_reward_min", 2500, 0, CFG.MaxReward))
	local high = math.floor(robNum(def, "rewardMax", "rob_reward_max", 7500, 0, CFG.MaxReward))

	if high < low then low, high = high, low end

	return low, high
end


 
 
 
function Vendor.RobJobAllowed(ply)
	if not IsValid(ply) then return false end
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end

	return not (ply.isCP and ply:isCP())
end

 
 
 
 
 
 

 
function Vendor.Money(amount)
	return MRP.Money(math.floor(tonumber(amount) or 0))
end

 
function Vendor.Duration(seconds)
	return MRP.FormatDuration(math.max(0, math.floor(tonumber(seconds) or 0)))
end

 
 
 















 
function Vendor.HoursEnabled()
	return setting("open_hours_enabled", true) == true
end

 
 
 
 
 
 
 
function Vendor.DefaultHours()
	if not Vendor.HoursEnabled() then return nil, nil end
	if not MRP.Time or not isfunction(MRP.Time.ParseRange) then return nil, nil end

	local raw = setting("open_hours", "")

	if not isstring(raw) then return nil, nil end

	local from, to = MRP.Time.ParseRange(raw)

	return from, to
end

 
function Vendor.DefaultHoursLabel()
	if not MRP.Time then return nil end

	return MRP.Time.RangeLabel(Vendor.DefaultHours())
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_vendor", "Vendeurs",
	"Ce que tous les PNJ vendeurs partagent, et ce qu'on risque à braquer leur caisse.",
	"home")

local function register(def) MRP.Settings.Register("mrp_vendor", def) end

 
register({
	key = "open_hours_enabled", type = "bool", default = true,
	label = "Appliquer les horaires",
	help = "Décoché, plus aucun vendeur ne ferme à l'heure, y compris ceux " ..
		"qui ont les leurs. Les plages restent écrites : de quoi couvrir une " ..
		"soirée événement sans avoir à les retaper.",
})

register({
	key = "open_hours", type = "text", default = "", maxlen = 32,
	label = "Horaires par défaut",
	help = "Ce que suit un vendeur sans horaires à lui. Par exemple " ..
		"08:00-22:00, ou 24/24. Vide : ouvert en permanence. L'heure est " ..
		"celle du jeu, pas celle du serveur.",
})

register({
	key = "hours_edit", type = "action",
	label = "Horaires des vendeurs",
	help = "La liste de tous les vendeurs posés sur cette map, avec leurs " ..
		"horaires. Même fenêtre que la commande mrp_vendor_hours_editor.",
	button = "Ouvrir la liste", icon = "clock", variant = "primary",
	onClick = CLIENT and function() MRP.Vendor.OpenHoursEditor() end or nil,
})

 
register({
	key = "rob_enabled", type = "bool", default = true,
	label = "Braquages autorisés",
	help = "Décoché, aucun vendeur ne se braque, quel que soit son type.",
})

register({
	key = "rob_duration", type = "number", default = 60,
	min = 5, max = 900, decimals = 0, suffix = " s",
	label = "Durée d'un braquage",
	help = "Le temps pendant lequel le braqueur doit rester sur place. Une "
		.. "boutique peut imposer la sienne.",
})

register({
	key = "rob_reward_min", type = "number", default = 2500,
	min = 0, max = CFG.MaxReward, decimals = 0, suffix = " $",
	label = "Gain minimum",
})

register({
	key = "rob_reward_max", type = "number", default = 7500,
	min = 0, max = CFG.MaxReward, decimals = 0, suffix = " $",
	label = "Gain maximum",
	help = "Le gain est tiré entre les deux, puis réparti en liasses au sol.",
})

register({
	key = "rob_bags", type = "number", default = 5,
	min = 1, max = 20, decimals = 0,
	label = "Nombre de liasses",
	help = "Le gain est découpé en autant de sacs qui tombent autour du PNJ. "
		.. "Personne n'est crédité : il faut les ramasser, et la police a le "
		.. "temps d'arriver.",
})

register({
	key = "rob_radius", type = "number", default = 220,
	min = 64, max = 1024, decimals = 0, suffix = " u",
	label = "Rayon du braquage",
	help = "Sortir de ce rayon interrompt le braquage, si l'option ci-dessous "
		.. "est active.",
})

register({
	key = "rob_cancel_on_leave", type = "bool", default = true,
	label = "Interrompre si le braqueur s'éloigne",
	help = "Décoché, seule la mort du braqueur arrête le compte à rebours.",
})

register({
	key = "rob_require_weapon", type = "bool", default = true,
	label = "Arme en main obligatoire",
	help = "Les mains, le physgun et le tool gun ne comptent pas.",
})

register({
	key = "rob_min_police", type = "number", default = 1,
	min = 0, max = 64, decimals = 0,
	label = "Policiers en service requis",
	help = "0 : braquable même sans police connectée.",
})

register({
	key = "rob_cooldown", type = "number", default = 900,
	min = 0, max = 7200, decimals = 0, suffix = " s",
	label = "Délai avant de rebraquer ce PNJ",
})

register({
	key = "rob_global_cooldown", type = "number", default = 300,
	min = 0, max = 7200, decimals = 0, suffix = " s",
	label = "Délai entre deux braquages sur la map",
	help = "Empêche d'enchaîner tous les commerces de la carte à la suite.",
})

register({
	key = "rob_player_cooldown", type = "number", default = 1200,
	min = 0, max = 7200, decimals = 0, suffix = " s",
	label = "Délai avant qu'un joueur rebraque",
})

register({
	key = "rob_disable_time", type = "number", default = 300,
	min = 0, max = 3600, decimals = 0, suffix = " s",
	label = "Fermeture après un braquage",
	help = "Le PNJ ne vend plus rien pendant ce temps-là.",
})

register({
	key = "rob_announce", type = "bool", default = false,
	label = "Annoncer le braquage à tout le monde",
	help = "Éteint (par défaut depuis le 23/11/2026, comme l'épicerie) : seuls la police et le braqueur sont prévenus, "
		.. "au début comme à la fin, avis de recherche compris. Allumé, toute la ville l'apprend.",
})

register({
	key = "rob_wanted", type = "bool", default = true,
	label = "Rendre le braqueur recherché",
})

register({
	key = "rob_wanted_time", type = "number", default = 300,
	min = 10, max = 3600, decimals = 0, suffix = " s",
	label = "Durée de l'avis de recherche",
})

