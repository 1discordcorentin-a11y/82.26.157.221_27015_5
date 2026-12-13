-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/sh_settings.lua



















MRP_NPCStore = MRP_NPCStore or {}

local CFG = MRP_NPCStore.Config

 
 
 
local COMMUNS = {}
for _, k in ipairs({ "rob_enabled", "rob_duration", "rob_bags", "rob_radius", "rob_cancel_on_leave", "rob_require_weapon", "rob_min_police", "rob_cooldown", "rob_global_cooldown", "rob_player_cooldown", "rob_disable_time", "rob_announce", "rob_wanted", "rob_wanted_time" }) do COMMUNS[k] = true end

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get(COMMUNS[key] and "mrp_vendor" or "mrp_npcstore", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
 

function MRP_NPCStore.UseDistance()    return num("use_distance", 160, 48, 512) end
function MRP_NPCStore.BuyDelay()       return num("buy_delay", 0.75, 0.1, 10) end
function MRP_NPCStore.MaxQuantity()    return math.floor(num("max_quantity", 10, 1, CFG.MaxStack)) end
function MRP_NPCStore.AllowDead()      return setting("allow_dead", false) == true end
function MRP_NPCStore.AllowArrested()  return setting("allow_arrested", false) == true end
function MRP_NPCStore.MaxOwned()     return math.floor(num("max_owned", 20, 0, 200)) end






function MRP_NPCStore.LegacyEnabled()      return setting("enabled", true) == true end
function MRP_NPCStore.LegacyDropDistance() return math.floor(num("drop_distance", 42, 16, 160)) end
function MRP_NPCStore.LegacyDropHeight()   return math.floor(num("drop_height", 46, 0, 128)) end

function MRP_NPCStore.ConfirmOver()    return math.floor(num("confirm_over", 5000, 0, CFG.MaxPrice)) end
function MRP_NPCStore.DefaultTitle()
	local title = MRP_NPCStore.CleanText(setting("npc_title", CFG.DefaultTitle), CFG.MaxName)

	return title ~= "" and title or CFG.DefaultTitle
end






















function MRP_NPCStore.HoursEnabled()
	return setting("open_hours_enabled", true) == true
end

function MRP_NPCStore.DefaultHours()
	if not MRP_NPCStore.HoursEnabled() then return nil, nil end
	if not MRP.Time or not isfunction(MRP.Time.ParseRange) then return nil, nil end

	local raw = setting("open_hours", "")

	if not isstring(raw) then return nil, nil end

	local from, to = MRP.Time.ParseRange(raw)

	return from, to
end

 
function MRP_NPCStore.DefaultHoursLabel()
	if not MRP.Time then return nil end

	return MRP.Time.RangeLabel(MRP_NPCStore.DefaultHours())
end

 
 
 

function MRP_NPCStore.RobEnabled()      return setting("rob_enabled", true) == true end
function MRP_NPCStore.RobDuration()     return num("rob_duration", 60, 5, 900) end
function MRP_NPCStore.RobRadius()       return num("rob_radius", 220, 64, 1024) end
function MRP_NPCStore.RobBags()         return math.floor(num("rob_bags", 5, 1, 20)) end
function MRP_NPCStore.RobCooldown()     return num("rob_cooldown", 900, 0, 7200) end
function MRP_NPCStore.RobGlobalCooldown() return num("rob_global_cooldown", 300, 0, 7200) end
function MRP_NPCStore.RobPlayerCooldown() return num("rob_player_cooldown", 1200, 0, 7200) end
function MRP_NPCStore.RobDisableTime()  return num("rob_disable_time", 300, 0, 3600) end
function MRP_NPCStore.RobMinPolice()    return math.floor(num("rob_min_police", 1, 0, 64)) end
function MRP_NPCStore.RobRequireWeapon() return setting("rob_require_weapon", true) == true end
function MRP_NPCStore.RobAnnounce()     return setting("rob_announce", false) == true end
function MRP_NPCStore.RobWanted()       return setting("rob_wanted", true) == true end
function MRP_NPCStore.RobWantedTime()   return num("rob_wanted_time", 300, 10, 3600) end
function MRP_NPCStore.RobCancelOnLeave() return setting("rob_cancel_on_leave", true) == true end

 
function MRP_NPCStore.RobReward()
	local low = math.floor(num("rob_reward_min", 2500, 0, CFG.MaxPrice))
	local high = math.floor(num("rob_reward_max", 7500, 0, CFG.MaxPrice))

	if high < low then low, high = high, low end

	return low, high
end


 
 
 
function MRP_NPCStore.RobJobAllowed(ply)
	if not IsValid(ply) then return false end
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end

	return not (ply.isCP and ply:isCP())
end

 
 
 
 

function MRP_NPCStore.EtalageReach()    return num("clerk_etalage_reach", 120, 48, 400) end
function MRP_NPCStore.CaisseReach()     return num("clerk_caisse_reach", 130, 48, 400) end
function MRP_NPCStore.ScanReach()       return num("clerk_scan_reach", 110, 48, 300) end
function MRP_NPCStore.PostRadius()      return num("clerk_post_radius", 180, 64, 1024) end
function MRP_NPCStore.PostGrace()       return num("clerk_post_grace", 10, 0, 120) end
function MRP_NPCStore.AbandonDistance() return num("clerk_abandon", 350, 100, 2000) end
function MRP_NPCStore.NPCPayDelay()     return num("clerk_npc_pay_delay", 1.5, 0, 10) end
function MRP_NPCStore.CartMax()
	return math.floor(num("clerk_cart_max", 20, 1, MRP_NPCStore.Clerk and MRP_NPCStore.Clerk.Limits.MaxCart or 40))
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_npcstore", "Épicier",
	"Le PNJ qui vend, et ce qu'on risque en le braquant.", "food")

