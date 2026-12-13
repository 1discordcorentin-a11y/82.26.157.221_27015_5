-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/sh_settings.lua






















MRP_Level = MRP_Level or {}

local CFG = MRP_Level.Config

 
 
function MRP_Level.SourceCap(source)
	local rows = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_level", "plafonds_source")

	if not istable(rows) then
		local cap = CFG.SourceCap[source]
		return cap and math.min(cap, CFG.HourlyCap) or nil
	end

	for _, r in ipairs(rows) do
		if r.key == source then
			return math.Clamp(math.floor(tonumber(r.plafond) or 0), 0, CFG.HourlyCap)
		end
	end
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_level", "Niveaux et expérience",
	"Le rythme auquel on progresse, et ce qui le fait avancer.", "star")

MRP.Settings.Register("mrp_level", {
	key = "rate",
	type = "number",
	default = 1,
	min = 0.25, max = 3, decimals = 2, step = 0.05,
	label = "Rythme général",
	help = "Multiplie tout ce qui est gagné, quelle qu'en soit la source. " ..
		"C'est le réglage d'un week-end double XP : il ne touche pas au " ..
		"coût des niveaux, donc personne ne voit son niveau bouger.",
})

 
 
local SOURCES = {
	{ value = "kill",   label = "Combat (éliminations)" },
	{ value = "active", label = "Présence active" },
	{ value = "darkrp", label = "Police DarkRP (arrestation, libération, mandat)" },
	{ value = "job",    label = "Métiers" },
	{ value = "event",  label = "Événements" },
	{ value = "quest",  label = "Quêtes et succès" },
	{ value = "pass",   label = "Passe de saison" },
}

