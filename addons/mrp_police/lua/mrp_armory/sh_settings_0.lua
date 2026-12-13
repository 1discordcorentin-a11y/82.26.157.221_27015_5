-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/sh_settings.lua












local A = MRP_Armory
local ID = "mrp_armory"

local function setting(key, fallback)
	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

 
 
 
 
 
local listCache = {}

local function commands(key, fallback)
	local raw = setting(key, fallback)

	if not isstring(raw) then return {} end

	local cached = listCache[key]
	if cached and cached.raw == raw then return cached.set end

	local out = {}

	for _, part in ipairs(string.Explode(",", raw)) do
		local cmd = string.lower(string.Trim(part))

		if cmd ~= "" then out[cmd] = true end
	end

	listCache[key] = { raw = raw, set = out }

	return out
end

 
 
 

function A.Enabled()          return setting("enabled", true) == true end
function A.ArmoryModel()      return A.CleanModel(setting("armory_model", "")) or A.DefaultArmoryModel end

function A.PoliceJobs()       return commands("police_jobs", "") end
function A.ConvoyJobs()       return commands("convoy_jobs", "convoyeur") end
function A.GuardJobs()        return commands("guard_jobs", "gardemaire") end
function A.ServiceRequired()  return setting("require_service", true) == true end
function A.MaxLoans()         return int("max_loans", 3, 1, 10) end
function A.SupplyCooldown()   return int("supply_cooldown", 120, 0, 3600) end
function A.SupplyArmor()      return int("supply_armor", 50, 0, 255) end

 
function A.ServiceAccessories()
	local rows = setting("service_acc", nil)
	return istable(rows) and rows or {}
end

 
function A.AmmoRefill()         return setting("ammo_refill", true) == true end
function A.AmmoRefillAll()      return setting("ammo_refill_weapons", "service") == "all" end
function A.AmmoRefillMags()     return int("ammo_refill_mags", 3, 1, 20) end
function A.AmmoRefillCooldown() return int("ammo_refill_cooldown", 60, 0, 3600) end
function A.RestockInterval()  return int("restock_interval", 600, 30, 7200) end

function A.AlertJobs()        return commands("alert_jobs", "chief, mayor") end
function A.HeavyJobs()        return commands("heavy_jobs", "swat") end
function A.AlertDuration()    return int("alert_duration", 600, 60, 3600) end
function A.AlertCooldown()    return int("alert_cooldown", 1800, 0, 14400) end

function A.RobEnabled()       return setting("rob_enabled", true) == true end
function A.MinPolice()        return int("min_police", 2, 0, 16) end
function A.HoldupTime()       return int("holdup_time", 10, 3, 60) end
function A.HoldupRange()      return int("holdup_range", 200, 80, 600) end
function A.OpenWindow()       return int("open_window", 90, 20, 600) end
function A.MaxBags()          return int("max_bags", 2, 1, 6) end
function A.RobCooldown()      return int("rob_cooldown", 1800, 0, 14400) end
function A.FailCooldown()     return int("fail_cooldown", 120, 0, 3600) end
function A.SafeDistance()     return int("safe_distance", 1500, 0, 8000) end
function A.BagLifetime()      return int("bag_lifetime", 1200, 120, 7200) end
function A.MarkerTime()       return int("marker_time", 300, 30, 1800) end

function A.RecoverXP()        return int("recover_xp", 150, 0, 5000) end
function A.RobberyXP()        return int("robbery_xp", 60, 0, 5000) end

 
 
 

MRP.Settings.Addon(ID, "Armurerie", "Armes de la police : prêt, stock, code rouge, braquage de l'armurerie", "shield")

local function reg(def) MRP.Settings.Register(ID, def) end

 
MRP.RegisterPrivilege(A.Privilege, "superadmin", "Éditer le catalogue de l'armurerie et poser les armureries")
MRP.RegisterPrivilege(A.AlertPrivilege, "admin", "Déclarer le code rouge sans en avoir le métier")

 
 
MRP.Settings.PoseButton(ID, "Les armureries se posent, se déplacent, se renomment, changent de modèle " ..
	"et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({
	key = "edit", type = "action",
	label = "Catalogue de l'armurerie",
	help = "Les armes prêtées : stock, munitions, métiers, grade, code rouge, place dans un sac de braquage.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() A.OpenEditor() end or nil,
})

 
reg({
	key = "restock", type = "action",
	label = "Remplir le stock",
	help = "Toutes les armes du catalogue reviennent à leur stock (mrp_armory_restock).",
	button = "Remplir", icon = "refresh",
	onClick = CLIENT and function() RunConsoleCommand("mrp_armory_restock") end or nil,
})

reg({
	key = "list", type = "action",
	label = "État de l'armurerie",
	help = "Armureries, stock, prêts, armes volées, écrits dans la console (mrp_armory_list).",
	button = "Afficher", icon = "info",
	onClick = CLIENT and function() RunConsoleCommand("mrp_armory_list") end or nil,
})

reg({
	key = "enabled", type = "bool", default = true,
	label = "Armurerie ouverte",
	help = "Coupé, plus aucune arme ne sort. Les armes déjà prêtées restent aux mains des policiers.",
})

