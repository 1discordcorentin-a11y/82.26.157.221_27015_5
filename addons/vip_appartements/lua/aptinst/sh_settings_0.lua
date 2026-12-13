-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/sh_settings.lua
















AptInst.Cfg = AptInst.Cfg or {}

local Cfg = AptInst.Cfg
local C = AptInst.Config
local ID = "vip_appartements"

AptInst.SettingsID = ID

 
 
 

 
 
AptInst.PRIV_MODERATE = MRP.RegisterPrivilege("vip_appartements_moderate", "admin",
	"Appartements : entrer partout et modérer")

 
AptInst.PRIV_MANAGE = MRP.RegisterPrivilege("vip_appartements_manage", "superadmin",
	"Appartements : catalogue, attributions et instances")

 
 
 

MRP.Settings.Addon(ID, "Appartements",
	"Les appartements privés : ce qu'ils coûtent, qui y entre, ce qu'on peut y faire.",
	"home")

 
 
 
MRP.Settings.Defs[ID] = {}
MRP.Settings.Order[ID] = {}

local function reg(def) MRP.Settings.Register(ID, def) end

 
MRP.Settings.PoseButton(ID,
	"Les interphones de résidence se posent au mur, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}), " ..
	"enregistrés pour cette carte à chaque geste. Posé au menu Q ou déplacé au physgun, un interphone s'enregistre aussi tout seul.")

 

reg({ key = "catalog", type = "action",
	label = "Catalogue des appartements",
	help = "Prix en Gold, mise en vente, réservé aux VIP ou non, et nom affiché de chacun des dix appartements.",
	button = "Ouvrir le catalogue", icon = "edit", variant = "primary",
	onClick = CLIENT and function() AptInst.OpenCatalogEditor() end or nil })

reg({ key = "vip_groups", type = "groups", default = { "prestige", "ultra" },
	label = "Rangs VIP",
	help = "Ceux qui peuvent acheter et ouvrir les appartements marqués VIP dans le catalogue. Un VIP qui perd son rang garde ses appartements, mais verrouillés." })

reg({ key = "shop_text", type = "text", maxlen = 220,
	default = "Achetez votre appartement en Gold : il vous appartient pour toujours. Les duplex sont réservés aux VIP.",
	label = "Message de la boutique",
	help = "Affiché dans l'interphone au-dessus des appartements à vendre." })

reg({ key = "enabled", type = "bool", default = true,
	label = "Ouvrir les résidences",
	help = "Décoché, seuls les modérateurs entrent encore. Ceux qui sont déjà chez eux y restent." })

reg({ key = "staff_bypass", type = "bool", default = true,
	label = "Passe-droit des modérateurs",
	help = "Privilège vip_appartements_moderate (admin) : tous les styles, et l'entrée partout sans sonner." })

reg({ key = "residence_name", type = "text", default = "Résidence", maxlen = 40,
	label = "Nom de la résidence",
	help = "Titre du menu de l'interphone, de sa plaque et de l'écran de chargement." })

 

reg({ key = "empty_lifetime", type = "number", default = 60, min = 10, max = 900, decimals = 0,
	label = "Fermeture d'un appartement vide",
	help = "Secondes. Un appartement fermé perd tout ce qui y a été posé : c'est aussi le délai de grâce d'un propriétaire qui sort une minute." })

reg({ key = "max_allowed", type = "number", default = 30, min = 1, max = 60, decimals = 0,
	label = "Accès permanents par propriétaire",
	help = "Joueurs qu'un propriétaire autorise à entrer sans sonner, dans tous ses appartements." })

reg({ key = "terminal_distance", type = "number", default = 120, min = 60, max = 300, decimals = 0,
	label = "Portée d'un interphone",
	help = "Unités de jeu entre le joueur et l'interphone pour acheter, entrer ou sonner." })

reg({ key = "zone_radius", type = "number", default = 26, min = 16, max = 48, decimals = 0,
	label = "Cercles au sol",
	help = "Rayon en unités de jeu des cercles dessinés au sol, devant l'interphone et à l'armurerie : y entrer ouvre le menu." })

 

