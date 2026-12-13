-- oink.industries
-- lua source: addons/mrp_rappel/lua/mrp_rappel/sh_settings.lua









local R = MRP_Rappel

R.ID = "mrp_rappel"
R.Privilege = "mrp_rappel_staff"

 
R.M = 52.49

MRP.RegisterPrivilege(R.Privilege, "admin", "Rappel du SWAT : retirer les cordes posées")

MRP.Settings.Addon(R.ID, "Rappel",
	"La corde de rappel du SWAT : posée du toit ou au grappin depuis le bas, pour monter, descendre et bondir le long d'une façade.", "arrowdown")

local function reg(def) MRP.Settings.Register(R.ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le rappel",
	help = "Décoché, plus personne ne pose ni n'utilise de corde, et celles en place sont retirées." })

reg({ key = "jobs", type = "jobs", default = "swat, commandantswat", maxlen = 240,
	label = "Métiers du rappel",
	help = "Ceux qui peuvent poser une corde, tirer le grappin et s'accrocher. Le kit se prête à l'armurerie." })

MRP.Settings.Section(R.ID, "corde", "La corde")

reg({ key = "rope_length", type = "number", default = 30, min = 5, max = 60, decimals = 0,
	label = "Longueur de la corde (m)",
	help = "Une corde posée du toit descend au plus de cette longueur. Plus courte que la façade, elle s'arrête dans le vide." })

reg({ key = "grapple_range", type = "number", default = 25, min = 5, max = 50, decimals = 0,
	label = "Portée du grappin (m)",
	help = "Distance maximale entre le tireur et le rebord qu'il vise depuis le bas." })

reg({ key = "max_ropes", type = "number", default = 6, min = 1, max = 20, decimals = 0,
	label = "Cordes en même temps",
	help = "Nombre de cordes posées en même temps sur tout le serveur." })

reg({ key = "max_riders", type = "number", default = 3, min = 1, max = 6, decimals = 0,
	label = "Opérateurs par corde",
	help = "Combien d'opérateurs peuvent être accrochés à la même corde, l'un au-dessus de l'autre." })

reg({ key = "idle_minutes", type = "number", default = 5, min = 1, max = 60, decimals = 0,
	label = "Retrait sans usage (min)",
	help = "Une corde sans personne dessus ni près de son ancrage pendant ce temps est retirée." })

reg({ key = "place_hold", type = "number", default = 2, min = 0.5, max = 5, decimals = 1,
	label = "Temps de pose (s)",
	help = "Secondes pendant lesquelles on maintient le clic pour fixer l'ancrage sur le rebord." })

MRP.Settings.Section(R.ID, "vitesses", "Les vitesses")

reg({ key = "speed_down", type = "number", default = 2, min = 0.5, max = 6, decimals = 1,
	label = "Descente (m/s)",
	help = "Vitesse de descente normale, touche reculer." })

reg({ key = "speed_fast", type = "number", default = 5, min = 1, max = 12, decimals = 1,
	label = "Descente rapide (m/s)",
	help = "Avec la touche de sprint en plus." })

reg({ key = "speed_up", type = "number", default = 1, min = 0.3, max = 4, decimals = 1,
	label = "Montée (m/s)",
	help = "Vitesse de montée, touche avancer." })

reg({ key = "speed_side", type = "number", default = 1.2, min = 0.3, max = 4, decimals = 1,
	label = "De côté (m/s)",
	help = "Vitesse sur la façade, touches gauche et droite." })

MRP.Settings.Section(R.ID, "staff", "Gestes du staff")

reg({ key = "remove_aimed", type = "action",
	label = "Retirer la corde visée",
	help = "Visez la corde ou son ancrage avant d'ouvrir ce menu. Les opérateurs accrochés sont lâchés.",
	button = "Retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		net.Start("mrp_rappel.Staff")
			net.WriteUInt(1, 2)
		net.SendToServer()
	end or nil })

reg({ key = "remove_all", type = "action",
	label = "Retirer toutes les cordes",
	help = "Toutes les cordes de la carte disparaissent, et les opérateurs accrochés sont lâchés.",
	button = "Tout retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer toutes les cordes ?",
			"Les opérateurs encore accrochés tombent.",
			function()
				net.Start("mrp_rappel.Staff")
					net.WriteUInt(2, 2)
				net.SendToServer()
			end,
			{ confirmLabel = "Tout retirer", variant = "danger" })
	end or nil })

 

local function get(key, fallback)
	local v = MRP.Settings.Get(R.ID, key)
	if v == nil then return fallback end
	return v
end

local function num(key, fallback, lo, hi)
	return math.Clamp(tonumber(get(key, fallback)) or fallback, lo, hi)
end

function R.Enabled()      return get("enabled", true) == true end
function R.RopeLength()   return num("rope_length", 30, 5, 60) * R.M end
function R.GrappleRange() return num("grapple_range", 25, 5, 50) * R.M end
function R.MaxRopes()     return math.floor(num("max_ropes", 6, 1, 20)) end
function R.MaxRiders()    return math.floor(num("max_riders", 3, 1, 6)) end
function R.IdleTime()     return num("idle_minutes", 5, 1, 60) * 60 end
function R.PlaceHold()    return num("place_hold", 2, 0.5, 5) end
function R.SpeedDown()    return num("speed_down", 2, 0.5, 6) * R.M end
function R.SpeedFast()    return num("speed_fast", 5, 1, 12) * R.M end
function R.SpeedUp()      return num("speed_up", 1, 0.3, 4) * R.M end
function R.SpeedSide()    return num("speed_side", 1.2, 0.3, 4) * R.M end

 
local jobCache = {}

function R.Jobs()
	local raw = tostring(get("jobs", "swat, commandantswat") or "")
	local set = jobCache[raw]
	if set then return set end

	set = {}
	for cmd in string.gmatch(string.lower(raw), "[^,%s]+") do set[cmd] = true end
	jobCache[raw] = set

	return set
end

