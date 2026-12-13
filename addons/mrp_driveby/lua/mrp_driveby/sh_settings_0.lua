-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/sh_settings.lua








MRP_DriveBy = MRP_DriveBy or {}

MRP.Settings.Addon("mrp_driveby", "Tir en véhicule",
	"Sortir par la fenêtre d'une voiture pour tirer, ou lâcher le guidon d'une moto pour une arme de poing.", "weapon")

local function reg(def) MRP.Settings.Register("mrp_driveby", def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Autoriser le tir en véhicule",
	help = "Décoché, personne ne sort son arme et ceux qui tiraient rentrent aussitôt." })

reg({ key = "car", type = "bool", default = true,
	label = "Passagers de voiture",
	help = "Le passager s'assoit sur la portière, buste dehors. Le conducteur ne tire jamais : il conduit." })

reg({ key = "bike", type = "bool", default = true,
	label = "Motos",
	help = "Pilote et passager tiennent une arme de poing d'une main, l'autre reste au guidon." })

reg({ key = "smoke", type = "bool", default = true,
	label = "Fumer à bord",
	help = "Cigarette et vapes (mrp_tabac) se prennent en main assis, à toutes les places, conducteur compris, avec la même touche. À moto, la main droite lâche le guidon." })

reg({ key = "bike_holdtypes", type = "text", default = "pistol, revolver", maxlen = 200,
	label = "Armes permises à moto",
	help = "Types de tenue TFA séparés par des virgules. Par défaut, les armes de poing seulement." })

reg({ key = "melee", type = "bool", default = false,
	label = "Armes blanches en voiture",
	help = "Décoché, seules les armes à feu permettent de sortir par la fenêtre." })

 
 
reg({ key = "allow", type = "classes", kind = "weapon", default = "mrp_gps_launcher, mrp_police_radar", maxlen = 400,
	label = "Autres armes autorisées",
	help = "Pour une arme qui n'est pas une TFA. À moto, elles s'ajoutent aux armes de poing." })

reg({ key = "deny", type = "classes", kind = "weapon", default = "", maxlen = 400,
	label = "Armes exclues",
	help = "Cette liste gagne toujours sur les autres." })

reg({ key = "duration", type = "number", default = 0.55, min = 0.25, max = 1.5, decimals = 2,
	label = "Durée pour sortir",
	help = "En secondes : le temps de se hisser sur la portière. L'arme n'est en main qu'à la fin. Rentrer prend la même durée." })

reg({ key = "cooldown", type = "number", default = 1, min = 0, max = 5, decimals = 1,
	label = "Délai entre deux sorties",
	help = "En secondes, depuis qu'on est rentré. Empêche d'entrer et sortir en boucle pour esquiver." })

reg({ key = "recoil", type = "number", default = 1.6, min = 1, max = 4, decimals = 1,
	label = "Recul en véhicule",
	help = "Multiplie le recul de l'arme quand on tire depuis un véhicule, davantage encore avec la vitesse. 1 : comme à pied." })

reg({ key = "spread", type = "number", default = 0.015, min = 0, max = 0.1, decimals = 3,
	label = "Dispersion en véhicule",
	help = "Dispersion ajoutée par le serveur à chaque balle tirée d'un véhicule (0,015 : environ un degré). Ne se contourne pas." })

reg({ key = "spread_speed", type = "number", default = 0.025, min = 0, max = 0.1, decimals = 3,
	label = "Dispersion due à la vitesse",
	help = "Ajoutée en plus par tranche de 1000 unités/s (environ 90 km/h) du véhicule." })

reg({ key = "eject", type = "number", default = 250, min = 100, max = 600, decimals = 0,
	label = "Choc qui éjecte le tireur",
	help = "Variation de vitesse du véhicule, en unités/s, au-delà de laquelle le passager penché à la fenêtre est projeté dehors. Assis sans ceinture, c'est 600 et au moins 40 km/h ; 250 : un bon accrochage suffit." })

 

local function get(key)
	return MRP.Settings.Get("mrp_driveby", key)
end

function MRP_DriveBy.Enabled() return get("enabled") ~= false end
function MRP_DriveBy.CarEnabled() return get("car") ~= false end
function MRP_DriveBy.BikeEnabled() return get("bike") ~= false end
function MRP_DriveBy.AllowMelee() return get("melee") == true end
function MRP_DriveBy.SmokeEnabled() return get("smoke") ~= false end

function MRP_DriveBy.RecoilMult()
	return math.Clamp(tonumber(get("recoil")) or 1.6, 1, 4)
end

function MRP_DriveBy.Spread()
	return math.Clamp(tonumber(get("spread")) or 0.015, 0, 0.1)
end

function MRP_DriveBy.SpreadSpeed()
	return math.Clamp(tonumber(get("spread_speed")) or 0.025, 0, 0.1)
end

function MRP_DriveBy.Duration()
	return math.Clamp(tonumber(get("duration")) or 0.55, 0.25, 1.5)
end

function MRP_DriveBy.EjectSpeed()
	return math.Clamp(tonumber(get("eject")) or 250, 100, 600)
end

function MRP_DriveBy.Cooldown()
	return math.Clamp(tonumber(get("cooldown")) or 1, 0, 5)
end





local lists = {}

local function list(key)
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

function MRP_DriveBy.AllowList() return list("allow") end
function MRP_DriveBy.DenyList() return list("deny") end
function MRP_DriveBy.BikeHoldTypes() return list("bike_holdtypes") end

