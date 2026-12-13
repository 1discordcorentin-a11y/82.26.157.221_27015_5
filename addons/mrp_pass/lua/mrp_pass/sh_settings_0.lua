-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/sh_settings.lua













MRP_Pass = MRP_Pass or {}

local CFG = MRP_Pass.Config

local ADDON = "mrp_pass"

MRP_Pass.PRIV_MANAGE = "mrp_pass_manage"

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_Pass.PRIV_MANAGE, "superadmin",
		"Passe de saison : éditer les paliers, offrir un Ultra de saison")
end

if not MRP.Settings then return end

MRP.Settings.Addon(ADDON, "Passe de saison",
	"Les paliers de la saison, le prix de l'Ultra et le rythme de progression.", "star")

MRP.Settings.Register(ADDON, {
	key = "enabled", type = "bool", default = true,
	label = "Passe ouvert",
	help = "Fermé, les points ne s'accumulent plus et l'Ultra ne s'achète plus. "
		.. "Les Ultra déjà payés le restent jusqu'à la fin de leur saison.",
})

MRP.Settings.Register(ADDON, {
	key = "edit", type = "action",
	label = "Paliers de la saison",
	help = "Le nom de la saison et, pour chaque palier, la récompense de la "
		.. "piste gratuite et celle de la piste Ultra.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() if MRP_Pass.OpenEditor then MRP_Pass.OpenEditor() end end or nil,
})

 
 
 
MRP.Settings.Register(ADDON, {
	key = "staff_ultras", type = "action",
	label = "Gérer les Ultras",
	help = "La liste de tous les Ultras de la saison et de la suivante, avec leur origine "
		.. "(payé, offert, rang). Offrir ou retirer un Ultra offert, même à un absent.",
	button = "Ouvrir", icon = "star", variant = "secondary",
	onClick = CLIENT and function() if MRP_Pass.OpenUltras then MRP_Pass.OpenUltras() end end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "vip_price", type = "number", default = 5,
	min = 0.1, max = 50, decimals = 1, step = 0.5, suffix = " G",
	label = "Prix de l'Ultra de saison",
	help = "Payé au coffre, pour une saison de " .. CFG.SeasonWeeks .. " semaines. "
		.. "La piste Ultra ne peut pas rendre plus de Gold que ce prix. Un changement "
		.. "vaut pour les achats suivants, jamais pour ceux déjà faits.",
})

MRP.Settings.Register(ADDON, {
	key = "tier_points", type = "number", default = 3600,
	min = 100, max = 100000, decimals = 0, step = 100,
	label = "Points par palier",
	help = "3 600 : environ 1 h 10 de jeu actif pour un joueur médian "
		.. "(3 000 XP par heure). 50 paliers font alors une soixantaine d'heures.",
})

MRP.Settings.Register(ADDON, {
	key = "week_cap", type = "number", default = 28000,
	min = 0, max = 1000000, decimals = 0, step = 1000,
	label = "Plafond de points par semaine",
	help = "Cumulatif : la semaine 3, on peut avoir trois plafonds. Une semaine "
		.. "d'absence se rattrape ; un acharné ne finit pas la saison en trois "
		.. "jours. 0 retire le plafond.",
})

MRP.Settings.Register(ADDON, {
	key = "xp_ratio", type = "number", default = 1,
	min = 0, max = 5, decimals = 2, step = 0.05,
	label = "Points par point d'XP",
	help = "L'XP gagnée en jouant (hors ajustement staff) donne des points de "
		.. "saison, comptée avant le rythme du serveur, le bonus d'XP Ultra et le "
		.. "niveau du joueur. mrp_level filtre déjà l'AFK et plafonne par heure.",
})

MRP.Settings.Register(ADDON, {
	key = "vip_rate", type = "number", default = 1.25,
	min = 1, max = 3, decimals = 2, step = 0.05, suffix = " ×",
	label = "Rythme du passe pour les Ultra",
	help = "Les points de saison d'un Ultra (XP et quêtes) sont multipliés par ce "
		.. "nombre, et son plafond hebdomadaire avec : il finit le passe plus tôt. "
		.. "Les points gagnés avant l'achat ne sont pas recomptés. 1,25 (Daykew, 15/11/2026) : "
		.. "le passe en ~48 h au lieu de ~60, comme le +25 % d'XP de l'Ultra. 1 : même rythme pour tous.",
})

MRP.Settings.Register(ADDON, {
	key = "quest_daily", type = "number", default = 300,
	min = 0, max = 20000, decimals = 0, step = 50,
	label = "Points par quête journalière",
})

MRP.Settings.Register(ADDON, {
	key = "quest_weekly", type = "number", default = 1500,
	min = 0, max = 50000, decimals = 0, step = 100,
	label = "Points par quête hebdomadaire",
})

MRP.Settings.Register(ADDON, {
	key = "quest_achievement", type = "number", default = 500,
	min = 0, max = 50000, decimals = 0, step = 50,
	label = "Points par palier de succès",
})

MRP.Settings.Register(ADDON, {
	key = "remind", type = "bool", default = true,
	label = "Rappeler la fin de l'Ultra",
	help = "Le renouvellement est manuel : le joueur est prévenu à la connexion "
		.. "dans les sept derniers jours, puis quand son Ultra a pris fin.",
})

 
 
 

local function get(key, fallback)
	local v = MRP.Settings.Get(ADDON, key)

	if v == nil then return fallback end

	return v
end

function MRP_Pass.Enabled() return get("enabled", true) == true end

 
function MRP_Pass.VIPPrice()
	local v = math.floor((tonumber(get("vip_price", 5)) or 5) * 1000000 + 0.5)

	 
	 
	 
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("vip", "season", v) or v end

	return v
end

function MRP_Pass.TierPoints()
	return math.max(100, math.floor(tonumber(get("tier_points", 3600)) or 3600))
end

function MRP_Pass.WeekCap()
	return math.max(0, math.floor(tonumber(get("week_cap", 28000)) or 0))
end

function MRP_Pass.XPRatio()
	return math.Clamp(tonumber(get("xp_ratio", 1)) or 1, 0, 5)
end

 
 
 
 
 
function MRP_Pass.VIPRate()
	return math.Clamp(tonumber(get("vip_rate", 1.25)) or 1.25, 1, 3)
end

function MRP_Pass.RateOf(ply)
	if IsValid(ply) and MRP.IsVIP(ply) then return MRP_Pass.VIPRate() end

	return 1
end

function MRP_Pass.QuestPoints(kind)
	return math.max(0, math.floor(tonumber(get("quest_" .. tostring(kind), 0)) or 0))
end

function MRP_Pass.RemindOn() return get("remind", true) == true end

 
 
 
 
function MRP_Pass.CapNow(t, ply)
	local cap = MRP_Pass.WeekCap()

	if cap <= 0 then return nil end

	return math.floor(cap * MRP_Pass.WeeksOpen(t) * (ply and MRP_Pass.RateOf(ply) or 1))
end

