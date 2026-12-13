-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_centrale/sh_config.lua


















local C = MRP_Centrale
local ID = "mrp_centrale"

C.ID = ID
C.Privilege = "mrp_centrale_manage"
C.NetAnnonce = "mrp_centrale.Annonce"
C.NetStaff = "mrp_centrale.Staff"
C.NetListe = "mrp_centrale.Liste"

C.NumMax = 99           
C.AppMax = 12           
C.Ouvertures = 3

 
 
C.Types = {
	{ id = "appel911",   label = "Appel au 911",           code = "911",  sous = "Appel d'urgence",      prio = 2,
		nat = "appel d'urgence au 911," },
	{ id = "banque",     label = "Braquage de la banque",  code = "211",  sous = "Braquage en cours",    prio = 3,
		nat = "deux-onze en cours," },
	{ id = "bijouterie", label = "Bijouterie",             code = "211",  sous = "Braquage en cours",    prio = 3,
		nat = "deux-onze en cours," },
	{ id = "casino",     label = "Casino",                 code = "211",  sous = "Braquage en cours",    prio = 3,
		nat = "deux-onze en cours," },
	{ id = "magasin",    label = "Braquage d'un magasin",  code = "211",  sous = "Braquage d'un commerce", prio = 3,
		nat = "deux-onze, braquage d'un commerce,", delai = true },
	{ id = "tirs",       label = "Coups de feu",           code = "246",  sous = "Coups de feu signalés", prio = 3,
		nat = "coups de feu signalés,", delai = true },
	{ id = "agent",      label = "Agent à terre",          code = "999",  sous = "Agent à terre",        prio = 3,
		nat = "agent à terre, je répète, agent à terre," },
	{ id = "evasion",    label = "Évasion de cellule",     code = "4532", sous = "Évasion",              prio = 2,
		nat = "évasion signalée," },
	{ id = "corps",      label = "Scène de crime",         code = "187",  sous = "Corps découvert",      prio = 2,
		nat = "un-huit-sept, corps découvert,", fin = "legiste" },
}

C.TypeById = {}
for i, t in ipairs(C.Types) do t.order = i C.TypeById[t.id] = t end

 
 
 
 
C.Apportes = C.Apportes or {}

