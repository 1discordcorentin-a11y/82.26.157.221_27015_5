-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/sh_settings.lua








local L = MRP_Livreur
local ID = L.ID

L.SettingsID = ID

MRP.Settings.Addon(ID, "Livreur", "Dépôt, fourgons, adresses, lancer de colis et paie", "box")
MRP.RegisterPrivilege(L.Privilege, "superadmin", "Gérer le livreur (dépôt, garage, adresses de livraison)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

MRP.Settings.PoseButton(ID,
	"Le dépôt (PNJ), la place du fourgon et les adresses de livraison se posent dans l'éditeur de pose ({touche:@mrp_pose}). Une adresse se pose sur le paillasson, face à la rue.")

 
 
 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Livreur actif",
	help = "Coupé : le dépôt ne donne plus de tournée. Les tournées en cours s'arrêtent à leur prochain colis.",
})

 
 
 

MRP.Settings.Section(ID, "fourgon", "Fourgons", "Le véhicule dépend de l'amélioration « Fourgon » du personnage.")

 
 
 
 
L.VanDefault = "td_truck3_glide"

local fourgonsDepart = { { key = "0", vehicule = L.VanDefault } }

reg({
	key = "fourgons", type = "rows", default = fourgonsDepart, depart = true, maxrows = 11, maxkey = 2,
	label = "Fourgon de chaque niveau",
	help = "Le véhicule Glide que reçoit le livreur selon son niveau d'amélioration « Fourgon ». Un niveau sans ligne prend "
		.. "le fourgon du niveau d'avant. Par défaut le fourgon de livraison (« Van 2 » de The Division), catégorie Rockford - Services.",
	addlabel = "Choisir un niveau…",
	options = CLIENT and function()
		local out = { { value = "0", label = "Sans amélioration" } }
		for n = 1, (L.MaxLevel and L.MaxLevel("fourgon") or 2) do out[#out + 1] = { value = tostring(n), label = "Niveau " .. n } end
		return out
	end or nil,
	columns = {
		{ key = "vehicule", label = "Fourgon", type = "classes", kind = "vehicle", single = true, default = L.VanDefault },
	},
	 
	migrer = function(ancien)
		local out, vu = {}, false

		for n = 0, 2 do
			local v = ancien("van_class_" .. n)

			if isstring(v) and v ~= "" then
				vu = true
				out[#out + 1] = { key = tostring(n), vehicule = v }
			elseif n == 0 then
				out[#out + 1] = { key = "0", vehicule = L.VanDefault }
			end
		end

		return vu and out or nil
	end,
})

num("van_skin", 1, 0, 31, "Livrée du fourgon (skin du modèle)",
	"1 : Rockford Parcel Service, sur le fourgon de livraison. 0 : fourgon uni. Un numéro que le modèle n'a pas donne le fourgon uni.")
num("capacity_0", 6, 1, 30, "Colis par chargement : fourgon de départ",
	"Avec l'amélioration « Fourgon », c'est la valeur du niveau acheté qui compte (réglages « Améliorations » plus bas).")
num("take_range", 220, 60, 600, "Prendre un colis : distance au fourgon (unités)",
	"Clic droit à moins de cette distance de l'arrière du fourgon.")
num("reload_range", 1500, 200, 5000, "Recharger : distance du fourgon à sa place (unités)",
	"Le fourgon doit être revenu près du dépôt pour recharger.")
num("van_idle", 300, 30, 1800, "Fourgon abandonné : rangé après (s)",
	"Personne de la tournée à moins de 3 000 unités pendant ce temps : le fourgon rentre et la tournée s'arrête.")

 
 
 

MRP.Settings.Section(ID, "lancer", "Lancer")

num("throw_min", 220, 50, 1500, "Lancer : vitesse à vide (u/s)")
num("throw_max", 820, 100, 2500, "Lancer : vitesse à pleine charge (u/s)")
num("throw_charge", 1.1, 0.2, 4, "Lancer : temps de charge complète (s)", nil, 1)
num("throw_lift", 12, 0, 45, "Lancer : élévation ajoutée au regard (degrés)")
num("break_speed", 640, 100, 3000, "Colis cassé au-dessus de (u/s)",
	"Vitesse du premier choc. Un lancer trop fort casse le colis : pas de paie, le client est fâché.")
num("perfect_radius", 26, 4, 200, "Rayon « Pile sur le paillasson » (unités)")
num("ok_radius", 80, 10, 400, "Rayon « Livré » (unités)")
num("near_radius", 220, 20, 800, "Rayon « Un peu court » (unités)",
	"Au-delà, le colis n'est pas livré : on le ramasse ({touche:+use}) et on recommence.")
num("lost_after", 60, 10, 600, "Colis abandonné au sol : perdu après (s)")
num("arc_base", 40, 5, 100, "Arc de visée affiché sans amélioration (% de la trajectoire)")

 
 
 

MRP.Settings.Section(ID, "paie", "Paie", "Versée par Rockford Parcel Service à chaque colis livré.")

num("pay_base", 220, 0, 10000, "Paie par colis livré ($)")
num("pay_distance", 30, 0, 1000, "Paie par tranche de 100 m entre le dépôt et l'adresse ($)")
num("perfect_bonus", 50, 0, 300, "Bonus « Pile sur le paillasson » (%)")
num("near_malus", 50, 0, 100, "Retenue « Un peu court » (%)")
num("combo_step", 10, 0, 100, "Combo : bonus par livraison parfaite d'affilée (%)")
num("combo_max", 50, 0, 300, "Combo : bonus au plus (%)")
num("tip_chance", 35, 0, 100, "Pourboire : chance (%)", "Doublée pour une livraison parfaite, au plus 95 %.")
num("tip_min", 30, 0, 5000, "Pourboire : au moins ($)")
num("tip_max", 140, 0, 5000, "Pourboire : au plus ($)")
num("tour_bonus", 300, 0, 20000, "Prime de tournée sans casse ($)",
	"Au rechargement ou au retour du fourgon, si tous les colis du chargement ont été livrés sans casse.")
num("xp_parcel", 8, 0, 500, "XP de métier par colis livré")

 
 
 

MRP.Settings.Section(ID, "equipe", "Équipe")

num("team_max", 2, 1, 4, "Livreurs par tournée au plus")
num("team_bonus", 15, 0, 100, "Bonus d'équipe sur chaque colis (%)", "Quand la tournée compte au moins deux livreurs.")
num("join_range", 500, 50, 3000, "Rejoindre une tournée : distance au chef de tournée (unités)")

 
 
 

MRP.Settings.Section(ID, "mystere", "Colis mystères", "Un colis sans destinataire : le client le laisse au livreur, il rejoint sa collection.")

num("mystery_chance", 4, 0, 100, "Chance qu'un colis livré soit un colis mystère (%)", nil, 1)

 
 
 

 
 
 

MRP.Settings.Section(ID, "ameliorations", "Améliorations",
	"Achetées en $ au dépôt, par personnage. Prix et valeur de chaque niveau : réglages de mrp_metiers (onglet Métiers). " ..
	"Fourgon : la valeur est le nombre de colis par chargement. Visée : la valeur multiplie le rayon « pile dessus ».")

num("visee_arc", 20, 0, 100, "Visée : arc affiché en plus par niveau (% de la trajectoire)")

 
 
 

MRP.Settings.Section(ID, "types", "Types de livraison",
	"Chaque adresse d'un chargement reçoit un type tiré au sort selon ces poids. Express : un seul par chargement. " ..
	"Enlèvement : deux au plus par chargement, on reprend un colis chez le client et on le dépose au dépôt.")

 
 
L.TypesLivraison = {
	{ key = "normal", nom = "Colis ordinaire", poids = 50 }, { key = "fragile", nom = "Fragile", poids = 15 },
	{ key = "encombrant", nom = "Encombrant", poids = 12 }, { key = "express", nom = "Express", poids = 13 },
	{ key = "enlevement", nom = "Enlèvement", poids = 10 },
}

local typesDepart = {}
for _, t in ipairs(L.TypesLivraison) do
	BORNES["kind_" .. t.key] = { default = t.poids, min = 0, max = 1000 }
	typesDepart[#typesDepart + 1] = { key = t.key, poids = t.poids }
end

reg({
	key = "types", type = "rows", default = typesDepart, depart = true, maxrows = 8, maxkey = 16,
	label = "Poids des types de livraison",
	help = "Plus le poids est haut, plus le type sort souvent. 0 : le type ne sort plus.",
	options = CLIENT and function()
		local out = {}
		for _, t in ipairs(L.TypesLivraison) do out[#out + 1] = { value = t.key, label = t.nom } end
		return out
	end or nil,
	columns = { { key = "poids", label = "Poids", type = "number", min = 0, max = 1000, decimals = 0, default = 10 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(typesDepart) do
			local v = ancien("kind_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, poids = tonumber(v) or r.poids }
		end
		return vu and out or nil
	end,
})

num("fragile_break", 55, 10, 100, "Fragile : casse dès (% du seuil de casse normal)")
num("fragile_bonus", 50, 0, 300, "Fragile : bonus de paie (%)")
num("heavy_bonus", 60, 0, 300, "Encombrant : bonus de paie (%)")
num("heavy_speed", 45, 10, 100, "Encombrant : vitesse de marche, seul (% de la marche)")
num("heavy_duo_speed", 80, 10, 100, "Encombrant : vitesse de marche avec un équipier à côté (%)")
num("heavy_duo_range", 160, 40, 600, "Encombrant : distance de l'équipier qui aide (unités)")
num("express_base", 40, 5, 600, "Express : temps de base (s)")
num("express_per_m", 0.15, 0, 2, "Express : temps ajouté par mètre entre le dépôt et l'adresse (s)", nil, 2)
num("express_bonus", 60, 0, 300, "Express : bonus si livré dans les temps (%)", "Hors délai, le colis est payé comme un colis ordinaire.")
num("pickup_bonus", 30, 0, 300, "Enlèvement : bonus de paie (%)", "Versé au dépôt, au rechargement ou en rendant le fourgon.")

 
 
 

function L.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local kind = string.match(key, "^kind_(.+)$")
	local r = kind and R.Row("types", kind)

	return MRP.Settings.Bound(r and r.poids, b.default, b.min, b.max)
end

function L.Int(key) return math.floor(L.Num(key)) end

 
 
function L.VanClass(lvl)
	local rows = MRP.Settings.Get(ID, "fourgons")
	local best, bestN = nil, -1

	for _, r in ipairs(istable(rows) and rows or fourgonsDepart) do
		local n = istable(r) and tonumber(r.key)
		if n and n <= lvl and n > bestN and isstring(r.vehicule) and r.vehicule ~= "" then best, bestN = r.vehicule, n end
	end

	return best or L.VanDefault
end

function L.Text(key, default) return R.Text(key, default) end

function L.Enabled() return R.Bool("enabled", true) end

