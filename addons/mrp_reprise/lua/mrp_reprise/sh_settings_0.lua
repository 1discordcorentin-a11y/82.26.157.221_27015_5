-- oink.industries
-- lua source: addons/mrp_reprise/lua/mrp_reprise/sh_settings.lua









local R = MRP_Reprise

R.ID = "mrp_reprise"

 
 
R.Priv = {
	voir       = MRP.RegisterPrivilege("mrp_reprise_voir", "admin",
		"Reprise après crash : voir les objets d'un joueur, leur état et leur historique"),
	rendre     = MRP.RegisterPrivilege("mrp_reprise_rendre", "admin",
		"Reprise après crash : relancer la restauration d'un objet"),
	rembourser = MRP.RegisterPrivilege("mrp_reprise_rembourser", "superadmin",
		"Reprise après crash : rembourser un objet à la main, au prix payé"),
	regler     = MRP.RegisterPrivilege("mrp_reprise_regler", "superadmin",
		"Reprise après crash : prendre un instantané à la demande"),
}

 
R.NetStaff  = MRP.Net.Register("mrp_reprise.Staff")    
R.NetListe  = MRP.Net.Register("mrp_reprise.Liste")    
R.NetJoueur = MRP.Net.Register("mrp_reprise.Joueur")   
R.NetAVous  = MRP.Net.Register("mrp_reprise.AVous")    

 
R.OP_VISE       = 1
R.OP_CHERCHE    = 2
R.OP_BILAN      = 3
R.OP_INSTANTANE = 4
R.OP_RENDRE     = 5
R.OP_REMBOURSER = 6
R.OP_JOURNAL    = 7
R.OP_BITS       = 4

 
R.J_LISTE      = 1
R.J_POSER      = 2
R.J_REMBOURSER = 3
R.J_BITS       = 3

MRP.Settings.Addon(R.ID, "Reprise après crash",
	"Après un crash du serveur, les joueurs retrouvent ce qu'ils avaient payé et posé : imprimantes et leurs améliorations, appareils, postes, matériel. Ce qui ne sait pas revenir est remboursé au prix payé.",
	"shield")

local function reg(def) MRP.Settings.Register(R.ID, def) end

local function staff(op, extra)
	net.Start(R.NetStaff)
		net.WriteUInt(op, R.OP_BITS)
		if extra then extra() end
	net.SendToServer()
end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer la reprise",
	help = "Décoché, plus rien n'est suivi ni rendu. Ce qui attend déjà son propriétaire reste en base et revient quand on recoche." })

MRP.Settings.Section(R.ID, "regles", "Les règles",
	"Choix de Daykew du 15/11/2026 : reprise après un crash seulement, délai de grâce de 15 minutes à la déconnexion, 7 jours pour revenir.")

reg({ key = "after_restart", type = "bool", default = false,
	label = "Aussi après un redémarrage normal",
	help = "Décoché, un redémarrage annoncé (5 h, Stop depuis le panel) reste un nouveau départ, comme avant. Coché, les objets survivent aussi à la nuit." })

 
 
 
reg({ key = "refund_nocrash", type = "bool", default = false,
	label = "Rembourser aussi sans crash",
	help = "Décoché, seul ce qu'un crash a fait perdre se rembourse. Un objet mis de côté à une déconnexion, à l'AFK ou à un changement de personnage revient en jeu, jamais en argent : si sa place est prise, le joueur le pose lui-même, et il est perdu au-delà du délai pour revenir. Coché, il se rembourse aussi au prix payé." })

 
 
 
reg({ key = "proprietes", type = "bool", default = false,
	label = "Rendre les propriétés après un crash",
	help = "Décoché, une propriété achetée repart libre après un crash, comme après un redémarrage ou une déconnexion : elle n'est ni rendue ni remboursée. Coché, la possession revient au propriétaire à sa connexion, sans frais." })

reg({ key = "grace_min", type = "number", default = 15, min = 0, max = 60, decimals = 0,
	label = "Délai de grâce à la déconnexion (min)",
	help = "Un joueur qui perd la connexion retrouve ses objets à leur place s'il revient dans ce délai ; au-delà, ils sont mis de côté et rendus à son retour. 0 : ils partent avec lui, comme avant." })

