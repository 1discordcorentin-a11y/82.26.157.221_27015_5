-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_warns.lua
























local A = MRP_Admin

A.Warn = A.Warn or {}

local W = A.Warn

 
W.PRIV = "mrp_admin_warn"
W.PRIV_REMOVE = "mrp_admin_warn_remove"
W.PRIV_DECIDE = "mrp_admin_warn_decide"

 
W.REASON_MAX = 120

 
W.DefaultReasons = {
	{ key = "HRP en jeu",                 value = "Le hors RP se garde pour le canal prévu." },
	{ key = "Non-respect de la NLR",      value = "Après ta mort, tu oublies la scène et tu n'y retournes pas." },
	{ key = "Freekill",                   value = "On ne tue pas sans raison RP valable." },
	{ key = "Conduite dangereuse",        value = "Un véhicule n'est pas une arme, et la ville n'est pas un circuit." },
	{ key = "Insulte, manque de respect", value = "Respecte les joueurs et le staff, en RP comme hors RP." },
	{ key = "Refus de RP",                value = "Joue la scène qu'on te propose, même si elle ne t'arrange pas." },
	{ key = "Métier mal joué",            value = "Joue ton métier comme il est prévu." },
	{ key = "Abus de props",              value = "Pas de prop pour bloquer, grimper ou gêner." },
	{ key = "Spam (chat, micro, sons)",   value = "Laisse la place aux autres, dans le chat comme au micro." },
	{ key = "Nom RP inapproprié",         value = "Prends un prénom et un nom crédibles." },
	{ key = "Bug exploité",               value = "Un bug se signale au staff, il ne s'exploite pas." },
}

 
W.RULE_REASON_MAX = 120
W.RULE_MESSAGE_MAX = 200
W.RULES_MAX = 16

 
W.Actions = {
	{ id = "message", label = "Message seul" },
	{ id = "kick",    label = "Exclusion" },
	{ id = "ban",     label = "Ban" },
}

 
W.DefaultRules = {
	{ count = 2, action = "message", auto = true, alert = true, reset = false, duration = "",
		reason = "", message = "Deuxième avertissement : la prochaine fois, c'est l'exclusion." },
	{ count = 3, action = "kick", auto = true, alert = true, reset = false, duration = "",
		reason = "{nombre} avertissements actifs (dernier : {motif})", message = "" },
	{ count = 5, action = "ban", auto = true, alert = true, reset = false, duration = "1 j",
		reason = "{nombre} avertissements actifs (dernier : {motif})", message = "" },
	{ count = 7, action = "ban", auto = false, alert = true, reset = true, duration = "7 j",
		reason = "{nombre} avertissements actifs (dernier : {motif})", message = "" },
}

local ACTION = { message = true, kick = true, ban = true }

local function line(v, max)
	v = isstring(v) and v or ""

	return MRP.CleanLine and MRP.CleanLine(v, max) or string.sub(v, 1, max)
end

 
function W.CleanRule(r)
	if not istable(r) then return nil end

	local n = tonumber(r.count)

	if not n or n < 1 or n > 99 or n ~= math.floor(n) or not ACTION[r.action] then return nil end

	local rule = {
		count = n,
		action = r.action,
		auto = r.auto ~= false,
		alert = r.alert == true,
		reset = r.reset == true,
		duration = line(r.duration, 16),
		reason = line(r.reason, W.RULE_REASON_MAX),
		message = line(r.message, W.RULE_MESSAGE_MAX),
	}

	if rule.action == "ban" then
		local p = A.ParsePenalty(rule.duration)

		if not p or p.kind ~= "ban" then rule.duration = "1 j" end
	else
		rule.duration = ""
	end

	return rule
