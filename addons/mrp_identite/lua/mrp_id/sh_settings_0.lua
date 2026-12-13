-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/sh_settings.lua









MRP_ID = MRP_ID or {}

MRP.Settings.Addon("mrp_id", "Identité",
	"Personne n'a de nom tant qu'il ne l'a pas donné : présentations, anonymat et carnet.", "user")

local function reg(def) MRP.Settings.Register("mrp_id", def) end

 
 
 

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer l'anonymat",
	help = "Décoché, tout le monde retrouve son nom partout, immédiatement et sans redémarrage. Les connaissances déjà nouées sont conservées." })

reg({ key = "unknown_label", type = "text", default = "Inconnu", maxlen = 24,
	label = "Comment s'appelle un inconnu",
	help = "Le mot affiché à la place d'un nom qu'on ne connaît pas : au scoreboard, dans le chat et dans le journal des morts." })

reg({ key = "plate_range", type = "number", default = 320, min = 128, max = 2048, decimals = 0,
	label = "Portée des plaques",
	help = "Distance à laquelle le nom d'une connaissance s'affiche au-dessus de sa tête, en unités de jeu. Au-delà, plus rien : reconnaître quelqu'un à cent mètres n'a pas de sens." })

reg({ key = "plate_job", type = "bool", default = true,
	label = "Afficher le métier sous le nom",
	help = "Sur la plaque d'une connaissance uniquement. Un inconnu n'affiche jamais rien, métier compris." })

 
 
 

reg({ key = "range", type = "number", default = 160, min = 64, max = 512, decimals = 0,
	label = "Portée de la présentation",
	help = "Distance maximale pour se présenter à quelqu'un. On se présente de près." })

reg({ key = "offer_time", type = "number", default = 20, min = 5, max = 120, decimals = 0,
	label = "Durée d'une main tendue",
	help = "Secondes pendant lesquelles une présentation reste en attente. Passé ce délai, elle s'oublie sans bruit : refuser, c'est ne rien faire." })

reg({ key = "hint_delay", type = "number", default = 1.5, min = 0, max = 10, decimals = 1,
	label = "Délai avant l'invitation à se présenter",
	help = "Secondes pendant lesquelles il faut regarder un inconnu avant qu'un rappel discret, sous le réticule, propose de se présenter. Un regard qui passe ne doit rien afficher." })

reg({ key = "need_alive", type = "bool", default = true,
	label = "Être vivant pour se présenter",
	help = "Décoché, un joueur à terre peut encore se présenter. Coché, la mort coupe l'échange." })

reg({ key = "block_arrested", type = "bool", default = false,
	label = "Empêcher les personnes arrêtées de se présenter",
	help = "Un interrogatoire au commissariat est justement le moment où l'on décline son identité : la présentation reste ouverte par défaut." })

 
 
 
 
 
 
 
 

MRP.Settings.Section("mrp_id", "passe", "Qui voit les noms",
	"Le vrai nom de chacun reste toujours le sien (serveur, console, logs). Ces réglages disent à qui il s'affiche sans présentation.")

 
MRP_ID.STAFF_GROUPS = { "moderateur_test", "moderateur", "admin", "superadmin" }

reg({ key = "see_duty_groups", type = "groups", default = MRP_ID.STAFF_GROUPS, maxrows = 32,
	label = "En poste : groupes qui voient tous les noms",
	help = "Un membre du staff en prise de poste (Administration, Mon poste) dont le groupe est coché voit le vrai nom de chacun : vision staff, tableau des joueurs, tchat, logs, tickets, même sous un masque. Il le perd en quittant son poste." })

reg({ key = "see_always_groups", type = "groups", default = {}, maxrows = 32,
	label = "Même hors poste : groupes qui voient tous les noms",
	help = "Hors poste, le staff joue comme tout le monde : il ne connaît que ceux qui se sont présentés. Un groupe coché ici voit tous les noms même hors poste (chacun peut alors jouer en aveugle avec le bouton des gestes du staff)." })

reg({ key = "public_jobs", type = "jobs", default = "", maxlen = 300,
	label = "Métiers dont le nom est connu de tous",
	help = "Le nom de celui qui exerce ce métier s'affiche pour tout le monde, sans présentation : une personnalité publique. Un visage caché reste caché. Le maire et les candidats aux élections se règlent dans l'onglet Mairie." })














MRP_ID.COLLEAGUE_DEFAULT = "police, motard, acu, swat, commandantswat, chief, legiste"

