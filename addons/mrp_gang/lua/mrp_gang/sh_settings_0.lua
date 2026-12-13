-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/sh_settings.lua












local DEFAULTS = {
	found_gold     = 1,  
	 
	 
	 
	upgrade_gold   = 10,
	 
	 
	found_dollar   = true,  
	found_cost     = 2000000,  
	base_members   = 5,
	base_zones     = 1,
	full_hangar    = true,
	full_places    = true,
	full_diplo     = true,
	full_outfit    = false,
	max_gangs      = 0,  
	found_announce = true,
	found_playtime = 5,
	edit_cost      = 5000,
	vault_max      = 0,
	take_default   = 10000,
	salary_period  = 600,
	salary_default = 0,  
	max_members    = 20,
	max_ranks      = 6,
	invite_ttl     = 15,
	world_tags     = true,
	world_range    = 600,
	hud            = true,
	chat_tag       = true,
	chat_channel   = true,
	log_keep       = 200,
	income_period  = 300,
	zone_income    = 500,  
	zone_radius    = 450,
	zone_capture   = 120,
	raid_min       = 2,
	raid_grace     = 30,
	raid_max       = 300,
	raid_shield    = 1800,
	raid_retry     = 900,
	score_hold     = 1,
	score_take     = 3,
	score_take_free = 1,
	score_defense  = 2,
	score_war      = 5,
	prize_1        = 50000,
	prize_2        = 25000,
	prize_3        = 10000,
	max_zones      = 3,
	max_allies     = 2,
	war_duration   = 3600,
	war_loot       = 15,
	war_cooldown   = 3600,
	war_kill_delay = 45,
	outfit_enabled = true,
	livery_enabled = true,
	outfit_cap_max = 20000,
	outfit_call_delay = 300,
}

MRP_Gang.Defaults = DEFAULTS

local function setting(key)
	if not MRP.Settings then return DEFAULTS[key] end

	local value = MRP.Settings.Get("mrp_gang", key)

	if value == nil then return DEFAULTS[key] end

	return value
end

 
function MRP_Gang.FoundCost()
	return math.max(0, math.floor(tonumber(setting("found_cost")) or 0))
end



















 
 
 
function MRP_Gang.DollarFounding()
	return setting("found_dollar") == true and MRP_Gang.FoundGold() > 0
end

 
 
function MRP_Gang.IsComplete(gang)
	if not istable(gang) then return true end
	if MRP_Gang.FoundGold() <= 0 then return true end

	if gang.complete ~= nil then return gang.complete ~= false end

	return gang.complet == nil or gang.complet ~= ""
end

 
 
 
function MRP_Gang.UpgradeGold()
	local g = tonumber(setting("upgrade_gold")) or 0
	if g ~= g or g <= 0 then return 0 end

	local base = math.floor(math.min(g, 100) * 1000000 + 0.5)

	if MRP_Shop and MRP_Shop.GoldPrice then
		return MRP_Shop.GoldPrice("gang_complete", "complete", base) or 0
	end

	return base
end

 
function MRP_Gang.BaseMembers()
	return math.Clamp(math.floor(tonumber(setting("base_members")) or 5), 2, 64)
end

 
function MRP_Gang.BaseZones()
	return math.Clamp(math.floor(tonumber(setting("base_zones")) or 1), 0, 32)
end

 
 
MRP_Gang.FullFeatures = {
	{ key = "hangar", setting = "full_hangar", label = "Hangar et ses améliorations", what = "Le hangar" },
	{ key = "places", setting = "full_places", label = "Paliers de places", what = "Les places en plus" },
	{ key = "diplo", setting = "full_diplo", label = "Guerres et alliances", what = "Les guerres et les alliances" },
	{ key = "outfit", setting = "full_outfit", label = "Couleurs : tenue et véhicules", what = "Les couleurs de l'organisation (tenue et véhicules)" },
}

local FEATURE = {}
for _, f in ipairs(MRP_Gang.FullFeatures) do FEATURE[f.key] = f end

 
 
function MRP_Gang.Locked(gang, feature)
	local f = FEATURE[feature]

	if not f or setting(f.setting) ~= true then return nil end
	if MRP_Gang.IsComplete(gang) then return nil end

	return ("%s : réservé à l'organisation complète. Un membre peut l'améliorer depuis l'accueil du menu "
		.. "de l'organisation, ou dans la boutique Gold (rayon Organisation)."):format(f.what)
end

 
function MRP_Gang.LockedList(gang)
	local out = {}

	if MRP_Gang.IsComplete(gang) then return out end

	for _, f in ipairs(MRP_Gang.FullFeatures) do
		if setting(f.setting) == true then out[f.key] = true end
	end

	return out
