-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_settings.lua







local M = MRP_Miner
local ID = "mrp_miner"

M.SettingsID = ID

MRP.Settings.Addon(ID, "Mineur", "Gisements, fonderie, lingots et négociant", "tool")
MRP.RegisterPrivilege(M.Privilege, "superadmin", "Gérer la mine (poser gisements, machines et négociant)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end







local LISTE = {}    

local function enListe(key, default, min, max, reglage, ligne, colonne)
	BORNES[key] = { default = default, min = min, max = max }
	LISTE[key] = { reglage, ligne, colonne }
end

 
 
 

 
 
MRP.Settings.PoseButton(ID,
	"Gisements, centrale, machines et négociant : dans l'éditeur de pose ({touche:@mrp_pose}), la carte « Mine et machines » ouvre l'éditeur de la mine "
		.. "(une barre en bas de l'écran : la molette choisit, le clic pose, le clic droit retire). En console : mrp_miner_menu.")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Mine active",
	help = "Coupée : on ne pioche plus, les machines s'arrêtent, le négociant n'achète plus.",
})

reg({
	key = "job_only", type = "bool", default = true,
	label = "Piocher est réservé au métier Mineur",
	help = "Décoché : quiconque tient une pioche peut miner. Vendre et fondre restent ouverts à tous, c'est ce qui permet le vol.",
})

num("bag_cap", 40, 5, 500, "Sac : pièces au plus (minerais et lingots confondus)")

 
 
reg({
	key = "my_level", type = "action",
	label = "Mon niveau de mineur",
	help = "Change votre niveau de mineur, sur le personnage joué : de 1 au niveau maximum. Si vos talents placés dépassent les points du nouveau niveau, ils vous sont rendus à replacer.",
	button = "Changer…", icon = "star",
	onClick = CLIENT and function()
		if M.PromptLevel then M.PromptLevel() end
	end or nil,
})

 
 
 

num("hit_delay",     0.5, 0.1, 3, "Pioche : délai minimal entre deux coups comptés (s)",
	"Garde-fou : la cadence réelle est celle de la pioche. Un coup plus rapproché n'est pas compté.", 2)
num("pick_reach",    2.5, 1, 4, "Pioche : portée, en multiple de celle du pack (75 unités)",
	"2,5 : on frappe un gisement à près de 190 unités. Le pack NMRIH n'est pas modifié : la portée est posée sur l'arme au chargement.", 1)
num("rock_reserve_min", 4, 1, 200, "Gisement : minerais au moins",
	"À chaque apparition (pose, démarrage, retour après épuisement), un gisement tire au hasard sa réserve entre ce nombre et le maximum.")
num("rock_reserve",  12, 1, 200, "Gisement : minerais au plus (limite)")
num("rock_respawn",  240, 10, 7200, "Gisement : retour après épuisement (s)")
num("rich_chance",   15, 0, 100, "Veine riche : chance à chaque retour du gisement (%)",
	"Une veine riche brille sur sa plaque et donne plus de minerai jusqu'à son épuisement.")
num("rich_mult",     2, 1, 5, "Veine riche : minerais par extraction")
num("cadence_window", 2.4, 0.5, 5, "Cadence : délai au plus entre deux coups (s)",
	"Un coup donné dans ce délai après le précédent monte la cadence d'un cran ; un coup trop tard la remet à zéro.", 2)
num("cadence_max",   5, 0, 20, "Cadence : crans au plus")
num("cadence_bonus", 6, 0, 50, "Cadence : chance d'un minerai de plus, par cran (%)")
num("level_coal",    1, 1, 50, "Charbon : niveau de mineur requis",
	"Le charbon nourrit la centrale, qui alimente les machines : au niveau 1, un mineur seul n'est jamais bloqué.")
num("hits_coal",     4, 1, 60, "Charbon : coups de pioche par extraction")
num("coal_yield",    2, 1, 20, "Charbon : morceaux par extraction")
num("xp_coal",       2, 0, 500, "XP de mineur par morceau de charbon extrait")

 
 
 

num("xp_base",     120, 10, 10000, "Niveau : XP du niveau 1 au niveau 2")
num("xp_growth",   1.36, 1, 2, "Niveau : chaque niveau demande ce multiple du précédent",
	"À 1,36 avec 120 XP au départ : 120, 163, 222, 302… (Daykew, 04/10).", 2)
