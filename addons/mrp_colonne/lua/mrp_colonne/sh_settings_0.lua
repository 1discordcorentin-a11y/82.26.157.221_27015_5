-- oink.industries
-- lua source: addons/mrp_colonne/lua/mrp_colonne/sh_settings.lua







local C = MRP_Colonne

C.ID = "mrp_colonne"

MRP.Settings.Addon(C.ID, "Colonne d'assaut",
	"La file indienne du SWAT derrière le porteur du bouclier : qui la rejoint, à quelle distance, quand elle se rompt.", "shield")

local function reg(def) MRP.Settings.Register(C.ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer la colonne d'assaut",
	help = "Décoché, plus personne ne peut rejoindre de colonne, et celles en cours se dispersent." })

reg({ key = "jobs", type = "jobs", default = "swat, commandantswat", maxlen = 240,
	label = "Métiers de la colonne",
	help = "Ceux qui peuvent mener la colonne (bouclier en main) et la rejoindre (arme à feu en main)." })

reg({ key = "max_followers", type = "number", default = 4, min = 1, max = 8, decimals = 0,
	label = "Suiveurs au maximum",
	help = "Nombre de joueurs qui peuvent se ranger derrière un même bouclier." })

reg({ key = "gap", type = "number", default = 28, min = 16, max = 48, decimals = 0,
	label = "Écart dans la file",
	help = "Distance entre deux joueurs de la file, en unités de jeu. Elle règle aussi la main sur l'épaule : trop grand, le bras ne l'atteint plus." })

reg({ key = "speed", type = "number", default = 100, min = 60, max = 160, decimals = 0,
	label = "Vitesse de la colonne",
	help = "Vitesse de marche maximale du meneur tant que la file le suit, en unités par seconde (marche normale : 160). Trop vite, les suiveurs décrochent et leur bras s'étire." })

reg({ key = "join_range", type = "number", default = 110, min = 48, max = 256, decimals = 0,
	label = "Portée pour rejoindre",
	help = "Distance maximale entre un agent et celui qu'il vise pour rejoindre la colonne." })

reg({ key = "break_distance", type = "number", default = 160, min = 64, max = 512, decimals = 0,
	label = "Distance de rupture",
	help = "Un suiveur resté plus loin que cela de celui qui le précède (coincé dans le décor) se détache tout seul." })

reg({ key = "go_hold", type = "number", default = 0.6, min = 0.2, max = 2, decimals = 1,
	label = "Durée de l'ordre « Go »",
	help = "Secondes pendant lesquelles le meneur maintient la touche d'usage pour lâcher toute la file. Un appui bref garde son rôle habituel (ouvrir une porte)." })

 

local function get(key, fallback)
	local v = MRP.Settings.Get(C.ID, key)
	if v == nil then return fallback end
	return v
end

local function num(key, fallback, lo, hi)
	return math.Clamp(tonumber(get(key, fallback)) or fallback, lo, hi)
end

function C.Enabled()       return get("enabled", true) == true end
function C.MaxFollowers()  return math.floor(num("max_followers", 4, 1, 8)) end
function C.Gap()           return num("gap", 28, 16, 48) end
function C.Speed()         return num("speed", 100, 60, 160) end
function C.JoinRange()     return num("join_range", 110, 48, 256) end
function C.BreakDistance() return num("break_distance", 160, 64, 512) end
function C.GoHold()        return num("go_hold", 0.6, 0.2, 2) end

 
local jobCache = {}

function C.Jobs()
	local raw = tostring(get("jobs", "swat, commandantswat") or "")
	local set = jobCache[raw]
	if set then return set end

	set = {}
	for cmd in string.gmatch(string.lower(raw), "[^,%s]+") do set[cmd] = true end
	jobCache[raw] = set

	return set
end

