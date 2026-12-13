-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/mrp_deratiseur/sh_settings.lua








local B = MRP_Deratiseur
local ID = "mrp_deratiseur"

B.SettingsID = ID

MRP.Settings.Addon(ID, "Dératiseur", "Interventions, nuisibles, primes, pulvérisateur et pièges", "target")
MRP.RegisterPrivilege(B.Privilege, "superadmin", "Gérer le dératiseur (poser le bureau et les bâtiments)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

 
local function bornes(key, default, min, max)
	BORNES[key] = { default = default, min = min, max = max }
end

local function section(key, title, help)
	if MRP.Settings.Section then MRP.Settings.Section(ID, key, title, help) end
end

if MRP.Settings.PoseButton then
	MRP.Settings.PoseButton(ID,
		"Les bâtiments d'intervention se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Les interventions se prennent depuis le menu Mon métier.")
end

 
 
 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Dératiseur actif",
	help = "Coupé : plus aucune intervention n'est confiée ; celles en cours s'arrêtent sans prime.",
})

 
 
 

section("intervention", "Interventions")

num("pests_min",     6, 1, 30, "Nuisibles par intervention : au moins",
	"Un bâtiment posé peut fixer son propre nombre dans sa fiche, dans l'éditeur de pose ({touche:@mrp_pose}).")
num("pests_max",     10, 1, 40, "Nuisibles par intervention : au plus")
num("duo_mult",      1.6, 1, 3, "À deux : nuisibles et prime de base (×)",
	"Un deuxième dératiseur qui entre dans le bâtiment fait venir des bêtes en plus ; la prime de base est partagée.", 1)
num("time_limit",    240, 60, 900, "Temps pour finir sur place (s)",
	"Passé ce délai, le gérant ne paie que les bêtes éliminées, sans la prime de base.")
num("par_time",      110, 20, 600, "Temps de référence pour 3 étoiles (s)",
	"Fini avant : 3 étoiles et bonus plein. Jusqu'au double : 2 étoiles. Au-delà : 1 étoile.")
num("route_limit",   300, 60, 1200, "Temps pour se rendre sur place (s)",
	"Passé ce délai, l'intervention est annulée sans pénalité.")
num("min_distance",  1500, 0, 20000, "Distance minimale du bâtiment confié (unités)",
	"Le bureau évite d'envoyer sur le bâtiment d'à côté quand il en a un plus loin.")
num("cooldown",      8, 0, 300, "Attente entre deux interventions (s)")
num("max_pests_total", 60, 5, 300, "Nuisibles en jeu au plus, toutes interventions confondues")

 
 
 

section("primes", "Primes")

num("base_prime",    320, 0, 10000, "Prime de base par intervention ($)",
	"Versée quand le bâtiment est propre, partagée entre les dératiseurs présents.")
num("speed_bonus",   30, 0, 200, "Bonus de rapidité à 3 étoiles (%)", "Sur la prime de base. 2 étoiles : la moitié.")
num("combo_window",  4, 0.5, 20, "Combo : délai entre deux captures (s)", nil, 1)
num("combo_step",    8, 0, 100, "Combo : bonus par capture enchaînée (%)", "Sur la prime de la bête.")
num("combo_cap",     5, 1, 20, "Combo : enchaînement compté au plus")
num("xp_intervention", 25, 0, 1000, "XP par intervention terminée")
num("xp_pest",       3, 0, 200, "XP par nuisible")

 

 
 
 

section("nuisibles", "Nuisibles", "Chance d'apparition (poids relatif), résistance au jet, taille de chaque bête. Modèle automatique : le rat ou le cafard du contenu du serveur.")

num("flee_range",    320, 50, 1500, "Les bêtes détalent quand un dératiseur approche à (unités)")
num("trap_lure",     260, 0, 1500, "Un piège attire les bêtes à (unités)")
num("trap_lure_chance", 35, 0, 100, "Chance qu'une bête en balade aille vers un piège (%)")








local COLS = { prime = "prime", chance = "chance", hp = "hp", speed = "speed", scale = "scale" }








local DOSSIERS_MODELES = { "models/vermin/", "models/modernlyrp/metiers/deratiseur/" }
local modelesVus