reg({ key = "ring_timeout", type = "number", default = 30, min = 10, max = 120, decimals = 0,
	label = "Durée d'un coup de sonnette",
	help = "Secondes pendant lesquelles le résident peut ouvrir." })

reg({ key = "ring_cooldown", type = "number", default = 10, min = 3, max = 120, decimals = 0,
	label = "Délai entre deux coups de sonnette",
	help = "Secondes, par visiteur. Évite qu'on harcèle un résident." })

 

reg({ key = "perma_max", type = "number", default = 2, min = 0, max = 10, decimals = 0,
	label = "Armes permanentes portées à la fois",
	help = "0 : pas de limite. Au-delà, le propriétaire choisit lesquelles à l'armurerie de son appartement ; les autres restent à son râtelier. Sans appartement, il porte son dernier choix, ou les premières achetées." })

 
 
 
 

reg({ key = "safe_cap", type = "number", default = 5, min = 0, max = 1000, decimals = 2,
	label = "Coffre : plafond sans rang VIP",
	help = "En Gold. Ce qu'un propriétaire sans rang VIP peut ranger dans le coffre de ses appartements." })
reg({ key = "safe_cap_prestige", type = "number", default = 25, min = 0, max = 1000, decimals = 2,
	label = "Coffre : plafond Prestige",
	help = "En Gold, pour le rang prestige (et ce qui en hérite)." })
reg({ key = "safe_cap_ultra", type = "number", default = 100, min = 0, max = 1000, decimals = 2,
	label = "Coffre : plafond Ultra",
	help = "En Gold, pour le rang ultra. Un joueur qui perd son rang garde son Gold et peut le sortir ; il ne peut plus en ajouter au-delà." })

 
 
 
AptInst.SafeUpgradeDefaults = {
	{ gain = 10, price = 50000 },
	{ gain = 15, price = 150000 },
	{ gain = 25, price = 400000 },
	{ gain = 50, price = 1000000 },
}
 
 
 
local paliersDepart = {}
for i, d in ipairs(AptInst.SafeUpgradeDefaults) do
	paliersDepart[i] = { key = tostring(i), gain = d.gain, price = d.price, actif = true }
end

