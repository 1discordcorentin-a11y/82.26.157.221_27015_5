-- oink.industries
-- lua source: addons/mrp_cycle/lua/mrp_cycle/sh_settings.lua

















MRP_Cycle = MRP_Cycle or {}

local C = MRP_Cycle
local ID = "mrp_cycle"

C.Priv = "mrp_cycle_admin"
C.NetAdmin = "mrp_cycle.Admin"
C.NetStatus = "mrp_cycle.Status"
C.NetRelight = "mrp_cycle.Relight"

MRP.RegisterPrivilege(C.Priv, "superadmin", "Piloter l'heure du jeu (mrp_cycle)")
MRP.Net.Register(C.NetAdmin)
MRP.Net.Register(C.NetStatus)
MRP.Net.Register(C.NetRelight)

 
 
 

 
C.StartTime = 6

local DEFAULTS = {
	day_length = 40,        
	sunrise = "06:30",
	sunset = "20:30",
	night_light = 0,        
	night_dark = 0.5,
	night_fog = 3500,
	relight_every = 20,
}

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

function C.DayLength()     return num("day_length", DEFAULTS.day_length, 1, 10080) end
function C.RealClock()     return setting("realtime", false) == true end
function C.Paused()        return setting("paused", false) == true end
function C.Persist()       return setting("persist", false) == true end
function C.NightLight()    return num("night_light", DEFAULTS.night_light, 0, 1) end
function C.NightDark()     return num("night_dark", DEFAULTS.night_dark, 0, 1) end
function C.NightFog()      return num("night_fog", DEFAULTS.night_fog, 0, 20000) end
function C.MoonOn()        return setting("moon", true) == true end
function C.SunMoves()      return setting("sun_moves", false) == true end
function C.RelightEvery()  return num("relight_every", DEFAULTS.relight_every, 0, 300) end

 
 
function C.Sunrise() return C.ParseTime(setting("sunrise", DEFAULTS.sunrise), 6.5) end
function C.Sunset()  return C.ParseTime(setting("sunset", DEFAULTS.sunset), 20.5) end

 
 
 
function C.TargetSpeed()
	if C.Paused() then return 0 end
	if C.RealClock() then return 1 / 3600 end

	return 24 / (C.DayLength() * 60)
end





C.Shortcuts = {
	{ id = "dawn",     label = "Aube (lever du soleil)",       icon = "sun",   hours = function() return C.Sunrise() end },
	{ id = "noon",     label = "Midi",                         icon = "sun",   hours = function() return 12 end },
	{ id = "dusk",     label = "Crépuscule (coucher du soleil)", icon = "moon", hours = function() return C.Sunset() end },
	{ id = "midnight", label = "Minuit",                       icon = "moon",  hours = function() return 0 end },
}

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon(ID, "Heure, cycle jour / nuit et météo",
	"L'heure du jeu, sa vitesse, le lever et le coucher du soleil, et la neige. "
	.. "Le HUD, le téléphone, les commerces et les écrans en jeu suivent cette heure.", "clock")

local function reg(def) MRP.Settings.Register(ID, def) end

local function send(op, value)
	net.Start(C.NetAdmin)
	net.WriteString(op)
	net.WriteString(value or "")
	net.SendToServer()
end

 
MRP.Settings.Section(ID, "heure", "Heure du jeu")

reg({ key = "set_time", type = "action",
	label = "Poser l'heure",
	help = "Saute directement à l'heure voulue : le ciel, la lumière et les lampadaires se recalent aussitôt.",
	button = "Choisir l'heure", icon = "clock", variant = "primary",
	onClick = CLIENT and function()
		MRP.Prompt("Poser l'heure", "Heure du jeu, par exemple 21:30 ou 7h", function(value)
			send("set", value)
		end, { placeholder = "21:30", default = MRP.Time and MRP.Time.Clock and MRP.Time.Clock() or nil })
	end or nil })