end

 
 
 
function MRP_Gang.EditCost()
	return math.max(0, math.floor(tonumber(setting("edit_cost")) or 0))
end

 
 
 
function MRP_Gang.VaultMax()
	return math.max(0, math.floor(tonumber(setting("vault_max")) or 0))
end

 
 
 
function MRP_Gang.TakeDefault()
	return math.max(0, math.floor(tonumber(setting("take_default")) or 0))
end

 
 
function MRP_Gang.SalaryPeriod()
	return math.Clamp(math.floor(tonumber(setting("salary_period")) or 600), 60, 7200)
end

 
 
 
function MRP_Gang.SalaryDefault()
	return math.max(0, math.floor(tonumber(setting("salary_default")) or 0))
end

 
 
 
 
function MRP_Gang.FoundGold()
	local g = tonumber(setting("found_gold")) or 0
	if g ~= g or g <= 0 then return 0 end

	local base = math.floor(math.min(g, 100) * 1000000 + 0.5)

	if MRP_Shop and MRP_Shop.GoldPrice then
		return MRP_Shop.GoldPrice("gang_found", "found", base) or base
	end

	return base
end

 
function MRP_Gang.MaxGangs()
	return math.max(0, math.floor(tonumber(setting("max_gangs")) or 0))
end

 
function MRP_Gang.FoundAnnounce()
	return setting("found_announce") ~= false
end

 
function MRP_Gang.FoundPlaytime()
	return math.max(0, tonumber(setting("found_playtime")) or 0)
end

 
function MRP_Gang.MaxMembers()
	return math.Clamp(math.floor(tonumber(setting("max_members")) or 20), 2, 64)