reg({ key = "safe_paliers", type = "rows", default = paliersDepart, depart = true, maxrows = 12, maxkey = 4,
	label = "Coffre : paliers d'amélioration",
	help = "Dans l'ordre de la liste : chaque palier s'achète une fois, en $, et ajoute ses Gold au plafond du rang. "
		.. "Un palier désactivé (ou à 0 Gold) arrête la liste : ceux qui le suivent ne sont plus proposés.",
	addlabel = "Ajouter un palier",
	columns = {
		{ key = "gain", label = "Gold en plus", type = "number", min = 0, max = 1000, decimals = 2, default = 10 },
		{ key = "price", label = "Prix ($)", type = "number", min = 0, max = 100000000, decimals = 0, default = 50000 },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for i, d in ipairs(AptInst.SafeUpgradeDefaults) do
			local gain, price = ancien("safe_up_" .. i .. "_gain"), ancien("safe_up_" .. i .. "_price")
			if gain ~= nil or price ~= nil then vu = true end
			out[i] = { key = tostring(i), gain = tonumber(gain) or d.gain, price = tonumber(price) or d.price, actif = true }
		end
		return vu and out or nil
	end,
})

 

reg({ key = "prep_price_plans", type = "number", default = 15000, min = 0, max = 1000000, decimals = 0,
	label = "Prix : Plans des lieux", help = "En $." })
reg({ key = "prep_price_cameras", type = "number", default = 25000, min = 0, max = 1000000, decimals = 0,
	label = "Prix : Repérage des caméras", help = "En $." })
 
 
reg({ key = "prep_price_patrol", type = "number", default = 40000, min = 0, max = 1000000, decimals = 0,
	label = "Prix : Horaires de la patrouille", help = "En $." })
reg({ key = "prep_price_electric", type = "number", default = 60000, min = 0, max = 1000000, decimals = 0,
	label = "Prix : Contact électricien", help = "En $." })

 

reg({ key = "tour_enabled", type = "bool", default = true,
	label = "Visite avant achat",
	help = "Depuis la boutique, un joueur visite seul un appartement en vente, le temps d'un aperçu. Les garde-fous d'entrée s'appliquent." })

reg({ key = "tour_duration", type = "number", default = 30, min = 10, max = 120, decimals = 0,
	label = "Durée d'une visite",
	help = "Secondes. Le visiteur est ensuite ramené devant l'interphone, la boutique rouverte." })

reg({ key = "tour_cooldown", type = "number", default = 90, min = 0, max = 900, decimals = 0,
	label = "Délai entre deux visites",
	help = "Secondes, par joueur, comptées depuis le début de la visite précédente. Une visite n'est pas une cachette." })

 

reg({ key = "block_wanted", type = "bool", default = true,
	label = "Pas d'appartement pour les recherchés",
	help = "Recherché ou arrêté, on n'entre pas : un appartement n'est pas une cachette." })

reg({ key = "combat_delay", type = "number", default = 20, min = 0, max = 180, decimals = 0,
	label = "Délai après un combat",
	help = "Secondes sans avoir donné ni reçu de dégâts avant de pouvoir entrer. 0 : désactivé." })

reg({ key = "strip_weapons", type = "bool", default = true,
	label = "Armes rangées à l'entrée",
	help = "Le joueur entre les mains vides ; il retrouve ses armes, telles quelles, en sortant." })

reg({ key = "blocked_items", type = "classes", kind = "weapon", maxlen = 240, default = "mrp_heist_bag",
	label = "Objets qui interdisent l'entrée",
	help = "Les armes cochées. Par défaut, le sac de butin : on ne cache pas un braquage chez soi." })

reg({ key = "block_entities", type = "bool", default = true,
	label = "Pas d'achat F4 à l'intérieur",
	help = "Ni entité, cargaison, arme, véhicule, munitions ou nourriture, ni objet sorti de la poche." })

reg({ key = "block_spawn", type = "bool", default = true,
	label = "Pas de menu Q à l'intérieur",
	help = "Ni props, ni entités, ni armes, ni PNJ, ni véhicules, ni outils." })

 

reg({ key = "view_set", type = "action",
	label = "Vue des fenêtres",
	help = "Ce qu'on voit par les fenêtres des appartements : la ville photographiée depuis ce point. Placez-vous en l'air (noclip) en haut de l'immeuble, regardez vers où doivent donner les baies, puis cliquez.",
	button = "Poser la vue ici", icon = "camera", variant = "primary",
	onClick = CLIENT and function() RunConsoleCommand("aptinst_vue_poser") end or nil })

reg({ key = "view_align", type = "action",
	label = "Vue des fenêtres : orientation",
	help = "Depuis l'intérieur d'un appartement, regardez par sa baie principale puis cliquez : la ville vue en posant le point s'y retrouve. Les duplex partagent le même réglage ; le studio et le classique ont chacun le leur.",
	button = "Aligner sur mon regard", icon = "eye", variant = "secondary",
	onClick = CLIENT and function() RunConsoleCommand("aptinst_vue_aligner") end or nil })

reg({ key = "view_reset", type = "action",
	label = "Vue des fenêtres : autres choix",
	help = "Revenir au point prévu pour cette carte, ou remettre l'ancien ciel de GTA.",
	button = "Choisir…", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Choose("Vue des fenêtres", {
			{ label = "Point prévu pour cette carte", data = "defaut" },
			{ label = "Ancien ciel de GTA", data = "gta" },
		}, function(_, _, v) RunConsoleCommand("aptinst_vue_poser", v) end)
	end or nil })

reg({ key = "close_all", type = "action",
	label = "Fermer tous les appartements",
	help = "Tous les occupants sont raccompagnés et les objets posés disparaissent.",
	button = "Tout fermer", icon = "lock", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Fermer tous les appartements",
			"Tous les occupants sont raccompagnés là d'où ils venaient, et tout ce qui a été posé dans les appartements disparaît.",
			function() RunConsoleCommand("aptinst_closeall") end,
			{ variant = "danger", confirmLabel = "Tout fermer" })
	end or nil })

 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function text(key, fallback, max)
	local value = setting(key, fallback)

	if not isstring(value) then return fallback end

	value = MRP.CleanLine and MRP.CleanLine(value, max) or string.sub(value, 1, max)

	return value ~= "" and value or fallback
