-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/sh_settings.lua







local B = MRP_Cascadeur
local ID = "mrp_cascadeur"

B.SettingsID = ID

MRP.Settings.Addon(ID, "Fraudeur à l'assurance", "Accidents arrangés, sinistres, assureur et service fraude", "target")
MRP.RegisterPrivilege(B.Privilege, "superadmin", "Gérer le fraudeur à l'assurance (poser l'assureur)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

 
 
MRP.Settings.PoseButton(ID,
	"L'assureur se pose, se déplace, change de modèle et se retire dans l'éditeur de pose ({touche:@mrp_pose}).")

 
 
 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Fraudeur à l'assurance actif",
	help = "Coupé : plus aucun accident ne se déclenche, l'assureur ne reçoit plus personne.",
})

reg({
	key = "immunity", type = "bool", default = true,
	label = "Immunité aux accidents, carnet en main",
	help = "Ni chute, ni véhicule, ni objet ne le blessent tant qu'il tient son carnet ET que son prochain accident est disponible. Pendant le délai, il se blesse normalement. Balles, lames et explosions le touchent toujours.",
})

 
 
 

num("cooldown",      25, 0, 600, "Délai entre deux accidents (s)")
num("hit_speed",     250, 80, 1500, "Choc de véhicule : vitesse minimale (u/s)",
	"250 u/s, environ 17 km/h. En dessous, la voiture pousse, elle ne percute pas.")
num("launch_mult",   1.6, 0.5, 4, "Envol : multiplicateur de la vitesse du véhicule",
	"Au-dessus de 1, le fraudeur part plus vite que la voiture : c'est le spectacle.", 2)
num("launch_lift",   0.55, 0, 2, "Envol : part de la vitesse renvoyée vers le haut", nil, 2)
num("rag_weight",    25, 5, 100, "Poids du corps en vol (% du poids normal)",
	"Léger, il s'envole loin et une voiture qui le reprend l'envoie encore plus loin.")
num("rag_heavy",     150, 25, 400, "Poids du corps quand il redescend (% du poids normal)",
	"Léger en montant pour voler loin, lourd en retombant pour s'écraser au sol.")
num("fall_gravity",  1.8, 1, 4, "Pesanteur quand il redescend (× normale)",
	"Au-dessus de 1, il ne flotte pas : il retombe vite et frappe fort.", 1)
num("blood",         1, 0, 3, "Sang (0 : aucun, 1 : normal, 3 : beaucoup)",
	"Sur le sol ou le mur touché, plus une traînée quand le corps glisse.", 1)
num("blood_speed",   240, 80, 1500, "Sang : choc minimal pour saigner (u/s)")
num("fall_speed",    600, 300, 2000, "Chute : vitesse de descente qui déclenche (u/s)",
	"600 u/s, une chute d'environ 6 m.")
num("dive_speed",    180, 0, 1500, "Glissade : élan ajouté vers l'avant (u/s)",
	"S'ajoute à la vitesse du joueur : il garde son allure, il court, il se jette.")
num("dive_lift",     170, 0, 1000, "Glissade : élan vers le haut (u/s)")
num("flight_max",    12, 3, 30, "Vol : durée maximale (s)")
num("settle_speed",  45, 5, 300, "Immobile sous cette vitesse (u/s)")
num("settle_time",   1.2, 0.2, 5, "Immobile pendant (s) avant de se relever", nil, 1)
num("fracture_speed", 520, 200, 2000, "Fracture : choc du corps au-dessus de (u/s)",
	"Bruit d'os, cri, et 8 points de gravité par fracture.")
num("injury_rate",   0.25, 0, 2, "Blessure : PV perdus par point de gravité", nil, 2)
num("injury_max",    60, 0, 99, "Blessure : PV perdus au plus",
	"Un accident ne tue jamais : il reste au moins 5 PV.")
num("combat_lock",   15, 0, 120, "Pas d'accident après une blessure par un joueur (s)",
	"Le carnet n'est pas une échappatoire en pleine fusillade.")

 
 
 

 
 
 
B.Sinistres = {
	{ key = "vehicle", nom = "Percuté par un véhicule", prime = 120 },
	{ key = "moto", nom = "Éjecté d'un deux-roues", prime = 100 },
	{ key = "fall", nom = "Chute de hauteur", prime = 200 },
	{ key = "dive", nom = "Glissade", prime = 15 },
}

local sinistres = {}
for _, t in ipairs(B.Sinistres) do
	BORNES["base_" .. t.key] = { default = t.prime, min = 0, max = 5000 }
	sinistres[#sinistres + 1] = { key = t.key, prime = t.prime }
end

reg({
	key = "sinistres", type = "rows", default = sinistres, depart = true, maxrows = 8, maxkey = 16,
	label = "Prime de base par type de sinistre",
	help = "En $, avant la prime par point de gravité et le bonus des témoins.",
	options = CLIENT and function()
		local out = {}
		for _, t in ipairs(B.Sinistres) do out[#out + 1] = { value = t.key, label = t.nom } end
		return out
	end or nil,
	columns = { { key = "prime", label = "Prime ($)", type = "number", min = 0, max = 5000, decimals = 0, default = 100 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(sinistres) do
			local v = ancien("base_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, prime = tonumber(v) or r.prime }
		end
		return vu and out or nil
	end,
})
num("rate",          4, 0, 100, "Prime par point de gravité ($)", nil, 1)  
num("mult_dive",     40, 0, 100, "Glissade : part de la prime de gravité (%)",
	"La glissade se déclenche seule, sans voiture ni toit : elle paie moins.")
num("claim_max",     2500, 100, 50000, "Prime d'un sinistre au plus ($)")
num("witness_range", 1500, 200, 5000, "Témoins : distance de vue (unités)")
num("witness_bonus", 15, 0, 100, "Témoins : bonus par témoin au-delà du premier (%)")
num("witness_cap",   5, 1, 20, "Témoins : comptés au plus")
num("no_witness",    60, 0, 100, "Sans témoin : part de la prime versée (%)")
num("driver_bonus",  25, 0, 200, "Chauffeur identifié (un joueur) : bonus (%)")
num("claim_expire",  15, 1, 120, "Un sinistre se déclare dans les (min)")
num("claims_max",    3, 1, 10, "Sinistres en attente au plus")
num("xp_claim",      20, 0, 1000, "XP par sinistre indemnisé")

 
 
 

num("susp_claim",      8, 0, 100, "Soupçon : par sinistre déclaré")
num("susp_same_place", 15, 0, 100, "Soupçon : sinistre au même endroit qu'un précédent")
num("susp_place_range", 800, 100, 5000, "Soupçon : rayon du « même endroit » (unités)")
num("susp_no_witness", 8, 0, 100, "Soupçon : sinistre sans témoin")
num("susp_decay",      3, 0, 50, "Soupçon : oubli par minute", nil, 1)
num("susp_threshold",  60, 1, 99, "Soupçon : seuil de vigilance",
	"Au-dessus, la prime baisse et un dossier peut être refusé. À 100, liste noire.")
num("blacklist_time",  20, 1, 600, "Liste noire : durée (min)")

 
 
 

function B.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local kind = string.match(key, "^base_(.+)$")
	local r = kind and R.Row("sinistres", kind)

	return MRP.Settings.Bound(r and r.prime, b.default, b.min, b.max)
end

function B.Int(key) return math.floor(B.Num(key)) end

function B.Enabled() return R.Bool("enabled", true) end