num("xp_knee",     12, 1, 50, "Niveau : passages de niveau à ce multiple, ensuite plus doux",
	"Les 12 premiers passages suivent le multiple ci-dessus (jusqu'au niveau 13), les suivants le multiple tardif : le niveau 30 reste atteignable (206 000 XP au lieu de plusieurs millions).")
num("xp_growth_late", 1.12, 1, 2, "Niveau : multiple tardif, après ces passages", nil, 2)
num("max_level",   30, 1, 50, "Niveau de mineur au plus")
num("level_speed", 1.0, 0, 10, "Niveau : coups en moins par niveau (%)", nil, 1)
num("level_speed_max", 30, 0, 80, "Niveau : coups en moins au plus (%)",
	"Plafond du réglage précédent : un métal rare reste long à extraire, même au niveau 30 (cobalt : 20 coups, 14 au niveau max).")
num("xp_ore",      4, 0, 500, "XP de mineur par minerai extrait (× rang du minerai)")
num("xp_ingot",    3, 0, 500, "XP de mineur par lingot sorti de presse (× rang du minerai)")
num("lvl_xp_sale", 2, 0, 200, "XP de personnage (mrp_level) par lingot vendu")

reg({
	key = "talents", type = "bool", default = true,
	label = "Arbre des talents",
	help = "Décoché : les talents posés ne font plus rien et l'arbre ne s'ouvre plus (rien n'est effacé).",
})
num("talent_points", 2, 1, 10, "Talents : points gagnés par niveau de mineur",
	"À 2 par niveau : 60 points au niveau 30, pour un arbre qui en compte 95. On ne prend jamais tout : on choisit un build.")
num("talent_reset", 2500, 0, 1000000, "Talents : prix d'une réinitialisation ($)",
	"Rend tous les points posés. 0 : gratuite.")

 
 
 

num("boulder_min",  60, 5, 400, "Rocher : coups au moins avant qu'il ne s'effondre",
	"Chaque coup le fait rapetisser un peu : beaucoup de coups, une réduction douce.")
num("boulder_max",  90, 5, 400, "Rocher : coups au plus")
num("boulder_size_max", 150, 100, 250, "Rocher : taille au plus, en % de la plus petite",
	"À chaque apparition, un rocher tire sa taille entre la plus petite (100 %) et ce maximum, selon ses coups : le plus gros est aussi le plus long à abattre. 100 : tous de la même taille.")
num("filon_chance", 22, 0, 100, "Rocher : chance qu'un coup découvre un filon (%)",
	"À 12 % sur 60 à 90 coups, un rocher donne une dizaine de filons.", 1)
num("filon_second", 25, 0, 100, "Rocher : chance qu'il en découvre un deuxième (%)")
num("boulder_bonus", 12, 0, 200, "Rocher : coups portés pour gagner un filon de plus à son effondrement (0 : aucun)")
num("filon_max",    8, 1, 16, "Rocher : filons découverts en même temps, au plus")
num("filon_yield",  2, 1, 20, "Filon : minerais qu'il donne")
num("filon_life",   300, 30, 3600, "Filon : secondes avant de se refermer s'il n'est pas pioché")
num("boulder_vein", 6, 0, 100, "Rocher : chance de revenir en gisement complet (%)",
	"Quand un rocher épuisé se reforme : parfois, un vrai gisement riche remonte à sa place (métal tiré selon les poids de rareté ci-dessous). Une fois vidé, il redevient rocher.", 1)
num("hitter_window", 45, 5, 300, "Rocher : un mineur compte parmi ceux qui le frappent pendant (s)",
	"Le filon découvert est tiré au niveau du plus haut de ces mineurs.")
 
for _, o in ipairs(M.Ores) do
	enListe("chance_" .. o.id, M.StoneChance[o.id] or 1, 0, 100, "minerais", o.id, "chance")
end

 
 
 

reg({
	key = "smelt_raw", type = "bool", default = false,
	label = "La fonderie accepte aussi le minerai brut",
	help = "Décoché : il faut passer le minerai au concasseur avant de le fondre.",
})
num("belt_speed",   45, 5, 400, "Tapis : vitesse du minerai (unités par seconde)",
	"Un concasseur relié à une fonderie par des tapis y envoie son concassé tout seul.")