end

function Cfg.Enabled()          return setting("enabled", true) == true end
function Cfg.StaffBypass()      return setting("staff_bypass", true) == true end
function Cfg.ResidenceName()    return text("residence_name", "Résidence", 40) end
function Cfg.ShopText()         return text("shop_text", "", 220) end
function Cfg.EmptyLifetime()    return num("empty_lifetime", 60, 10, 900) end
function Cfg.MaxAllowed()       return math.floor(num("max_allowed", 30, 1, 60)) end
function Cfg.TerminalDistance() return num("terminal_distance", 120, 60, 300) end
function Cfg.ZoneRadius()       return num("zone_radius", 26, 16, 48) end
function Cfg.RingTimeout()      return num("ring_timeout", 30, 10, 120) end
function Cfg.RingCooldown()     return num("ring_cooldown", 10, 3, 120) end
function Cfg.BlockWanted()      return setting("block_wanted", true) == true end
function Cfg.CombatDelay()      return num("combat_delay", 20, 0, 180) end
function Cfg.BlockEntities()    return setting("block_entities", true) == true end
function Cfg.BlockSpawn()       return setting("block_spawn", true) == true end
function Cfg.PermaMax()         return math.floor(num("perma_max", 2, 0, 10)) end





local SAFE_RANKS = { { group = "ultra", key = "safe_cap_ultra", def = 100 }, { group = "prestige", key = "safe_cap_prestige", def = 25 } }
function Cfg.SafeCap(ply)
	local best = num("safe_cap", 5, 0, 1000)
	if IsValid(ply) then
		 
		 
		local ultra = (MRP.HasUltraAccess and MRP.HasUltraAccess(ply)) or (MRP.IsVIP and MRP.IsVIP(ply))
		if ultra then best = math.max(best, num("safe_cap_ultra", 100, 0, 1000)) end

		for _, r in ipairs(SAFE_RANKS) do
			local has = (ply.CheckGroup and ply:CheckGroup(r.group)) or string.lower(ply:GetUserGroup()) == r.group
			if has then best = math.max(best, num(r.key, r.def, 0, 1000)) end
		end
	end
	return math.floor(best * 1000000)
end