function C.AjouterType(t)
	if not istable(t) or not isstring(t.id) or #t.id > 40 or not string.match(t.id, "^[%w_]+$") then return nil end

	C.Apportes[t.id] = t

	local old = C.TypeById[t.id]
	if old == t then return t end
	if old then
		local order = old.order
		for k in pairs(old) do old[k] = nil end
		for k, v in pairs(t) do old[k] = v end
		old.order = order
		return old
	end

	C.Types[#C.Types + 1] = t
	t.order = #C.Types
	C.TypeById[t.id] = t

	return t
end

 
C.TextesFixes = {
	ouv_1 = "À toutes les unités,",
	ouv_2 = "Central à toutes les unités,",
	ouv_3 = "Unités disponibles,",
	prio_2 = "Code 2.",
	prio_3 = "Code 3.",
	fin_legiste = "Le légiste est demandé.",
	qua_rockford = "Rockford.",
}

 
 
C.LieuxDits = {
	lieu_banque = "à la banque,", lieu_casino = "au casino,", lieu_motel = "au motel,",
	lieu_mairie = "à la mairie,", lieu_hopital = "à l'hôpital,", lieu_concessionnaire = "chez le concessionnaire,",
	lieu_poste_de_police = "au poste de police,", lieu_caserne_de_pompiers = "à la caserne des pompiers,",
	lieu_dream_machine_garage = "au Dream Machine Garage,", lieu_rockford_jewelry = "à Rockford Jewelry,",
	lieu_rockford_eats = "au Rockford Eats,", lieu_7_eleven = "au 7-Eleven,", lieu_mines = "aux mines,",
	lieu_chantier = "au chantier,", lieu_point_de_vue_du_quai = "au point de vue du quai,",
	lieu_chantier_forestier = "au chantier forestier,",
}

 
local ACCENTS = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ç"] = "c", ["é"] = "e", ["è"] = "e", ["ê"] = "e",
	["ë"] = "e", ["î"] = "i", ["ï"] = "i", ["í"] = "i", ["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["ù"] = "u",
	["û"] = "u", ["ü"] = "u", ["ú"] = "u", ["ÿ"] = "y", ["œ"] = "oe", ["æ"] = "ae",
	["À"] = "a", ["Â"] = "a", ["Ç"] = "c", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o",
	["Ù"] = "u", ["Û"] = "u",
}

function C.Slug(name)
	local s = tostring(name or "")
	for from, to in pairs(ACCENTS) do s = string.Replace(s, from, to) end
	s = string.lower(s):gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
	return string.sub(s, 1, 40)
end

 
function C.FragValide(id)
	return isstring(id) and #id <= 48 and string.match(id, "^[%w_]+$") ~= nil
end

 
function C.Titre(t)
	if not t then return "" end
	return (t.code and t.code ~= "") and (t.code .. " - " .. t.sous) or t.sous
end

 
 
 

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(C.Privilege, "superadmin", "Centrale radio du R.P.D. : annonces d'essai et d'événement, file d'attente")
end

MRP.Settings.Addon(ID, "Centrale radio",
	"La voix de la centrale du R.P.D. : elle annonce aux agents en service, sur le canal Police du talkie, ce qui se passe et où.", "mic")

local function reg(def) MRP.Settings.Register(ID, def) end

local function staff(action, arg)
	net.Start(C.NetStaff)
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteString(arg or "", 16)
	net.SendToServer()
end

local function choisirType(titre, suite)
	local choix = {}
	for _, t in ipairs(C.Types) do choix[#choix + 1] = { label = t.label .. "  (" .. C.Titre(t) .. ")", data = t.id } end
	MRP.Choose(titre, choix, suite)
end

reg({ key = "enabled", type = "bool", default = true,
	label = "Centrale radio",
	help = "Coupée, plus aucune annonce ne part." })

MRP.Settings.Section(ID, "gestes", "Gestes du staff")

reg({ key = "act_essai", type = "action",
	label = "Annonce d'essai ici",
	help = "Choisir un type : l'annonce part à ta position, pour toi seul, sans passer par la file.",
	button = "Essayer", icon = "play", variant = "primary",
	onClick = CLIENT and function() choisirType("Annonce d'essai", function(id) staff("essai", id) end) end or nil })

reg({ key = "act_adresse", type = "action",
	label = "Lire l'adresse d'ici",
	help = "L'adresse que la centrale donnerait à ta position : numéro, rue, bien, lieu, quartier.",
	button = "Lire", icon = "search", variant = "secondary",
	onClick = CLIENT and function() staff("adresse") end or nil })

reg({ key = "act_evenement", type = "action",
	label = "Annonce d'événement",
	help = "Choisir un type : l'annonce part pour tous les agents en service, à l'endroit que tu vises.",
	button = "Annoncer", icon = "mic", variant = "secondary",
	onClick = CLIENT and function() choisirType("Annonce d'événement", function(id) staff("evenement", id) end) end or nil })

reg({ key = "act_vider", type = "action",
	label = "Vider la file",
	help = "Les annonces en attente sont abandonnées. Celle qui parle va au bout.",
	button = "Vider", icon = "close", variant = "danger",
	onClick = CLIENT and function() staff("vider") end or nil })

reg({ key = "act_sansvoix", type = "action",
	label = "Noms sans voix",
	help = "Rues, quartiers et lieux du GPS qui n'ont pas encore leur fragment de voix. La centrale les remplace par le quartier.",
	button = "Voir la liste", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() staff("sansvoix") end or nil })

reg({ key = "act_manifeste", type = "action",
	label = "Relire les voix",
	help = "Relit la liste des fragments publiés sur le site, après l'ajout d'un lot.",
	button = "Relire", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() staff("manifeste") end or nil })

MRP.Settings.Section(ID, "sources", "Ce qui déclenche une annonce")

for _, t in ipairs(C.Types) do
	reg({ key = "src_" .. t.id, type = "bool", default = true,
		label = t.label,
		help = C.Titre(t) .. ", Code " .. t.prio .. (t.delai and ". Part après un court délai tiré au hasard." or ".") })
end

reg({ key = "tirs_seuil", type = "number", default = 8, min = 1, max = 60, decimals = 0,
	label = "Coups de feu : tirs avant l'appel",
	help = "Nombre de tirs dans la même zone avant que la centrale soit prévenue. Un tir au silencieux compte pour un quart. 1 = chaque tir." })

reg({ key = "tirs_fenetre", type = "number", default = 30, min = 5, max = 180, decimals = 0,
	label = "Coups de feu : pendant (s)",
	help = "Les tirs plus anciens sortent de la jauge." })

reg({ key = "tirs_rayon", type = "number", default = 40, min = 5, max = 150, decimals = 0,
	label = "Coups de feu : rayon de la zone (m)",
	help = "Les tirs de plusieurs tireurs dans ce rayon s'additionnent : une fusillade remplit la jauge plus vite." })

reg({ key = "tirs_temoin", type = "number", default = 30, min = 5, max = 100, decimals = 0,
	label = "Coups de feu : distance du témoin (m)",
	help = "Annoncés seulement si quelqu'un d'étranger à la fusillade (passant, joueur qui ne tire pas) est à cette distance du tireur." })

reg({ key = "tirs_repit", type = "number", default = 300, min = 0, max = 1800, decimals = 0,
	label = "Coups de feu : répit après un appel (s)",
	help = "Après un appel, plus aucun appel de coups de feu dans la zone ni pour les mêmes tireurs, même s'ils bougent. 0 = pas de répit." })

reg({ key = "tirs_repit_rayon", type = "number", default = 100, min = 10, max = 300, decimals = 0,
	label = "Coups de feu : rayon du répit (m)",
	help = "Autour de l'endroit annoncé. Les tirs d'autres tireurs dans ce rayon ne relancent pas d'appel non plus." })

reg({ key = "delai_min", type = "number", default = 5, min = 0, max = 60, decimals = 0,
	label = "Délai avant l'annonce : au moins (s)",
	help = "Pour les sources sans alarme à elles (magasins, coups de feu). Banque, bijouterie et casino suivent leur propre alarme." })

reg({ key = "delai_max", type = "number", default = 20, min = 0, max = 120, decimals = 0,
	label = "Délai avant l'annonce : au plus (s)" })

MRP.Settings.Section(ID, "ecoute", "Qui entend")

reg({ key = "radio_requise", type = "bool", default = true,
	label = "Radio réglée sur un canal de police",
	help = "L'agent doit avoir son talkie allumé sur un des canaux ci-dessous. Pas d'appareil, pas de radio." })

reg({ key = "canaux", type = "text", default = "police, cmd, inter", maxlen = 80,
	label = "Canaux qui reçoivent la centrale",
	help = "Identifiants des canaux du talkie, séparés par des virgules (police, cmd, inter, ems…)." })

MRP.Settings.Section(ID, "file", "File d'attente et adresses")

reg({ key = "file_max", type = "number", default = 4, min = 1, max = 10, decimals = 0,
	label = "Annonces en attente, au plus" })

reg({ key = "attente_max", type = "number", default = 45, min = 10, max = 300, decimals = 0,
	label = "Attente au-delà de laquelle une annonce est abandonnée (s)" })

reg({ key = "doublon_delai", type = "number", default = 60, min = 0, max = 600, decimals = 0,
	label = "Doublons : même type au même endroit pendant (s)" })

reg({ key = "doublon_rayon", type = "number", default = 30, min = 5, max = 200, decimals = 0,
	label = "Doublons : rayon (m)" })

reg({ key = "portee_lieu", type = "number", default = 25, min = 0, max = 100, decimals = 0,
	label = "Lieu du GPS annoncé jusqu'à (m)",
	help = "Plus près d'un lieu du GPS (banque, casino…), la centrale le nomme avant l'adresse." })

reg({ key = "portee_rue", type = "number", default = 60, min = 10, max = 300, decimals = 0,
	label = "Rue la plus proche cherchée jusqu'à (m)",
	help = "Au-delà, la centrale ne donne que le quartier." })

reg({ key = "voix_url", type = "text", default = "https://modernlyrp.fr/centrale/voix/1/", maxlen = 200,
	label = "Adresse des fragments de voix",
	help = "Dossier du site qui porte les fichiers .ogg et manifeste.json." })

function C.Get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

 
function C.U(m) return (tonumber(m) or 0) / 0.01905 end

 
 
for _, t in pairs(C.Apportes) do C.AjouterType(t) end

