-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/sh_settings.lua








local B = MRP_Tresors
local ID = "mrp_tresors"

B.SettingsID = ID

MRP.Settings.Addon(ID, "Chercheur de trésors", "Détecteur, fouille, antiquaire, carnet et améliorations", "search")
MRP.RegisterPrivilege(B.Privilege, "superadmin", "Gérer le chercheur de trésors (sites de fouille, antiquaire)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals, hidden)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help,
		hidden = hidden or nil })
end

 
 
 
local HIDE_DUP = MRP.Metiers ~= nil

local function section(key, label, help)
	if MRP.Settings.Section then MRP.Settings.Section(ID, key, label, help) end
end

if MRP.Settings.PoseButton then
	MRP.Settings.PoseButton(ID,
		"Les sites de fouille (centre et rayon) et l'antiquaire se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")
end

reg({
	key = "enabled", type = "bool", default = true,
	label = "Chercheur de trésors actif",
	help = "Coupé : le détecteur reste muet, plus rien ne s'enterre, l'antiquaire n'achète plus.",
})

 
section("detect", "Détecteur")

num("detect_range",  260, 100, 2000, "Portée du détecteur sans amélioration (unités)",
	"260 unités, environ 5 m. L'amélioration du détecteur la multiplie.")
num("detect_tick",   0.25, 0.1, 1, "Fréquence de lecture du signal (s)",
	"Le serveur recalcule le signal de chaque détecteur qui balaie à ce rythme.", 2)
num("detect_depth",  1, 1, 3, "Profondeur entendue sans amélioration (1 à 3)",
	"Chaque niveau du détecteur entend une profondeur de plus, jusqu'à 3.")
num("detect_here",   80, 30, 300, "« Ça sonne en continu » sous (unités)",
	"Distance à laquelle le détecteur dit de creuser.")

 
section("sites", "Sites de fouille")

num("site_radius",   900, 200, 4000, "Rayon d'un site posé sans rayon (unités)")
 
 
num("caches_per_site", 2, 1, 20, "Trouvailles enterrées par site, au plus")
num("cache_respawn", 150, 5, 600, "Une nouvelle trouvaille s'enterre après (s)")
num("cache_spacing", 300, 40, 1000, "Écart minimal entre deux trouvailles (unités)")
num("cache_reburial", 180, 0, 3600, "Une trouvaille pas sortie se réenterre ailleurs après (s)",
	"Dans son site, à une nouvelle profondeur : un débutant n'attend pas qu'un autre sorte les trouvailles profondes "
	.. "qu'il n'entend pas. Jamais pendant qu'on la creuse ou qu'un détecteur sonne dessus (30 s de répit). 0 : jamais.")
num("depth2_share",  30, 0, 100, "Part des trouvailles à mi-profondeur (%)")
num("depth3_share",  12, 0, 100, "Part des trouvailles en profondeur (%)")
num("deep_bonus",    60, 0, 400, "Bonus de rareté par profondeur (%)",
	"Plus c'est profond, plus les trouvailles peu communes à très rares sortent souvent.")

 
section("dig", "Fouille")

num("dig_radius",    70, 20, 300, "Une pelletée touche une trouvaille à moins de (unités)")
num("dig_strikes",   3, 1, 20, "Pelletées par niveau de profondeur, sans amélioration")
num("dig_heavy",     1.5, 1, 4, "Pelletée lourde : multiplicateur", nil, 1)
num("bag_max",       10, 1, 50, "Trouvailles dans le sac, au plus",
	"Sac plein : il faut passer chez l'antiquaire avant de creuser encore.")
num("state_min",     35, 0, 100, "État d'une trouvaille : au plus bas (%)")
num("state_max",     100, 0, 100, "État d'une trouvaille : au mieux (%)")
num("state_floor",   50, 0, 100, "Prix d'une trouvaille en ruine (% du prix plein)",
	"Une trouvaille à 0 % d'état vaut ce pourcentage de son prix ; à 100 %, son prix plein.")
num("xp_find",       6, 0, 500, "XP par trouvaille sortie de terre")

 
section("finds", "Trouvailles : prix et fréquence",
	"Le prix est celui d'une trouvaille en parfait état. La fréquence est un poids de tirage : seul le rapport entre les poids compte.")

local PRICES = { capsule = 120, cle = 180, boucle = 380, montre = 750, bague = 1600, piece = 9000 }
local WEIGHTS = { capsule = 40, cle = 30, boucle = 16, montre = 9, bague = 4, piece = 0.6 }

 
 
 
 