function Cfg.SafeUpgrades()
	local rows = MRP and MRP.Settings and MRP.Settings.Get and MRP.Settings.Get(ID, "safe_paliers")
	local out = {}

	if not istable(rows) then
		rows = {}
		for i, d in ipairs(AptInst.SafeUpgradeDefaults) do rows[i] = { gain = d.gain, price = d.price, actif = true } end
	end

	for _, row in ipairs(rows) do
		local gain = math.Clamp(tonumber(row.gain) or 0, 0, 1000)
		if row.actif == false or gain <= 0 then break end
		out[#out + 1] = { gain = math.floor(gain * 1000000), price = math.floor(math.Clamp(tonumber(row.price) or 0, 0, 100000000)) }
	end

	return out
end

 
 
 
function Cfg.PrepPrice(def)
	if def.currency == "gold" then
		local base = math.floor(num("prep_price_" .. def.id, 1, 0, 100) * 1000000)

		 
		if base > 0 and MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("preps", def.id, base) end

		return base
	end
	return math.floor(num("prep_price_" .. def.id, 15000, 0, 1000000))
end
function Cfg.TourEnabled()      return setting("tour_enabled", true) == true end
function Cfg.TourDuration()     return num("tour_duration", 30, 10, 120) end
function Cfg.TourCooldown()     return num("tour_cooldown", 90, 0, 900) end
function Cfg.StripWeapons()     return setting("strip_weapons", true) == true end

 
function Cfg.BlockedItems()
	local out = {}
	for piece in string.gmatch(tostring(setting("blocked_items", "mrp_heist_bag")), "[^,%s]+") do
		out[string.lower(piece)] = true
	end
	return out
end

 
function Cfg.VIPGroups()
	local out = {}
	local raw = setting("vip_groups", { "prestige", "ultra" })

	for _, g in ipairs(istable(raw) and raw or {}) do
		if isstring(g) and g ~= "" then out[#out + 1] = string.lower(g) end
	end

	return out
end

 
 
 
function AptInst.IsVIPRank(ply)
	if not IsValid(ply) then return false end
	if MRP.IsVIP and MRP.IsVIP(ply) then return true end
	if MRP.HasUltraAccess and MRP.HasUltraAccess(ply) then return true end

	for _, g in ipairs(Cfg.VIPGroups()) do
		if ply.CheckGroup and ply:CheckGroup(g) then return true end
		if string.lower(ply:GetUserGroup()) == g then return true end
	end

	return false
end

 
 
 
 
 
 
 
 

AptInst.CATALOG = "vip_appartements.catalog"

local UG = 1000000             
local MAX_PRICE = 9000000000   

local function styleDef(id)
	for _, s in ipairs(C.Styles) do
		if s.id == id then return s end
	end
	return AptInst.Procedural and AptInst.Procedural[id] or nil
end






local DEFAULT_PRICE = { studio = 1.5, classic = 2.25 }
local DUPLEX_PRICE = 3.75

function AptInst.DefaultEntry(id)
	local s = styleDef(id)
	local duplex = s and s.kind == "Duplex"

	return {
		sale = true,
		price = math.floor((DEFAULT_PRICE[id] or DUPLEX_PRICE) * UG + 0.5),
		vip = duplex and true or false,
		name = "",
	}
end

 
function AptInst.CleanCatalog(raw)
	local out = {}

	raw = istable(raw) and raw or {}

	for _, s in ipairs(C.Styles) do
		local r = raw[s.id]

		if istable(r) then
			local price = tonumber(r.price)

			if not price or price ~= price then price = AptInst.DefaultEntry(s.id).price end

			local name = isstring(r.name) and r.name or ""
			name = MRP.CleanLine and MRP.CleanLine(name, 32) or string.sub(name, 1, 32)

			out[s.id] = {
				sale = r.sale == true,
				vip = r.vip == true,
				price = math.Clamp(math.floor(price), 0, MAX_PRICE),
				name = name,
			}
		else
			out[s.id] = AptInst.DefaultEntry(s.id)
		end
	end

	return out
end

 
 
local cache, cacheSrc

function AptInst.Catalog()
	local raw

	if SERVER then
		raw = AptInst.CatalogData
	elseif MRP.Sync and MRP.Sync.Get then
		raw = MRP.Sync.Get(AptInst.CATALOG)
	end

	if not cache or raw ~= cacheSrc then
		cacheSrc = raw
		cache = AptInst.CleanCatalog(raw)
	end

	return cache
end








local function goldPrice(id, e)
	if not (e and e.sale and e.price > 0) then return nil end

	 
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("apartments", id, e.price) end

	return e.price
end

function AptInst.StyleGoldPrice(id)
	return goldPrice(id, AptInst.Catalog()[id])
end








function AptInst.StyleEntry(id)
	local e = AptInst.Catalog()[id]
	if not (e and e.sale and e.price > 0) then return e end

	local price = goldPrice(id, e)
	if price == e.price then return e end

	return {
		sale = price ~= nil,
		price = price or e.price,
		vip = e.vip,
		name = e.name,
	}
end

 
function AptInst.FormatPrice(ug)
	ug = math.floor(tonumber(ug) or 0)

	if ug <= 0 then return "Gratuit" end
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end

	return (string.format("%.4f G", ug / UG):gsub("%.", ","))
end

 
 
 

 
function AptInst.StyleName(id)
	local e = AptInst.StyleEntry(id)

	if e and e.name ~= "" then return e.name end

	local s = styleDef(id)

	return s and s.name or tostring(id or "?")
end

 
function AptInst.StyleKind(id)
	local s = styleDef(id)

	return s and s.kind or ""
end

 
function AptInst.StyleDesc(id)
	local s = styleDef(id)
	if not s then return "" end

	return s.desc or (C.KindDesc and C.KindDesc[s.kind]) or ""
end

 
function AptInst.StyleOffered(id)
	local e = AptInst.StyleEntry(id)

	return e ~= nil and e.sale
end

 
function AptInst.StyleVIP(id)
	local e = AptInst.StyleEntry(id)

	return e ~= nil and e.vip
end

 
function AptInst.DefaultStyle()
	return C.DefaultStyle
end

