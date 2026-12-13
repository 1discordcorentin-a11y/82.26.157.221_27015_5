-- oink.industries
-- lua source: addons/mrp_nouveautes/lua/mrp_nouveautes/sh_settings.lua










MRP_News = MRP_News or {}

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_News.Priv, "admin", "Nouveautés : masquer, mettre à la une, ajouter un événement")
	MRP.RegisterPrivilege(MRP_News.PrivApprove, "superadmin",
		"Nouveautés : publier, réécrire ou refuser une ligne retenue avant publication")
end

MRP_News.Op = { ADD = 1, HIDE = 2, IMAGE = 3, UNE = 4, DELETE = 5, RELOAD = 6, PRICES = 7,
	PUBLISH = 8, REJECT = 9, REWRITE = 10 }

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local v = MRP.Settings.Get("mrp_nouveautes", key)

	if v == nil then return fallback end

	return v
end

function MRP_News.Enabled() return setting("enabled", true) ~= false end

function MRP_News.Days() return math.Clamp(tonumber(setting("days", 30)) or 30, 1, 120) end

function MRP_News.OpenDelay() return math.Clamp(tonumber(setting("open_delay", 3)) or 3, 0, 30) end

 
function MRP_News.ImageBase()
	local v = setting("image_base", "")

	return isstring(v) and string.Trim(v) or ""
end

if not MRP.Settings then return end

local S = MRP.Settings

S.Addon("mrp_nouveautes", "Nouveautés",
	"Le journal des changements montré aux joueurs à leur retour.", "bell")

S.Register("mrp_nouveautes", {
	key = "enabled", type = "bool", default = true,
	label = "Ouvrir à la connexion",
	help = "Un joueur qui revient voit ce qui a changé depuis sa dernière visite. "
		.. "Coupé, le journal reste dans le menu Échap.",
})

S.Register("mrp_nouveautes", {
	key = "days", type = "number", default = 30,
	min = 1, max = 120, decimals = 0, suffix = " jours",
	label = "Durée affichée",
	help = "Ce qui est plus ancien sort du journal (rien n'est effacé).",
})

S.Register("mrp_nouveautes", {
	key = "open_delay", type = "number", default = 3,
	min = 0, max = 30, decimals = 0, suffix = " s",
	label = "Délai avant ouverture",
	help = "Compté une fois le joueur en jeu, après la cinématique, l'écran de personnage et le tutoriel. "
		.. "Son rang parmi les autres fenêtres d'arrivée (compte Discord...) se règle dans mrp_config > Socle.",
})

S.Register("mrp_nouveautes", {
	key = "image_base", type = "text", default = "https://modernlyrp.fr/devlog/",
	maxlen = 200,
	label = "Adresse des images",
	help = "Une image notée « capture.png » dans un commit devient cette adresse suivie "
		.. "du nom. Le domaine doit figurer dans les hébergeurs d'images autorisés (mrp_core).",
})

S.Section("mrp_nouveautes", "gestes", "Le journal")

local function send(op, write)
	net.Start(MRP_News.Net.Admin)
		net.WriteUInt(op, 4)
		if write then write() end
	net.SendToServer()
end

MRP_News.SendOp = send

S.Register("mrp_nouveautes", {
	key = "list", type = "action",
	label = "Entrées du journal",
	help = "Tout ce qui passe par le journal, avec son statut (publiée, en attente, refusée, "
		.. "masquée, équipe) : masquer une ligne, la mettre à la une, lui poser une image.",
	button = "Ouvrir la liste", icon = "menu", variant = "primary",
	onClick = CLIENT and function() MRP_News.OpenAdmin() end or nil,
})

S.Register("mrp_nouveautes", {
	key = "approve", type = "action",
	label = "Lignes à approuver",
	help = "Ce que le déploiement a retenu (code, vocabulaire ou fichiers d'équipe) : publier, "
		.. "réécrire ou refuser. S'ouvre aussi seul à la connexion d'un superadmin. Sans décision, "
		.. "rien ne part aux joueurs.",
	button = "Approuver", icon = "check",
	onClick = CLIENT and function()
		if #MRP_News.PendingEntries() == 0 then return MRP.Notify("Aucune ligne en attente.", "info") end
		MRP_News.OpenApproval()
	end or nil,
})

S.Register("mrp_nouveautes", {
	key = "add_event", type = "action",
	label = "Annoncer un événement",
	help = "Une ligne « Événement » datée d'aujourd'hui, vue par tous à leur prochain passage.",
	button = "Ajouter", icon = "calendar",
	onClick = CLIENT and function() MRP_News.AskEntry("evenement") end or nil,
})

S.Register("mrp_nouveautes", {
	key = "preview", type = "action",
	label = "Voir la fenêtre",
	help = "Telle qu'un joueur la voit, avec tout le journal compté comme neuf.",
	button = "Aperçu", icon = "eye",
	onClick = CLIENT and function() MRP_News.Open({ preview = true }) end or nil,
})

S.Register("mrp_nouveautes", {
	key = "reload", type = "action",
	label = "Relire le journal des déploiements",
	help = "Le serveur le lit à son démarrage. Ce bouton reprend tout de suite ce que les "
		.. "derniers déploiements y ont ajouté.",
	button = "Relire", icon = "refresh",
	onClick = CLIENT and function() send(MRP_News.Op.RELOAD) end or nil,
})

S.Register("mrp_nouveautes", {
	key = "prices", type = "action",
	label = "Relever les prix maintenant",
	help = "Les prix de la boutique sont comparés tout seuls toutes les quinze minutes ; "
		.. "ceci le fait sans attendre.",
	button = "Relever", icon = "gold",
	onClick = CLIENT and function() send(MRP_News.Op.PRICES) end or nil,
})

