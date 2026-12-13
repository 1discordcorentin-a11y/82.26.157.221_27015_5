-- oink.industries
-- lua source: addons/mrp_pets/lua/mrp_pets/sh_settings.lua




local ID = "mrp_pets"

MRP.Settings.Addon(ID, "Animaux",
	"Le chat ou le chien des appartements : l'adoption et son prix.", "heart")

MRP.Settings.Defs[ID] = {}
MRP.Settings.Order[ID] = {}

local function reg(def) MRP.Settings.Register(ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Animaux des appartements",
	help = "Éteint, plus aucun animal n'apparaît ni ne s'adopte ; les animaux adoptés restent enregistrés." })

reg({ key = "price", type = "number", default = 1.25, min = 0, max = 100, decimals = 2,
	label = "Prix du chat",
	help = "En Gold. Nom, pelage et accessoires se changent ensuite gratuitement." })

reg({ key = "price_dog", type = "number", default = 1.25, min = 0, max = 100, decimals = 2,
	label = "Prix du chien",
	help = "En Gold. Un joueur n'a qu'un animal : passer du chat au chien (ou l'inverse) coûte le prix du nouveau." })

reg({ key = "meow_volume", type = "number", default = 60, min = 0, max = 90, decimals = 0,
	label = "Volume des animaux",
	help = "Niveau sonore (dB) des miaulements et aboiements. 0 : muets." })

MRP_Pets.Cfg = MRP_Pets.Cfg or {}
local Cfg = MRP_Pets.Cfg

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get(ID, key)
	if v == nil then return fallback end
	return v
end

local function num(key, fallback, min, max)
	local v = tonumber(setting(key, fallback))
	if not v or v ~= v then return fallback end
	return math.Clamp(v, min, max)
end

function Cfg.Enabled()    return setting("enabled", true) == true end
 
 
 
function Cfg.Price(species)
	local key = species == "dog" and "price_dog" or "price"
	local base = math.floor(num(key, 1.25, 0, 100) * 1000000 + 0.5)

	 
	if base > 0 and MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("pets", species, base) end

	return base
end
function Cfg.MeowVolume() return math.floor(num("meow_volume", 60, 0, 90)) end

