-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_settings.lua
















MRP_Quests = MRP_Quests or {}

local CFG = MRP_Quests.Config







local MAX_CYCLE_MONEY = 3000000

function MRP_Quests.CycleMoneyCap()
	local v = MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get("mrp_quests", "cycle_money_cap"))

	return math.Clamp(math.floor(v or CFG.CycleMoneyCap), 0, MAX_CYCLE_MONEY)
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_quests", "Quêtes et succès",
	"Ce qu'un joueur se voit proposer chaque jour, et ce qu'il en tire.", "star")

MRP.Settings.Register("mrp_quests", {
	key = "reset_hour",
	type = "number",
	default = CFG.ResetHour,
	min = 0, max = 23, decimals = 0, suffix = " h",
	label = "Heure de réinitialisation",
	help = "Sur l'horloge du serveur. Cinq heures du matin plutôt que " ..
		"minuit : à minuit le serveur est plein, et voir ses quêtes " ..
		"disparaître en pleine partie rend une série odieuse.",
})

MRP.Settings.Register("mrp_quests", {
	key = "daily_count",
	type = "number",
	default = CFG.DailyCount,
	min = 0, max = 8, decimals = 0,
	label = "Quêtes journalières proposées",
	help = "Trois est le nombre qui tient dans un coin d'écran sans être " ..
		"lu comme une liste de corvées.",
})

MRP.Settings.Register("mrp_quests", {
	key = "weekly_count",
	type = "number",
	default = CFG.WeeklyCount,
	min = 0, max = 8, decimals = 0,
	label = "Quêtes hebdomadaires proposées",
})

MRP.Settings.Register("mrp_quests", {
	key = "cycle_money_cap",
	type = "number",
	default = CFG.CycleMoneyCap,
	min = 0, max = MAX_CYCLE_MONEY, decimals = 0, suffix = " $",
	label = "Argent des quêtes par jour, au plus",
	help = "Ce que toutes les quêtes et tous les succès réunis peuvent verser à un même personnage " ..
		"entre deux réinitialisations. Le dernier filet contre une quête mal réglée. Le reste est " ..
		"perdu pour ce jour-là. Jamais plus de 3 000 000 $. 0 : les quêtes ne versent plus d'argent.",
})

MRP.Settings.Register("mrp_quests", {
	key = "streak_step",
	type = "number",
	default = CFG.StreakStep,
	min = 0, max = 0.5, decimals = 2, step = 0.05,
	label = "Bonus par jour de série",
	help = "Ajouté au multiplicateur de récompense pour chaque jour " ..
		"consécutif où toutes les journalières sont terminées. Plafonné à ×" ..
		tostring(CFG.StreakMax) .. " quoi qu'il arrive.",
})

MRP.Settings.Register("mrp_quests", {
	key = "hud",
	type = "bool",
	default = true,
	label = "Suivi à l'écran",
	help = "Le panneau qui liste les quêtes en cours. Chaque joueur peut " ..
		"le replier de son côté ; ce réglage dit seulement s'il existe.",
})

MRP.Settings.Register("mrp_quests", {
	key = "announce",
	type = "bool",
	default = true,
	label = "Annoncer les succès rares",
	help = "Un message pour tout le serveur quand un joueur décroche un " ..
		"succès épique ou légendaire. C'est ce qui donne envie aux autres " ..
		"d'aller voir ce que c'était.",
})

MRP.Settings.Register("mrp_quests", {
	key = "announce_chat",
	type = "bool",
	default = true,
	label = "Succès dans le tchat",
	help = "Une ligne dans le tchat de tout le serveur à chaque succès " ..
		"décroché, quelle que soit sa rareté. Les nouveaux qui finissent " ..
		"leur premier guide se font remarquer, et les autres ont une " ..
		"occasion de leur dire bonjour.",
})

MRP.Settings.Register("mrp_quests", {
	key = "edit",
	type = "action",
	label = "Contenu des quêtes et des succès",
	help = "Un verbe, un objectif, des filtres et une récompense. Les lieux " ..
		"se posent depuis la même fenêtre, à l'endroit où l'on se tient.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Quests.OpenEditor() end or nil,
})

 
 
