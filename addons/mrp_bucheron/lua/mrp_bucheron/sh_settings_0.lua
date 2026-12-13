-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_settings.lua







local B = MRP_Bucheron
local ID = "mrp_bucheron"

B.SettingsID = ID

MRP.Settings.Addon(ID, "Bûcheron", "Abattage, scierie, palettes et négociant", "tool")
MRP.RegisterPrivilege(B.Privilege, "superadmin", "Gérer le bûcheron (poser arbres et négociant)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

 
 
MRP.Settings.PoseButton(ID,
	"Les arbres (et leur essence), le négociant, les dépôts et les sorties de camion se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

 
 
 
 

MRP.Settings.Section(ID, "entretien", "Entretien", "Bennes des plateaux, et tout ce qui est posé sur la carte.")

 
 
local function staff(...)
	local args = { ... }
	return SERVER and function(ply) B.StaffCommand(ply, args) end or nil
end

reg({ key = "bed_show", type = "action",
	label = "Benne du plateau visé : voir le réglage",
	help = "Visez un véhicule à plateau (ou la palette posée dessus) : hauteur et avance de la benne pour ce modèle.",
	button = "Voir", icon = "eye", variant = "ghost",
	privilege = B.Privilege, run = staff("benne") })

reg({ key = "bed_set", type = "action",
	label = "Benne du plateau visé : corriger",
	help = "Visez un véhicule à plateau. Deux nombres : hauteur (−80 à 80) puis avance (−200 à 200), par exemple « 6 -10 ». Vaut pour tous les véhicules de ce modèle.",
	button = "Corriger", icon = "edit", variant = "secondary",
	privilege = B.Privilege,
	ask = { { type = "text", label = "Hauteur puis avance, ex. « 6 -10 »", max = 32 } },
	run = SERVER and function(ply, args)
		local dz, dx = string.match(args[1] or "", "^%s*(%-?[%d%.]+)%s*(%-?[%d%.]*)")
		if not dz then return false, "Deux nombres : la hauteur puis l'avance, par exemple « 6 -10 »." end

		B.StaffCommand(ply, dx == "" and { "benne", dz } or { "benne", dz, dx })
	end or nil })

reg({ key = "reload", type = "action",
	label = "Tout reposer",
	help = "Retire et repose tout ce qui est retenu pour la carte (arbres, négociant, dépôts, sorties de camion).",
	button = "Reposer", icon = "refresh", variant = "secondary",
	privilege = B.Privilege, run = staff("reload") })

 
 
 

MRP.Settings.Section(ID, "general", "Général et F4")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Bûcheron actif",
	help = "Coupé : on ne coupe plus, la scie s'arrête, le négociant n'achète plus.",
})

reg({
	key = "category", type = "text", default = "Bûcheron", maxlen = 32,
	label = "Catégorie du F4",
})

num("price_mill",     4000, 0, 100000, "Prix : scie de tête ($)")  
num("max_mill",       1, 1, 4,  "Posées au plus : scie de tête")
num("price_pallet",   150, 0, 20000, "Prix : palette ($)")
num("max_pallet",     4, 1, 10, "Achetées au plus : palettes")
num("price_jerrican", 350, 0, 20000, "Prix : jerrican d'essence ($)")  
num("max_jerrican",   3, 1, 10, "Achetés au plus : jerricans")

 
 
 

MRP.Settings.Section(ID, "abattage", "Abattage")

num("cut_time",    14, 3, 120, "Abattage : secondes de coupe dans la zone (feuillu)",
	"Le temps qu'il faut en suivant parfaitement la zone. Le chêne demande 40 % de plus, le bouleau 20 % de moins.")
num("out_rate",    35, 0, 100, "Abattage : vitesse hors de la zone (%)",
	"La lame mord aussi à côté de la zone, mais plus lentement, et la qualité baisse.")