end











 
function MRP_Gang.SlotTiers()
	local out = {}

	for _, row in ipairs(istable(setting("slot_tiers")) and setting("slot_tiers") or {}) do
		local n = tonumber(row.key)
		local places = math.floor(tonumber(row.places) or 0)
		local g = tonumber(row.prix) or 0

		if n and places > 0 and g > 0 then
			out[#out + 1] = { n = n, places = places, ug = math.floor(g * 1000000 + 0.5) }
		end
	end

	table.sort(out, function(a, b) return a.n < b.n end)

	 
	 
	if MRP_Shop and MRP_Shop.GoldPrice then
		for i, t in ipairs(out) do
			t.ug = MRP_Shop.GoldPrice("gang_places", tostring(i), t.ug) or 0
		end
	end

	return out
end

 
 
 
 
 
function MRP_Gang.MaxMembersOf(paliers)
	if istable(paliers) then
		if not MRP_Gang.IsComplete(paliers) then return MRP_Gang.BaseMembers() end
		paliers = paliers.paliers
	end
	paliers = math.max(0, math.floor(tonumber(paliers) or 0))

	local max = MRP_Gang.MaxMembers()

	for i, t in ipairs(MRP_Gang.SlotTiers()) do
		if i > paliers then break end
		max = max + t.places
	end

	return math.min(max, 256)
end

 
function MRP_Gang.NextSlotTier(paliers)
	if istable(paliers) then paliers = paliers.paliers end
	paliers = math.max(0, math.floor(tonumber(paliers) or 0))

	local t = MRP_Gang.SlotTiers()[paliers + 1]
	if not t then return nil end

	return { n = paliers + 1, places = t.places, ug = t.ug }
end

 
function MRP_Gang.MaxRanks()
	return math.Clamp(math.floor(tonumber(setting("max_ranks")) or 6), 2, 12)
end

 
function MRP_Gang.InviteTTL()
	return math.Clamp(math.floor(tonumber(setting("invite_ttl")) or 15), 1, 120) * 60
end

 
function MRP_Gang.WorldTags()
	return setting("world_tags") == true
end

 
 
 
function MRP_Gang.WorldRange()
	if MRP_ID and MRP_ID.PlateRange then return MRP_ID.PlateRange() end

	return math.Clamp(math.floor(tonumber(setting("world_range")) or 600), 100, 2000)
end

 
function MRP_Gang.ShowHUD()
	return setting("hud") == true
end

 
function MRP_Gang.ChatTag()
	return setting("chat_tag") == true
end

 
function MRP_Gang.ChatChannel()
	return setting("chat_channel") == true
end

 
function MRP_Gang.OutfitEnabled()
	return setting("outfit_enabled") == true
end

 
function MRP_Gang.LiveryEnabled()
	return setting("livery_enabled") == true
end

 
 
function MRP_Gang.OutfitCapMax()
	return math.max(0, math.floor(tonumber(setting("outfit_cap_max")) or 0))
end

 
function MRP_Gang.OutfitCallDelay()
	return math.max(0, math.floor(tonumber(setting("outfit_call_delay")) or 0))
end

 
 
function MRP_Gang.AllowPublic()
	return true
end

 
function MRP_Gang.LogKeep()
	return math.Clamp(math.floor(tonumber(setting("log_keep")) or 200), 20, 1000)
end

 
 
function MRP_Gang.IncomePeriod()
	return math.Clamp(math.floor(tonumber(setting("income_period")) or 300), 30, 3600)
end

 
function MRP_Gang.ZoneIncome()
	return math.max(0, math.floor(tonumber(setting("zone_income")) or 0))
end

 
function MRP_Gang.ZoneRadius()
	return math.Clamp(math.floor(tonumber(setting("zone_radius")) or 450), 100, 3000)
end

 
function MRP_Gang.ZoneCapture()
	return math.Clamp(math.floor(tonumber(setting("zone_capture")) or 120), 5, 3600)
end

 
function MRP_Gang.RaidMin()
	return math.Clamp(math.floor(tonumber(setting("raid_min")) or 2), 1, 16)
end

 
function MRP_Gang.RaidGrace()
	return math.Clamp(math.floor(tonumber(setting("raid_grace")) or 30), 5, 600)
end

 
function MRP_Gang.RaidMaxTime()
	return math.Clamp(math.floor(tonumber(setting("raid_max")) or 300), 60, 3600)
end

 
function MRP_Gang.RaidShield()
	return math.Clamp(math.floor(tonumber(setting("raid_shield")) or 1800), 0, 86400)
end

 
 
 
function MRP_Gang.ScoreWeights()
	local function w(key) return math.Clamp(tonumber(setting(key)) or 0, 0, 1000) end

	return {
		hold = w("score_hold"), take = w("score_take"), take_free = w("score_take_free"),
		defense = w("score_defense"), war = w("score_war"),
	}
end

 
function MRP_Gang.SeasonPrizes()
	local function p(key) return math.Clamp(math.floor(tonumber(setting(key)) or 0), 0, 100000000) end

	return { p("prize_1"), p("prize_2"), p("prize_3") }
end

 
function MRP_Gang.RaidRetry()
	return math.Clamp(math.floor(tonumber(setting("raid_retry")) or 900), 0, 86400)
end

 
function MRP_Gang.MaxZones()
	return math.max(0, math.floor(tonumber(setting("max_zones")) or 0))
end

 
 
 
function MRP_Gang.MaxZonesOf(gang)
	if istable(gang) and not MRP_Gang.IsComplete(gang) then
		local base, full = MRP_Gang.BaseZones(), MRP_Gang.MaxZones()

		if full > 0 then base = math.min(base, full) end

		return base, true
	end

	return MRP_Gang.MaxZones(), false
end

 
function MRP_Gang.MaxAllies()
	return math.max(0, math.floor(tonumber(setting("max_allies")) or 0))
end

 
function MRP_Gang.WarDuration()
	return math.Clamp(math.floor(tonumber(setting("war_duration")) or 3600), 300, 86400)
end

 
function MRP_Gang.WarLoot()
	return math.Clamp((tonumber(setting("war_loot")) or 0) / 100, 0, 0.9)
end

 
function MRP_Gang.WarCooldown()
	return math.Clamp(math.floor(tonumber(setting("war_cooldown")) or 0), 0, 86400)
end

 
 
 
function MRP_Gang.WarKillDelay()
	return math.Clamp(math.floor(tonumber(setting("war_kill_delay")) or 45), 0, 3600)
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_gang", "Organisations",
	"Ce que coûte une organisation, ce qu'elle peut peser, et ce qu'on en voit.",
	"shield")

 
MRP.Settings.PoseButton("mrp_gang",
	"Les territoires se posent, se déplacent, se règlent (nom, rayon, revenu, capture) et se retirent " ..
	"dans l'éditeur de pose ({touche:@mrp_pose}), qui dessine leur cercle au sol.")

MRP.Settings.Register("mrp_gang", {
	key = "found_gold",
	type = "number",
	default = DEFAULTS.found_gold,
	min = 0, max = 100, decimals = 2, suffix = " G",
	label = "Prix de la fondation en Gold",
	help = "Payé par le fondateur, ou acheté d'avance dans la boutique Gold. " ..
		"0 : la fondation se paie en dollars, au prix ci-dessous.",
})

MRP.Settings.Register("mrp_gang", {
	key = "found_dollar",
	type = "bool",
	default = DEFAULTS.found_dollar,
	label = "Fondation en dollars (organisation de base)",
	help = "On fonde en dollars, au prix ci-dessous, une organisation de base : nom, tag, couleurs, rangs, " ..
		"coffre, canal /o et territoires, dans les limites ci-dessous. Elle s'améliore ensuite en " ..
		"organisation complète au prix de la fondation en Gold (boutique Gold, rayon Organisation), qui " ..
		"ouvre tout le reste. La fondation en Gold reste possible et donne directement l'organisation complète.",
})