num("belt_queue",   6, 0, 30, "Tapis : concassés en attente devant une fonderie pleine, au plus",
	"Une fonderie pleine n'arrête pas le tapis : le concassé roule jusqu'au bout et attend devant la trémie, les suivants alignés derrière. Au-delà, il reste au concasseur.")
num("pipe_speed",   70, 5, 400, "Tuyaux : vitesse du métal (unités par seconde)",
	"Une fonderie reliée à une presse par un collecteur et des tuyaux y coule son creuset toute seule.")
num("ingot_cool",   25, 2, 300, "Presse : secondes pour que le métal durcisse dans le moule",
	"Le métal coule dans le moule, durcit, puis la presse le frappe. Tant que ce n'est pas fini, il ne se démoule pas.")
num("hub_cap",      200, 10, 2000, "Centrale de tri : minerais en stock au plus")
num("crush_time",   3, 0.5, 60, "Concasseur : secondes par minerai", nil, 1)
num("crush_bonus",  10, 0, 100, "Concasseur : chance d'un concassé de plus par minerai (%)")
num("crush_hopper", 24, 4, 200, "Concasseur : minerais en attente au plus")

num("smelt_batch",  4, 1, 20, "Fonderie : minerais par creuset")
num("hopper_cap",   24, 4, 200, "Fonderie : minerais en attente au plus")
num("claim_time",   30, 0, 300, "Creuset et lingots réservés à leur mineur pendant (s)",
	"Passé ce délai, n'importe qui peut sortir le creuset ou ramasser les lingots.")
num("cool_time",    120, 15, 900, "Creuset : secondes avant de figer",
	"Un creuset figé est perdu : il faut l'avoir versé dans une presse avant.")
num("press_time",   3, 1, 30, "Presse : durée de la frappe (descente, coup, remontée), en s")
num("crate_size",   50, 5, 500, "Emballeur : lingots par caisse",
	"Placé devant une presse, l'emballeur reçoit les lingots démoulés et les range dans une caisse ; pleine, elle sort devant lui. Une caisse compte pour un seul objet dans l'inventaire et les coffres.")
num("pack_time",    8, 0.5, 60, "Emballeur : secondes par lingot rangé",
	"Le bras prend les lingots un par un. À 8 s il suit une presse sans talent ; « Vérins rapides » le rend plus vif.", 1)
num("press_yield",  1, 1, 10, "Presse : lingots par creuset",
	"Un creuset remplit un moule. À 1, le moule rend un lingot ; au-delà, il en tombe autant au démoulage.")
num("ingot_life",   900, 60, 7200, "Lingot au sol : secondes avant de disparaître")
num("buyer_range",  220, 60, 800, "Négociant : portée de rachat des lingots posés devant lui (unités)")

 
 
 

reg({
	key = "build", type = "bool", default = true,
	label = "Les mineurs construisent leurs machines",
	help = "Le kit de construction du métier : concasseurs, fonderies, presses, répartiteurs, centrales, tapis et tuyaux, payés et retirés à la déconnexion.",
})
num("build_refund", 50, 0, 100, "Construction : part remboursée quand on la reprend (%)",
	"Vaut aussi pour ce qui est retiré à la déconnexion.")
num("build_range", 450, 100, 1500, "Construction : portée de pose (unités)")
M.BuildKinds = {
	{ kind = "crusher",  price = 2500, max = 2 },
	{ kind = "smelter",  price = 3000, max = 4 },
	{ kind = "press",    price = 2500, max = 4 },
	{ kind = "hub",      price = 4000, max = 1 },
	{ kind = "splitter", price = 600,  max = 4 },
	{ kind = "packer",   price = 1500, max = 4 },
	{ kind = "part",     price = 80,   max = 40 },
	{ kind = "plant",    price = 6000, max = 1 },
	{ kind = "pole",     price = 150,  max = 30 },
}
 
