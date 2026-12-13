-- oink.industries
-- lua source: addons/mrp_stats/lua/mrp_stats/sh_config.lua









local Stats = MRP_Stats
local ID = "mrp_stats"

Stats.ID = ID
Stats.NET_REQ  = "mrp_stats.Req"
Stats.NET_DATA = "mrp_stats.Data"
Stats.PRIV = "mrp_stats_view"

MRP.RegisterPrivilege(Stats.PRIV, "superadmin", "Voir et exporter les statistiques du serveur")

 
 
 
 
 
 
 

Stats.Modules = {
	{ id = "presence", label = "Audience",
	  desc = "Joueurs connectés chaque minute, joueurs uniques, nouveaux, sessions, rétention, langue du jeu.",
	  cost = "Un comptage par minute, deux écritures par session." },
	{ id = "jobs", label = "Métiers",
	  desc = "Temps passé dans chaque métier et nombre de prises de poste, par jour.",
	  cost = "Se greffe sur le comptage de l'audience." },
	{ id = "activity", label = "Activité RP",
	  desc = "Messages, morts, arrestations, avis de recherche, achats, contrats, crochetages ; plus les compteurs des autres addons.",
	  cost = "Une addition en mémoire par événement." },
	{ id = "economy", label = "Économie",
	  desc = "Photo quotidienne de l'argent en circulation (portefeuilles, banque, médiane, part des 10 % les plus riches) et flux du jour.",
	  cost = "Trois requêtes une fois par jour, une addition par mouvement d'argent." },
	{ id = "perf", label = "Performance",
	  desc = "Tickrate réel, pires ralentissements, mémoire Lua et redémarrages, par heure.",
	  cost = "Une soustraction par tick du serveur." },
	{ id = "site", label = "Tableau de bord du site",
	  desc = "Envoie les chiffres de l'audience (heures, joueurs du jour, premières visites, sessions) au tableau de bord du site, par mrp_discord.",
	  cost = "Une requête toutes les 5 minutes, après l'écriture en base, hors du fil du jeu." },
}

Stats.ModuleById = {}
for _, m in ipairs(Stats.Modules) do Stats.ModuleById[m.id] = m end

 
 
 
 
 
 

Stats.CountLabels = {
	["act.chat"]      = "Messages de chat",
	["act.deaths"]    = "Morts",
	["act.kills"]     = "Morts infligées par un joueur",
	["act.arrests"]   = "Arrestations",
	["act.wanted"]    = "Avis de recherche",
	["act.purchases"] = "Achats F4",
	["act.hits"]      = "Contrats exécutés",
	["act.lockpicks"] = "Crochetages réussis",
	["act.lotteries"] = "Loteries",
	["act.namechange"] = "Changements de nom RP",
	["eco.gain"]      = "Argent reçu (portefeuilles)",
	["eco.spend"]     = "Argent dépensé (portefeuilles)",
	["eco.salary"]    = "Salaires versés",
	["perf.restart"]  = "Redémarrages du serveur",
}

 
function Stats.ValidKey(key)
	return isstring(key) and #key >= 2 and #key <= 48 and key:match("^[%w_%.%-]+$") ~= nil
end

 
 
 

MRP.Settings.Addon(ID, "Statistiques",
	"Mesures d'audience et d'activité pour le staff et les sponsors. Chaque module s'éteint séparément.", "gauge")

MRP.Settings.Defs[ID] = {}
MRP.Settings.Order[ID] = {}

MRP.Settings.Register(ID, {
	key = "open", type = "action",
	label = "Tableau de bord",
	help = "Chiffres clés, courbes, modules et export CSV.",
	button = "Ouvrir les statistiques", icon = "gauge", variant = "primary",
	onClick = CLIENT and function() RunConsoleCommand("mrp_stats") end or nil,
})

for _, m in ipairs(Stats.Modules) do
	MRP.Settings.Register(ID, {
		key = "mod_" .. m.id, type = "bool", default = true,
		label = "Module " .. m.label,
		help = m.desc .. " Éteint : aucun hook, aucun minuteur.",
	})
end

MRP.Settings.Register(ID, {
	key = "budget_ms", type = "number", default = 25, min = 5, max = 250, decimals = 0,
	label = "Budget processeur par module",
	help = "En millisecondes par minute. Un module qui le dépasse trois minutes de suite s'éteint tout seul. 25 ms par minute, c'est 0,04 % du temps.",
})

function Stats.ModuleOn(id)
	return MRP.Settings.Get(ID, "mod_" .. id) ~= false
end

 
 
 
 
 
 
 
 

local floor = math.floor

 
local function daysFromCivil(y, m, d)
	if m <= 2 then y = y - 1 end
	local era = floor(y / 400)
	local yoe = y - era * 400
	local mp = (m + 9) % 12
	local doy = floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + floor(yoe / 4) - floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

 
local function lastSunday(y, m)
	local nextFirst = m == 12 and daysFromCivil(y + 1, 1, 1) or daysFromCivil(y, m + 1, 1)
	local last = nextFirst - 1
	local dow = (last + 4) % 7           
	return (last - dow) * 86400 + 3600
end

local dstCache = {}

 
function Stats.Offset(ts)
	local y = tonumber(os.date("!%Y", ts))
	local r = dstCache[y]

	if not r then
		r = { lastSunday(y, 3), lastSunday(y, 10) }
		dstCache[y] = r
	end

	return (ts >= r[1] and ts < r[2]) and 7200 or 3600
end

 
function Stats.Day(ts)
	ts = ts or os.time()
	return os.date("!%Y-%m-%d", ts + Stats.Offset(ts))
end

 
function Stats.HourOfDay(ts)
	return tonumber(os.date("!%H", ts + Stats.Offset(ts)))
end

 
function Stats.Midnight(ts)
	local off = Stats.Offset(ts)
	return floor((ts + off) / 86400) * 86400 - off
end

 
function Stats.DayStart(day)
	local y, m, d = tostring(day or ""):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not y then return nil end
	return Stats.Midnight(daysFromCivil(tonumber(y), tonumber(m), tonumber(d)) * 86400 + 12 * 3600)
end

 
function Stats.HourKey(ts)
	return floor(ts / 3600) * 3600
end

