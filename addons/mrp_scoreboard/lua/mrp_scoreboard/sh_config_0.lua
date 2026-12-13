-- oink.industries
-- lua source: addons/mrp_scoreboard/lua/mrp_scoreboard/sh_config.lua











MRP_Scoreboard = MRP_Scoreboard or {}

local SB = MRP_Scoreboard

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 












SB.Actions = {
	



	{
		id = "goto", icon = "pin", label = "Se téléporter à lui",
		mod = "goto", anyTarget = true,
	},
	{
		id = "bring", icon = "arrowdown", label = "Le téléporter à moi",
		mod = "bring",
	},
	{
		id = "freeze", icon = "lock", label = "Geler / dégeler",
		mod = "freeze",
	},
	{
		id = "spectate", icon = "user", label = "Observer",
		mod = "spectate",
	},
	





	{
		id = "setteam", icon = "license", label = "Définir le métier",
		priv = "mrp_scoreboard_setteam", access = "admin", menu = true,
		desc = "Placer un joueur dans un métier, sans passer par le F4",
	},
	








	{
		id = "kick", icon = "logout", label = "Expulser", danger = true,
		mod = "kick",
	},
	{
		id = "ban", icon = "error", label = "Bannir", danger = true,
		mod = "ban",
	},
}

 
function SB.Action(id)
	for _, a in ipairs(SB.Actions) do
		if a.id == id then return a end
	end
end

 
SB.Privileges = {
	{ name = "mrp_scoreboard_info", access = "admin",
		desc = "Voir l'argent et les props des joueurs" },
	{ name = "mrp_scoreboard_cleanup", access = "admin",
		desc = "Nettoyer les props d'un joueur depuis le tableau" },
}

if MRP and MRP.RegisterPrivilege then
	for _, a in ipairs(SB.Actions) do
		if a.priv then MRP.RegisterPrivilege(a.priv, a.access, a.desc) end
	end

	for _, p in ipairs(SB.Privileges) do
		MRP.RegisterPrivilege(p.name, p.access, p.desc)
	end
end










function SB.Mod()
	local M = MRP_Admin and MRP_Admin.Mod

	if not istable(M) or not isfunction(M.Ready) or not M.Ready() then return nil end

	return M
end

 
function SB.BanMinutes()
	local n = MRP.Settings and MRP.Settings.Get("mrp_scoreboard", "ban_minutes")

	return math.max(0, math.floor(tonumber(n) or 0))
end

 
 
 
 
 
function SB.ModAllows(action, viewer, target)
	local M = SB.Mod()

	if not M or not action or not action.mod then return false end
	if not IsValid(viewer) or not IsValid(target) or viewer == target then return false end
	if not M.Can(viewer, action.mod) then return false end
	if not action.anyTarget and not M.CanTarget(viewer, target) then return false end

	if action.mod == "ban" then return M.CanBanFor(viewer, SB.BanMinutes()) end

	return true
end













function SB.AdminView(ply)
	ply = ply or (CLIENT and LocalPlayer() or nil)

	local A = MRP_Admin

	if not A or not isfunction(A.IsOnDuty) or not IsValid(ply) then return false end

	return A.IsOnDuty(ply) == true
end

 
 
 
 
 
 
 
 

 
 
SB.NW_PIONNIER = "mrp_scoreboard.pionnier"

 
 
 
function SB.PionnierUntil()
	local text = MRP.Settings and MRP.Settings.Get("mrp_scoreboard", "pionnier_until")
	local d, m, y = tostring(text or ""):match("^%s*(%d%d?)/(%d%d?)/(%d%d%d%d)%s*$")

	d, m, y = tonumber(d), tonumber(m), tonumber(y)
	if not d or m < 1 or m > 12 or d < 1 or d > 31 then return nil end

	return os.time({ year = y, month = m, day = d, hour = 23, min = 59, sec = 59 })
