-- oink.industries
-- lua source: addons/mrp_hangar/lua/mrp_hangar/sh_settings.lua













local H = MRP_Hangar
local Cfg = {}
H.Cfg = Cfg

H.UG = 1000000  
H.PRIV_MANAGE = "mrp_hangar_manage"

 
 
 
H.Items = {
	{ id = "hangar",   name = "Hangar de l'organisation", tier = 0, base = 8 },
	{ id = "printer1", name = "Imprimante, palier 1",     tier = 1, base = 1 },
	{ id = "printer2", name = "Imprimante, palier 2",     tier = 2, base = 1.5 },
	{ id = "printer3", name = "Imprimante, palier 3",     tier = 3, base = 1.65 },
	{ id = "tabac",    name = "Culture de tabac",         tier = 0, base = 1, side = true },
}
 
 
 
 
 
H.TabacLines = {
	{ id = "pots", name = "Pots de culture" },
	{ id = "etendoir", name = "Étendoir" },
	{ id = "machine", name = "Machine à cigarettes" },
}
H.TabacStart = { pots = 3, etendoir = 1, machine = 1 }
H.TabacMax = { pots = 12, etendoir = 3, machine = 3 }
 
 
 
H.TabacRow = 3
for row, base in ipairs({ 0.45, 0.6, 0.75 }) do
	local n = 3 + row * 3
	H.Items[#H.Items + 1] = { id = "tabac_pot" .. n, name = ("Tabac : %de rangée de pots"):format(row + 1), tier = 0, side = true,
		line = "pots", n = n, base = base }
