-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/sh_settings.lua












MRP_Lean = MRP_Lean or {}
MRP_Prone = MRP_Prone or {}

MRP.Settings.Addon("mrp_lean", "Postures",
	"Se pencher derrière un angle, arme en main, et s'allonger au sol.", "eye")

local function reg(def) MRP.Settings.Register("mrp_lean", def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Autoriser à se pencher",
	help = "Décoché, plus personne ne se penche et ceux qui le sont se redressent." })

reg({ key = "amount", type = "number", default = 16, min = 6, max = 20, decimals = 0,
	label = "Amplitude",
	help = "Décalage de la tête sur le côté, en unités de jeu. 16 laisse dépasser la tête et une épaule d'un angle de mur." })

reg({ key = "speed", type = "number", default = 0.7, min = 0.3, max = 1, decimals = 2,
	label = "Vitesse de déplacement penché",
	help = "Part de la vitesse normale. 1 ne ralentit pas ; en dessous, on ne court pas en se penchant." })

reg({ key = "cooldown", type = "number", default = 0.8, min = 0, max = 3, decimals = 1,
	label = "Délai entre deux penchements",
	help = "En secondes, depuis qu'on s'est redressé ou penché de l'autre côté. Empêche le va-et-vient pour esquiver. Se redresser reste immédiat." })

reg({ key = "crouch", type = "bool", default = true,
	label = "Se pencher accroupi",
	help = "Décoché, s'accroupir redresse le joueur." })

reg({ key = "melee", type = "bool", default = false,
	label = "Avec une arme blanche",
	help = "Couteaux, battes, épées TFA. Décoché, seules les armes à feu et les projectiles le permettent." })

reg({ key = "allow", type = "classes", kind = "weapon", default = "", maxlen = 400,
	label = "Autres armes autorisées",
	help = "Pour une arme qui n'est pas une TFA. Exemple : weapon_pistol, stungun." })

reg({ key = "deny", type = "classes", kind = "weapon", default = "", maxlen = 400,
	label = "Armes exclues",
	help = "Cette liste gagne toujours sur les autres." })

 

reg({ key = "prone_enabled", type = "bool", default = true,
	label = "Autoriser à s'allonger",
	help = "Décoché, plus personne ne s'allonge et ceux qui le sont se retrouvent debout." })

reg({ key = "prone_speed", type = "number", default = 50, min = 20, max = 120, decimals = 0,
	label = "Vitesse en rampant",
	help = "En unités par seconde. La marche est à 160 environ ; 50 laisse ramper sans en faire un moyen de fuir." })

reg({ key = "prone_cooldown", type = "number", default = 1, min = 0, max = 5, decimals = 1,
	label = "Délai entre deux changements de posture",
	help = "En secondes, une fois le geste terminé. Empêche de se jeter à terre et de se relever en boucle pendant un échange de tirs." })

reg({ key = "prone_fire_stops", type = "bool", default = true,
	label = "Tirer immobilise à terre",
	help = "Il n'existe pas d'animation de tir en rampant : décoché, un joueur qui tire en avançant semble, pour les autres, ramper sans tirer." })

reg({ key = "prone_fall", type = "number", default = 1.75, min = 1, max = 3, decimals = 2,
	label = "Dégâts de chute à terre",
	help = "Multiplicateur des dégâts de chute pris allongé. 1 ne change rien." })

 

local function get(key)
	return MRP.Settings.Get("mrp_lean", key)
end

function MRP_Lean.Enabled()
	return get("enabled") ~= false
end

function MRP_Lean.Amount()
	return math.Clamp(tonumber(get("amount")) or 16, 6, 20)
end

function MRP_Lean.SpeedFactor()
	return math.Clamp(tonumber(get("speed")) or 0.7, 0.3, 1)
end

function MRP_Lean.Cooldown()
	return math.Clamp(tonumber(get("cooldown")) or 0.8, 0, 3)
end

function MRP_Lean.AllowCrouch()
	return get("crouch") ~= false
end

function MRP_Lean.AllowMelee()
	return get("melee") == true
end

function MRP_Prone.Enabled()
	return get("prone_enabled") ~= false
end

function MRP_Prone.Speed()
	return math.Clamp(tonumber(get("prone_speed")) or 50, 20, 120)
end

function MRP_Prone.Cooldown()
	return math.Clamp(tonumber(get("prone_cooldown")) or 1, 0, 5)
end

function MRP_Prone.FireStops()
	return get("prone_fire_stops") ~= false
end

function MRP_Prone.FallScale()
	return math.Clamp(tonumber(get("prone_fall")) or 1.75, 1, 3)
end





local lists = {}

local function classList(key)
	local raw = tostring(get(key) or "")
	local cached = lists[key]

	if cached and cached.raw == raw then return cached.set end

	local set = {}

	for part in string.gmatch(raw, "[^,%s]+") do
		set[string.lower(part)] = true
	end

	lists[key] = { raw = raw, set = set }

	return set
end

function MRP_Lean.AllowList() return classList("allow") end
function MRP_Lean.DenyList()  return classList("deny") end