local function plafondsDepart()
	local out = {}
	for _, s in ipairs(SOURCES) do
		local cap = CFG.SourceCap[s.value]
		if cap then out[#out + 1] = { key = s.value, plafond = cap } end
	end
	return out
end

MRP.Settings.Register("mrp_level", {
	key = "plafonds_source", type = "rows", default = plafondsDepart(), depart = true,
	maxrows = #SOURCES, maxkey = 16, lowerkey = true,
	label = "Plafonds horaires par source",
	help = "Ce qu'une même source peut rapporter à un joueur en une heure glissante, avant le rythme général. " ..
		"Une source sans ligne n'a que le plafond global (" .. CFG.HourlyCap .. " XP, qui suit le coût du niveau). " ..
		"Les quêtes n'en ont pas d'office : elles ne se rendent qu'une fois par cycle. Jamais plus de " ..
		CFG.HourlyCap .. " XP par ligne.",
	addlabel = "Ajouter une source…",
	options = function() return SOURCES end,
	columns = {
		{ key = "plafond", label = "Par heure", type = "number", min = 0, max = CFG.HourlyCap, default = 2000, suffix = " XP" },
	},
})

MRP.Settings.Register("mrp_level", {
	key = "active_xp",
	type = "number",
	default = CFG.ActiveXP,
	min = 0, max = 200, decimals = 0, suffix = " XP",
	label = "Présence active",
	help = "Versé à chaque battement de présence (réglage suivant), et seulement si le joueur " ..
		"a fait quelque chose depuis le délai d'inactivité.",
})

 
 
MRP.Settings.Register("mrp_level", {
	key = "active_tick",
	type = "number",
	default = CFG.ActiveTick,
	min = 60, max = 900, decimals = 0, suffix = " s",
	label = "Battement de présence",
	help = "Toutes les combien de secondes la présence active est versée. 180 s : en même temps que le salaire DarkRP.",
})

MRP.Settings.Register("mrp_level", {
	key = "idle_after",
	type = "number",
	default = CFG.IdleAfter,
	min = 30, max = 900, decimals = 0, suffix = " s",
	label = "Inactif après",
	help = "Sans bouger, tirer, parler ni rien ouvrir depuis ce délai, le joueur ne touche plus la présence active.",
})

MRP.Settings.Register("mrp_level", {
	key = "kill_xp",
	type = "number",
	default = CFG.KillXP,
	min = 0, max = 200, decimals = 0, suffix = " XP",
	label = "Éliminer un joueur",
	help = "La même victime ne rapporte pas deux fois avant le délai suivant. " ..
		"Mourir, en revanche, ne coûte jamais d'XP, et ce n'est pas " ..
		"réglable.",
})

MRP.Settings.Register("mrp_level", {
	key = "kill_cooldown",
	type = "number",
	default = CFG.KillCooldown,
	min = 0, max = 3600, decimals = 0, suffix = " s",
	label = "Même victime : pas avant",
	help = "Ce qui enlève tout intérêt au spawnkill entre amis.",
})

MRP.Settings.Register("mrp_level", {
	key = "vip_boost",
	type = "number",
	default = CFG.MaxBoost,
	min = 1, max = CFG.MaxBoost, decimals = 2, step = 0.05,
	label = "Bonus des groupes premium",
	help = "Plafonné à ×" .. string.format("%.2f", CFG.MaxBoost) ..
		" par le code. C'est le multiplicateur le plus serré du serveur : " ..
		"le niveau est précisément ce que la boutique ne doit pas vendre. " ..
		"Il va aux Ultra réels (achat de saison, rangs VIP permanents) et aux " ..
		"rangs ci-dessous, pas à l'accès Ultra de la haute direction.",
})

MRP.Settings.Register("mrp_level", {
	key = "vip_groups",
	type = "groups",
	default = { "prestige", "ultra" },
	label = "Groupes concernés par le bonus",
	help = "Les rangs qui touchent le bonus ci-dessus. Un joueur qui en " ..
		"cumulerait deux ne le touche qu'une fois.",
})

MRP.Settings.Register("mrp_level", {
	key = "announce",
	type = "bool",
	default = true,
	label = "Annoncer les paliers",
	help = "Un message pour tout le serveur quand un joueur atteint 15, " ..
		"40, 75 ou 100. Ce sont les quatre entrées de palier : les voir " ..
		"passer est ce qui donne aux autres une idée de l'échelle.",
})

MRP.Settings.Register("mrp_level", {
	key = "toast",
	type = "bool",
	default = true,
	label = "Célébrer la montée de niveau",
	help = "Le bandeau plein écran au passage d'un niveau. Il dure une " ..
		"seconde et ne bloque rien.",
})

 
 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_level", key)

	if value == nil then return fallback end

	return value
end

 
function MRP_Level.Rate()
	return math.Clamp(tonumber(setting("rate", 1)) or 1, 0, 10)
end

function MRP_Level.ActiveXP()
	return MRP_Level.Int(setting("active_xp", CFG.ActiveXP), 0, 200, CFG.ActiveXP)
end

function MRP_Level.KillXP()
	return MRP_Level.Int(setting("kill_xp", CFG.KillXP), 0, 200, CFG.KillXP)
end

function MRP_Level.ActiveTick()
	return MRP_Level.Int(setting("active_tick", CFG.ActiveTick), 60, 900, CFG.ActiveTick)
end

function MRP_Level.IdleAfter()
	return MRP_Level.Int(setting("idle_after", CFG.IdleAfter), 30, 900, CFG.IdleAfter)
end

function MRP_Level.KillCooldown()
	return MRP_Level.Int(setting("kill_cooldown", CFG.KillCooldown), 0, 3600, CFG.KillCooldown)
end

 
 
 
 
function MRP_Level.Boost()
	return math.Clamp(tonumber(setting("vip_boost", CFG.MaxBoost)) or 1,
		1, CFG.MaxBoost)
end

 
 
 
 
 
 
 
function MRP_Level.BoostGroups()
	local v = setting("vip_groups", nil)

	if not istable(v) then return { "prestige", "ultra" } end

	local out = {}

	for _, entry in ipairs(v) do
		local name = istable(entry) and entry.group or entry

		if isstring(name) and name ~= "" then out[#out + 1] = string.lower(name) end
	end

	return out
end

function MRP_Level.Announce()
	return setting("announce", true) == true
end

function MRP_Level.Toast()
	return setting("toast", true) == true
end

 
 
 

MRP.Settings.Section("mrp_level", "staff", "Gestes du staff")

local function staffFlow(action, title, label, opts)
	local joueurs = player.GetHumans()
	table.sort(joueurs, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	if #joueurs == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

	local choix = {}
	for i, p in ipairs(joueurs) do
		local lvl = p:GetNWInt("mrp_level", 0)
		choix[i] = { label = lvl > 0 and ("%s - niveau %d"):format(MRP.NomStaff(p), lvl) or MRP.NomStaff(p), icon = "user" }
	end

	MRP.Choose(title, choix, function(index)
		local cible = joueurs[index]
		if not IsValid(cible) then return end

		MRP.Prompt(title .. " : " .. MRP.NomStaff(cible), label, function(n)
			if not IsValid(cible) then return end

			net.Start("mrp_level.Admin")
				net.WriteUInt(action, 2)
				net.WriteUInt(cible:UserID(), 32)
				net.WriteUInt(math.floor(n), 32)
			net.SendToServer()
		end, opts)
	end)
end

MRP.Settings.Register("mrp_level", {
	key = "staff_add", type = "action",
	label = "Donner de l'expérience",
	help = "S'ajoute à ce qu'il a, plafonds compris (geste de mrp_level add).",
	button = "Choisir…", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() staffFlow(1, "Donner de l'XP", "XP à ajouter.", { numeric = true, min = 1, max = 10000000 }) end or nil,
})

MRP.Settings.Register("mrp_level", {
	key = "staff_setlevel", type = "action",
	label = "Fixer le niveau",
	help = "Remplace son niveau, et l'XP qui va avec (geste de mrp_level setlevel). Journalisé.",
	button = "Choisir…", icon = "star", variant = "secondary",
	onClick = CLIENT and function() staffFlow(2, "Fixer le niveau", "Nouveau niveau.", { numeric = true, min = 1, max = 1000 }) end or nil,
})

MRP.Settings.Register("mrp_level", {
	key = "staff_setxp", type = "action",
	label = "Fixer l'expérience totale",
	help = "Remplace son XP cumulée ; le niveau suit (geste de mrp_level setxp). Journalisé.",
	button = "Choisir…", icon = "edit", variant = "secondary",
	onClick = CLIENT and function() staffFlow(3, "Fixer l'XP", "XP totale.", { numeric = true, min = 0, max = 100000000 }) end or nil,
})