end
H.Items[#H.Items + 1] = { id = "tabac_etendoir2", name = "Tabac : étendoir moyen", tier = 0, side = true, line = "etendoir", n = 2, base = 0.5 }
H.Items[#H.Items + 1] = { id = "tabac_etendoir3", name = "Tabac : grand étendoir", tier = 0, side = true, line = "etendoir", n = 3, base = 0.8 }
H.Items[#H.Items + 1] = { id = "tabac_machine2", name = "Tabac : machine semi-automatique", tier = 0, side = true, line = "machine", n = 2, base = 1 }
H.Items[#H.Items + 1] = { id = "tabac_machine3", name = "Tabac : ligne automatique", tier = 0, side = true, line = "machine", n = 3, base = 1.5 }
H.ItemById = {}
for i, it in ipairs(H.Items) do
	it.index = i
	H.ItemById[it.id] = it
end

 
function H.TabacLevel(h, line)
	local v = h and h.tabacLv and h.tabacLv[line]
	return math.Clamp(math.floor(tonumber(v) or H.TabacStart[line] or 1), H.TabacStart[line] or 1, H.TabacMax[line] or 1)
end

 
function H.TabacNext(h, line)
	local lv = H.TabacLevel(h, line)
	for _, it in ipairs(H.Items) do
		if it.line == line and it.n > lv then return it end    
	end
end

 
 
function H.ItemAlias(id)
	if H.ItemById[id] then return id end
	local n = tonumber(string.match(tostring(id), "^tabac_pot(%d+)$"))
	if n and n >= 4 and n <= 12 then return "tabac_pot" .. math.ceil(n / H.TabacRow) * H.TabacRow end
	return id
end
H.MaxTier = 3

local DEFAULTS = {
	enabled = true,
	rate1 = 6000, rate2 = 12000, rate3 = 20000,   
	mult2 = 1.3, mult3 = 1.5,                     
	period = 300,                                 
	cap_hours = 8,                                
	visit_hours = 6,                              
	idle = 600,                                   
	eclairage = 40,                               
}
H.Defaults = DEFAULTS

local function setting(key)
	local v = MRP.Settings and MRP.Settings.Get("mrp_hangar", key)
	if v == nil then return DEFAULTS[key] end
	return v
end

local function num(key, min, max)
	return math.Clamp(tonumber(setting(key)) or DEFAULTS[key], min, max)
end

function Cfg.Enabled() return setting("enabled") ~= false end
function Cfg.Rate(tier) return tier >= 1 and tier <= 3 and math.floor(num("rate" .. tier, 0, 1000000)) or 0 end
function Cfg.Period() return math.floor(num("period", 60, 3600)) end
function Cfg.CapSeconds() return math.floor(num("cap_hours", 1, 24) * 3600) end
function Cfg.VisitSeconds() return math.floor(num("visit_hours", 1, 72) * 3600) end
function Cfg.Idle() return math.floor(num("idle", 60, 3600)) end
function Cfg.Eclairage() return num("eclairage", 0, 100) / 100 end

 
function Cfg.Mult(n)
	if n <= 0 then return 0 end
	if n == 1 then return 1 end
	if n == 2 then return num("mult2", 1, 3) end
	return num("mult3", 1, 3)
end

 
function Cfg.Price(id)
	local it = H.ItemById[id]
	if not it then return nil end
	local base = math.floor(it.base * H.UG + 0.5)
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("organisation", id, base) end
	return base
end

 
function H.NextItem(hasHangar, tier)
	if not hasHangar then return H.Items[1] end
	local it = H.Items[(tier or 0) + 2]
	return it and not it.side and it or nil
end

 
function H.Owns(h, id)
	if id == "hangar" then return h ~= nil end
	if not h then return false end
	if id == "tabac" then return h.tabac == true end
	local it = H.ItemById[id]
	if it and it.line then return h.tabac == true and H.TabacLevel(h, it.line) >= it.n end
	return it ~= nil and it.tier > 0 and (h.tier or 0) >= it.tier
end

 
function H.Offers(h)
	if not h then return { H.Items[1] } end
	local out = {}
	local nx = H.NextItem(true, h.tier)
	if nx then out[#out + 1] = nx end
	if not h.tabac then
		out[#out + 1] = H.ItemById.tabac
	else
		 
		for _, l in ipairs(H.TabacLines) do
			local nx = H.TabacNext(h, l.id)
			if nx then out[#out + 1] = nx end
		end
	end
	return out
end

function H.FormatGold(ug)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end
	return (string.format("%.2f G", (ug or 0) / H.UG):gsub("%.", ","))
end

function H.FormatMoney(v)
	if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(v) end
	return tostring(v) .. " $"
end

 
if SERVER then MRP.RegisterPrivilege(H.PRIV_MANAGE, "superadmin", "Administrer les hangars des organisations") end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_hangar", "Hangar",
	"Le hangar des organisations : un grand repaire instancié, acheté en Gold par les membres, " ..
	"et son imprimante qui verse au coffre de l'organisation. Les prix se règlent dans la boutique " ..
	"(rayon Organisation).", "shield")

MRP.Settings.PoseButton("mrp_hangar",
	"Les digicodes d'entrée des hangars se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). " ..
	"Le rideau de hangar, lui, fait partie de la carte.")

local function reg(def) MRP.Settings.Register("mrp_hangar", def) end

reg({ key = "enabled", type = "bool", default = DEFAULTS.enabled,
	label = "Hangars ouverts", help = "Coupé : on n'entre plus, on n'achète plus, l'imprimante ne verse plus." })

MRP.Settings.Section("mrp_hangar", "imprimante", "Imprimante",
	"Ce qui tombe au coffre, par heure, coût de fonctionnement déjà retiré.")
for t = 1, 3 do
	reg({ key = "rate" .. t, type = "number", default = DEFAULTS["rate" .. t], min = 0, max = 1000000, decimals = 0,
		suffix = " $/h", label = ("Palier %d"):format(t), help = "Avec un seul membre actif en ligne." })
end
reg({ key = "mult2", type = "number", default = DEFAULTS.mult2, min = 1, max = 3, decimals = 2, suffix = " ×",
	label = "Deux membres actifs", help = "Multiplicateur du rendement quand deux membres sont en ligne." })
reg({ key = "mult3", type = "number", default = DEFAULTS.mult3, min = 1, max = 3, decimals = 2, suffix = " ×",
	label = "Trois membres actifs et plus", help = "Le plafond du multiplicateur." })
reg({ key = "period", type = "number", default = DEFAULTS.period, min = 60, max = 3600, decimals = 0, suffix = " s",
	label = "Entre deux versements", help = "Le coffre reçoit sa part à ce rythme." })
reg({ key = "cap_hours", type = "number", default = DEFAULTS.cap_hours, min = 1, max = 24, decimals = 1, suffix = " h",
	label = "Production par jour", help = "Heures de production au plus, sur 24 heures glissantes." })
reg({ key = "visit_hours", type = "number", default = DEFAULTS.visit_hours, min = 1, max = 72, decimals = 1, suffix = " h",
	label = "Passage exigé", help = "Sans membre passé au hangar depuis ce délai, l'imprimante s'arrête ; " ..
		"un membre la relance à son écran." })
reg({ key = "idle", type = "number", default = DEFAULTS.idle, min = 60, max = 3600, decimals = 0, suffix = " s",
	label = "Membre inactif", help = "Un membre sans signe de vie depuis ce délai ne fait pas tourner l'imprimante." })

MRP.Settings.Section("mrp_hangar", "ambiance", "Ambiance")
reg({ key = "eclairage", type = "number", default = DEFAULTS.eclairage, min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Éclaircir le hangar", help = "Le hangar reste lugubre, mais on doit voir dans les angles : relève les " ..
		"ombres de l'image tant qu'on est à l'intérieur. 0 : la lumière d'origine." })

MRP.Settings.Section("mrp_hangar", "gestes", "Gestes du staff")
local function action(key, label, help, button, icon, act, variant)
	reg({ key = key, type = "action", label = label, help = help, button = button, icon = icon,
		variant = variant or "secondary",
		onClick = CLIENT and function() if H.StaffAction then H.StaffAction(act) end end or nil })
end
action("a_list", "Les hangars", "Toutes les organisations qui ont un hangar, son palier, l'état de l'imprimante, " ..
	"et ceux qui sont mis de côté.", "Voir la liste", "layers", "list", "primary")
action("a_grant", "Offrir un hangar", "Donne un hangar à une organisation (geste commercial, remboursement). " ..
	"Son chef en devient le propriétaire.", "Choisir l'organisation", "star", "grant")
action("a_tabac", "Culture de tabac", "Donne ou retire la culture de tabac au hangar d'une organisation " ..
	"(geste commercial, remboursement). Les plants et les feuilles en cours sont gardés.",
	"Choisir l'organisation", "edit", "tabac")
action("a_tabac_lv", "Agrandir une culture de tabac", "Fixe le nombre de pots, l'étendoir ou la machine à cigarettes " ..
	"du hangar d'une organisation (geste commercial, remboursement, essai).", "Choisir l'organisation", "edit", "tabac_lv")
action("a_tier", "Régler l'imprimante", "Fixe le palier d'imprimante du hangar d'une organisation (0 à 3).",
	"Choisir l'organisation", "edit", "tier")
action("a_restart", "Relancer une imprimante", "Remet en marche l'imprimante arrêtée faute de passage.",
	"Choisir l'organisation", "refresh", "restart")
action("a_revoke", "Retirer un hangar", "Retire le hangar d'une organisation et ses améliorations. Rien n'est remboursé.",
	"Choisir l'organisation", "trash", "revoke", "danger")

