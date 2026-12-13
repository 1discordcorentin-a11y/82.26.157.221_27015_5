-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/sh_settings.lua











local P = MRP_Printer
local ID = "mrp_printer"

MRP.Settings.Addon(ID, "Imprimantes", "Imprimantes à billets : production, vol, saisie par la police", "money")

local function reg(def) MRP.Settings.Register(ID, def) end

 
MRP.RegisterPrivilege(P.Privilege, "superadmin", "Éditer et poser les imprimantes")

reg({
	key = "edit", type = "action",
	label = "Types d'imprimantes",
	help = "Créer un type, changer sa couleur, son rendement, son prix, celui de chacune de ses améliorations (overclock, réserve, blindage, silencieux, alertes), sa recharge et sa réparation, et le mettre en vente au F4.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() P.OpenEditor() end or nil,
})

reg({
	key = "spawn", type = "action",
	label = "Poser une imprimante",
	help = "Pour un essai ou un événement : une machine du catalogue, gratuite et à votre nom, posée là où vous regardez.",
	button = "Choisir…", icon = "printer", variant = "secondary",
	onClick = CLIENT and function()
		local list = P.Catalog()

		if #list == 0 then return MRP.Notify("Le catalogue est vide.", "warning") end

		local choices = {}
		for i, t in ipairs(list) do choices[i] = { label = t.name, icon = "printer" } end

		MRP.Choose("Poser une imprimante", choices, function(index)
			local t = list[index]
			if not t then return end

			net.Start("mrp_printer.Spawn")
				MRP.Net.WriteString(t.id, 32)
			net.SendToServer()
		end)
	end or nil,
})

reg({
	key = "enabled", type = "bool", default = true,
	label = "Production active",
	help = "Coupé, toutes les machines s'arrêtent d'imprimer sans être retirées.",
})

reg({
	key = "cycle", type = "number", default = 10, min = 5, max = 60,
	label = "Durée d'un cycle (s)",
	help = "Les revenus du catalogue sont exprimés par cycle. La grille de la charte est calée sur 10 s.",
})

reg({
	key = "category", type = "text", default = "Imprimantes", maxlen = 32,
	label = "Catégorie du F4",
	help = "Rubrique où les imprimantes sont vendues.",
})

reg({
	key = "max_total", type = "number", default = 0, min = 0, max = 30,
	label = "Plafond global par joueur",
	help = "Toutes gammes confondues. 0 : seul le maximum de chaque type compte (choix de la charte, 11.3).",
})

reg({
	key = "steal", type = "bool", default = true,
	label = "Piratage",
	help = "Un autre joueur peut vider la réserve en restant devant l'écran.",
})

reg({
	key = "steal_time", type = "number", default = 8, min = 3, max = 30,
	label = "Durée du piratage (s)",
})

reg({
	key = "seize", type = "bool", default = true,
	label = "Saisie par la police",
	help = "Un policier retire la machine ; la réserve est détruite, pas versée (charte, 4).",
})

reg({
	key = "seize_time", type = "number", default = 4, min = 1, max = 20,
	label = "Durée de la saisie (s)",
})

reg({
	key = "seize_xp", type = "number", default = 150, min = 0, max = 2000,
	label = "XP d'une saisie",
	help = "Versée au policier comme action de métier. Jamais d'argent : un raid détruit la monnaie.",
})

reg({
	key = "explode", type = "bool", default = true,
	label = "Explosion à la destruction",
	help = "Une machine détruite blesse ce qui l'entoure.",
})

reg({
	key = "battery_alert", type = "number", default = 15, min = 0, max = 50,
	label = "Seuil d'alerte batterie (%)",
})

reg({
	key = "vip_groups", type = "groups", default = {},
	label = "Rangs à production majorée",
	help = "En plus des VIP (statut VIP du socle, VIP de saison du passe compris), qui le sont toujours.",
})

reg({
	key = "vip_mult", type = "number", default = 1.2, min = 1, max = 1.35, decimals = 2,
	label = "Majoration VIP",
	help = "Plafonnée à ×1,35 par la charte (9).",
})

reg({
	key = "remote", type = "bool", default = true,
	label = "Pilotage à distance",
	help = "Autorise le futur smartphone à consulter les machines et à les allumer ou les éteindre.",
})