end

 
function SB.LevelSteps()
	local text = MRP.Settings and MRP.Settings.Get("mrp_scoreboard", "level_steps")
	local out, seen = {}, {}

	for n in tostring(text or ""):gmatch("%d+") do
		n = tonumber(n)

		if n and n > 0 and not seen[n] then
			seen[n] = true
			out[#out + 1] = n
		end
	end

	table.sort(out)

	return out
end

 
 
 

SB.Net = {
	Action = "mrp_scoreboard.Action",   
	Report = "mrp_scoreboard.Report",   
	Away = "mrp_scoreboard.Away",       
	AwayAsk = "mrp_scoreboard.AwayAsk",  
}

 
SB.AFK_LABEL = "AFK Farm"

 
 
 
 
 
 

if not (MRP and MRP.Settings) then return end

local Settings = MRP.Settings

Settings.Addon("mrp_scoreboard", "Tableau des joueurs",
	"La liste qui s'ouvre sur {touche:+showscores}, et ce qu'on peut y faire.", "users")

local function reg(def) Settings.Register("mrp_scoreboard", def) end

 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Utiliser le tableau ModernlyRP",
	help = "Décoché, le tableau d'origine de Garry's Mod revient",
})

reg({
	key = "title", type = "text", default = "ModernlyRP", maxlen = 48,
	label = "Titre affiché",
	help = "Le nom du serveur, en haut du tableau",
})

reg({
	key = "subtitle", type = "text", default = "", maxlen = 64,
	label = "Sous-titre",
	help = "Une ligne sous le titre. Vide, rien ne s'affiche",
})

reg({
	key = "show_logo", type = "bool", default = true,
	label = "Afficher le logo du serveur",
	help = "Le monogramme ModernlyRP, posé à gauche du titre",
})

reg({
	key = "group_jobs", type = "bool", default = true,
	label = "Regrouper par catégorie de métier (staff en poste)",
	help = "Les joueurs voient toujours une seule liste, sans métier : seul le staff en poste voit les groupes",
})

reg({
	key = "steam_name", type = "bool", default = false,
	label = "Afficher le pseudo Steam",
	help = "Plutôt que le nom RP donné par DarkRP",
})

reg({
	key = "show_job", type = "bool", default = true,
	label = "Afficher le métier (staff en poste)",
	help = "Les joueurs ne voient jamais le métier des autres dans le tableau",
})

 
 
 

 
 
 
reg({
	key = "ring_jobs_always", type = "jobs", default = "police, motard, acu, swat, commandantswat, chief, mayor", maxlen = 400,
	label = "Couleur du métier toujours visible pour ces métiers",
	help = "Seuls les métiers cochés sont entourés de la couleur de leur métier (tout le contour de la carte), pour tout le monde, staff compris (police et maire par défaut). Les autres métiers n'ont jamais de contour.",
})

reg({
	key = "ring_color_staff", type = "bool", default = true,
	label = "Couleur du métier pour le staff en poste",
	help = "La pastille de la colonne Métier, que seul le staff en poste voit, prend la couleur du métier.",
})

reg({
	key = "show_rank", type = "bool", default = true,
	label = "Afficher les tags",
	help = "Ultra, Pionnier, Booster, ancienneté, niveau, rangs et mentions : " ..
		"chacun se règle plus bas",
})

reg({
	key = "show_kd", type = "bool", default = true,
	label = "Afficher les éliminations et les morts",
})

reg({
	key = "show_ping", type = "bool", default = true,
	label = "Afficher la latence",
})

reg({
	key = "show_count", type = "bool", default = true,
	label = "Afficher le nombre de connectés",
	help = "Le compteur en bas du tableau",
})

 
 
reg({
	key = "show_afk", type = "bool", default = true,
	label = "Montrer les joueurs en AFK Farm",
	help = "Grisés, tout en bas de la liste. Décoché, ils n'apparaissent pas dans le tableau",
})

 

reg({
	key = "show_money", type = "bool", default = true,
	label = "Afficher l'argent d'un joueur",
	help = "Dans le panneau qui se déplie sous sa ligne",
})

reg({
	key = "show_props", type = "bool", default = true,
	label = "Afficher le nombre de props d'un joueur",
})

reg({
	key = "info_public", type = "bool", default = false,
	label = "Argent et props visibles par tous",
	help = "Décoché, seuls les détenteurs de « mrp_scoreboard_info » les voient",
})

 

reg({
	key = "report_mode", type = "choice", default = "chat",
	choices = {
		{ value = "none", label = "Pas de bouton signaler" },
		{ value = "chat", label = "Écrire une commande dans le chat" },
		{ value = "staff", label = "Prévenir le staff en jeu" },
		{ value = "url",  label = "Ouvrir un site web" },
	},
	label = "Bouton « Signaler »",
	help = "Ce que fait le bouton posé sur la ligne d'un joueur",
})