reg({
	key = "armory_model", type = "text", default = "", maxlen = 120,
	label = "Modèle de l'armurier",
	help = "Le modèle de départ des armureries qui n'en ont pas reçu un dans l'éditeur de pose (sa fiche le change armurier par armurier). " ..
		"Vide : " .. A.DefaultArmoryModel .. ". Un modèle de joueur donne un PNJ animé, un prop un meuble. Il doit être présent chez tous les joueurs : un modèle de jeu tiers (CSS) s'affiche en ERROR chez qui ne l'a pas. Pris en compte à la prochaine pose ou au prochain redémarrage.",
})

reg({
	key = "police_jobs", type = "jobs", default = "", maxlen = 200,
	label = "Métiers qui accèdent à l'armurerie",
	help = "Vide : toute la police au sens de DarkRP (isCP), maire compris.",
})

reg({
	key = "convoy_jobs", type = "jobs", default = "convoyeur", maxlen = 200,
	label = "Métiers de l'armurerie des convoyeurs",
	help = "Ceux qui se servent aux armuriers posés avec le profil « Convoyeurs » (éditeur de pose). " ..
		"Ils n'ont accès qu'aux articles réservés à leur métier, sans prise de service.",
})

reg({
	key = "guard_jobs", type = "jobs", default = "gardemaire", maxlen = 200,
	label = "Métiers de l'armurerie de la garde du maire",
	help = "Ceux qui se servent aux armuriers posés avec le profil « Garde du maire » (éditeur de pose). " ..
		"Ils prennent leur service à cet armurier et n'ont accès qu'aux articles réservés à leur métier.",
})

reg({
	key = "require_service", type = "bool", default = true,
	label = "Armes prêtées en service seulement",
	help = "Hors service, l'armurier ouvre sur la prise de service et ne prête rien ; la fin du service rend toutes les armes. Sans effet pour un métier qui n'a pas de prise de service (mrp_tenues).",
})

reg({
	key = "max_loans", type = "number", default = 3, min = 1, max = 10,
	label = "Armes prêtées à la fois",
	help = "Par policier. Une arme rendue libère la place tout de suite.",
})

reg({
	key = "supply_cooldown", type = "number", default = 120, min = 0, max = 3600,
	label = "Délai entre deux ravitaillements (s)",
	help = "Le ravitaillement remet les munitions des armes prêtées à leur dotation, recharge le taser (3 cartouches) et remet le gilet au niveau de son grade.",
})

reg({
	key = "ammo_refill", type = "bool", default = true,
	label = "Reprendre des munitions de l'arme portée",
	help = "Onglet « Munitions » de l'armurerie : chaque arme portée qui prend des munitions a son bouton, qui remplit "
		.. "sa réserve jusqu'au plafond (la dotation du catalogue pour un prêt ou une arme du catalogue, sinon "
		.. "des chargeurs pleins, réglés ci-dessous). Le taser se recharge de même, jusqu'à son plafond (onglet Police).",
})

reg({
	key = "ammo_refill_weapons", type = "choice", default = "service",
	choices = {
		{ value = "service", label = "Armes de service : prêts, armes du métier, taser" },
		{ value = "all",     label = "Toutes les armes portées" },
	},
	label = "Munitions : armes concernées",
	help = "« Toutes » ouvre la reprise aux armes personnelles des policiers en service.",
})

reg({
	key = "ammo_refill_mags", type = "number", default = 3, min = 1, max = 20,
	label = "Munitions : chargeurs de réserve",
	help = "Pour une arme sans dotation au catalogue : la réserve est remplie jusqu'à ce nombre de chargeurs pleins.",
})

reg({
	key = "ammo_refill_cooldown", type = "number", default = 60, min = 0, max = 3600,
	label = "Munitions : délai par arme (s)",
	help = "Entre deux reprises de munitions d'une même arme, par policier.",
})