function B.ModelesConnus()
	if modelesVus then return modelesVus end

	local out = { { value = "", label = "Automatique" } }

	local function scan(dir, depth)
		local files, dirs = file.Find(dir .. "*", "GAME")

		for _, f in ipairs(files or {}) do
			if string.EndsWith(string.lower(f), ".mdl") then
				out[#out + 1] = { value = dir .. f, label = string.StripExtension(f) .. " (" .. dir .. ")" }
			end
		end

		if depth < 3 then
			for _, d in ipairs(dirs or {}) do scan(dir .. d .. "/", depth + 1) end
		end
	end

	for _, d in ipairs(DOSSIERS_MODELES) do scan(d, 0) end

	modelesVus = out
	return out
end

for _, s in ipairs(B.Species) do
	bornes("prime_" .. s.id, s.prime, 0, 20000)
	bornes("chance_" .. s.id, s.chance, 0, 1000)
	bornes("hp_" .. s.id, s.hp, 0.1, 20)
	bornes("speed_" .. s.id, s.speed, 20, 800)
	bornes("scale_" .. s.id, s.scale, 0.05, 4)
end

local nuisiblesDepart = {}
for _, s in ipairs(B.Species) do
	nuisiblesDepart[#nuisiblesDepart + 1] = { key = s.id, prime = s.prime, chance = s.chance, hp = s.hp, speed = s.speed, scale = s.scale, modele = "" }
end

reg({
	key = "nuisibles", type = "rows", default = nuisiblesDepart, depart = true, maxrows = 16, maxkey = 32,
	label = "Nuisibles",
	help = "Prime ($ par bête), chance d'apparition (poids relatif ; 0 : n'apparaît plus), résistance (secondes de jet), "
		.. "vitesse de fuite (u/s), taille (×), modèle (choisi parmi ceux du métier ; Automatique : celui de l'espèce).",
	options = CLIENT and function()
		local out = {}
		for _, s in ipairs(B.Species) do out[#out + 1] = { value = s.id, label = s.nom } end
		return out
	end or nil,
	columns = {
		{ key = "prime", label = "Prime ($)", type = "number", min = 0, max = 20000, decimals = 0, default = 50 },
		{ key = "chance", label = "Chance", type = "number", min = 0, max = 1000, decimals = 0, default = 10 },
		{ key = "hp", label = "Résistance (s)", type = "number", min = 0.1, max = 20, decimals = 1, default = 1 },
		{ key = "speed", label = "Vitesse (u/s)", type = "number", min = 20, max = 800, decimals = 0, default = 200 },
		{ key = "scale", label = "Taille (×)", type = "number", min = 0.05, max = 4, decimals = 2, default = 1 },
		{ key = "modele", label = "Modèle", type = "choice", maxlen = 128, default = "", choices = B.ModelesConnus },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for _, s in ipairs(B.Species) do
			local row = { key = s.id, modele = "" }
			for cle, col in pairs(COLS) do
				local v = ancien(cle .. "_" .. s.id)
				if v ~= nil then vu = true end
				row[col] = tonumber(v) or s[cle]
			end
			local m = ancien("model_" .. s.id)
			if isstring(m) then row.modele = m vu = true end
			out[#out + 1] = row
		end
		return vu and out or nil
	end,
})

 
 
 

section("types", "Types d'intervention", "Chaque intervention tire un type au hasard, selon ces poids. Un poids à 0 retire le type.")

local typesDepart = {}
for _, k in ipairs(B.Kinds) do
	bornes("kind_" .. k.id, k.poids, 0, 1000)
	typesDepart[#typesDepart + 1] = { key = k.id, poids = k.poids }
end

reg({
	key = "types", type = "rows", default = typesDepart, depart = true, maxrows = 16, maxkey = 32,
	label = "Poids des types d'intervention",
	help = "Plus le poids est haut, plus le type sort souvent. 0 : le type ne sort plus.",
	options = CLIENT and function()
		local out = {}
		for _, k in ipairs(B.Kinds) do out[#out + 1] = { value = k.id, label = k.nom } end
		return out
	end or nil,
	columns = { { key = "poids", label = "Poids", type = "number", min = 0, max = 1000, decimals = 0, default = 15 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, k in ipairs(B.Kinds) do
			local v = ancien("kind_" .. k.id)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = k.id, poids = tonumber(v) or k.poids }
		end
		return vu and out or nil
	end,
})

num("insp_time",     180, 30, 900, "Inspection sanitaire : temps sur place (s)")
num("insp_roach",    85, 0, 100, "Inspection sanitaire : part de cafards (%)")
num("insp_mult",     1.5, 1, 5, "Inspection sanitaire : prime de base (×)", "Si tout est propre à temps.", 1)
num("nest_interval", 5, 1, 60, "Le nid : un cafard en sort toutes les (s)", nil, 1)
num("nest_alive",    6, 1, 30, "Le nid : cafards sortis encore en vie au plus")
num("nest_hp",       4, 0.5, 30, "Le nid : secondes de jet pour le noyer", "Multipliées par l'amélioration du pulvérisateur.", 1)
num("nest_prime",    150, 0, 5000, "Le nid : prime du nid noyé ($)")
num("tour_stops",    3, 2, 6, "La tournée : bâtiments à la suite")
num("tour_pests_min", 2, 1, 20, "La tournée : nuisibles par bâtiment, au moins")
num("tour_pests_max", 3, 1, 20, "La tournée : nuisibles par bâtiment, au plus")
num("tour_mult",     1.6, 1, 5, "La tournée : prime de base (×)", nil, 1)
num("tour_par",      420, 60, 3600, "La tournée : temps pour le bonus et les 3 étoiles (s)")
num("tour_bonus",    40, 0, 300, "La tournée : bonus si tout est fait dans ce temps (%)")

 
 
 

section("outils", "Pulvérisateur et pièges")

num("spray_range",   260, 50, 1000, "Pulvérisateur : portée (unités)", "Multipliée par l'amélioration du pulvérisateur.")
num("spray_cone",    22, 5, 60, "Pulvérisateur : demi-angle du jet (°)")
num("spray_rate",    1, 0.1, 10, "Pulvérisateur : doses par seconde de jet", "Multipliées par l'amélioration du pulvérisateur.", 1)
num("tank_drain",    18, 0, 100, "Réservoir : vidé par seconde de jet (sur 100)", nil, 1)
num("tank_refill",   14, 0, 100, "Réservoir : rempli par seconde au repos (sur 100)", nil, 1)
num("traps_max",     4, 1, 20, "Tapettes posées en même temps, par joueur", "Les tapettes sont illimitées : au-delà, la plus ancienne disparaît pour la nouvelle. Plus une par niveau de l'amélioration des pièges.")
num("trap_clear",    3, 0, 60, "Une tapette qui a pris un rat disparaît après (s)")
num("trap_radius",   26, 8, 120, "Piège : rayon de capture (unités)")

reg({ key = "model_trap", type = "choice", default = "", maxlen = 128, choices = B.ModelesConnus,
	label = "Modèle du piège", help = "Un modèle du contenu du métier. Automatique : la tapette du métier." })

 
 
 

 
local function ligne(liste, id, col)
	local r = R.Row(liste, id)
	return r and r[col]
end

function B.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local pref, id = string.match(key, "^(%a+)_(.+)$")
	local v

	if pref and COLS[pref] and B.SpeciesByID[id] then
		v = ligne("nuisibles", id, COLS[pref])
	elseif pref == "kind" and B.KindsByID[id] then
		v = ligne("types", id, "poids")
	end

	return MRP.Settings.Bound(v, b.default, b.min, b.max)
end

function B.Int(key) return math.floor(B.Num(key)) end

function B.Bool(key, default) return R.Bool(key, default) end

function B.Enabled() return B.Bool("enabled", true) end

function B.Text(key) return string.Trim(R.Text(key, "")) end

function B.SpeciesModel(id)
	local s = B.SpeciesByID[id]
	if not s then return B.RatModel end

	local custom = ligne("nuisibles", id, "modele")
	custom = isstring(custom) and string.Trim(custom) or ""
	if custom ~= "" and util.IsValidModel(custom) then return custom, true end

	return s.model, false
end

function B.TrapModel()
	local custom = B.Text("model_trap")
	if custom ~= "" and util.IsValidModel(custom) then return custom end
	return B.PickModel(B.Models.trap.final, B.Models.trap.placeholder)
end

