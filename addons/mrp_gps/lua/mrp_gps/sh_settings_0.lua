-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_settings.lua







local DEFAULTS = {
	city = "",
}

MRP_GPS.Defaults = DEFAULTS

local function setting(key)
	if not MRP.Settings then return DEFAULTS[key] end

	local value = MRP.Settings.Get("mrp_gps", key)

	if value == nil then return DEFAULTS[key] end

	return value
end

 
 
 
function MRP_GPS.City()
	local v = setting("city")

	return isstring(v) and v ~= "" and v or nil
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_gps", "GPS", "Quartiers, rues et lieu affiché au HUD", "pin")

 
 
if MRP.Settings.PoseButton then
	MRP.Settings.PoseButton("mrp_gps",
		"Quartiers et rues se tracent avec leur outil dédié, ouvert depuis l'éditeur de pose ({touche:@mrp_pose}) : " ..
		"clic gauche pose un point, clic droit retire le dernier, la touche de rechargement ({touche:+reload}) ouvre le panneau. Console : mrp_gps_edit.")
end

MRP.Settings.Register("mrp_gps", {
	key = "city",
	type = "text",
	default = DEFAULTS.city,
	maxlen = 32,
	label = "Nom de la ville",
	help = "Affiché au HUD quand on n'est dans aucun quartier. Vide : rien.",
})

MRP.Settings.Register("mrp_gps", {
	key = "poi_classes",
	type = "pairlist",
	default = {},
	maxrows = 48, maxkey = 64, maxlen = 40, lowerkey = true, allowfree = true,
	label = "Lieux automatiques",
	help = "Une classe d'entité, un type de lieu : banque, sante, commerce, vehicule, " ..
		"emploi, loisirs, public, autre. « banque:Distributeur » impose le nom affiché.",
	valuelabel = "Type (ou type:Nom)",
	addlabel = "Ajouter une classe…",
	keylabel = "… ou saisir une classe, puis Entrée",
})






