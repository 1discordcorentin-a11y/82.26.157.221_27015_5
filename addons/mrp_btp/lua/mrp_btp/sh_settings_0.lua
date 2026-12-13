-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/sh_settings.lua












local B = MRP_BTP
local ID = "mrp_btp"

B.SettingsID = ID

MRP.Settings.Addon(ID, "BTP", "Le chantier perpétuel : commandes, primes, outils", "tool")
MRP.RegisterPrivilege(B.Privilege, "superadmin", "Gérer le chantier (poser les postes et le tableau)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

 
 
 
local PRIMES = {
	{ key = "dalle", prime = 300 }, { key = "tas", prime = 500 }, { key = "mur", prime = 450 },
	{ key = "ferraille", prime = 400 }, { key = "tranchee", prime = 380 }, { key = "prefa", prime = 350 },
}

local function prime(kind, default)
	BORNES["prime_" .. kind] = { default = default, min = 0, max = 20000 }
end

 
 
 
 
 
 

MRP.Settings.PoseButton(ID, "Les postes (dalle, tas, mur, semelle, tranchée, préfa), la décharge, le stock, "
	.. "le tableau, les places d'engins et les deux coins de la zone de chantier se posent, se déplacent "
	.. "et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Les postes d'une même sorte prennent une lettre dans "
	.. "l'ordre de pose (Dalle A, Dalle B…).")

 
 
local function staff(...)
	local args = { ... }
	return SERVER and function(ply) B.StaffCommand(ply, args) end or nil
end

reg({ key = "order_now", type = "action",
	label = "Ouvrir une commande tout de suite",
	help = "Sur le premier poste libre, sans attendre le délai entre deux commandes.",
	button = "Ouvrir", icon = "plus", variant = "secondary",
	privilege = B.Privilege, run = staff("commande") })

reg({ key = "reload", type = "action",
	label = "Tout reposer",
	help = "Retire et repose tout ce qui est retenu pour la carte (postes, tableau, places d'engins, zone).",
	button = "Reposer", icon = "refresh", variant = "secondary",
	privilege = B.Privilege, run = staff("reload") })

 
 
 

MRP.Settings.Section(ID, "chantier", "Le chantier")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Chantier actif",
	help = "Coupé : plus aucune commande ne s'ouvre, celles en cours ne paient plus.",
})

num("orders_open",  3, 1, 12, "Commandes ouvertes en même temps, au plus",
	"Si le chantier compte moins de postes libres, il en ouvre moins.")
num("order_delay",  6, 0, 120, "Délai avant d'ouvrir une nouvelle commande (s)")
num("rebuild_time", 45, 5, 1800, "Poste terminé : « on refait » pendant (s)",
	"Le temps que le chantier remette le poste en état avant de pouvoir le recommander.")

 
 
 

MRP.Settings.Section(ID, "paie", "La paie")

prime("dalle", 300)
num("prime_jitter", 20, 0, 100, "Prime : variation au hasard (± %)",
	"Une commande n'en vaut pas exactement une autre : on choisit sa prochaine.")
num("team_bonus",   15, 0, 100, "Équipe : bonus par ouvrier en plus (%)",
	"Deux ouvriers sur une dalle : +15 % sur la prime totale, trois : +30 %.")
num("team_cap",     45, 0, 300, "Équipe : bonus au plus (%)")
num("min_share",    10, 0, 50, "Part de travail minimale pour être payé (%)",
	"Un coup de masse en passant ne fait pas une paie.")
num("hour_soft",    20000, 1000, 500000, "Plafond doux : gains par heure glissante ($)",
	"Au-delà, chaque prime baisse, jusqu'au plancher. Le chantier lance, il ne fait pas carrière.")
num("hour_floor",   40, 0, 100, "Plafond doux : prime au plancher (%)")
num("xp_order",     20, 0, 1000, "XP par commande terminée (à partager)")