local frequences = {}
for _, f in ipairs(B.Finds) do
	num("price_" .. f.id, PRICES[f.id] or 100, 0, 100000, f.nom .. " : prix ($)", nil, nil, HIDE_DUP)
	BORNES["weight_" .. f.id] = { default = WEIGHTS[f.id] or 1, min = 0, max = 100 }
	frequences[#frequences + 1] = { key = f.id, poids = WEIGHTS[f.id] or 1 }
end

reg({
	key = "frequences", type = "rows", default = frequences, depart = true, maxrows = 32, maxkey = 32,
	label = "Fréquence des trouvailles",
	help = "Un poids de tirage par trouvaille : seul le rapport entre les poids compte. 0 : elle ne sort plus.",
	options = CLIENT and function()
		local out = {}
		for _, f in ipairs(B.Finds) do out[#out + 1] = { value = f.id, label = f.nom } end
		return out
	end or nil,
	columns = { { key = "poids", label = "Fréquence", type = "number", min = 0, max = 100, decimals = 1, default = 1 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(frequences) do
			local v = ancien("weight_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, poids = tonumber(v) or r.poids }
		end
		return vu and out or nil
	end,
})

 
section("dealer", "Antiquaire")

num("sell_range",    160, 60, 500, "Distance de vente à l'antiquaire (unités)")
num("xp_sale",       2, 0, 500, "XP par trouvaille vendue")

 
section("upgrades", "Améliorations",
	"Achetées en $ chez l'antiquaire, par personnage. Le détecteur multiplie sa portée et entend une profondeur de plus par niveau ; la pelle multiplie l'avancée de chaque pelletée.")

local UP = {
	detecteur = { { 4000, 1.25 }, { 12000, 1.5 }, { 30000, 1.8 } },
	pelle     = { { 2500, 1.3 },  { 7000, 1.7 },  { 16000, 2.2 } },
}
B.UpgradeDefaults = UP

for _, up in ipairs({ "detecteur", "pelle" }) do
	local nom = up == "detecteur" and "Détecteur" or "Pelle"
	for lvl, d in ipairs(UP[up]) do
		num(("up_%s_%d_prix"):format(up, lvl), d[1], 0, 1000000, ("%s niveau %d : prix ($)"):format(nom, lvl), nil, nil, HIDE_DUP)
		num(("up_%s_%d_val"):format(up, lvl), d[2], 1, 5, ("%s niveau %d : multiplicateur"):format(nom, lvl), nil, 2, HIDE_DUP)
	end
end

 
 
 

function B.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local id = string.match(key, "^weight_(.+)$")
	local r = id and B.FindsById and B.FindsById[id] and R.Row("frequences", id)

	return MRP.Settings.Bound(r and r.poids, b.default, b.min, b.max)
end

function B.Int(key) return math.floor(B.Num(key)) end

function B.Enabled()
	local v = MRP.Settings.Get(ID, "enabled")
	if v == nil then return true end
	return v == true
end

 
 
function B.FullPrice(id)
	local M = MRP.Metiers
	local o = M and M.Objet and M.Objet(B.ID, id)
	if o and o.prix then return o.prix end
	return B.Num("price_" .. id)
end

 
function B.PriceOf(id, state)
	if not B.FindsById[id] then return 0 end
	local full = B.FullPrice(id)
	local floor = B.Num("state_floor") / 100
	local s = math.Clamp(tonumber(state) or 100, 0, 100) / 100
	return math.floor(full * (floor + (1 - floor) * s))
end

 
 
 
 
 
 

function B.Declare()
	local M = MRP.Metiers
	if not (M and M.Collection and M.Amelioration) then return false end

	local objets = {}
	for _, f in ipairs(B.Finds) do
		objets[#objets + 1] = {
			id = f.id, nom = f.nom, rarete = f.rarete, modele = B.FindModel(f),
			description = f.sous_titre,
			prix = B.Num("price_" .. f.id),
			 
			gold = f.rarete >= 4 and 0.02 or 0,
		}
	end

	M.Collection(B.ID, {
		titre = "Carnet de fouilles", couverture = "bois",
		records = { { cle = "etat", nom = "État", unite = "%" } },
		objets = objets,
	})

	for _, up in ipairs({ "detecteur", "pelle" }) do
		local niveaux = {}
		for lvl = 1, #UP[up] do
			niveaux[lvl] = { prix = B.Num(("up_%s_%d_prix"):format(up, lvl)), valeur = B.Num(("up_%s_%d_val"):format(up, lvl)) }
		end
		M.Amelioration(B.ID, {
			id = up,
			nom = up == "detecteur" and "Détecteur" or "Pelle",
			icone = up == "detecteur" and "search" or "tool",
			description = up == "detecteur"
				and "Entend plus loin, et une profondeur de plus par niveau."
				or "Chaque pelletée creuse davantage.",
			niveaux = niveaux,
		})
	end

	 
	 
	if M.Bureau then
		M.Bureau(B.ID, {
			titre = "Chercheur de trésors", icone = "search", sousTitre = "Fouilles et trouvailles",
			equipe = function(ply) return B.IsHunter(ply) end,
		})
	end

	B.Declared = true
	return true
end

 
function B.UpgradeLevels(up)
	local M = MRP.Metiers
	local out = {}
	for lvl = 1, #UP[up] do
		local p = M and M.Palier and M.Palier(B.ID, up, lvl)
		out[lvl] = p or { prix = B.Num(("up_%s_%d_prix"):format(up, lvl)), valeur = B.Num(("up_%s_%d_val"):format(up, lvl)) }
	end
	return out
end

B.Declare()
hook.Add("Initialize", "MRP_Tresors.Declare", function() B.Declare() end)