num("zone_speed",  1, 0.3, 3, "Abattage : vitesse de la zone", nil, 2)
num("zone_width",  8, 3, 25, "Abattage : demi-hauteur de la zone (unités)")
num("quality_floor", 50, 0, 100, "Qualité minimale d'une grume (%)")
num("fall_time",   3.2, 1.5, 8, "Chute de l'arbre (s)", nil, 1)
num("fall_damage", 40, 0, 200, "Dégâts à qui se trouve sous l'arbre")
num("regrow_time", 480, 30, 7200, "Repousse : souche visible (s)")
num("grow_time",   25, 5, 300, "Repousse : croissance (s)")
num("idle_reset",  120, 10, 1800, "Entaille abandonnée : remise à zéro après (s)")
num("spawn_fuel",  200, 0, 1000, "Essence de la tronçonneuse à l'apparition (unités)",
	"100 unités = un plein, environ 15 s de coupe.")
num("jerrican_fuel", 300, 10, 2000, "Essence d'un jerrican plein (unités de tronçonneuse)")
num("max_fuel",    500, 100, 3000, "Essence de réserve au plus (unités)")
num("xp_tree",     25, 0, 1000, "XP par arbre abattu")
num("hatchet_speed", 0.35, 0.05, 3, "Hachette de départ : vitesse (part de la tronçonneuse de base)",
	"La hachette donnée à l'embauche, avant toute amélioration. Les niveaux suivants (hachette, hache, tronçonneuse) se règlent dans leurs améliorations, plus bas.", 2)

 
 
 

MRP.Settings.Section(ID, "outils", "Outils et matériel du métier",
	"Ce que le bûcheron porte sur lui, et ce qui part quand il quitte le métier.")

reg({
	key = "tools_all", type = "bool", default = true,
	label = "Porter tous ses outils",
	help = "Le bûcheron porte à la fois la hachette, la hache et la tronçonneuse qu'il a achetées dans « Mon métier ». Coupé : seul le meilleur outil acheté est donné, les autres sont retirés.",
})

reg({
	key = "leave_clear", type = "bool", default = true,
	label = "Le matériel part avec le bûcheron",
	help = "Quand il quitte le métier ou se déconnecte : ses scies, palettes et jerricans sont retirés de la carte, et ses outils de bûcheron de ses mains.",
})

reg({
	key = "leave_clear_wood", type = "bool", default = true,
	label = "Le bois coupé part aussi",
	help = "Avec le réglage précédent : ses grumes et ses fûts (posés au sol ou chargés sur un véhicule) sont retirés aussi.",
})

 
 
 

MRP.Settings.Section(ID, "repere", "Repère de chute et carnet",
	"Un piquet au sol montre où coucher l'arbre ; les arbres remarquables remplissent le carnet d'essences.")

reg({
	key = "mark_enabled", type = "bool", default = true,
	label = "Repère de chute",
	help = "Un piquet planté au sol près de chaque arbre debout. L'arbre tombe à l'opposé du bûcheron : coupé du bon côté, il se couche sur le piquet (« Pile poil ! »).",
})
num("mark_tolerance", 15, 2, 90, "Repère : écart toléré (degrés)")
num("mark_bonus",     5, 0, 50, "Repère : qualité gagnée quand l'arbre tombe pile (points)",
	"S'ajoute à la qualité du fût, sans dépasser 100 %. 0 : le tampon seul.")
num("fall_jitter",    12, 0, 45, "Chute : écart au hasard autour de la direction opposée au bûcheron (degrés)")
num("rare_chance",    3, 0, 100, "Merisier : chance qu'un hêtre ou un charme repousse en merisier (%)", nil, 1)
num("centenaire_chance", 0.5, 0, 100, "Chêne centenaire : chance qu'un chêne repousse centenaire (%)", nil, 1)

 
 
 

MRP.Settings.Section(ID, "fut", "Le fût entier", "Le grand circuit : le fût sur une remorque plateau.")

num("buck_time",   4, 1, 30, "Débiter un fût en grumes (s de tronçonneuse)",
	"Le petit circuit : le fût tombé se coupe en grumes pour la scie.")
num("value_trunk", 320, 1, 5000, "Valeur d'un fût, par grume qu'il contient (qualité 100 %) ($)",  
	"Un hêtre de 3 grumes à 320 $ : 960 $. Calé à ~1,6 fois les planches qu'il aurait données : le camion doit valoir le détour.")
reg({
	key = "trunk_vehicles", type = "classes", kind = "vehicle", default = "gtav_trailer_flat", maxlen = 200,
	label = "Véhicules qui portent les fûts",
})
num("trunk_range", 450, 100, 1200, "Distance fût - remorque pour charger")
 