reg({
	key = "armor_grades", type = "action",
	label = "Armure par grade",
	help = "Le gilet remis à la prise de service et au ravitaillement : c'est l'armure de chaque grade, réglée dans l'onglet Grades (une seule valeur par grade). Il ne retire jamais d'armure.",
	button = "Ouvrir les grades", icon = "shield",
	onClick = CLIENT and function()
		if MRP_JobRanks and MRP_JobRanks.OuvrirEchelles then MRP_JobRanks.OuvrirEchelles() else A.OpenArmorEditor() end
	end or nil,
})

 
 
 
reg({
	key = "service_acc", type = "rows", depart = true, maxrows = 32, maxkey = 32,
	default = { { key = "balaclava", metiers = "swat, commandantswat", teinte = 0, actif = true } },
	label = "Accessoires de service",
	help = "Portés d'office de la prise de service à la fin du service, par-dessus les accessoires du joueur, "
		.. "sans rien lui donner. Ils ne s'enlèvent pas en service. Un emplacement déjà pris par la tenue du métier "
		.. "garde la pièce du métier.",
	addlabel = "Choisir un accessoire…",
	options = function()
		local out = {}
		local Acc = MRP_Accessories

		for _, item in ipairs(Acc and Acc.List and Acc.List() or {}) do
			if item.model then
				local slot = Acc.SlotNames and Acc.SlotNames[item.slot]
				out[#out + 1] = { value = item.id, label = slot and (item.name .. " (" .. string.lower(slot) .. ")") or item.name }
			end
		end

		return out
	end,
	columns = {
		{ key = "metiers", label = "Métiers", type = "jobs", maxlen = 200, default = "" },
		{ key = "teinte", label = "Teinte", type = "number", min = 0, max = 31, default = 0 },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

reg({
	key = "supply_armor", type = "number", default = 50, min = 0, max = 255,
	label = "Gilet des métiers sans grades",
	help = "Armure rendue au ravitaillement à un métier de l'armurerie qui n'a pas d'échelle de grades. 0 : pas de gilet.",
})

reg({
	key = "restock_interval", type = "number", default = 600, min = 30, max = 7200,
	label = "Réapprovisionnement : un exemplaire toutes les (s)",
	help = "Pour chaque arme sous son stock plein. Une arme volée puis retrouvée revient tout de suite.",
})

reg({
	key = "alert_jobs", type = "jobs", default = "chief, mayor", maxlen = 200,
	label = "Métiers qui déclarent le code rouge",
	help = "Le code rouge déverrouille les armes lourdes pour toute la police.",
})

reg({
	key = "heavy_jobs", type = "jobs", default = "swat", maxlen = 200,
	label = "Métiers armés lourds en permanence",
	help = "Ces métiers sortent les armes lourdes sans code rouge. Vide : personne.",
})

reg({
	key = "alert_duration", type = "number", default = 600, min = 60, max = 3600,
	label = "Durée du code rouge (s)",
})

reg({
	key = "alert_cooldown", type = "number", default = 1800, min = 0, max = 14400,
	label = "Délai entre deux codes rouges (s)",
	help = "Compté depuis la fin du précédent. Un code rouge permanent vaut un SWAT pour tout le monde.",
})

reg({
	key = "rob_enabled", type = "bool", default = true,
	label = "Braquage de l'armurerie",
	help = "L'armurier se braque en le tenant en joue. Coupé, il ignore les armes pointées sur lui.",
})

reg({
	key = "min_police", type = "number", default = 2, min = 0, max = 16,
	label = "Policiers connectés requis",
	help = "En dessous, l'armurier ne cède pas : personne ne pourrait défendre l'armurerie.",
})

reg({
	key = "holdup_time", type = "number", default = 10, min = 3, max = 60,
	label = "Durée de la mise en joue (s)",
	help = "Le temps de tenir l'armurier en joue avant qu'il ouvre la réserve. La police est prévenue dès le début.",
})

reg({
	key = "holdup_range", type = "number", default = 200, min = 80, max = 600,
	label = "Portée de la mise en joue (unités)",
	help = "Au-delà, l'armurier ne se sent pas menacé. 200 ≈ 4 m.",
})

reg({
	key = "open_window", type = "number", default = 90, min = 20, max = 600,
	label = "Réserve ouverte : temps pour se servir (s)",
	help = "Passé ce délai, ou si un policier arrive, l'armurier referme la réserve.",
})

reg({
	key = "max_bags", type = "number", default = 2, min = 1, max = 6,
	label = "Sacs par braquage",
	help = "Sacs que les braqueurs peuvent remplir à la réserve. La place d'un sac est celle de mrp_heist (8 : environ 4 armes).",
})

reg({
	key = "rob_cooldown", type = "number", default = 1800, min = 0, max = 14400,
	label = "Délai entre deux braquages (s)",
	help = "Par armurerie, compté depuis que la réserve s'est refermée.",
})

reg({
	key = "fail_cooldown", type = "number", default = 120, min = 0, max = 3600,
	label = "Délai après une mise en joue interrompue (s)",
	help = "Sans lui, viser l'armurier et baisser l'arme en boucle ferait sonner la police sans fin.",
})

reg({
	key = "safe_distance", type = "number", default = 1500, min = 0, max = 8000,
	label = "Distance pour ouvrir un sac (unités)",
	help = "Un sac posé au moins à cette distance de l'armurerie s'ouvre et laisse ses armes au sol. 1500 ≈ 28 m.",
})

reg({
	key = "bag_lifetime", type = "number", default = 1200, min = 120, max = 7200,
	label = "Sac jamais ouvert : retour au stock après (s)",
	help = "Compté depuis que le sac a été rempli. Ses armes rentrent à l'armurerie, le sac ne vaut plus rien.",
})

reg({
	key = "marker_time", type = "number", default = 300, min = 30, max = 1800,
	label = "Repère de l'alerte à l'écran de la police (s)",
})

reg({
	key = "recover_xp", type = "number", default = 150, min = 0, max = 5000,
	label = "XP d'une arme volée retrouvée",
	help = "Par sac saisi ou arme confisquée. Jamais d'argent : ce serait en créer.",
})

reg({
	key = "robbery_xp", type = "number", default = 60, min = 0, max = 5000,
	label = "XP des braqueurs à l'ouverture d'un sac",
})