MRP.Settings.Register("mrp_gang", {
	key = "upgrade_gold",
	type = "number",
	default = DEFAULTS.upgrade_gold,
	min = 0, max = 100, decimals = 2, suffix = " G",
	label = "Prix de l'organisation complète en Gold",
	help = "Ce que coûte le passage d'une organisation de base en organisation complète (boutique Gold, rayon " ..
		"Organisation). Indépendant du prix de la fondation. Se règle aussi, et se retire, dans le mode admin " ..
		"de la boutique. 0 : l'amélioration n'est pas en vente.",
})

MRP.Settings.Register("mrp_gang", {
	key = "found_cost",
	type = "number",
	default = DEFAULTS.found_cost,
	min = 0, max = 100000000, decimals = 0, suffix = " $",
	label = "Prix de la fondation en dollars",
	help = "L'organisation de base, quand la fondation en dollars est ouverte (et toute fondation quand le " ..
		"prix en Gold vaut 0). Prélevé au fondateur, et perdu : c'est le prix qui fait la rareté.",
})

MRP.Settings.Register("mrp_gang", {
	key = "base_members",
	type = "number",
	default = DEFAULTS.base_members,
	min = 2, max = 64, decimals = 0,
	label = "Effectif d'une organisation de base",
	help = "Fondateur compris. L'organisation complète passe à l'effectif à la fondation, plus ses paliers.",
})

MRP.Settings.Register("mrp_gang", {
	key = "base_zones",
	type = "number",
	default = DEFAULTS.base_zones,
	min = 0, max = 32, decimals = 0,
	label = "Territoires d'une organisation de base",
	help = "Territoires tenus en même temps, sans dépasser celui des organisations complètes. 0 : aucun.",
})

for _, f in ipairs(MRP_Gang.FullFeatures) do
	MRP.Settings.Register("mrp_gang", {
		key = f.setting,
		type = "bool",
		default = DEFAULTS[f.setting],
		label = "Réservé à l'organisation complète : " .. string.lower(f.label),
		help = "Coché : une organisation de base ne l'a pas, et le refus dit comment l'améliorer.",
	})
end

MRP.Settings.Register("mrp_gang", {
	key = "max_gangs",
	type = "number",
	default = DEFAULTS.max_gangs,
	min = 0, max = 64, decimals = 0,
	label = "Organisations en même temps",
	help = "0 : aucune limite (le choix de ModernlyRP : on limite les membres, pas les organisations). " ..
		"Au-delà de 0, plus personne ne fonde tant qu'une organisation n'a pas disparu.",
})

MRP.Settings.Register("mrp_gang", {
	key = "found_announce",
	type = "bool",
	default = DEFAULTS.found_announce,
	label = "Annoncer les fondations",
	help = "Tout le serveur apprend la naissance d'une organisation.",
})

MRP.Settings.Register("mrp_gang", {
	key = "found_playtime",
	type = "number",
	default = DEFAULTS.found_playtime,
	min = 0, max = 100, decimals = 0, suffix = " h",
	label = "Ancienneté exigée",
	help = "Heures de jeu avant de pouvoir fonder. Rejoindre n'en demande aucune : " ..
		"le filtre porte sur qui crée une structure, pas sur qui y entre.",
})

MRP.Settings.Register("mrp_gang", {
	key = "edit_cost",
	type = "number",
	default = DEFAULTS.edit_cost,
	min = 0, max = 1000000, decimals = 0, suffix = " $",
	label = "Prix d'une modification",
	help = "Prélevé à chaque enregistrement de l'identité (nom, tag, couleur, " ..
		"emblème, devise ou visibilité), et seulement si quelque chose a " ..
		"vraiment changé. Une organisation qui change de nom toutes les heures " ..
		"n'a plus de nom ; c'est ce prix qui rend l'identité stable.",
})

MRP.Settings.Register("mrp_gang", {
	key = "vault_max",
	type = "number",
	default = DEFAULTS.vault_max,
	min = 0, max = 100000000, decimals = 0, suffix = " $",
	label = "Plafond du coffre",
	help = "0 : aucun plafond. Un coffre borné pousse à dépenser plutôt qu'à " ..
		"thésauriser, mais un plafond trop bas fait perdre les dépôts de ceux " ..
		"qui arrivent après.",
})