num("trunk_max", 3, 1, 8, "Fûts au plus sur une remorque")
num("trunk_overhang", 22, 0, 60, "Débord permis des fûts de chaque côté de la remorque (u)",
	"Le plancher fait 108 u de large. À 22 u, deux chênes tiennent côte à côte ; à 0, le second se pose sur le premier.")
num("trunk_height", 160, 40, 300, "Hauteur de charge au plus, au-dessus du plancher (u)",
	"Un fût qui monterait plus haut est refusé : pas de tour de chênes sur la remorque.")

 
 
 
 
 
 
 
B.TrunkModelRadius = 26
local essences = {}
for _, t in ipairs(B.TreeTypes) do
	local ep = math.Clamp(math.Round(t.radius / B.TrunkModelRadius * 100), 20, 200)
	BORNES["fut_epaisseur_" .. t.id] = { default = ep, min = 20, max = 200 }
	BORNES["fut_longueur_" .. t.id] = { default = 100, min = 50, max = 150 }
	essences[#essences + 1] = { key = t.id, epaisseur = ep, longueur = 100 }
end

reg({
	key = "futs", type = "rows", default = essences, depart = true, maxrows = 24, maxkey = 32,
	label = "Taille des fûts, par essence",
	help = "Épaisseur et longueur en % du modèle, physique comprise. Rien ne change au prix.",
	options = CLIENT and function()
		local out = {}
		for _, t in ipairs(B.TreeTypes) do out[#out + 1] = { value = t.id, label = t.name } end
		return out
	end or nil,
	columns = {
		{ key = "epaisseur", label = "Épaisseur (%)", type = "number", min = 20, max = 200, decimals = 0, default = 100 },
		{ key = "longueur", label = "Longueur (%)", type = "number", min = 50, max = 150, decimals = 0, default = 100 },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(essences) do
			local e, l = ancien("fut_epaisseur_" .. r.key), ancien("fut_longueur_" .. r.key)
			if e ~= nil or l ~= nil then vu = true end
			out[#out + 1] = { key = r.key, epaisseur = tonumber(e) or r.epaisseur, longueur = tonumber(l) or r.longueur }
		end
		return vu and out or nil
	end,
})
 
 
reg({
	key = "pallet_beds", type = "classes", kind = "vehicle", maxlen = 400,
	default = "exid_1986_gmc_sierra",
	label = "Véhicules à plateau : palette posée sur la benne",
})
reg({
	key = "pallet_vans", type = "classes", kind = "vehicle", maxlen = 400,
	default = "",
	label = "Fourgons : palette rangée à l'intérieur",
})
num("van_pallets", 2, 1, 6, "Palettes dans un fourgon, au plus")

 
 
 

MRP.Settings.Section(ID, "depot", "Dépôt", "Le camion et les pick-up de la société.")

reg({ key = "truck_class", type = "classes", kind = "vehicle", single = true, default = "gtav_hauler", maxlen = 64, label = "Dépôt : classe du camion" })
reg({ key = "trailer_class", type = "classes", kind = "vehicle", single = true, default = "gtav_trailer_flat", maxlen = 64, label = "Dépôt : classe de la remorque" })
num("truck_cooldown", 60, 0, 900, "Dépôt : délai entre deux sorties d'un même bûcheron (s)")
num("store_range",    900, 200, 3000, "Dépôt : distance du camion pour le ranger")
 
reg({ key = "pickup_class", type = "classes", kind = "vehicle", single = true, default = "exid_1986_gmc_sierra", maxlen = 64, label = "Dépôt : classe du pick-up (un par bûcheron)" })
num("pickup_cooldown", 30, 0, 900, "Dépôt : délai entre deux sorties du pick-up d'un bûcheron (s)")

 
 
 

MRP.Settings.Section(ID, "scierie", "Scierie")

num("mill_planks",   20, 3, 300, "Scie : une grume en planches (s)")
num("mill_firewood", 10, 2, 300, "Scie : une grume en bûches (s)")
num("yield_planks",  1, 1, 10, "Paquets de planches par grume")
num("yield_firewood", 2, 1, 20, "Stères de bûches par grume")
num("hopper",        3, 1, 8, "Grumes en attente dans la trémie")
num("fuel_per_log",  10, 0, 100, "Essence de la scie par grume (%)")
num("cap_planks",    6, 1, 30, "Palette : paquets de planches au plus")
num("cap_firewood",  12, 1, 60, "Palette : stères de bûches au plus")

 
 
 

MRP.Settings.Section(ID, "transport", "Transport et vol")

num("strap_time",  4, 0, 30, "Charger et sangler une palette (s)")
num("unload_time", 3, 0, 30, "Décharger sa palette (s)")
num("steal_time",  9, 0, 60, "Décharger la palette d'un autre (s)",
	"Le propriétaire est prévenu dès le début.")
num("crash_speed", 650, 100, 3000, "Choc qui arrache les sangles (variation de vitesse, u/s)")
num("vehicle_range", 260, 80, 800, "Distance palette - véhicule pour charger")

 
 
 

MRP.Settings.Section(ID, "vente", "Vente et équipe")

num("value_planks",   200, 1, 5000, "Valeur d'un paquet de planches (qualité 100 %) ($)")  
num("value_firewood", 70, 1, 5000, "Valeur d'un stère de bûches (qualité 100 %) ($)")  
num("fence_rate",     70, 0, 100, "Palette d'un autre : part payée au vendeur (%)",
	"Le négociant paie moins une marchandise dont on ne peut pas montrer la provenance.")
num("market_period",  30, 1, 240, "Cours du bois : durée d'un cours (min)")
num("market_min",     80, 10, 200, "Cours du bois : plus bas (%)")
num("market_max",     130, 10, 300, "Cours du bois : plus haut (%)")
num("buyer_range",    450, 100, 1500, "Négociant : portée de rachat (unités)",
	"Il rachète les palettes posées ou sanglées dans ce rayon : on peut vendre sans décharger.")
num("xp_unit",        4, 0, 200, "XP par unité vendue")
num("crew_window",    10, 1, 120, "Équipe : fenêtre de participation (min)",
	"Le travail compté pour la part d'un coéquipier : celui de ces dernières minutes (temps de lame sur le bois, camion qui roule, chargements, appels de véhicule, ventes).")
num("crew_full",      150, 10, 1800, "Équipe : travail pour une part complète (s)",
	"Secondes de travail dans la fenêtre pour toucher toute sa part. Moins : une part réduite d'autant.")
num("crew_min",       15, 0, 100, "Équipe : participation minimale (%)",
	"Sous ce pourcentage du travail pour une part complète, le coéquipier ne touche rien : un geste en passant ou un joueur AFK ne suffit pas.")
num("crew_share",     0, 0, 100, "Équipe : part d'un coéquipier pleinement impliqué (%)",  
	"Le vendeur touche toujours la vente entière ; chaque autre bûcheron touche ce pourcentage, fois son implication.")

 
 
 

 
function B.TrunkScale(kind)
	local t = B.TreeTypes[kind] or B.TreeTypes[1]
	return B.Num("fut_longueur_" .. t.id) / 100, B.Num("fut_epaisseur_" .. t.id) / 100
end

function B.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local col, essence = string.match(key, "^fut_(%a+)_(.+)$")
	local r = (col == "epaisseur" or col == "longueur") and R.Row("futs", essence)

	return MRP.Settings.Bound(r and r[col], b.default, b.min, b.max)
end

function B.Int(key) return math.floor(B.Num(key)) end

function B.Enabled() return R.Bool("enabled", true) end

 
function B.Flag(key) return R.Bool(key, true) end

function B.Text(key, fallback) return R.Text(key, fallback) end

function B.Capacity(product)
	local p = B.Products[product]
	return p and B.Int("cap_" .. p.key) or 0
end

function B.MillTime(product)
	local p = B.Products[product]
	return p and B.Num("mill_" .. p.key) or 10
end

function B.Yield(product)
	local p = B.Products[product]
	return p and B.Int("yield_" .. p.key) or 1
end

 
function B.Market(product)
	return GetGlobal2Float("mrpBucheronMarket" .. product, 1)
end

 
function B.TrunkPrice(logs, quality)
	return B.Num("value_trunk") * (logs or 0) * math.Clamp(quality or 0, 0, 100) / 100
end

 
function B.UnitPrice(product, quality)
	local p = B.Products[product]
	if not p then return 0 end
	return B.Num("value_" .. p.key) * B.Market(product) * math.Clamp(quality or 0, 0, 100) / 100
end

