-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_afk.lua




























MRP = MRP or {}
MRP.AFK = MRP.AFK or {}

local A = MRP.AFK

A.NW = "MRP.AFK"

 
function MRP.IsAFK(ply)
	return IsValid(ply) and ply:GetNW2Bool(A.NW, false) or false
end

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege("mrp_afk_exempt", "admin",
		"N'est jamais déconnecté pour inactivité (il reste noté absent)")
end

local Settings = MRP.Settings

if not Settings then return end

Settings.Addon("mrp_core", "Socle", "Ce que la lib impose a tous les addons.", "layers")

Settings.Section("mrp_core", "afk", "Absence (AFK)",
	"Un joueur qui ne touche à rien est noté absent, puis déconnecté.")

Settings.Register("mrp_core", {
	key = "afk_enabled", type = "bool", default = true,
	label = "Détecter les absents",
	help = "Sans touche, souris ni message pendant le délai, le joueur est noté absent. "
		.. "Le moindre geste le fait revenir.",
})

Settings.Register("mrp_core", {
	key = "afk_delay", type = "number", default = 10,
	min = 2, max = 60, decimals = 0, suffix = " min",
	label = "Absent au bout de",
})

Settings.Register("mrp_core", {
	key = "afk_menus", type = "bool", default = true,
	label = "Les menus comptent comme un geste",
	help = "Jouer au casino, aux fléchettes, dans un menu ou un écran à la souris, "
		.. "personnage immobile : le joueur n'est pas absent.",
})

Settings.Register("mrp_core", {
	key = "afk_voice", type = "bool", default = true,
	label = "La voix compte comme un geste",
	help = "Parler au micro garde le joueur présent. À couper si des absents "
		.. "restent notés présents par un micro ouvert.",
})

Settings.Register("mrp_core", {
	key = "afk_salary", type = "bool", default = true,
	label = "Pas de salaire en absence",
	help = "La paie reprend au retour du joueur.",
})

Settings.Register("mrp_core", {
	key = "afk_kick", type = "bool", default = true,
	label = "Déconnecter les absents",
	help = "Prévenu une minute avant. Libère la place pour ceux qui attendent.",
})

Settings.Register("mrp_core", {
	key = "afk_kick_delay", type = "number", default = 30,
	min = 5, max = 240, decimals = 0, suffix = " min",
	label = "Déconnecté au bout de",
	help = "Temps sans geste, absence comprise. Toujours au moins une minute après le délai d'absence.",
})

Settings.Register("mrp_core", {
	key = "afk_kick_min", type = "number", default = 0,
	min = 0, max = 128, decimals = 0, suffix = " joueurs",
	label = "Seulement à partir de",
	help = "Ne déconnecte que si le serveur compte au moins ce nombre de joueurs. 0 : toujours.",
})

Settings.Register("mrp_core", {
	key = "afk_staff", type = "bool", default = true,
	label = "Épargner le staff",
	help = "Les groupes qui ont l'accès « mrp_afk_exempt » (XGUI, ModernlyRP) restent connectés.",
})

