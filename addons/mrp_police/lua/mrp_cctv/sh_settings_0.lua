-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/sh_settings.lua







local C = MRP_CCTV
local ID = "mrp_cctv"

MRP.Settings.Addon(ID, "Vidéosurveillance", "Caméras de plafond et moniteurs : quotas, prix, rendu", "camera")

local function reg(def) MRP.Settings.Register(ID, def) end

 
 
MRP.Settings.PoseButton(ID, "Les caméras des bâtiments publics (commissariat, mairie) se posent au plafond, " ..
	"se déplacent, changent de bâtiment ou de nom et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({
	key = "max_cameras", type = "number", default = 4, min = 1, max = 12,
	label = "Caméras par joueur",
})

reg({
	key = "max_monitors", type = "number", default = 2, min = 1, max = 6,
	label = "Moniteurs par joueur",
})

reg({
	key = "camera_price", type = "number", default = 1500, min = 0, max = 100000,
	label = "Prix d'une caméra ($)",
})

reg({
	key = "monitor_price", type = "number", default = 800, min = 0, max = 100000,
	label = "Prix d'un moniteur ($)",
})

reg({
	key = "health", type = "number", default = 100, min = 10, max = 1000,
	label = "Points de vie d'une caméra",
})

reg({
	key = "fps", type = "number", default = 12, min = 4, max = 30,
	label = "Images par seconde d'une caméra",
	help = "Chaque image est un rendu du monde de plus chez le joueur qui regarde.",
})

reg({
	key = "public_health", type = "number", default = 150, min = 10, max = 2000,
	label = "Points de vie d'une caméra de bâtiment",
	help = "Caméras permanentes du commissariat, de la mairie… posées par le staff.",
})

reg({
	key = "public_repair", type = "number", default = 10, min = 1, max = 120,
	label = "Remise en service d'une caméra de bâtiment (min)",
	help = "Détruite, elle se répare seule après ce délai.",
})

reg({
	key = "category", type = "text", default = "Vidéosurveillance", maxlen = 32,
	label = "Catégorie du F4",
})

 
 
 

local function get(key) return MRP.Settings.Get(ID, key) end

local function num(key, lo, hi, def)
	local v = tonumber(get(key))
	if not v or v ~= v then return def end
	return math.Clamp(v, lo, hi)
end

function C.MaxCameras() return math.floor(num("max_cameras", 1, 12, 4)) end
function C.MaxMonitors() return math.floor(num("max_monitors", 1, 6, 2)) end
function C.CameraPrice() return math.floor(num("camera_price", 0, 100000, 1500)) end
function C.MonitorPrice() return math.floor(num("monitor_price", 0, 100000, 800)) end
function C.Health() return math.floor(num("health", 10, 1000, 100)) end
function C.PublicHealth() return math.floor(num("public_health", 10, 2000, 150)) end
function C.PublicRepair() return num("public_repair", 1, 120, 10) * 60 end
function C.FPS() return num("fps", 4, 30, 12) end

function C.CategoryName()
	local name = get("category")
	if not isstring(name) or name == "" then return "Vidéosurveillance" end
	return MRP.CleanLine and MRP.CleanLine(name, 32) or name
end

