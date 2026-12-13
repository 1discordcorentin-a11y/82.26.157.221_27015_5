-- oink.industries
-- lua source: addons/mrp_places/lua/mrp_places/sh_places.lua




local P = MRP_Places

P.ID = "mrp_places"

if not (MRP and MRP.Settings) then return end

local ID = P.ID

MRP.Settings.Addon(ID, "Places réservées",
	"Les dernières places du serveur, gardées pour le staff et l'Ultra.", "users")

local function reg(def) MRP.Settings.Register(ID, def) end

 
 
reg({
	key = "places", type = "number", default = 10, min = 0, max = 64, decimals = 0, suffix = " places",
	label = "Places réservées",
	help = "Les dernières places du serveur. Quand il ne reste qu'elles, seuls les groupes ci-dessous et "
		.. "l'Ultra entrent. 0 : aucune réserve.",
})

reg({
	key = "groupes", type = "groups", default = { "superadmin", "admin", "moderateur" }, maxrows = 16,
	label = "Groupes qui y ont droit",
	help = "Les rangs du staff qui entrent par la réserve.",
})

reg({
	key = "ultra", type = "bool", default = true,
	label = "L'Ultra y a droit",
	help = "Ultra de la saison (acheté ou offert) et rangs VIP permanents. Un Ultra déjà connecté n'est jamais "
		.. "expulsé pour faire de la place.",
})

reg({
	key = "expulser", type = "bool", default = true,
	label = "Faire de la place",
	help = "Serveur plein : quelqu'un qui a droit à la réserve fait sortir le dernier arrivé qui n'y a pas droit.",
})

MRP.Settings.Section(ID, "messages", "Messages", "Ce que lit le joueur refusé ou expulsé.")

reg({ key = "msg_bloque", type = "text", maxlen = 200,
	default = "Les dernières places sont réservées au staff et à l'Ultra. Réessayez dans quelques minutes.",
	label = "Réserve atteinte" })
reg({ key = "msg_expulse", type = "text", maxlen = 200,
	default = "Le serveur est plein et une personne qui dispose d'une place réservée arrive : vous étiez le dernier arrivé. Revenez dès qu'une place se libère.",
	label = "Expulsé pour faire de la place" })
reg({ key = "msg_aucune", type = "text", maxlen = 200,
	default = "Le serveur est plein et aucune place ne peut être libérée pour vous.",
	label = "Aucune place à libérer" })
reg({ key = "msg_plein", type = "text", maxlen = 200,
	default = "Le serveur est plein, places réservées comprises.",
	label = "Serveur plein" })