local ANCIENNES = { "colleague_jobs", "colleague_jobs_2", "colleague_jobs_3" }

 
if MRP.Settings and MRP.Settings.Defs then
	for _, key in ipairs(ANCIENNES) do
		if MRP.Settings.Defs.mrp_id then MRP.Settings.Defs.mrp_id[key] = nil end
		if MRP.Settings.Order.mrp_id then table.RemoveByValue(MRP.Settings.Order.mrp_id, key) end
	end
end

reg({ key = "equipes", type = "rows", depart = true, maxrows = 16, maxkey = 32,
	default = { { key = "Forces de l'ordre", metiers = MRP_ID.COLLEAGUE_DEFAULT, actif = true } },
	label = "Équipes de collègues",
	help = "Les métiers d'une même équipe se connaissent entre eux : chacun lit le nom des autres sans présentation "
		.. "(tableau, plaque, tchat), tant qu'il exerce. Un métier peut être dans plusieurs équipes ; deux équipes "
		.. "ne se connaissent pas entre elles. Un visage caché reste caché. Aucune équipe : chacun se présente.",
	addlabel = "Ajouter une équipe…",
	allowfree = true,
	keylabel = "Nom d'une nouvelle équipe (ex. Secours), puis Entrée",
	columns = {
		{ key = "metiers", label = "Métiers", type = "jobs", maxrows = 64, default = "" },
		{ key = "actif", label = "Active", type = "bool", default = true },
	},
	migrer = function(ancien)
		local v1, v2, v3 = ancien("colleague_jobs"), ancien("colleague_jobs_2"), ancien("colleague_jobs_3")
		if v1 == nil and v2 == nil and v3 == nil then return nil end

		 
		local pris = {}
		local function nom(metiers, defaut)
			local cat
			for cmd in string.gmatch(metiers, "[^,;%s]+") do
				for _, job in pairs(RPExtraTeams or {}) do
					if istable(job) and isstring(job.command) and string.lower(job.command) == string.lower(cmd) then
						if cat == nil then cat = job.category elseif cat ~= job.category then cat = false end
					end
				end
			end
			local n = isstring(cat) and cat ~= "" and not pris[cat] and cat or defaut
			pris[n] = true
			return n
		end

		local out = { { key = nom("", "Forces de l'ordre"), metiers = v1 == nil and MRP_ID.COLLEAGUE_DEFAULT or v1, actif = true } }
		if isstring(v2) and string.Trim(v2) ~= "" then out[#out + 1] = { key = nom(v2, "Deuxième équipe"), metiers = v2, actif = true } end
		if isstring(v3) and string.Trim(v3) ~= "" then out[#out + 1] = { key = nom(v3, "Troisième équipe"), metiers = v3, actif = true } end
		return out
	end })

reg({ key = "learn_gang", type = "bool", default = true,
	label = "Les membres d'une organisation se connaissent",
	help = "Entrer dans une organisation fait se connaître ses membres présents. Sans cela, le chat d'organisation n'affiche que des inconnus." })

reg({ key = "filter_chat", type = "bool", default = true,
	label = "Masquer les noms dans le chat",
	help = "Le nom de celui qui parle devient « Inconnu » tant qu'on ne le connaît pas. Décoché, le chat trahit chaque identité à la première phrase." })

reg({ key = "filter_notify", type = "bool", default = true,
	label = "Masquer les noms dans les notifications",
	help = "Les messages de DarkRP (annonces, avis de recherche, arrestations) citent des noms. Ils sont réécrits pour chaque destinataire." })

 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_id", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

function MRP_ID.Enabled()       return setting("enabled", true) == true end
function MRP_ID.PlateJob()      return setting("plate_job", true) == true end
function MRP_ID.NeedAlive()     return setting("need_alive", true) == true end
function MRP_ID.BlockArrested() return setting("block_arrested", false) == true end
function MRP_ID.LearnGang()     return setting("learn_gang", true) == true end
function MRP_ID.FilterChat()    return setting("filter_chat", true) == true end
function MRP_ID.FilterNotify()  return setting("filter_notify", true) == true end

function MRP_ID.Range()      return num("range", 160, MRP_ID.RANGE_MIN, MRP_ID.RANGE_MAX) end
function MRP_ID.OfferTime()  return num("offer_time", 20, MRP_ID.OFFER_MIN, MRP_ID.OFFER_MAX) end
function MRP_ID.HintDelay()  return num("hint_delay", 1.5, 0, 10) end
function MRP_ID.PlateRange() return num("plate_range", 320, MRP_ID.PLATE_MIN, MRP_ID.PLATE_MAX) end

 
 
 
 
function MRP_ID.UnknownLabel()
	local label = string.Trim(tostring(setting("unknown_label", MRP_ID.UNKNOWN) or ""))

	if label == "" then return MRP_ID.UNKNOWN end

	return MRP.Cut and MRP.Cut(label, 24) or label
end

 
 
function MRP_ID.MaskedLabel()
	return MRP_ID.MASKED
end

 
 
local function inGroups(ply, key, fallback)
	local list = setting(key, fallback)

	if not istable(list) then return false end

	local group = string.lower(ply:GetUserGroup() or "")

	for _, g in ipairs(list) do
		if g == group then return true end
	end

	return false
end

local jobsKey, jobsSet = nil, {}

 
function MRP_ID.PublicJobs()
	local raw = tostring(setting("public_jobs", "") or "")

	if raw ~= jobsKey then
		jobsKey, jobsSet = raw, {}

		for cmd in string.gmatch(raw, "[^,%s]+") do jobsSet[string.lower(cmd)] = true end
	end

	return jobsSet
end

 
function MRP_ID.HasPublicJob(ply)
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local cmd = job and job.command

	return isstring(cmd) and MRP_ID.PublicJobs()[string.lower(cmd)] == true
end

 
 
local equipesVue, equipesIndex = nil, {}

local function colleagueIndex()
	local rows = setting("equipes", nil)

	if rows == equipesVue then return equipesIndex end

	equipesVue, equipesIndex = rows, {}

	for i, r in ipairs(istable(rows) and rows or {}) do
		if r.actif ~= false and isstring(r.metiers) then
			for cmd in string.gmatch(r.metiers, "[^,;%s]+") do
				cmd = string.lower(cmd)
				equipesIndex[cmd] = equipesIndex[cmd] or {}
				equipesIndex[cmd][i] = true
			end
		end
	end

	return equipesIndex
end

local function jobCommand(ply)
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local cmd = job and job.command

	return isstring(cmd) and string.lower(cmd) or nil
end

 
function MRP_ID.HasColleagueTeams()
	return next(colleagueIndex()) ~= nil
end

 
 
 
 
function MRP_ID.AreColleagues(a, b)
	if not IsValid(a) or not IsValid(b) or a == b then return false end
	if not a:IsPlayer() or not b:IsPlayer() then return false end

	local verdict = hook.Run("MRP_ID.AreColleagues", a, b)
	if verdict ~= nil then return verdict == true end

	local ca, cb = jobCommand(a), jobCommand(b)
	if not ca or not cb then return false end

	local index = colleagueIndex()
	local ea, eb = index[ca], index[cb]
	if not ea or not eb then return false end

	for i in pairs(ea) do
		if eb[i] then return true end
	end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
function MRP_ID.OnDuty(ply)
	return MRP_Admin ~= nil and isfunction(MRP_Admin.IsOnDuty) and MRP_Admin.IsOnDuty(ply) == true
end

 
function MRP_ID.InSeeAlways(ply)
	return IsValid(ply) and ply:IsPlayer() and inGroups(ply, "see_always_groups", {})
end

 
 
 
function MRP_ID.StaffSees(viewer)
	if CLIENT then
		return (viewer == nil or viewer == LocalPlayer()) and MRP_ID.SeesAll ~= nil and MRP_ID.SeesAll() == true
	end

	if not IsValid(viewer) or not viewer:IsPlayer() then return false end

	if MRP_ID.OnDuty(viewer) and inGroups(viewer, "see_duty_groups", MRP_ID.STAFF_GROUPS) then return true end

	if MRP_ID.InSeeAlways(viewer) then
		local account = MRP_ID.Store and MRP_ID.Store.Account(viewer)

		return not (account and MRP_ID.Blind and MRP_ID.Blind[account])
	end

	return false
end

 
 
 
 
 
 
function MRP_ID.IsStaffMember(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if inGroups(ply, "see_duty_groups", MRP_ID.STAFF_GROUPS) or MRP_ID.InSeeAlways(ply) then return true end

	return MRP_Admin ~= nil and isfunction(MRP_Admin.IsStaff) and MRP_Admin.IsStaff(ply) == true
end

 
MRP_ID.Publics = MRP_ID.Publics or {}

 
 
 
 
 
function MRP_ID.DeclarePublic(id, fn)
	if not isstring(id) or id == "" then return end

	MRP_ID.Publics[id] = isfunction(fn) and fn or nil
end

 
 
 
function MRP_ID.IsPublic(target)
	if not IsValid(target) or not target:IsPlayer() then return false end

	if CLIENT then return target:GetNW2Bool("MRPIDPublic", false) end

	if MRP_ID.HasPublicJob(target) then return true end

	for id, fn in pairs(MRP_ID.Publics) do
		local ok, yes = pcall(fn, target)

		if not ok then
			MRP_ID.Publics[id] = nil
			ErrorNoHalt(("[mrp_id] personnalité publique « %s » retirée : %s\n"):format(id, tostring(yes)))
		elseif yes == true then
			return true
		end
	end

	return false
end

 
 
 
 
function MRP_ID.CanSeeName(viewer, target)
	if not IsValid(target) or not target:IsPlayer() then return false end

	if CLIENT then
		local me = LocalPlayer()

		if viewer ~= nil and viewer ~= me then return false end
		if target == me or not MRP_ID.Enabled() then return true end

		return MRP_ID.Knows(target)
	end

	if viewer == nil then return true end
	if not IsValid(viewer) then return false end
	if viewer == target or not MRP_ID.Enabled() then return true end
	if MRP_ID.StaffSees(viewer) then return true end
	if MRP_ID.Hidden(target) then return false end

	return MRP_ID.CanSee(viewer, target)
end

 
 
 
 
function MRP_ID.DisplayName(viewer, target)
	if not IsValid(target) or not target:IsPlayer() then return "?" end
	if CLIENT then return target:Nick() end
	if MRP_ID.CanSeeName(viewer, target) then return target:Nick() end

	return MRP_ID.Hidden(target) and MRP_ID.MaskedLabel() or MRP_ID.UnknownLabel()
end

 
 
 
 
 
 
 

MRP.Settings.Section("mrp_id", "staff", "Gestes du staff")

local function send(action, a, b)
	net.Start("mrp_id.Admin")
		MRP.Net.WriteString(action, 8)
		net.WriteUInt(IsValid(a) and a:UserID() or 0, 32)
		net.WriteUInt(IsValid(b) and b:UserID() or 0, 32)
	net.SendToServer()
end

 
 
 
local function label(p)
	return MRP.NomStaff(p)
end

local function pick(title, except, onPick)
	local players = {}

	for _, p in ipairs(player.GetHumans()) do
		if p ~= except then players[#players + 1] = p end
	end

	table.sort(players, function(x, y) return string.lower(label(x)) < string.lower(label(y)) end)

	if #players == 0 then return MRP.Notify("Aucun autre joueur connecté.", "info") end

	local choices = {}
	for i, p in ipairs(players) do choices[i] = { label = label(p), icon = "user" } end

	MRP.Choose(title, choices, function(index)
		local p = players[index]
		if IsValid(p) then onPick(p) end
	end)
end

local function pair(action, title)
	pick(title .. " : premier joueur", nil, function(a)
		pick(title .. " : avec qui ?", a, function(b) send(action, a, b) end)
	end)
end

reg({ key = "staff_link", type = "action",
	label = "Faire se connaître deux joueurs",
	help = "Comme s'ils s'étaient présentés : pour deux joueurs qui se connaissaient avant l'anonymat (geste de mrp_id_link).",
	button = "Choisir…", icon = "users", variant = "secondary",
	onClick = CLIENT and function() pair("link", "Faire se connaître") end or nil })

reg({ key = "staff_unlink", type = "action",
	label = "Défaire une connaissance",
	help = "Une connaissance nouée par erreur : chacun perd le nom de l'autre (geste de mrp_id_unlink).",
	button = "Choisir…", icon = "minus", variant = "secondary",
	onClick = CLIENT and function() pair("unlink", "Défaire une connaissance") end or nil })

reg({ key = "staff_wipe", type = "action",
	label = "Effacer toutes les connaissances d'un joueur",
	help = "Il ne connaît plus personne, et plus personne ne le connaît (geste de mrp_id_wipe).",
	button = "Choisir…", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		pick("Effacer les connaissances de qui ?", nil, function(p)
			MRP.Confirm(("Effacer les connaissances de %s ?"):format(label(p)),
				"Chacun devra se présenter de nouveau. Rien ne se défait.",
				function() send("wipe", p) end, { confirmLabel = "Effacer", variant = "danger" })
		end)
	end or nil })

reg({ key = "staff_who", type = "action",
	label = "Qui connaît qui",
	help = "Les connaissances entre joueurs connectés, écrites dans votre console (touche ²).",
	button = "Afficher", icon = "eye", variant = "ghost",
	onClick = CLIENT and function() send("who") end or nil })

reg({ key = "staff_reveal_toggle", type = "action",
	label = "Jouer en aveugle hors poste",
	help = "Pour les groupes qui voient tous les noms même hors poste : bascule pour vous seul entre voir tous les noms et ne connaître que ceux qui se sont présentés. En poste, rien ne change.",
	button = "Basculer", icon = "eye", variant = "secondary",
	onClick = CLIENT and function() send("reveal") end or nil })