local function chooseHuman(title, onPick)
	local list = player.GetHumans()
	table.sort(list, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	if #list == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

	local choices = {}
	for i, p in ipairs(list) do choices[i] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose(title, choices, function(index)
		local p = list[index]
		if IsValid(p) then onPick(p) end
	end)
end

local function staff(action, write)
	net.Start("mrp_quests.Staff")
		MRP.Net.WriteString(action, 8)
		write()
	net.SendToServer()
end

MRP.Settings.Register("mrp_quests", {
	key = "staff_reset",
	type = "action",
	label = "Remettre à zéro les quêtes d'un joueur",
	help = "Sa série, ses quêtes du jour et de la semaine et ses succès repartent de zéro, "
		.. "puis de nouvelles quêtes sont tirées.",
	button = "Choisir…", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		chooseHuman("Remettre à zéro les quêtes", function(p)
			MRP.Confirm(("Remettre à zéro les quêtes de %s ?"):format(MRP.NomStaff(p)),
				"Sa progression, sa série et ses succès sont effacés, sans retour possible.",
				function() staff("reset", function() net.WriteUInt(p:UserID(), 32) end) end,
				{ confirmLabel = "Remettre à zéro", variant = "danger" })
		end)
	end or nil,
})

MRP.Settings.Register("mrp_quests", {
	key = "staff_set",
	type = "action",
	label = "Forcer la progression d'une quête",
	help = "Pour réparer une quête restée bloquée : choisissez le joueur, la quête, puis la valeur "
		.. "atteinte. La récompense tombe si l'objectif est atteint.",
	button = "Choisir…", icon = "edit", variant = "secondary",
	onClick = CLIENT and function()
		chooseHuman("Forcer une progression", function(p)
			local defs = MRP.Sync.Get(MRP_Quests.SyncDefs) or {}
			if #defs == 0 then return MRP.Notify("Aucune quête enregistrée.", "info") end

			local choices = {}
			for i, d in ipairs(defs) do
				choices[i] = { label = ("%s - %s"):format(d.title ~= "" and d.title or "Succès caché n°" .. d.id, d.kind),
					icon = d.icon or "flag" }
			end

			MRP.Choose("Quelle quête ?", choices, function(index)
				local d = defs[index]
				if not d or not IsValid(p) then return end

				MRP.Prompt("Progression de " .. MRP.NomStaff(p), ("Valeur atteinte (0 à %s)"):format(MRP.Number(d.goal or 0)),
					function(n)
						staff("set", function()
							net.WriteUInt(p:UserID(), 32)
							net.WriteUInt(d.id, 32)
							net.WriteUInt(math.floor(n), 32)
						end)
					end, { numeric = true, min = 0, max = d.goal, confirmLabel = "Appliquer" })
			end)
		end)
	end or nil,
})

MRP.Settings.Register("mrp_quests", {
	key = "staff_give",
	type = "action",
	label = "Donner une quête",
	help = "À un joueur, à tout un métier ou à tout le serveur (animation, événement). "
		.. "La quête arrive à zéro ; une ponctuelle « manuelle » n'arrive que par ce bouton.",
	button = "Choisir…", icon = "flag", variant = "secondary",
	onClick = CLIENT and function()
		local defs = {}

		for _, d in ipairs(MRP.Sync.Get(MRP_Quests.SyncDefs) or {}) do
			if d.title ~= "" then defs[#defs + 1] = d end
		end

		if #defs == 0 then return MRP.Notify("Aucune quête publiée.", "info") end

		table.sort(defs, function(a, b) return a.title < b.title end)

		local choices = {}

		for i, d in ipairs(defs) do
			choices[i] = { label = ("%s - %s"):format(d.title, MRP_Quests.Kinds[d.kind] and MRP_Quests.Kinds[d.kind].label or d.kind),
				icon = d.icon or "flag" }
		end

		MRP.Choose("Quelle quête ?", choices, function(index)
			local d = defs[index]

			if not d then return end

			local function send(scope, who)
				net.Start("mrp_quests.Staff")
					MRP.Net.WriteString("give", 8)
					MRP.Net.WriteString(scope, 8)
					MRP.Net.WriteString(who or "", 64)
					net.WriteUInt(d.id, 32)
				net.SendToServer()
			end

			MRP.Choose("À qui ?", {
				{ label = "Un joueur", icon = "user" },
				{ label = "Tout un métier", icon = "license" },
				{ label = "Tout le serveur", icon = "users" },
			}, function(scope)
				if scope == 1 then
					chooseHuman("À quel joueur ?", function(p) send("player", tostring(p:UserID())) end)
				elseif scope == 2 then
					local jobs = {}

					for _, team in pairs(RPExtraTeams or {}) do
						jobs[#jobs + 1] = { label = team.name, icon = "license", value = string.lower(team.command) }
					end

					table.sort(jobs, function(a, b) return a.label < b.label end)

					MRP.Choose("À quel métier ?", jobs, function(k)
						if jobs[k] then send("job", jobs[k].value) end
					end)
				else
					MRP.Confirm("Donner à tout le serveur ?",
						("« %s » arrive chez tous les joueurs connectés, à zéro."):format(d.title),
						function() send("all") end)
				end
			end)
		end)
	end or nil,
})

 
 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_quests", key)

	if value == nil then return fallback end

	return value
end

function MRP_Quests.ShowHUD()
	return setting("hud", true) == true
end

function MRP_Quests.Announce()
	return setting("announce", true) == true
end

 
function MRP_Quests.AnnounceChat()
	return setting("announce_chat", true) == true
end