local function register(def) MRP.Settings.Register("mrp_npcstore", def) end

 
 
MRP.Settings.PoseButton("mrp_npcstore")

 
MRP.Settings.Section("mrp_npcstore", "boutique", "Boutique")

 
 
register({
	key = "enabled", type = "bool", default = true, hidden = true,
	label = "Boutique ouverte",
})

 
 
register({
	key = "npc_title", type = "text", default = CFG.DefaultTitle, maxlen = CFG.MaxName,
	hidden = true,
	label = "Enseigne par défaut",
	help = "Le nom affiché au-dessus d'un PNJ posé sans nom propre.",
})

register({
	key = "open_hours_enabled", type = "bool", default = true,
	label = "Appliquer les horaires",
	help = "Décoché, plus aucune épicerie ne ferme à l'heure, y compris " ..
		"celles qui ont les leurs. La plage ci-dessous reste écrite : de " ..
		"quoi couvrir une soirée événement sans avoir à la retaper.",
})

register({
	key = "open_hours", type = "text", default = "", maxlen = 32,
	label = "Horaires d'ouverture",
	help = "Par exemple 08:00-22:00, ou 22h-6h pour une épicerie de nuit " ..
		"qui traverse minuit. Vide ou 24/24 : ouvert en permanence. L'heure " ..
		"est celle du jeu, pas celle du serveur. Un épicier peut aussi avoir " ..
		"les siens, dans sa fiche de l'éditeur de pose ({touche:@mrp_pose}).",
})

register({
	key = "use_distance", type = "number", default = 160,
	min = 48, max = 512, decimals = 0, suffix = " u",
	label = "Distance d'utilisation",
	help = "Au-delà, le serveur referme la boutique : c'est aussi ce qui " ..
		"empêche d'acheter à travers un mur depuis l'autre bout de la rue.",
})

register({
	key = "buy_delay", type = "number", default = 0.75,
	min = 0.1, max = 10, decimals = 2, suffix = " s",
	label = "Délai entre deux achats",
	help = "Un client qui enchaîne les achats spawne autant d'entités : " ..
		"ce délai est ce qui tient le serveur debout, pas une politesse.",
})

register({
	key = "max_quantity", type = "number", default = 10,
	min = 1, max = CFG.MaxStack, decimals = 0,
	label = "Quantité maximale par achat",
})

register({
	key = "drop_distance", type = "number", default = 42, hidden = true,
	min = 16, max = 160, decimals = 0, suffix = " u",
	label = "Distance de dépose",
})

register({
	key = "drop_height", type = "number", default = 46, hidden = true,
	min = 0, max = 128, decimals = 0, suffix = " u",
	label = "Hauteur de dépose",
})