reg({
	key = "report_command", type = "text", default = "/report", maxlen = 32,
	label = "Commande de signalement",
	help = "Écrite dans le chat en mode « commande ». Le pseudo est ajouté après",
})

reg({
	key = "report_url", type = "text", default = "", maxlen = 160,
	label = "Adresse du formulaire",
	help = "Ouverte en mode « site web »",
})

 

reg({
	key = "ban_minutes", type = "number", default = 120, min = 0, max = 43200,
	label = "Durée d'un bannissement (minutes)",
	help = "0 bannit définitivement. Un rang dont le plafond ULX est plus court " ..
		"(Modérateur : 3 jours) ne voit pas le bouton",
})

reg({
	key = "ban_reason", type = "text", default = "Banni depuis le tableau des joueurs",
	maxlen = 96, label = "Motif du bannissement",
})

reg({
	key = "kick_reason", type = "text", default = "Expulsé depuis le tableau des joueurs",
	maxlen = 96, label = "Motif de l'expulsion",
})

 
 
 
 

reg({
	key = "tag_ultra", type = "bool", default = true,
	label = "Tag Ultra",
	help = "Sur les joueurs Ultra (saison ou permanent). Il porte le nom du grade réglé dans le Socle",
})

reg({
	key = "tag_pionnier", type = "bool", default = true,
	label = "Tag Pionnier",
	help = "Sur ceux dont la première connexion date d'avant la fin de la période ci-dessous. Gardé à vie",
})

reg({
	key = "pionnier_until", type = "text", default = "21/12/2026", maxlen = 10,
	label = "Pionnier : première connexion jusqu'au",
	help = "Date au format JJ/MM/AAAA, journée comprise. Le premier mois après l'ouverture du 21/11/2026",
})

reg({
	key = "tag_nouveau", type = "bool", default = true,
	label = "Tag Nouveau",
	help = "Sur un joueur qui commence, pour qu'on le repère et qu'on l'accueille",
})

reg({
	key = "nouveau_hours", type = "number", default = 3, min = 1, max = 100, suffix = " h",
	label = "Nouveau : moins de",
	help = "Temps de jeu cumulé sous lequel un joueur porte le tag Nouveau",
})

reg({
	key = "tag_veteran", type = "bool", default = true,
	label = "Tag Vétéran",
})

reg({
	key = "veteran_hours", type = "number", default = 200, min = 10, max = 10000, suffix = " h",
	label = "Vétéran : à partir de",
	help = "Temps de jeu cumulé à partir duquel un joueur porte le tag Vétéran",
})

reg({
	key = "tag_level", type = "bool", default = true,
	label = "Tag de niveau",
	help = "« Niveau 50 » : le plus haut palier atteint, jamais le niveau exact",
})

reg({
	key = "level_steps", type = "text", default = "25, 50, 100", maxlen = 64,
	label = "Paliers de niveau",
	help = "Séparés par des virgules. Sous le premier palier, pas de tag",
})

 

reg({
	key = "ranks", type = "grouplist", default = {}, maxrows = 24,
	label = "Rangs mis en avant",
	help = "L'intitulé et la couleur affichés à droite du nom. Un rang absent " ..
		"de cette liste n'affiche rien",
})

reg({
	key = "tags", type = "pairlist", default = {}, maxrows = 48,
	maxkey = 32, maxlen = 96, lowerkey = true,
	label = "Mentions personnelles",
	valuelabel = "Tags (séparés par des virgules)",
	addlabel = "Ajouter un joueur…",
	keylabel = "… ou saisir un SteamID, puis Entrée",
	allowfree = true,
	help = "Des tags remis à un joueur précis, par son SteamID, séparés par des " ..
		"virgules. Chacun peut commencer par un emoji du tchat : « :trophy: Gagnant " ..
		"d'Halloween, :handshake: Partenaire » (trophée par défaut). Ils remplacent son rang",
	options = CLIENT and function()
		local out = {}

		for _, ply in ipairs(player.GetAll()) do
			out[#out + 1] = {
				value = string.lower(ply:SteamID()),
				label = ply:Nick(),
				suggest = ply:Nick(),
			}
		end

		return out
	end or nil,
})