MRP.Settings.Register("mrp_gang", {
	key = "take_default",
	type = "number",
	default = DEFAULTS.take_default,
	min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "Plafond de retrait proposé",
	help = "Valeur proposée quand un rang reçoit le droit de retirer, par tranche " ..
		"de 24 heures. Chaque organisation règle ensuite le sien ; le chef, lui, " ..
		"n'est jamais plafonné.",
})

MRP.Settings.Register("mrp_gang", {
	key = "salary_period",
	type = "number",
	default = DEFAULTS.salary_period,
	min = 60, max = 7200, decimals = 0, suffix = " s",
	label = "Période des salaires",
	help = "Chaque rang peut recevoir un salaire, fixé par le chef dans l'éditeur " ..
		"des rangs. Il est pris au coffre à chaque période, pour chaque membre " ..
		"connecté ; un coffre vide ne paie rien.",
})

MRP.Settings.Register("mrp_gang", {
	key = "salary_default",
	type = "number",
	default = DEFAULTS.salary_default,
	min = 0, max = 1000000, decimals = 0, suffix = " $",
	label = "Salaire proposé",
	help = "Salaire d'un rang neuf et des rangs d'une organisation qui vient " ..
		"d'être fondée. Chaque organisation règle ensuite le sien ; les rangs " ..
		"déjà en place ne changent pas.",
})

MRP.Settings.Register("mrp_gang", {
	key = "outfit_enabled",
	type = "bool",
	default = DEFAULTS.outfit_enabled,
	label = "Tenue d'organisation",
	help = "Un gradé pose une tenue commune, chaque membre la met d'un geste et " ..
		"achète chez un vendeur de vêtements les pièces qui lui manquent. " ..
		"Purement visuelle : aucun bonus.",
})

MRP.Settings.Register("mrp_gang", {
	key = "livery_enabled",
	type = "bool",
	default = DEFAULTS.livery_enabled,
	label = "Couleurs des véhicules",
	help = "Un gradé pose les couleurs de l'organisation en reprenant la carrosserie " ..
		"d'une de ses voitures ; chaque membre les met sur la sienne d'un clic, à la " ..
		"cabine de peinture, au prix habituel. Purement visuel : aucun bonus.",
})

MRP.Settings.Register("mrp_gang", {
	key = "outfit_cap_max",
	type = "number",
	default = DEFAULTS.outfit_cap_max,
	min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "Couleurs payées par le coffre : plafond maximum",
	help = "Le chef peut décider que le coffre paie les couleurs des membres (pièces " ..
		"de la tenue, couches de carrosserie imposées), dans un plafond par membre et " ..
		"par semaine qu'il choisit sans dépasser celui-ci. 0 : le coffre ne paie jamais. " ..
		"La main-d'œuvre et le Gold restent toujours à la charge du membre.",
})

MRP.Settings.Register("mrp_gang", {
	key = "outfit_call_delay",
	type = "number",
	default = DEFAULTS.outfit_call_delay,
	min = 0, max = 86400, decimals = 0, suffix = " s",
	label = "Délai entre deux appels en tenue",
	help = "Un appel en tenue envoie une demande à chaque membre connecté. Ce délai, " ..
		"par organisation, l'empêche de devenir une notification à répétition.",
})

MRP.Settings.Register("mrp_gang", {
	key = "max_members",
	type = "number",
	default = DEFAULTS.max_members,
	min = 2, max = 64, decimals = 0,
	label = "Effectif à la fondation",
	help = "Fondateur compris, avant tout palier acheté. Une organisation qui contient la moitié du serveur " ..
		"n'a plus personne en face.",
})

MRP.Settings.Register("mrp_gang", {
	key = "slot_tiers", type = "rows", default = {}, maxrows = 10, maxkey = 2,
	label = "Paliers de places",
	help = "Une organisation agrandit son effectif en achetant ces paliers en Gold, dans l'ordre (boutique Gold, "
		.. "rayon Organisation, ou depuis le menu de l'organisation). Chaque palier ajoute ses places à l'effectif "
		.. "de fondation. Un palier déjà acheté reste acquis si vous le retouchez ; en retirer un retire ses places.",
	addlabel = "Ajouter un palier…",
	columns = {
		{ key = "places", label = "Places en plus", type = "number", min = 1, max = 50, default = 5, suffix = " places" },
		{ key = "prix", label = "Prix", type = "number", min = 0.01, max = 100, default = 2, suffix = " G" },
	},
	options = CLIENT and function()
		local out = {}
		for i = 1, 10 do out[i] = { value = tostring(i), label = ("Palier %d"):format(i) } end
		return out
	end or nil,
})