reg({ key = "jump", type = "action",
	label = "Aller à un moment",
	help = "Aube et crépuscule suivent le lever et le coucher réglés plus bas.",
	button = "Choisir", icon = "sun", variant = "secondary",
	onClick = CLIENT and function()
		local choices = {}

		for _, s in ipairs(C.Shortcuts) do
			choices[#choices + 1] = { label = ("%s - %s"):format(s.label, C.FormatTime(s.hours())), data = s.id, icon = s.icon }
		end

		MRP.Choose("Aller à un moment", choices, function(_, _, id) send("jump", id) end)
	end or nil })

reg({ key = "status", type = "action",
	label = "État du cycle",
	help = "L'heure, la vitesse réelle, et ce que la map permet (ciel, soleil, lampadaires).",
	button = "Afficher", icon = "info", variant = "secondary",
	onClick = CLIENT and function() send("status") end or nil })

reg({ key = "paused", type = "bool", default = false,
	label = "Temps figé",
	help = "L'heure s'arrête là où elle est, jusqu'à ce qu'on décoche." })

 
MRP.Settings.Section(ID, "vitesse", "Vitesse et soleil")

reg({ key = "day_length", type = "number", default = DEFAULTS.day_length,
	min = 1, max = 10080, decimals = 0, suffix = " min",
	label = "Durée d'une journée",
	help = "Minutes réelles pour 24 h de jeu. 40 min : une heure de jeu passe en 1 min 40." })

reg({ key = "realtime", type = "bool", default = false,
	label = "Suivre l'heure réelle du serveur",
	help = "L'heure du jeu devient celle du serveur ; la durée d'une journée est alors ignorée." })

reg({ key = "sunrise", type = "text", default = DEFAULTS.sunrise, maxlen = 8,
	label = "Lever du soleil",
	help = "Au format HH:MM. Le ciel commence à pâlir 30 min avant." })

reg({ key = "sunset", type = "text", default = DEFAULTS.sunset, maxlen = 8,
	label = "Coucher du soleil",
	help = "Au format HH:MM. La nuit est noire 30 min après ; les lampadaires suivent." })

reg({ key = "persist", type = "bool", default = false,
	label = "Reprendre l'heure après un redémarrage",
	help = "Sinon le serveur repart à 6 h du matin." })

 
MRP.Settings.Section(ID, "rendu", "Rendu de la nuit")

reg({ key = "night_light", type = "number", default = DEFAULTS.night_light,
	min = 0, max = 1, decimals = 2,
	label = "Lumière du soleil la nuit",
	help = "0 : noir complet dehors. 1 : comme le jour. Les intérieurs ne bougent pas." })

reg({ key = "night_dark", type = "number", default = DEFAULTS.night_dark,
	min = 0, max = 1, decimals = 2,
	label = "Obscurité côté joueur",
	help = "Assombrit et désature l'image de chaque joueur la nuit, progressivement au crépuscule. "
		.. "Les zones éclairées (lampadaires, intérieurs) restent lisibles. 0 : coupé." })

reg({ key = "night_fog", type = "number", default = DEFAULTS.night_fog,
	min = 0, max = 20000, decimals = 0, suffix = " u",
	label = "Brouillard de nuit : distance de visibilité",
	help = "Au-delà, la nuit avale tout (1 u ≈ 2 cm : 3 500 u ≈ 70 m). Le brouillard de la map revient au jour. "
		.. "0 : brouillard de la map toute la nuit." })

reg({ key = "moon", type = "bool", default = true,
	label = "Lune",
	help = "Un halo bleuté dans le ciel la nuit." })

reg({ key = "sun_moves", type = "bool", default = false,
	label = "Le soleil traverse le ciel",
	help = "Les ombres des murs restent celles de la map : à garder décoché sauf essai." })

reg({ key = "relight_every", type = "number", default = DEFAULTS.relight_every,
	min = 0, max = 300, decimals = 0, suffix = " s",
	label = "Rééclairage des objets, au plus toutes les",
	help = "Recalculer la lumière des objets du décor provoque un petit à-coup chez le joueur : "
		.. "pendant l'aube et le crépuscule, on l'espace d'autant. 0 : à chaque palier." })