reg({
	key = "rack", type = "bool", default = true,
	label = "Rack en vente",
	help = "Le meuble qui porte six machines, encaisse les dégâts à leur place et recharge tout d'un coup.",
})

reg({
	key = "rack_price", type = "number", default = 25000, min = 0, max = 1000000,
	label = "Prix du rack ($)",
	help = "25 000 $ dans la charte (11.3).",
})

reg({
	key = "rack_health", type = "number", default = 400, min = 50, max = 5000,
	label = "Points de vie du rack",
})

reg({
	key = "rack_repair", type = "number", default = 7500, min = 0, max = 1000000,
	label = "Réparation complète du rack ($)",
	help = "Payée au prorata des dégâts.",
})

reg({
	key = "rack_recharge", type = "number", default = 70, min = 0, max = 100,
	label = "Recharge groupée à partir de (%)",
	help = "Le rack recharge tout d'un coup dès qu'une machine descend à ce niveau. 70 % : au plus tôt toutes les 20 minutes (charte, 11.3).",
})

reg({
	key = "steam", type = "bool", default = true,
	label = "Jets de vapeur",
	help = "De temps en temps, une machine qui imprime se refroidit d'un coup : panache et sifflement (coupé par le silencieux).",
})

reg({
	key = "steam_min", type = "number", default = 3, min = 1, max = 30,
	label = "Vapeur : délai minimal (min)",
})

reg({
	key = "steam_max", type = "number", default = 7, min = 1, max = 60,
	label = "Vapeur : délai maximal (min)",
})

 
 
 

local function get(key) return MRP.Settings.Get(ID, key) end

local function num(key, lo, hi, def)
	local v = tonumber(get(key))
	if not v or v ~= v then return def end
	return math.Clamp(v, lo, hi)
end

function P.Enabled() return get("enabled") ~= false end
function P.Cycle() return num("cycle", 5, 60, 10) end
function P.StealEnabled() return get("steal") ~= false end
function P.StealTime() return num("steal_time", 3, 30, 8) end
function P.SeizeEnabled() return get("seize") ~= false end
function P.SeizeTime() return num("seize_time", 1, 20, 4) end
function P.SeizeXP() return math.floor(num("seize_xp", 0, 2000, 150)) end
function P.Explodes() return get("explode") ~= false end
function P.BatteryAlert() return num("battery_alert", 0, 50, 15) end
function P.MaxTotal() return math.floor(num("max_total", 0, 30, 0)) end
function P.RemoteEnabled() return get("remote") ~= false end
function P.RackEnabled() return get("rack") ~= false end
function P.SteamEnabled() return get("steam") ~= false end

 
function P.SteamDelay()
	local lo = num("steam_min", 1, 30, 3)
	local hi = math.max(lo, num("steam_max", 1, 60, 7))
	return math.Rand(lo, hi) * 60
end

 
function P.LoopSound()
	return P.LoopSounds[1]
end
function P.RackPrice() return math.floor(num("rack_price", 0, 1000000, 25000)) end
function P.RackHealth() return math.floor(num("rack_health", 50, 5000, 400)) end
function P.RackRepair() return math.floor(num("rack_repair", 0, 1000000, 7500)) end
function P.RackThreshold() return num("rack_recharge", 0, 100, 70) end

 
function P.RackDef(model)
	return P.Racks[model or ""] or P.Racks[P.RackModel]
end

function P.CategoryName()
	local name = get("category")
	if not isstring(name) or name == "" then return "Imprimantes" end
	return MRP.CleanLine and MRP.CleanLine(name, 32) or name
end

 
function P.Multiplier(ply)
	if not IsValid(ply) then return 1 end

	if MRP.HasUltraAccess(ply) then return num("vip_mult", 1, 1.35, 1) end

	local groups = get("vip_groups")
	if not istable(groups) or #groups == 0 then return 1 end

	local group = string.lower(ply:GetUserGroup() or "")

	for _, g in ipairs(groups) do
		if g == group then return num("vip_mult", 1, 1.35, 1) end
	end

	return 1
end

 
function P.IsPolice(ply)
	return IsValid(ply) and ply.isCP ~= nil and ply:isCP() == true
		and not (ply.isMayor and ply:isMayor())
end