MRP.Settings.Register("mrp_gang", {
	key = "max_ranks",
	type = "number",
	default = DEFAULTS.max_ranks,
	min = 2, max = 12, decimals = 0,
	label = "Nombre de rangs",
	help = "Le rang du fondateur compris. Au-delà de cinq ou six, une hiérarchie " ..
		"ne se retient plus.",
})

MRP.Settings.Register("mrp_gang", {
	key = "invite_ttl",
	type = "number",
	default = DEFAULTS.invite_ttl,
	min = 1, max = 120, decimals = 0, suffix = " min",
	label = "Durée d'une invitation",
	help = "Passé ce délai, l'invitation disparaît d'elle-même. Sans expiration, " ..
		"la liste des invitations en attente devient un cimetière.",
})

MRP.Settings.Register("mrp_gang", {
	key = "world_tags",
	type = "bool",
	default = DEFAULTS.world_tags,
	label = "Tags au-dessus des têtes",
	help = "Les membres se reconnaissent entre eux ; les autres ne voient que les " ..
		"organisations qui se sont déclarées publiques.",
})

 
 

MRP.Settings.Register("mrp_gang", {
	key = "hud",
	type = "bool",
	default = DEFAULTS.hud,
	label = "Bloc d'organisation sur le HUD",
	help = "Emblème, tag et rang porté, en haut à gauche de l'écran.",
})

MRP.Settings.Register("mrp_gang", {
	key = "chat_tag",
	type = "bool",
	default = DEFAULTS.chat_tag,
	label = "Tag dans le chat",
	help = "Préfixe coloré devant les messages. Comme les tags du monde, il ne " ..
		"s'affiche que pour ceux qui ont le droit de savoir.",
})

MRP.Settings.Register("mrp_gang", {
	key = "chat_channel",
	type = "bool",
	default = DEFAULTS.chat_channel,
	label = "Canal d'organisation (/o)",
	help = "Une radio entre membres d'une même organisation, sans limite de " ..
		"portée. Seuls les membres actifs l'entendent : sous l'uniforme, le " ..
		"canal est coupé dans les deux sens.",
})

MRP.Settings.Register("mrp_gang", {
	key = "zone_income",
	type = "number",
	default = DEFAULTS.zone_income,
	min = 0, max = 1000000, decimals = 0, suffix = " $",
	label = "Revenu d'un territoire",
	help = "Versé au coffre à chaque période, pour chaque zone tenue. Valeur " ..
		"proposée dans la fiche de l'éditeur de pose : chaque zone garde ensuite la sienne.",
})

MRP.Settings.Register("mrp_gang", {
	key = "income_period",
	type = "number",
	default = DEFAULTS.income_period,
	min = 30, max = 3600, decimals = 0, suffix = " s",
	label = "Période de versement",
	help = "Une zone disputée ne verse rien, et une organisation dont personne " ..
		"n'est connecté non plus.",
})

MRP.Settings.Register("mrp_gang", {
	key = "zone_capture",
	type = "number",
	default = DEFAULTS.zone_capture,
	min = 5, max = 3600, decimals = 0, suffix = " s",
	label = "Durée d'une prise",
	help = "Au minimum d'attaquants armés. Chaque attaquant en plus accélère de " ..
		"moitié, jamais au-delà du triple : sinon la carte se jouerait au nombre " ..
		"plutôt qu'à l'organisation. Valeur proposée à la pose, chaque zone garde la sienne.",
})

MRP.Settings.Register("mrp_gang", {
	key = "raid_min",
	type = "number",
	default = DEFAULTS.raid_min,
	min = 1, max = 16, decimals = 0,
	label = "Attaquants armés exigés",
	help = "Pour lancer une prise et la faire avancer. Seuls comptent les membres " ..
		"vivants, arme en main, hors des bâtiments.",
})

MRP.Settings.Register("mrp_gang", {
	key = "raid_grace",
	type = "number",
	default = DEFAULTS.raid_grace,
	min = 5, max = 600, decimals = 0, suffix = " s",
	label = "Sursis sous le minimum",
	help = "Sous le minimum d'attaquants, la jauge s'arrête ; passé ce délai, la " ..
		"prise échoue. Plus aucun attaquant debout sur la zone : échec immédiat.",
})

MRP.Settings.Register("mrp_gang", {
	key = "raid_max",
	type = "number",
	default = DEFAULTS.raid_max,
	min = 60, max = 3600, decimals = 0, suffix = " s",
	label = "Durée maximale d'une prise",
	help = "Une prise que la défense tient en échec jusque-là échoue.",
})

MRP.Settings.Register("mrp_gang", {
	key = "raid_shield",
	type = "number",
	default = DEFAULTS.raid_shield,
	min = 0, max = 86400, decimals = 0, suffix = " s",
	label = "Protection après une prise",
	help = "Le temps pour le nouveau propriétaire de s'installer avant d'être attaqué.",
})