register({
	key = "max_owned", type = "number", default = 20,
	min = 0, max = 200, decimals = 0,
	label = "Articles posés en même temps",
	help = "Tous produits confondus, par joueur. C'est le garde-fou contre " ..
		"le client qui vide son compte pour ensevelir la map. 0 : sans limite.",
})

register({
	key = "confirm_over", type = "number", default = 5000,
	min = 0, max = CFG.MaxPrice, decimals = 0, suffix = " $",
	label = "Confirmer au-delà de",
	help = "Une fenêtre de confirmation s'ouvre à partir de ce total. 0 : jamais.",
})

register({
	key = "allow_dead", type = "bool", default = false,
	label = "Acheter en étant mort",
})

register({
	key = "allow_arrested", type = "bool", default = false,
	label = "Acheter en étant arrêté",
})

MRP.Settings.Section("mrp_npcstore", "catalogue", "Catalogue")

register({
	key = "edit", type = "action",
	label = "Boutiques et catalogue",
	help = "Les boutiques (ouverture, dépose), leurs rayons, produits, prix et " ..
		"restrictions de métier. Chaque épicier choisit sa boutique dans sa " ..
		"fiche de l'éditeur de pose ({touche:@mrp_pose}).",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_NPCStore.OpenEditor() end or nil,
})


 
MRP.Settings.Section("mrp_npcstore", "braquage", "Braquage",
	"Durée, rayon, délais, policiers et avis de recherche : les réglages communs des commerces (onglet Vendeurs). "
		.. "Ici, le gain propre à l'épicier.")

register({
	key = "rob_reward_min", type = "number", default = 2500,
	min = 0, max = CFG.MaxPrice, decimals = 0, suffix = " $",
	label = "Gain minimum",
})

register({
	key = "rob_reward_max", type = "number", default = 7500,
	min = 0, max = CFG.MaxPrice, decimals = 0, suffix = " $",
	label = "Gain maximum",
	help = "Le gain est tiré entre les deux, puis réparti en liasses au sol.",
})

 
MRP.Settings.Section("mrp_npcstore", "commerce", "Employé de commerce",
	"Tenable, places, commission, fourchette de prix et clients PNJ se règlent boutique par boutique, " ..
		"dans la fiche de l'épicier, éditeur de pose ({touche:@mrp_pose}). Les caisses et les étalages se posent aussi depuis l'éditeur de pose.")

register({
	key = "clerk_etalage_reach", type = "number", default = 120, min = 48, max = 400, decimals = 0, suffix = " u",
	label = "Portée d'un étalage", help = "Distance à laquelle un client peut prendre sur un étalage.",
})

register({
	key = "clerk_caisse_reach", type = "number", default = 130, min = 48, max = 400, decimals = 0, suffix = " u",
	label = "Portée d'une caisse", help = "Pour la prendre, ou y poser son panier.",
})

register({
	key = "clerk_scan_reach", type = "number", default = 110, min = 48, max = 300, decimals = 0, suffix = " u",
	label = "Portée de la scannette",
})

register({
	key = "clerk_post_radius", type = "number", default = 180, min = 64, max = 1024, decimals = 0, suffix = " u",
	label = "Rayon du poste (minimum)",
	help = "Au-delà, le caissier a quitté sa caisse. Par boutique, le rayon couvre aussi ses étalages et sa réserve (fiche de l'épicier).",
})

register({
	key = "clerk_post_grace", type = "number", default = 10, min = 0, max = 120, decimals = 0, suffix = " s",
	label = "Délai avant le retour de l'épicier", help = "Hors de son poste plus longtemps, le caissier rend la caisse.",
})

register({
	key = "clerk_abandon", type = "number", default = 350, min = 100, max = 2000, decimals = 0, suffix = " u",
	label = "Client qui s'éloigne", help = "Au-delà, sa vente est annulée et il retrouve son panier.",
})

register({
	key = "clerk_cart_max", type = "number", default = 20, min = 1, max = 40, decimals = 0,
	label = "Articles par panier",
})

register({
	key = "clerk_npc_pay_delay", type = "number", default = 1.5, min = 0, max = 10, decimals = 1, suffix = " s",
	label = "Paiement d'un client PNJ", help = "Le temps qu'il sort sa carte.",
})

