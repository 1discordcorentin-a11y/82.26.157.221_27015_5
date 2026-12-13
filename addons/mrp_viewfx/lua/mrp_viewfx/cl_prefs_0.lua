-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_prefs.lua











MRP_ViewFX = MRP_ViewFX or {}

local GROUP = "Vue"

local PREFS = {
	{ id = "bob", default = 1,
		label = "Balancement de la tête",
		help = "La caméra suit vos pas en vue à la première personne" },
	{ id = "bob_reduced", default = 0,
		label = "Balancement atténué",
		help = "Moitié moins de mouvement, pour ceux que ça gêne" },
	{ id = "fire", default = 1,
		label = "Recul de la caméra au tir",
		help = "Petit dézoom et secousse à chaque coup tiré. La visée n'en dépend pas" },
	{ id = "sprint", default = 1,
		label = "Champ de vision élargi en courant",
		help = "La vue s'ouvre un peu au sprint et se referme à l'arrêt" },
	{ id = "focus", default = 1,
		label = "Concentration en longue salve",
		help = "La vue se resserre et s'assombrit quand on tient la détente longtemps" },
	{ id = "kills", default = 1,
		label = "Moments forts des kills",
		help = "Headshot, Triple kill, Revanche... en petits tampons en haut de l'écran" },
	{ id = "hit", default = 1,
		label = "Réaction aux impacts reçus",
		help = "La tête part du côté du tireur, le bord de l'écran rougit" },
	{ id = "near", default = 1,
		label = "Balles qui frôlent",
		help = "Claquement, secousse et léger flou quand une balle passe tout près" },
	{ id = "tp_left", default = 0,
		label = "Troisième personne : épaule gauche",
		help = "La caméra passe derrière l'épaule gauche au lieu de la droite" },
	{ id = "lowhealth", default = 1,
		label = "Effets de santé basse",
		help = "Couleurs ternies, bords assombris et battement de cœur quand vous êtes blessé" },
}

local cvars = {}

for _, p in ipairs(PREFS) do
	local name = "mrp_viewfx_" .. p.id

	cvars[p.id] = CreateClientConVar(name, tostring(p.default), true, false, p.label, 0, 1)
end








local PREFS_VERSION = 2
local cvVersion = CreateClientConVar("mrp_viewfx_prefs_version", "0", true, false,
	"Version des choix de vue deja migres", 0)

if cvVersion:GetInt() < PREFS_VERSION then
	RunConsoleCommand("mrp_viewfx_bob", "1")
	RunConsoleCommand("mrp_viewfx_prefs_version", tostring(PREFS_VERSION))
end

 
function MRP_ViewFX.Pref(id)
	local cv = cvars[id]

	return cv ~= nil and cv:GetBool()
end

if MRP and MRP.Keys then
	for i, p in ipairs(PREFS) do
		MRP.Keys.Option({
			id = "viewfx_" .. p.id, group = GROUP, order = i * 10,
			label = p.label, help = p.help,
			convar = "mrp_viewfx_" .. p.id, default = p.default,
		})
	end
end