MRP.Settings.Register("mrp_gang", {
	key = "raid_retry",
	type = "number",
	default = DEFAULTS.raid_retry,
	min = 0, max = 86400, decimals = 0, suffix = " s",
	label = "Délai après un échec",
	help = "L'organisation qui a échoué ne relance pas sur la même zone avant ce délai.",
})

MRP.Settings.Register("mrp_gang", {
	key = "zone_radius",
	type = "number",
	default = DEFAULTS.zone_radius,
	min = 100, max = 3000, decimals = 0, suffix = " u",
	label = "Rayon d'un territoire",
	help = "Valeur proposée à la pose. Deux zones ne peuvent pas se chevaucher.",
	 
	hidden = true,
})

MRP.Settings.Register("mrp_gang", {
	key = "max_zones",
	type = "number",
	default = DEFAULTS.max_zones,
	min = 0, max = 32, decimals = 0,
	label = "Territoires par organisation",
	help = "0 : aucune limite. Sans plafond, la première bande sérieuse prend " ..
		"toute la carte et il ne reste rien à disputer.",
})

local function scoreSetting(key, label, help)
	MRP.Settings.Register("mrp_gang", {
		key = key,
		type = "number",
		default = DEFAULTS[key],
		min = 0, max = 1000, decimals = 0, suffix = " pt",
		label = label,
		help = help,
	})
end

scoreSetting("score_hold", "Classement : une heure de territoire",
	"Points par heure et par zone tenue, connecté ou non. C'est le cœur du classement : " ..
	"à égalité, celle qui a tenu le plus longtemps passe devant.")
scoreSetting("score_take", "Classement : zone prise à une organisation", "Points par prise réussie sur une zone tenue.")
scoreSetting("score_take_free", "Classement : zone libre prise", "Points par prise d'une zone que personne ne tenait.")
scoreSetting("score_defense", "Classement : prise repoussée", "Points pour l'organisation dont la zone a résisté à une prise.")
scoreSetting("score_war", "Classement : guerre gagnée", "Points pour le vainqueur d'une guerre de diplomatie.")

local function prizeSetting(key, label)
	MRP.Settings.Register("mrp_gang", {
		key = key,
		type = "number",
		default = DEFAULTS[key],
		min = 0, max = 100000000, decimals = 0, suffix = " $",
		label = label,
		help = "Versée au coffre en fin de saison du passe, même au-delà du plafond du coffre. 0 : aucune prime.",
	})
end

prizeSetting("prize_1", "Prime de fin de saison : 1re")
prizeSetting("prize_2", "Prime de fin de saison : 2e")
prizeSetting("prize_3", "Prime de fin de saison : 3e")

MRP.Settings.Register("mrp_gang", {
	key = "max_allies",
	type = "number",
	default = DEFAULTS.max_allies,
	min = 0, max = 16, decimals = 0,
	label = "Alliances simultanées",
	help = "0 : aucune limite. Si tout le monde peut s'allier à tout le monde, " ..
		"il ne reste personne en face.",
})

MRP.Settings.Register("mrp_gang", {
	key = "war_duration",
	type = "number",
	default = DEFAULTS.war_duration,
	min = 300, max = 86400, decimals = 0, suffix = " s",
	label = "Durée d'une guerre",
	help = "À son terme, celui qui mène l'emporte. À égalité, personne ne gagne " ..
		"et personne ne paie.",
})

MRP.Settings.Register("mrp_gang", {
	key = "war_loot",
	type = "number",
	default = DEFAULTS.war_loot,
	min = 0, max = 90, decimals = 0, suffix = " %",
	label = "Butin de guerre",
	help = "Part du coffre du perdant qui passe au vainqueur. Sans enjeu, une " ..
		"déclaration de guerre n'est qu'une insulte ; à 100 %, l'organisation " ..
		"battue n'a plus de raison de continuer.",
})

MRP.Settings.Register("mrp_gang", {
	key = "war_cooldown",
	type = "number",
	default = DEFAULTS.war_cooldown,
	min = 0, max = 86400, decimals = 0, suffix = " s",
	label = "Délai avant de rattaquer les mêmes",
	help = "Sans ce délai, une organisation battue se fait remettre en guerre à " ..
		"la seconde où la précédente s'achève, et le harcèlement remplace le jeu.",
})

MRP.Settings.Register("mrp_gang", {
	key = "war_kill_delay",
	type = "number",
	default = DEFAULTS.war_kill_delay,
	min = 0, max = 3600, decimals = 0, suffix = " s",
	label = "Délai entre deux morts comptées",
	help = "Retuer la même personne tout de suite ne compte pas : c'est le schéma " ..
		"exact du fermage à deux comptes.",
})