reg({
	key = "primes", type = "rows", default = PRIMES, depart = true, maxrows = 16, maxkey = 24,
	label = "Primes des postes",
	help = "Ce que rapporte une commande terminée, par poste ($), avant la variation au hasard et le bonus d'équipe. "
		.. "Le tas se partage entre la chargeuse et le camion.",
	options = CLIENT and function()
		local out = {}
		for _, k in ipairs(B.KindOrder or {}) do out[#out + 1] = { value = k, label = B.Kinds[k] and B.Kinds[k].order or k } end
		return out
	end or nil,
	columns = { { key = "prime", label = "Prime ($)", type = "number", min = 0, max = 20000, decimals = 0, default = 300 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(PRIMES) do
			local v = ancien("prime_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, prime = tonumber(v) or r.prime }
		end
		return vu and out or nil
	end,
})

 
 
 

MRP.Settings.Section(ID, "dalle", "La dalle")

num("dalle_lit_max",   3, 1, 8, "Dalle : carreaux allumés au plus",
	"Un carreau allumé par ouvrier autour de la dalle, jusqu'à ce plafond : à plusieurs, chacun a le sien.")
num("dalle_lit_range", 350, 100, 1500, "Dalle : portée pour compter les ouvriers autour (unités)")
num("dalle_charge",    1, 0, 4, "Dalle : carreaux voisins brisés en plus par un coup chargé",
	"Le clic droit tenu de la masse, sur un carreau allumé : plus lent, il emporte aussi des voisins.")

 
 
 

MRP.Settings.Section(ID, "terrassement", "Le terrassement")

prime("tas", 500)
num("tas_godets",     6, 1, 30, "Tas : godets à évacuer")
num("benne_godets",   3, 1, 12, "Camion-benne : godets au plus")
num("decharge_radius", 320, 100, 1500, "Décharge : rayon (unités)")
num("benne_tip",      28, 5, 45, "Décharge : benne levée d'au moins (degrés)")
num("scoop_radius",   130, 30, 300, "Tas : portée du godet autour du tas (unités)",
	"Distance au centre du tas où le godet se remplit. Large : on vise un tas, pas un pixel.")

 
 
 

MRP.Settings.Section(ID, "mur", "Le mur")

prime("mur", 450)
num("palette_blocks", 16, 1, 18, "Palette : parpaings à l'arrivée")
num("palettes_max",   3, 1, 10, "Palettes sur le chantier, au plus",
	"Une commande de mur fait livrer une palette au stock ; au-delà de ce nombre, on réutilise celles qui traînent.")
num("palette_work",   4, 0, 20, "Livrer la palette au pied du mur : part de travail (en parpaings)",
	"Poser un parpaing vaut 1, l'aligner 1 : livrer la palette au chariot en vaut 4 par défaut.")
num("mur_lay_delay",  1.5, 0, 10, "Mur : attente entre deux parpaings posés (s)",
	"Un anneau sous le réticule montre l'attente.", 1)
num("mur_collapse",   4, 0, 30, "Mur fini : s'écroule après (s)",
	"Le chantier ne finit jamais : le mur terminé tombe sous l'œil de ceux qui l'ont monté.")

 
 
 

MRP.Settings.Section(ID, "fers", "Les fers en attente")

prime("ferraille", 400)
num("rebar_cut_time",  1.6, 0.3, 10, "Fers : secondes de disqueuse sur le trait pour couper un fer",
	"La lame doit rester sur le trait : à côté, elle ne mord pas.", 1)
num("rebar_lit_max",   3, 1, 8, "Fers : traits allumés au plus",
	"Un trait allumé par ouvrier autour de la semelle, jusqu'à ce plafond.")
num("rebar_refuel",    300, 0, 2000, "Fers : la semelle fait le plein de la disqueuse dans ce rayon (unités)",
	"La disqueuse NMRiH boit de l'essence : sur le chantier, on ne tombe jamais en panne.")

 
 
 

MRP.Settings.Section(ID, "tranchee", "La tranchée")

prime("tranchee", 380)
num("trench_lit",     34, 1, 100, "Tranchée : pelletée dans le tronçon qui brille (% du tronçon)",
	"34 % : trois pelletées par tronçon.")
num("trench_off",     6, 0, 100, "Tranchée : pelletée ailleurs (% du tronçon)")
num("trench_charge",  1.5, 1, 4, "Tranchée : pelletée chargée (multiplicateur)", nil, 1)
num("trench_delay",   1.2, 0.25, 5, "Tranchée : attente entre deux pelletées (s)",
	"La pelle se relève moins vite ; un anneau sous le réticule montre l'attente.", 1)
num("trench_lit_max", 2, 1, 4, "Tranchée : tronçons allumés au plus",
	"Un tronçon allumé par ouvrier autour, jusqu'à ce plafond.")

 
 
 

MRP.Settings.Section(ID, "prefa", "La préfa")

prime("prefa", 350)
num("prefa_zone",    22, 5, 60, "Préfa : largeur de la zone verte du malaxage (% de la jauge)")
num("prefa_speed",   2.6, 0.5, 8, "Préfa : vitesse de la jauge de malaxage", nil, 1)
num("prefa_set",     5, 0, 60, "Préfa : temps de prise dans le moule (s)")
num("palette_backup", 240, 0, 3600, "Mur sans préfa : palette de secours au stock après (s)",
	"Si personne ne fait la préfa, une palette arrive quand même au stock après ce délai. 0 : tout de suite.")

 
 
 

MRP.Settings.Section(ID, "engins", "Le parc d'engins")

reg({ key = "zone_loader", type = "bool", default = true,
	label = "Chargeuse : restreinte à la zone de chantier",
	help = "Elle ne sert qu'au chantier : dehors, elle rentre au parc." })
reg({ key = "zone_forklift", type = "bool", default = true,
	label = "Chariot élévateur : restreint à la zone de chantier" })
reg({ key = "zone_tipper", type = "bool", default = false,
	label = "Camions-bennes : restreints à la zone de chantier",
	help = "Coupé : ils roulent librement (la décharge peut être loin)." })
num("engin_radius",   3500, 500, 20000, "Engins restreints, sans zone posée : rayon autour de leur place (unités)",
	"Tant qu'aucune zone de chantier n'est posée (éditeur de pose, {touche:@mrp_pose}), un engin restreint ne s'éloigne pas plus de sa place.")
num("engin_out_time", 4, 1, 60, "Engins : secondes hors zone avant le retour au parc",
	"Un compte à rebours s'affiche au conducteur. Court : on fait demi-tour, on ne part pas en balade.")
num("engin_idle",     120, 20, 3600, "Engins : abandonné loin de sa place, revient au parc après (s)")
num("engin_respawn",  20, 5, 600, "Engins : détruit, réapparaît après (s)")

 
 
 

MRP.Settings.Section(ID, "effets", "Niveau à bulle, équipe et trouvailles")

num("niveau_vitesse",   2.2, 0.5, 8, "Mur : vitesse de la bulle du niveau",
	"Au marteau, la bulle du niveau va et vient : frapper quand elle est au centre redresse « pile d'aplomb ».", 1)
num("niveau_tolerance", 22, 5, 60, "Mur : largeur du centre du niveau (% de la fiole)",
	"Plus large : plus facile d'être pile d'aplomb.")
num("niveau_voisins",   1, 0, 3, "Mur : parpaings de travers redressés en plus par un coup pile d'aplomb",
	"0 : le coup parfait ne fait que l'effet, sans avancer plus vite.")
num("combo_fenetre",    4, 1, 30, "Équipe : secondes entre deux gestes pour garder le combo",
	"Deux ouvriers ou plus sur le même poste font monter un compteur x2, x3… (effet seul, sans paie en plus).")
num("trouvaille_chance", 15, 0, 1000, "Trouvailles : chance par carreau brisé ou pelletée (pour mille)",
	"Une dalle ou une tranchée sort parfois un objet de la collection « Trouvailles de chantier ».")
num("trouvaille_delai", 300, 0, 7200, "Trouvailles : délai minimum entre deux trouvailles d'un joueur (s)")

 
 
 

 
local function primeListe(kind)
	local rows = MRP.Settings.Get(ID, "primes")
	if not istable(rows) then return nil end
	for _, row in ipairs(rows) do
		if row.key == kind then return row.prime end
	end
end

function B.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local kind = string.match(key, "^prime_(.+)$")

	return MRP.Settings.Bound(kind and B.Kinds[kind] and primeListe(kind), b.default, b.min, b.max)
end

function B.Int(key) return math.floor(B.Num(key)) end

function B.Enabled() return R.Bool("enabled", true) end

 
 
 
 
 
 

B.CollectionID = "btp"

 
 
 
B.Trouvailles = {
	{ id = "capsule",   nom = "Capsule de soda",                  rarete = 1, gold = 0,
		modele = "models/modernlyrp/metiers/tresors/capsule.mdl", icone = "box" },
	{ id = "clou",      nom = "Clou de charpente forgé",          rarete = 1, gold = 0,
		icone = "tool" },
	{ id = "bouteille", nom = "Bouteille de la Prohibition",       rarete = 2, gold = 0,
		icone = "food" },
	{ id = "plaque",    nom = "Plaque de l'Illinois (1957)",       rarete = 2, gold = 0,
		icone = "license" },
	{ id = "piece",     nom = "Pièce Indian Head (1890)",          rarete = 3, gold = 0.01,
		icone = "money" },
	{ id = "fossile",   nom = "Ammonite fossile",                  rarete = 4, gold = 0.03,
		icone = "sparkle" },
}





function B.DeclarerCollection()
	if not (MRP.Metiers and MRP.Metiers.Collection) then return false end
	if B.CollectionDeclareePour == MRP.Metiers then return true end

	MRP.Metiers.Collection(B.CollectionID, {
		titre = "Trouvailles de chantier",
		couverture = "bois",
		onglet = B.SettingsID,
		objets = B.Trouvailles,
	})

	B.CollectionDeclareePour = MRP.Metiers
	return true
end


B.DeclarerCollection()
hook.Add("Initialize", "MRP_BTP.Collection", function() B.DeclarerCollection() end)
hook.Add("InitPostEntity", "MRP_BTP.Collection", function() B.DeclarerCollection() end)
hook.Add("MRP.Metiers.Pret", "MRP_BTP.Collection", function() B.DeclarerCollection() end)