MRP.Settings.Register("mrp_gps", {
	key = "job_places_on", type = "bool", default = true,
	label = "Lieux des métiers sur la carte",
	help = "Chaque joueur voit sur la carte du GPS (téléphone) et dans « Mon métier » les lieux de son métier : PNJ acheteurs et vendeurs, coins et zones de récolte. " ..
		"Ils sont trouvés seuls dans l'éditeur de pose et parmi les entités du métier posées sur la carte.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_places_max", type = "number", default = 12, min = 1, max = 60, decimals = 0,
	label = "Lieux d'un même type, au plus",
	help = "Un type de lieu qui en compte davantage (30 conteneurs, 20 adresses de livraison) n'est pas montré de lui-même : ajoutez-le aux réglages des lieux pour le montrer.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_places_group", type = "number", default = 2000, min = 0, max = 8000, decimals = 0,
	label = "Regrouper les lieux proches",
	help = "Des lieux du même type plus proches que cette distance (en unités) ne font qu'un point, au milieu : les arbres d'une forêt, les filons d'une mine. 0 : jamais.",
})

 
MRP.Settings.Register("mrp_gps", {
	key = "job_card_on", type = "bool", default = true,
	label = "Guide « Où aller » à la prise d'un métier",
	help = "Le guide s'ouvre de lui-même, sur « Mon métier », quand un joueur prend un autre métier en cours de partie. À la connexion, il ne s'ouvre qu'une fois (voir « Ouvrir le guide aux premières connexions »). " ..
		"Le joueur qui coche « Ne plus l'ouvrir tout seul » ne le voit plus s'ouvrir, ni à la connexion ni à la prise d'un métier ; il se rouvre par sa touche, le menu C ou le F4.",
})

 
MRP.Settings.Register("mrp_gps", {
	key = "job_balise_on", type = "bool", default = true,
	label = "Point GPS à la prise d'un métier",
	help = "Le point GPS se pose de lui-même sur le lieu de travail le plus proche du métier pris, avec une ligne qui rappelle la touche de « Mon métier ». Il s'efface à l'arrivée, ou en recliquant « Retirer le point GPS ».",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_balise_premiere", type = "bool", default = true,
	label = "Point GPS : la première fois seulement",
	help = "Coché : le point se pose la première fois qu'un personnage prend ce métier, puis plus jamais. Décoché : à chaque prise du métier.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_balise_sans", type = "jobs", default = "citoyen", maxlen = 400,
	label = "Métiers sans point GPS à la prise",
	help = "Ces métiers ne reçoivent pas de point GPS en les prenant (le Citoyen n'a pas de lieu de travail). Leur guide « Où aller » reste là.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_zones_on", type = "bool", default = true,
	label = "Contour des zones de travail",
	help = "Les zones de forme connue (coins de pêche, sites de fouille, zones de chasse...) se dessinent au sol à l'approche, et le joueur est prévenu quand il y entre.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_zones_min", type = "number", default = 250, min = 0, max = 4000, decimals = 0,
	label = "Taille minimale d'une zone dessinée",
	help = "En unités : une zone plus petite (un étalage, une caisse) garde son repère mais ne se dessine pas au sol et n'annonce pas qu'on y entre.",
})

 
local function jobKindOptions()
	local data = MRP.Sync and MRP.Sync.Get("mrp_gps.poi")
	local out = {}

	for _, k in ipairs(istable(data) and istable(data.kinds) and data.kinds or {}) do
		if istable(k) and isstring(k.value) then out[#out + 1] = { value = k.value, label = k.label or k.value } end
	end

	return out
end

MRP.Settings.Register("mrp_gps", {
	key = "job_places", type = "rows", default = {},
	maxrows = 96, maxkey = 64,
	label = "Réglages des lieux des métiers",
	help = "Une ligne par type de lieu, ou par point posé avec le bouton ci-dessous. Métiers : ceux qui le voient, cochés dans la liste (aucun : ceux trouvés seuls). " ..
		"Nom : celui affiché (vide : le sien). Montrer décoché : retiré de la carte.",
	columns = {
		{ key = "metiers", label = "Métiers", type = "jobs", maxrows = 64, default = "", emptylabel = "Ceux trouvés seuls" },
		{ key = "nom", label = "Nom affiché", type = "text", maxlen = 40, default = "" },
		{ key = "montrer", label = "Montrer", type = "bool", default = true },
	},
	addlabel = "Régler un type de lieu…",
	emptylabel = "Aucun autre type de lieu",
	options = CLIENT and jobKindOptions or nil,
})

 
 
 
 
 
MRP.Settings.Register("mrp_gps", {
	key = "job_zones_kinds", type = "rows", default = { { key = "police.cellule", dessiner = false } },
	maxrows = 96, maxkey = 64,
	label = "Zones dessinées, par type de lieu",
	help = "Un type de lieu ajouté ici et décoché ne dessine plus sa zone au sol et n'annonce plus qu'on y entre (les cellules de police par défaut). Son repère reste sur la carte. Les types absents de la liste sont dessinés.",
	columns = {
		{ key = "dessiner", label = "Dessiner et annoncer", type = "bool", default = false },
	},
	addlabel = "Régler un type de lieu…",
	emptylabel = "Toutes les zones sont dessinées",
	options = CLIENT and jobKindOptions or nil,
})

 
MRP.Settings.Register("mrp_gps", {
	key = "town_on", type = "bool", default = true,
	label = "Guide « En ville » : les PNJ de la ville",
	help = "Les PNJ posés (commerces, services, emplois, illégal...) sur la carte du GPS et dans le guide Où aller : ceux de tous dans « En ville », ceux d'un métier (l'illégal pour le Citoyen, un PNJ d'emploi pour son métier) dans « Mon métier » de ce métier seulement. " ..
		"Trouvés seuls dans l'éditeur de pose et parmi les PNJ de la carte ; leur catégorie est devinée d'après leur addon, leur nom est le titre affiché au-dessus d'eux.",
})

local function townKindOptions()
	local data = MRP.Sync and MRP.Sync.Get("mrp_gps.poi")
	local out = {}

	for _, k in ipairs(istable(data) and istable(data.npcKinds) and data.npcKinds or {}) do
		if istable(k) and isstring(k.value) then out[#out + 1] = { value = k.value, label = k.label or k.value } end
	end

	return out
end

MRP.Settings.Register("mrp_gps", {
	key = "town_npcs", type = "rows", default = {},
	maxrows = 96, maxkey = 64,
	label = "Réglages des PNJ de la ville",
	help = "Une ligne par type de PNJ trouvé. Catégorie : devinée si on n'en choisit pas. " ..
		"Métiers : ceux qui le voient dans « Mon métier », cochés ; « Tous les métiers » pour tout le monde ; rien : trouvés seuls (l'illégal à ceux qui y ont droit, un PNJ d'emploi à son métier, un PNJ réservé à des métiers à ceux-là, le reste à tous). " ..
		"Nom : celui affiché (vide : le titre au-dessus du PNJ). Montrer décoché : caché de la carte et du guide (un PNJ secret).",
	columns = {
		{ key = "categorie", label = "Catégorie", type = "choice", default = "", choices = {
			{ value = "", label = "Devinée" }, { value = "public", label = "Services publics" }, { value = "sante", label = "Santé" },
			{ value = "banque", label = "Banque" }, { value = "commerce", label = "Commerce" }, { value = "vehicule", label = "Véhicules" },
			{ value = "emploi", label = "Emploi" }, { value = "loisirs", label = "Loisirs" }, { value = "illegal", label = "Illégal" },
			{ value = "autre", label = "Autre" },
		} },
		{ key = "metiers", label = "Métiers", type = "jobs", maxrows = 64, default = "", emptylabel = "Trouvés seuls" },
		{ key = "tous", label = "Tous les métiers", type = "bool", default = false },
		{ key = "nom", label = "Nom affiché", type = "text", maxlen = 40, default = "" },
		{ key = "montrer", label = "Montrer", type = "bool", default = true },
	},
	addlabel = "Régler un type de PNJ…",
	emptylabel = "Aucun autre type de PNJ",
	options = CLIENT and townKindOptions or nil,
})

MRP.Settings.Register("mrp_gps", {
	key = "town_card_on", type = "bool", default = true,
	label = "Ouvrir le guide aux premières connexions",
	help = "Le guide Où aller s'ouvre de lui-même, une seule fois par connexion, aux premières connexions de chaque personnage (sur « Mon métier » s'il y a des lieux, sinon « En ville »). Le joueur peut cocher « Ne plus l'ouvrir tout seul ».",
})

MRP.Settings.Register("mrp_gps", {
	key = "town_pick", type = "action",
	label = "Choisir les PNJ montrés",
	help = "La liste de tous les PNJ trouvés, par catégorie : décochez ceux qui ne doivent pas apparaître sur la carte du GPS ni dans le guide « En ville ».",
	button = "Ouvrir la liste", icon = "layers", variant = "primary",
	onClick = CLIENT and function() if MRP_GPS.OpenTownPicker then MRP_GPS.OpenTownPicker() end end or nil,
})

MRP.Settings.Register("mrp_gps", {
	key = "town_card_count", type = "number", default = 3, min = 1, max = 20, decimals = 0,
	label = "Premières connexions où le guide s'ouvre",
	help = "Par personnage, compté chez le joueur.",
})

MRP.Settings.Register("mrp_gps", {
	key = "job_place_here", type = "action",
	label = "Poser un lieu de métier ici",
	help = "Un point à l'endroit où vous vous tenez, pour les métiers choisis, avec son nom : une zone de récolte que rien ne marque sur la carte, par exemple. Il se retire de la liste des réglages.",
	button = "Poser ici", icon = "pin", variant = "primary",
	onClick = CLIENT and function() if MRP_GPS.PromptJobPlace then MRP_GPS.PromptJobPlace() end end or nil,
})

MRP.Settings.Register("mrp_gps", {
	key = "job_places_view", type = "action",
	label = "Lieux d'un métier",
	help = "Ce que voit un métier sur sa carte. Cliquer sur un lieu propose de le retirer.",
	button = "Voir", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() if MRP_GPS.OpenJobPlaces then MRP_GPS.OpenJobPlaces() end end or nil,
})

 
 
MRP.Settings.Register("mrp_gps", {
	key = "poi_filet", type = "number", default = 3, min = 2, max = 5, decimals = 1, suffix = " min",
	label = "Relevé de sécurité des lieux",
	help = "Les lieux de la carte (PNJ, lieux des métiers, stations) sont relevés dès qu'un objet de l'éditeur de pose, un réglage ou un PNJ change. " ..
		"Ce relevé de sécurité rattrape, à ce rythme, ce qu'aucun changement n'annonce, comme une zone de chasse retracée ou le titre d'un PNJ changé ailleurs. " ..
		"Chaque relevé coûte quelques millisecondes au serveur.",
})

MRP.Settings.Register("mrp_gps", {
	key = "trackers", type = "action",
	label = "Traceurs posés",
	help = "Chaque traceur de la carte : civil ou police, poseur, véhicule, batterie, écrit dans la console (mrp_gps_trackers).",
	button = "Afficher", icon = "target",
	onClick = CLIENT and function() RunConsoleCommand("mrp_gps_trackers") end or nil,
})

MRP.Settings.Register("mrp_gps", {
	key = "reload", type = "action",
	label = "Relire les tracés",
	help = "Recharge depuis la base les quartiers, rues et lieux de la map (mrp_gps_reload).",
	button = "Relire", icon = "refresh",
	onClick = CLIENT and function() RunConsoleCommand("mrp_gps_reload") end or nil,
})

MRP.Settings.Register("mrp_gps", {
	key = "darts", type = "action",
	label = "Lance-traceur et capsules",
	help = "Donne le lance-traceur s'il manque, remplit sa cassette et ajoute 8 capsules en réserve, sans passer par l'armurerie. " ..
		"Aussi : « Capsules GPS » dans le menu de spawn (ModernlyRP), à poser puis utiliser.",
	button = "Me les donner", icon = "target",
	onClick = CLIENT and function() RunConsoleCommand("mrp_gps_give_darts") end or nil,
})