MRP.Settings.Register("mrp_gang", {
	key = "zones",
	type = "action",
	label = "Territoires de la carte",
	help = "Qui tient chaque zone et depuis quand ; nom, rayon, revenu et durée de " ..
		"capture. Les zones se posent, se déplacent et se retirent dans l'éditeur " ..
		"de pose ({touche:@mrp_pose}).",
	button = "Ouvrir l'éditeur",
	icon = "pin",
	variant = "primary",
	onClick = CLIENT and function() MRP_Gang.ZoneEditor() end or nil,
})

MRP.Settings.Register("mrp_gang", {
	key = "admin_disband",
	type = "action",
	label = "Dissoudre une organisation",
	help = "Choisissez-la dans la liste de toutes les organisations. " ..
		"Ses membres sont libérés, ses territoires et ses pactes tombent, son coffre disparaît.",
	button = "Choisir…",
	icon = "trash",
	variant = "danger",
	onClick = CLIENT and function()
		MRP_Gang.AdminPurpose = "disband"
		net.Start("mrp_gang.Admin")
			MRP.Net.WriteString("list", 12)
		net.SendToServer()
	end or nil,
})

MRP.Settings.Register("mrp_gang", {
	key = "admin_palier",
	type = "action",
	label = "Organisation de base ou complète",
	help = "Fait passer une organisation de base en organisation complète, ou l'inverse, sans Gold. " ..
		"Ce qu'elle a déjà (membres, territoires, hangar) reste ; seuls les nouveaux gestes réservés changent.",
	button = "Choisir…",
	icon = "star",
	onClick = CLIENT and function()
		MRP_Gang.AdminPurpose = "palier"
		net.Start("mrp_gang.Admin")
			MRP.Net.WriteString("list", 12)
		net.SendToServer()
	end or nil,
})

if CLIENT then
	 
	local function choosePalier(list)
		local choices = {}

		for i, gang in ipairs(list) do
			choices[i] = { label = ("[%s] %s - %s"):format(gang.tag, gang.name,
				gang.complete == false and "de base" or "complète"), icon = gang.complete == false and "lock" or "star" }
		end

		MRP.Choose("Organisation de base ou complète", choices, function(index)
			local gang = list[index]

			if not gang then return end

			local up = gang.complete == false

			MRP.Confirm(up and ("« %s » en organisation complète ?"):format(gang.name)
					or ("« %s » en organisation de base ?"):format(gang.name),
				up and "Tout lui est ouvert, sans Gold : c'est un geste de l'équipe, noté au journal de l'organisation."
					or "Ce qu'elle a déjà reste ; les gestes réservés à l'organisation complète lui sont refusés. "
					.. "Aucun Gold n'est rendu.",
				function()
					net.Start("mrp_gang.Admin")
						MRP.Net.WriteString("palier", 12)
						net.WriteUInt(gang.id, 32)
					net.SendToServer()
				end,
				{ confirmLabel = up and "Passer en complète" or "Passer en base", variant = up and nil or "danger" })
		end)
	end

	net.Receive("mrp_gang.Admin", function()
		local list = MRP.Net.ReadTable() or {}
		local purpose = MRP_Gang.AdminPurpose

		MRP_Gang.AdminPurpose = nil

		if #list == 0 then return MRP.Notify("Aucune organisation enregistrée.", "info") end
		if purpose == "palier" then return choosePalier(list) end

		local choices = {}

		for i, gang in ipairs(list) do
			choices[i] = { label = ("[%s] %s - %d membre(s)"):format(gang.tag, gang.name, gang.members),
				icon = "shield" }
		end

		MRP.Choose("Dissoudre une organisation", choices, function(index)
			local gang = list[index]

			if not gang then return end

			MRP.Confirm(("Dissoudre « %s » ?"):format(gang.name),
				"Ses membres sont libérés et son coffre disparaît, sans retour possible.",
				function()
					net.Start("mrp_gang.Admin")
						MRP.Net.WriteString("disband", 12)
						net.WriteUInt(gang.id, 32)
					net.SendToServer()
				end,
				{ confirmLabel = "Dissoudre", variant = "danger" })
		end)
	end)
end

MRP.Settings.Register("mrp_gang", {
	key = "log_keep",
	type = "number",
	default = DEFAULTS.log_keep,
	min = 20, max = 1000, decimals = 0,
	label = "Entrées de journal conservées",
	help = "Par organisation. Les plus anciennes partent quand la limite est " ..
		"atteinte : c'est le journal qui règle les disputes, il vaut mieux qu'il " ..
		"soit long.",
})