reg({ key = "delay_days", type = "number", default = 7, min = 1, max = 30, decimals = 0,
	label = "Délai pour revenir (jours)",
	help = "Un objet perdu dans un crash que son propriétaire ne vient pas reprendre dans ce délai lui est remboursé à sa connexion suivante. Un objet mis de côté sans crash est alors perdu." })

MRP.Settings.Section(R.ID, "garde_fous", "Garde-fous",
	"Un remboursement automatique au-delà de ces plafonds attend la décision d'un superadmin, dans la fenêtre des objets du joueur.")

reg({ key = "cap_line", type = "number", default = 500000, min = 10000, max = 10000000, decimals = 0,
	label = "Plafond par objet ($)",
	help = "Au-delà, l'objet n'est pas remboursé tout seul." })

reg({ key = "cap_player", type = "number", default = 1500000, min = 10000, max = 50000000, decimals = 0,
	label = "Plafond par joueur et par retour ($)",
	help = "Total des remboursements automatiques d'un joueur en une fois. Au-delà, le reste attend un superadmin." })

reg({ key = "tries", type = "number", default = 2, min = 1, max = 5, decimals = 0,
	label = "Essais de restauration",
	help = "Un objet dont la restauration a déjà été tentée ce nombre de fois (le serveur est retombé pendant) est remboursé au lieu d'être reposé." })

MRP.Settings.Section(R.ID, "instantane", "L'instantané",
	"Seuls les objets qui ont changé sont réécrits. Ce qui sort d'un objet (argent encaissé, produit vendu) est écrit sur-le-champ, quelle que soit la fréquence.")

reg({ key = "every_min", type = "number", default = 2, min = 1, max = 10, decimals = 0,
	label = "Fréquence (min)",
	help = "C'est aussi ce qu'un joueur peut perdre au pire en argent imprimé après un crash." })

MRP.Settings.Section(R.ID, "staff", "Gestes du staff")

reg({ key = "aimed", type = "action",
	label = "Objets du joueur visé",
	help = "Visez un joueur, ou un objet qui lui appartient, avant d'ouvrir ce menu : la liste de ses objets, leur prix, leur état et leur issue.",
	button = "Ouvrir", icon = "target",
	onClick = CLIENT and function() staff(R.OP_VISE) end or nil })

reg({ key = "search", type = "action",
	label = "Chercher un joueur",
	help = "Par son nom s'il est connecté, ou par son SteamID (STEAM_0:… ou 7656…) même hors ligne.",
	button = "Chercher", icon = "user",
	onClick = CLIENT and function()
		MRP.Prompt("Chercher un joueur", "Nom ou SteamID", function(value)
			staff(R.OP_CHERCHE, function() MRP.Net.WriteString(value, 64) end)
		end, { placeholder = "STEAM_0:1:84572317", confirmLabel = "Chercher" })
	end or nil })

reg({ key = "report", type = "action",
	label = "Bilan du dernier crash",
	help = "Combien d'objets sont revenus, combien ont été remboursés, combien attendent encore leur propriétaire.",
	button = "Voir", icon = "eye",
	onClick = CLIENT and function() staff(R.OP_BILAN) end or nil })

reg({ key = "snapshot", type = "action",
	label = "Prendre un instantané",
	help = "Réécrit tout de suite l'état de chaque objet suivi. Utile avant une manipulation risquée du serveur.",
	button = "Prendre", icon = "refresh",
	onClick = CLIENT and function() staff(R.OP_INSTANTANE) end or nil })

 

local function get(key, fallback)
	local v = MRP.Settings.Get(R.ID, key)
	if v == nil then return fallback end
	return v
end

local function num(key, fallback, lo, hi)
	return math.Clamp(math.floor(tonumber(get(key, fallback)) or fallback), lo, hi)
end

function R.Enabled()      return get("enabled", true) == true end
function R.AfterRestart() return get("after_restart", false) == true end
function R.Proprietes()   return get("proprietes", false) == true end
function R.RefundNoCrash() return get("refund_nocrash", false) == true end
function R.Grace()        return num("grace_min", 15, 0, 60) * 60 end
function R.Delay()        return num("delay_days", 7, 1, 30) * 86400 end
function R.CapLine()      return num("cap_line", 500000, 10000, 10000000) end
function R.CapPlayer()    return num("cap_player", 1500000, 10000, 50000000) end
function R.MaxTries()     return num("tries", 2, 1, 5) end
function R.Every()        return num("every_min", 2, 1, 10) * 60 end