local BUILD_NAMES = { packer = "Emballeur", crusher = "Concasseur", smelter = "Fonderie", press = "Presse", hub = "Centrale de tri", splitter = "Répartiteur", part = "Tapis et tuyaux (chaque pièce)",
	plant = "Centrale à charbon", pole = "Poteau électrique" }
local POWER_USE = { crusher = 25, smelter = 40, press = 25, hub = 10, splitter = 5, packer = 10 }

for _, b in ipairs(M.BuildKinds) do
	enListe("build_price_" .. b.kind, b.price, 0, 1000000, "constructions", b.kind, "prix")
	enListe("build_max_" .. b.kind, b.max, 0, 200, "constructions", b.kind, "max")
	if POWER_USE[b.kind] then enListe("power_use_" .. b.kind, POWER_USE[b.kind], 0, 1000, "constructions", b.kind, "puissance") end
end

do
	local depart = {}
	for _, b in ipairs(M.BuildKinds) do
		depart[#depart + 1] = { key = b.kind, prix = b.price, max = b.max, puissance = POWER_USE[b.kind] or 0 }
	end

	reg({
		key = "constructions", type = "rows", default = depart, depart = true, maxrows = #M.BuildKinds, maxkey = 16,
		label = "Constructions",
		help = "Ce que paie un mineur pour chaque machine du kit, combien il peut en avoir à la fois, et la "
			.. "puissance qu'elle demande en marche (machines seulement ; tapis, centrale et poteaux n'en demandent pas).",
		options = function()
			local out = {}
			for _, b in ipairs(M.BuildKinds) do out[#out + 1] = { value = b.kind, label = BUILD_NAMES[b.kind] } end
			return out
		end,
		columns = {
			{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 1000000, decimals = 0, default = 1000 },
			{ key = "max", label = "Par mineur", type = "number", min = 0, max = 200, decimals = 0, default = 1 },
			{ key = "puissance", label = "Puissance (kW)", type = "number", min = 0, max = 1000, decimals = 0, default = 0 },
		},
		 
		migrer = function(ancien)
			local out = {}
			for _, row in ipairs(depart) do
				local k = row.key
				out[#out + 1] = { key = k, prix = ancien("build_price_" .. k) or row.prix, max = ancien("build_max_" .. k) or row.max,
					puissance = ancien("power_use_" .. k) or row.puissance }
			end
			return out
		end,
	})
end

 
 
 

reg({
	key = "power", type = "bool", default = true,
	label = "Les machines ont besoin de courant",
	help = "Une centrale à charbon, des poteaux : une machine hors de portée d'un poteau alimenté ne tourne pas. Décoché : tout tourne sans courant.",
})
num("power_output",  50, 10, 5000, "Centrale : puissance au palier 1, à la pose (kW)",
	"Si les machines en marche en demandent plus, elles ralentissent toutes dans la même proportion.")
num("power_output2", 100, 10, 5000, "Centrale : puissance au palier 2 (kW)")
num("power_output3", 150, 10, 5000, "Centrale : puissance au palier 3 (kW)")
num("power_upgrade2", 5000, 0, 1000000, "Centrale : prix du palier 2 ($)",
	"Payé par le propriétaire depuis l'écran de la centrale ; rendu au même taux que la construction si elle est reprise.")
num("power_upgrade3", 10000, 0, 1000000, "Centrale : prix du palier 3 ($)")
num("power_burn",    30, 2, 900, "Centrale : secondes que dure un morceau de charbon à pleine charge")
num("power_idle",    15, 0, 100, "Centrale : consommation à vide (% de la pleine charge)",
	"Allumée sans rien alimenter, elle brûle encore un peu : on l'arrête quand on ne s'en sert pas.")
num("power_fuel",    120, 10, 5000, "Centrale : morceaux de charbon en soute, au plus")
num("power_reach",   520, 100, 3000, "Poteau : portée d'un câble (unités)",
	"Deux poteaux (ou un poteau et la centrale) plus proches que cela se relient d'eux-mêmes.")
num("power_supply",  300, 50, 2000, "Poteau : rayon alimenté autour de lui (unités)",
	"Une machine dans ce rayon d'un poteau relié à une centrale en marche a du courant.")
num("power_links",   3, 1, 8, "Poteau : câbles qu'il tire vers ses voisins, au plus")
 

 
 
 

num("raw_rate",      40, 0, 100, "Minerai brut : part de sa valeur en lingots (%)",
	"Vendre sans fondre rapporte moins : 4 minerais valent 2 lingots, payés à ce taux.")
num("crushed_rate",  60, 0, 100, "Minerai concassé : part de sa valeur en lingots (%)")
num("market_period", 30, 1, 240, "Cours des métaux : durée d'un cours (min)")
num("market_min",    80, 10, 200, "Cours des métaux : plus bas (%)")
num("market_max",    130, 10, 300, "Cours des métaux : plus haut (%)")

 
 
 

num("haggle_margin", 8, 0, 40, "Négociation : marge que le négociant peut lâcher au plus (%)",
	"Au-dessus du cours, ce qu'il accepte encore : plus haut pour un gros lot ou des métaux rares, un peu au hasard. Au-delà, il refuse et fait une contre-offre.")
num("haggle_patience", 3, 1, 10, "Négociation : refus avant qu'il ne s'agace")
num("haggle_cooldown", 45, 0, 600, "Négociation : secondes où il ne négocie plus, agacé")
num("contract_refresh", 45, 5, 1440, "Contrats : renouvellement des propositions (min)")
num("contract_money", 135, 100, 400, "Contrats : paiement, en % de la valeur livrée au cours plein")
num("contract_xp", 100, 0, 1000, "Contrats : XP de mineur (%)",
	"100 : l'XP prévue par pièce livrée (lingot, concassé, brut), selon le métal et la difficulté.")
num("contract_hard", 6, 0, 100, "Contrats : chance qu'une proposition soit une épreuve (%)",
	"Une épreuve : six fois plus à livrer, et un point de talent en plus de la récompense.")
num("contract_points", 3, 0, 20, "Contrats : points de talent que les épreuves donnent au plus, en tout")
 
num("contract_gold", 11000, 0, 100000, "Contrats au niveau max : gold (microgold, 1 G = 1 000 000)",
	"Au niveau maximum, l'XP n'a plus d'objet : un contrat paie en gold du serveur. Normal ×1, long ×2,5, épreuve ×6.")
num("contract_gold_hour", 10, 0, 100, "Contrats : payés en gold au plus, par heure",
	"Au-delà, sur l'heure glissante, un contrat ne paie plus que l'argent. 0 : sans plafond. Garde le rythme d'un mineur qui livre au fil de l'eau, même avec un gros stock.")
num("contract_abandon", 10, 0, 240, "Contrats : attente après un abandon (min)")

 
 
 

MRP.Settings.Section(ID, "critique", "Coup critique et effets",
	"Un point brille sur la roche à intervalles réguliers : la pioche qui touche à ce moment-là porte un coup critique.")

reg({
	key = "crit_enabled", type = "bool", default = true,
	label = "Coup critique",
	help = "Coupé : plus de point qui brille, chaque coup compte pour un.",
})
num("crit_period", 1.6, 0.6, 6, "Coup critique : un éclat toutes les (s)", nil, 1)
num("crit_window", 0.3, 0.05, 2, "Coup critique : durée de l'éclat (s)",
	"Plus court : plus difficile. La pioche touche environ 0,4 s après le clic, il faut l'anticiper.", 2)
num("crit_mult", 1.5, 1, 4, "Coup critique : un coup sur un gisement compte pour",
	"1,5 : un coup critique avance l'extraction d'un coup et demi. Sur un rocher : un éclat de plus ; sur un filon : un coup de plus. Ne change ni les minerais par extraction ni les prix.", 2)
num("ingot_bounce", 220, 0, 600, "Démoulage : élan du lingot qui saute de la presse (u/s)",
	"0 : il tombe sans sauter.")

 
 
 

num("death_drop", 50, 0, 100, "À la mort : part du sac qui tombe (%)",
	"Elle tombe dans un sac que n'importe qui peut ramasser.")
num("sack_life",  180, 10, 1800, "Sac tombé : secondes avant de disparaître")

 
 
 

do
	local COLS = { price = { "prix", 1, 20000 }, level = { "niveau", 1, 50 }, hits = { "coups", 1, 60 }, smelt = { "fonte", 1, 600 } }

	local depart = {}
	for _, o in ipairs(M.Ores) do
		for k, c in pairs(COLS) do enListe(k .. "_" .. o.id, o[k], c[2], c[3], "minerais", o.id, c[1]) end
		depart[#depart + 1] = { key = o.id, prix = o.price, niveau = o.level, coups = o.hits, fonte = o.smelt, chance = M.StoneChance[o.id] or 1 }
	end

	reg({
		key = "minerais", type = "rows", default = depart, depart = true, maxrows = #M.Ores, maxkey = 16,
		label = "Minerais",
		help = "Par métal : prix d'un lingot, niveau de mineur requis, coups de pioche par minerai, secondes de fonte "
			.. "d'un creuset, et son poids au tirage des filons (pas besoin que les poids fassent 100 ; un métal hors "
			.. "de portée du mineur ne sort pas).",
		options = function()
			local out = {}
			for _, o in ipairs(M.Ores) do out[#out + 1] = { value = o.id, label = o.name } end
			return out
		end,
		columns = {
			{ key = "prix", label = "Lingot ($)", type = "number", min = 1, max = 20000, decimals = 0, default = 100 },
			{ key = "niveau", label = "Niveau", type = "number", min = 1, max = 50, decimals = 0, default = 1 },
			{ key = "coups", label = "Coups", type = "number", min = 1, max = 60, decimals = 0, default = 5 },
			{ key = "fonte", label = "Fonte (s)", type = "number", min = 1, max = 600, decimals = 0, default = 20 },
			{ key = "chance", label = "Filon (poids)", type = "number", min = 0, max = 100, decimals = 1, default = 1 },
		},
		 
		migrer = function(ancien)
			local out = {}
			for _, row in ipairs(depart) do
				local id = row.key
				out[#out + 1] = { key = id, prix = ancien("price_" .. id) or row.prix, niveau = ancien("level_" .. id) or row.niveau,
					coups = ancien("hits_" .. id) or row.coups, fonte = ancien("smelt_" .. id) or row.fonte,
					chance = ancien("chance_" .. id) or row.chance }
			end
			return out
		end,
	})
end

 
 
 

local lignes = {}    

local function ligne(reglage, id)
	local list = MRP.Settings.Get(ID, reglage)
	local c = lignes[reglage]

	if not c or c.src ~= list then
		c = { src = list, map = {} }
		for _, r in ipairs(istable(list) and list or {}) do
			if istable(r) and isstring(r.key) then c.map[r.key] = r end
		end
		lignes[reglage] = c
	end

	return c.map[id]
end

function M.Num(key)
	local l = LISTE[key]
	local b = l and BORNES[key]
	if not b then return R.Num(key) end

	local r = ligne(l[1], l[2])

	return MRP.Settings.Bound(r and r[l[3]], b.default, b.min, b.max)
end

function M.Int(key) return math.floor(M.Num(key)) end

function M.Bool(key, default) return R.Bool(key, default) end









function M.CritPhase(ent, t)
	local period = M.Num("crit_period")
	local offset = (IsValid(ent) and ent:EntIndex() or 0) * 0.618
	return ((t or CurTime()) / period + offset) % 1
end

function M.CritOn(ent, t)
	if not M.Bool("crit_enabled", true) then return false end
	return M.CritPhase(ent, t) < M.Num("crit_window") / M.Num("crit_period")
end

function M.Enabled() return R.Bool("enabled", true) end

function M.JobOnly()
	local v = MRP.Settings.Get(ID, "job_only")
	if v == nil then return true end
	return v == true
end

function M.OreNum(key, index)
	local o = M.Ores[index]
	return o and M.Num(key .. "_" .. o.id) or 0
end

 
function M.ApplyPickReach()
	local mult = M.Num("pick_reach")

	local function set(t, base)
		if not istable(t) then return end
		 
		for _, k in ipairs({ "Primary", "Primary_TFA" }) do
			if istable(t[k]) then t[k].Reach = base.p * mult end
		end
		for _, k in ipairs({ "Secondary", "Secondary_TFA" }) do
			if istable(t[k]) then t[k].Reach = base.s * mult end
		end
	end

	local stored = weapons.GetStored(M.PickaxeClass)
	if not stored then return end

	 
	 
	if not M.PickBase or not M.PickBase.p or not M.PickBase.s then
		local base = weapons.GetStored(stored.Base or "") or {}
		M.PickBase = {
			p = tonumber(base.Primary and base.Primary.Reach) or 75,
			s = tonumber(base.Secondary and base.Secondary.Reach) or 70,
		}
	end
	set(stored, M.PickBase)

	for _, wep in ipairs(ents.FindByClass(M.PickaxeClass)) do set(wep, M.PickBase) end
end

hook.Add("InitPostEntity", "MRP_Miner.PickReach", function() M.ApplyPickReach() end)
hook.Add("MRP.SettingChanged", "MRP_Miner.PickReach", function(addon, key)
	if addon == ID and key == "pick_reach" then M.ApplyPickReach() end
end)
hook.Add("OnEntityCreated", "MRP_Miner.PickReach", function(ent)
	if ent:GetClass() ~= M.PickaxeClass then return end
	timer.Simple(0.2, function() if IsValid(ent) then M.ApplyPickReach() end end)
end)
timer.Simple(0, function() M.ApplyPickReach() end)

 
 
 
 
function M.XPForLevel(level)
	local base, g = M.Num("xp_base"), M.Num("xp_growth")
	local knee, g2 = M.Int("xp_knee"), M.Num("xp_growth_late")
	local n = math.max(0, (level or 1) - 1)
	local function geo(b, q, k) return q <= 1.0001 and b * k or b * (q ^ k - 1) / (q - 1) end
	if n <= knee then return math.floor(geo(base, g, n)) end
	local last = base * g ^ (knee - 1)           
	return math.floor(geo(base, g, knee) + geo(last * g2, g2, n - knee))
end

function M.LevelFromXP(xp)
	local max = M.Int("max_level")
	local level = 1
	while level < max and (xp or 0) >= M.XPForLevel(level + 1) do level = level + 1 end
	return level
end

 
function M.HitsNeeded(index, level)
	local cut = math.min(M.Num("level_speed_max") / 100, M.Num("level_speed") / 100 * math.max(0, (level or 1) - 1))
	local hits = index == M.STONE and 6 or (index == M.COAL and M.Num("hits_coal") or M.OreNum("hits", index))
	return math.max(2, math.Round(hits * (1 - cut)))
end

 
 
function M.FilonHits(index)
	return math.max(2, math.ceil(M.OreNum("hits", index) * 0.45))
end

 
function M.RockLevel(index)
	if index == M.STONE then return 1 end
	if index == M.COAL then return M.Int("level_coal") end
	return M.OreNum("level", index)
end

 
function M.StoneOdds(level)
	local out, total = {}, 0
	for i = 1, M.ORES do
		if level >= M.OreNum("level", i) then
			local w = M.OreNum("chance", i)
			if w > 0 then out[i] = w; total = total + w end
		end
	end
	if total > 0 then
		for i, w in pairs(out) do out[i] = w / total end
	end
	return out
end

 
function M.Market(index)
	return GetGlobal2Float("mrpMinerMarket" .. index, 1)
end

function M.IngotPrice(index)
	return M.OreNum("price", index) * M.Market(index)
end

function M.RawPrice(index)
	return M.IngotPrice(index) * M.Num("press_yield") / M.Num("smelt_batch") * M.Num("raw_rate") / 100
end

function M.CrushedPrice(index)
	return M.IngotPrice(index) * M.Num("press_yield") / M.Num("smelt_batch") * M.Num("crushed_rate") / 100
end

 
M.Kinds = { "raw", "crushed", "ingot" }

function M.UnitPrice(kind, index)
	if kind == "ingot" then return M.IngotPrice(index) end
	if kind == "crushed" then return M.CrushedPrice(index) end
	return M.RawPrice(index)
end

 
 
 
 
 
 
 

local function declareBureau()
	local MM = MRP.Metiers
	if not (MM and MM.Bureau) then return end
	MM.Bureau("mineur", {
		titre = "Mineur", icone = "tool", sousTitre = "Mine, fonderie et contrats",
		equipe = function(ply) return M.IsMiner(ply) end,
	})
end

hook.Add("Initialize", "MRP_Miner.Bureau", declareBureau)
declareBureau()