end

 
function W.CleanRules(v)
	if not istable(v) then return nil end

	local out, seen = {}, {}

	for _, r in ipairs(v) do
		if #out >= W.RULES_MAX then break end

		local rule = W.CleanRule(r)

		if rule and not seen[rule.count] then
			seen[rule.count] = true
			out[#out + 1] = rule
		end
	end

	table.sort(out, function(a, b) return a.count < b.count end)

	return out
end

A.SettingDefaults.warn_reasons  = W.DefaultReasons
A.SettingDefaults.warn_rules    = W.DefaultRules
A.SettingDefaults.warn_repeat   = true
A.SettingDefaults.warn_days     = 30
A.SettingDefaults.warn_announce = true

 
function W.Reasons()
	local raw = A.Setting("warn_reasons")
	local out = {}

	if not istable(raw) then raw = W.DefaultReasons end

	for _, row in ipairs(raw) do
		if isstring(row.key) and row.key ~= "" then
			out[#out + 1] = { label = row.key, hint = isstring(row.value) and row.value or "" }
		end
	end

	return out
end

 
function W.Hint(reason)
	for _, r in ipairs(W.Reasons()) do
		if r.label == reason then return r.hint end
	end

	return ""
end

 
function W.Rules()
	return W.CleanRules(A.Setting("warn_rules")) or W.CleanRules(W.DefaultRules)
end

 
 
 
 
function W.RuleFor(n)
	local rules = W.Rules()
	local last = rules[#rules]

	for _, r in ipairs(rules) do
		if r.count == n then return r end
	end

	if last and n > last.count and A.Setting("warn_repeat") then return last end
end

 
function W.RulePenalty(r)
	if r.action == "kick" then return { kind = "kick" } end
	if r.action == "ban" then return A.ParsePenalty(r.duration) end
end

 
function W.RuleText(r)
	if r.action == "message" then return "message" end
	if r.action == "kick" then return "exclusion" end

	local p = W.RulePenalty(r)

	if not p then return "ban" end

	return p.minutes == 0 and "ban définitif" or ("ban " .. A.PenaltyText(p))
end

 
function W.NextStep(n)
	for _, r in ipairs(W.Rules()) do
		if r.count > n and r.action ~= "message" then return r end
	end
end

 
 
 
function W.Fill(text, vars)
	return (string.gsub(text or "", "{(%a+)}", function(k)
		local v = vars[string.lower(k)]

		if v == nil then return nil end

		return tostring(v)
	end))
end

 
function W.Days()
	return math.max(0, math.floor(tonumber(A.Setting("warn_days")) or 30))
end

 
function W.Since(now)
	local days = W.Days()

	if days == 0 then return 0 end

	return (now or os.time()) - days * 86400
end

 
function W.ExpireAt(t)
	local days = W.Days()

	if days == 0 then return nil end

	return t + days * 86400
end

 
function W.Plural(n)
	return n .. (n > 1 and " avertissements" or " avertissement")
end

 
function W.Ordinal(n)
	return n == 1 and "1er" or (n .. "e")
end

 
function W.NextText(n)
	local nxt = W.NextStep(n)

	if not nxt then return nil end

	return ("Au %s : %s."):format(W.Ordinal(nxt.count), W.RuleText(nxt))
end

 
 
 
 
 
 
 
 

if MRP.Settings and MRP.Settings.Types then
	MRP.Settings.Types.warnrules = {
		clean = function(v) return W.CleanRules(v) end,
	}
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Section("mrp_admin", "avertissements", "Avertissements",
	"Avertir se fait en poste par la roue du joueur visé (Avertir), ou depuis la fenêtre des avertissements. " ..
	"Les droits sont dans XGUI : « mrp_admin_warn » pour avertir, « mrp_admin_warn_remove » pour retirer, " ..
	"« mrp_admin_warn_decide » pour appliquer ou refuser une sanction proposée.")

MRP.Settings.Register("mrp_admin", {
	key = "warn_open", type = "action",
	label = "Fenêtre des avertissements",
	help = "Avertir un joueur (en ligne ou par SteamID), voir son historique, retirer un avertissement donné par erreur.",
	button = "Ouvrir", icon = "warning", variant = "primary",
	onClick = CLIENT and function() A.OpenWarns() end or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "warn_reasons",
	type = "pairlist",
	default = W.DefaultReasons,
	maxrows = 24, maxkey = 48, maxlen = 90, allowfree = true,
	label = "Motifs d'avertissement",
	help = "Les pastilles de « Avertir » dans la roue, et la liste de la fenêtre. Le rappel, facultatif, " ..
		"est montré au joueur averti sous le motif.",
	valuelabel = "Rappel au joueur",
	addlabel = "Ajouter un motif…",
	keylabel = "… ou saisir un motif, puis Entrée",
})

MRP.Settings.Register("mrp_admin", {
	key = "warn_rules",
	type = "warnrules",
	default = W.DefaultRules,
	label = "Règles",
	help = "Au N-ième avertissement écrit actif, ce qui se passe : un message seul, une exclusion ou un ban. " ..
		"Chaque règle est automatique, ou proposée au staff qui décide. Dans le motif et le message, " ..
		"{nombre}, {motif}, {joueur}, {staff} et {duree} sont remplacés. Une règle avec remise à zéro " ..
		"fait repartir le compte de zéro : les règles au-dessus attendent un nouveau cycle.",
})

MRP.Settings.Register("mrp_admin", {
	key = "warn_repeat", type = "bool", default = A.SettingDefaults.warn_repeat,
	label = "Rejouer la dernière règle",
	help = "Au-delà de la dernière règle, chaque nouvel avertissement écrit la rejoue. Décoché : plus rien d'automatique.",
})

MRP.Settings.Register("mrp_admin", {
	key = "warn_days", type = "number", default = A.SettingDefaults.warn_days,
	min = 0, max = 365, decimals = 0,
	label = "Durée de vie (jours)",
	help = "Un avertissement écrit compte pour les règles pendant ce temps, puis reste dans l'historique comme expiré. " ..
		"0 : il compte toujours.",
})

MRP.Settings.Register("mrp_admin", {
	key = "warn_announce", type = "bool", default = A.SettingDefaults.warn_announce,
	label = "Annoncer dans le chat",
	help = "Tout le serveur lit « X a reçu un avertissement » avec le motif, quand le joueur est en ligne. Jamais pour un oral.",
})

