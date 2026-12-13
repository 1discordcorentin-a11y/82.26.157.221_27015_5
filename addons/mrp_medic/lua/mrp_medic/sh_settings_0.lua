-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_settings.lua








local M = MRP_Medic
local ID = "mrp_medic"

M.AdminPrivilege = "mrp_medic_admin"

local function setting(key, fallback)
	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

 
 
 

function M.Enabled()         return setting("enabled", true) == true end

 
function M.BleedTime()       return num("bleed_time", 180, 30, 900) end
function M.GiveUpDelay()     return num("giveup_delay", 45, 0, 600) end
function M.GiveUpAlone()     return num("giveup_alone", 10, 0, 600) end
function M.GiveUpHold()      return num("giveup_hold", 2, 0.5, 5) end
function M.FinishHealth()    return int("finish_health", 50, 0, 500) end
function M.MuteDown()        return setting("mute_down", true) == true end
function M.AlertMedics()     return setting("alert_medics", true) == true end
function M.Severity()        return setting("severity", true) == true end

 
function M.HealAmount()      return int("heal_amount", 40, 1, 100) end
function M.HealTime()        return num("heal_time", 1.5, 0.3, 10) end
function M.StableTime()      return num("stable_time", 120, 10, 600) end
function M.StableHold()      return num("stable_hold", 3, 0.5, 10) end
function M.BandageAmount()   return int("bandage_amount", 20, 1, 100) end
function M.BandageTime()     return num("bandage_time", 2, 0.3, 10) end
function M.BandageBleed()    return num("bandage_bleed", 20, 0, 120) end
function M.KitOn()           return setting("kit_on", true) == true end
function M.KitTime()         return num("kit_time", 300, 30, 1800) end
function M.ReviveHealth()    return int("revive_health", 30, 1, 100) end
function M.DefibHits()       return int("defib_hits", 3, 1, 5) end

 
 
 
 
local chocsSource, chocs = false, {}

 
 
function M.DefibChoc(n)
	local rows = setting("defib_chocs", nil)

	if rows ~= chocsSource then
		chocsSource, chocs = rows, {}
		for _, r in ipairs(istable(rows) and rows or {}) do
			local i = istable(r) and tonumber(r.key)
			if i then chocs[math.floor(i)] = r end
		end
	end

	local D = M.Config.Defib

	for i = n, 1, -1 do
		local r = chocs[i]
		if r then
			return math.Clamp((tonumber(r.zone) or 20) / 100, 0.05, 0.6), math.Clamp(tonumber(r.periode) or 2.2, 0.8, 6)
		end
	end

	local i = math.Clamp(n, 1, #D.Zone)

	return D.Zone[i], D.Period[i]
end
function M.DefibPenalty()    return num("defib_penalty", 5, 0, 60) end
function M.Range()           return num("range", 90, 50, 150) end

 
function M.AmbulanceRefill() return num("ambulance_refill", 2, 0, 10) end
function M.BedTime()         return num("bed_time", 8, 2, 60) end

 
function M.FeeRespawn()      return int("fee_respawn", 500, 0, 100000) end
function M.FeeRevive()       return int("fee_revive", 400, 0, 100000) end  
function M.FeeBed()          return int("fee_bed", 500, 0, 100000) end  
function M.Prime()           return int("prime", 200, 0, 100000) end  
function M.BandageMax()      return int("bandage_max", 10, 1, 50) end

 
function M.WoundsOn()         return setting("wounds_enabled", true) == true end
function M.WoundBonus()       return num("wound_bonus", 15, 0, 120) end
function M.GamePenalty()      return num("game_penalty", 3, 0, 30) end
function M.GameTimeout()      return num("game_timeout", 30, 10, 120) end
 
function M.GameTolerance()    return num("game_tolerance", 150, 50, 300) / 100 end
function M.GameLength()       return num("game_length", 70, 40, 150) / 100 end

 
function M.FightOn()          return setting("fight_enabled", true) == true end
function M.FightPeriod()      return num("fight_period", 1.0, 0.6, 2) end
function M.FightStreak()      return int("fight_streak", 5, 2, 20) end
function M.FightGain()        return num("fight_gain", 4, 0, 30) end
function M.FightMax()         return num("fight_max", 30, 0, 300) end

 
function M.BlocOn()           return setting("bloc_enabled", true) == true end
function M.BlocWait()         return num("bloc_wait", 120, 10, 600) end

 
function M.GuideOn()          return setting("guide_gps", true) == true end
 
function M.CallGPSOn()        return setting("call_gps", true) == true end

 
function M.MissionsOn()       return setting("missions_enabled", true) == true end
function M.MissionInterval()  return num("mission_interval", 300, 60, 3600) end
function M.MissionMax()       return int("mission_max", 2, 1, 6) end
function M.MissionCalm()      return num("mission_calm", 180, 0, 1800) end
function M.MissionTime()      return num("mission_time", 240, 60, 900) end
function M.MissionXP()        return int("mission_xp", 15, 0, 500) end

 
 
 
local genresDepart = {}
for _, id in ipairs(M.MissionGenreOrder) do
	local g = M.MissionGenres[id]
	genresDepart[#genresDepart + 1] = { key = id, actif = true, prime = g.prime, poids = g.poids }
end

 
local genresSource, genres = false, {}

 
 
function M.MissionGenre(genre)
	local rows = setting("missions_genres", nil)

	if rows ~= genresSource then
		genresSource, genres = rows, {}
		for _, r in ipairs(istable(rows) and rows or genresDepart) do
			if istable(r) and isstring(r.key) then genres[r.key] = r end
		end
	end

	return genres[genre]
end

 
function M.MissionGenreOn(genre)
	local r = M.MissionGenres[genre] and M.MissionGenre(genre)
	return r ~= nil and r.actif ~= false
end

 
 
function M.MissionGenrePoids(genre)
	local g = M.MissionGenres[genre]
	if not g or g.eau or not M.MissionGenreOn(genre) then return 0 end

	return math.Clamp(tonumber(M.MissionGenre(genre).poids) or 0, 0, 100)
end

 
 
function M.MissionPay(genre)
	local r = M.MissionGenre(genre)
	local g = M.MissionGenres[genre]
	local v = tonumber(r and r.prime) or (g and g.prime) or 900

	return math.floor(math.Clamp(v, 0, 100000))
end

 
function M.NPCEnabled()      return setting("npc_enabled", true) == true end
function M.NPCPriceHP()      return num("npc_price_hp", 10, 0, 1000) end

 
function M.NPCPrice(ply)
	local missing = math.max(0, ply:GetMaxHealth() - ply:Health())

	return math.ceil(missing * M.NPCPriceHP())
end

function M.NPCPriceArmor()   return num("npc_price_armor", 0, 0, 1000) end









function M.NPCArmorMissing(ply)
	local P = MRP_Perma
	if not (P and P.ArmorOf) or not IsValid(ply) then return nil end

	local level = P.ArmorOf(ply) or 0
	if level <= 0 then return nil end
	if P.JobBlocked and P.JobBlocked(ply) then return nil end
	if ply.isArrested and ply:isArrested() then return nil end    

	return math.max(0, level - ply:Armor())
end

 
function M.NPCArmorPrice(ply)
	return math.ceil((M.NPCArmorMissing(ply) or 0) * M.NPCPriceArmor())
end

 
function M.MedicJobs()
	local set = {}

	for cmd in string.gmatch(string.lower(tostring(setting("medic_jobs", "medic, chefems"))), "[^,%s]+") do
		set[cmd] = true
	end

	return set
end

 
M.DefaultAmbulances = "vapid_sandking_ambulance"

 
function M.AmbulanceClasses()
	local set, any = {}, false

	for cls in string.gmatch(string.lower(tostring(setting("ambulance_classes", M.DefaultAmbulances))), "[^,%s]+") do
		set[cls] = true
		any = true
	end

	return set, any
end

 
 
 

MRP.Settings.Addon(ID, "Médecine", "À terre, soins, défibrillateur, ambulance, hôpital et factures", "medkit")

MRP.RegisterPrivilege(M.AdminPrivilege, "superadmin", "Relever un joueur à terre, poser les lits et les points d'hôpital")

 
 
 
 
M.RespawnPrivilege = "mrp_medic_respawn"
M.RespawnGroups = { "operator" }

MRP.RegisterPrivilege(M.RespawnPrivilege, "admin", "Remettre en jeu un joueur mort (sans attendre son réveil) ou à terre")

local function reg(def) MRP.Settings.Register(ID, def) end

 
MRP.Settings.PoseButton(ID)

MRP.Settings.Section(ID, "general", "Général")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Médecine active",
	help = "Coupé, les joueurs meurent comme d'habitude. Ceux qui sont à terre sont relevés.",
})

reg({
	key = "medic_jobs", type = "jobs", default = "medic, chefems", maxlen = 200,  
	label = "Métiers médecins",
	help = "Ils soignent sans outil : plaques sur les blessés, l'ambulance et les lits ({touche:+use}, molette), roue {touche:+menu_context}.",
})

reg({
	key = "bleed_time", type = "number", default = 180, min = 30, max = 900,
	label = "Saignement (s)",
	help = "Le temps qu'un blessé à terre tient avant de mourir, sans aide.",
})

reg({
	key = "giveup_delay", type = "number", default = 45, min = 0, max = 600,
	label = "Lâcher prise : délai (s)",
	help = "Après la chute, le temps avant de pouvoir abandonner ({touche:+jump} maintenu) quand un médecin est en service.",
})

reg({
	key = "giveup_alone", type = "number", default = 10, min = 0, max = 600,
	label = "Lâcher prise sans médecin (s)",
	help = "Le même délai quand aucun médecin n'est en service : inutile de faire attendre.",
})

reg({
	key = "finish_health", type = "number", default = 50, min = 0, max = 500,
	label = "Achever : vie du blessé à terre",
	help = "Les dégâts reçus à terre l'entament ; à zéro, il meurt. 50 : deux ou trois balles de pistolet. 0 : un blessé à terre ne peut plus être achevé.",
})

reg({
	key = "mute_down", type = "bool", default = true,
	label = "Blessé à terre muet",
	help = "Ni voix ni tchat en jeu (les commandes et le hors-jeu passent). Il entend toujours ce qui se dit autour de lui.",
})

reg({
	key = "severity", type = "bool", default = true,
	label = "Blessures graves",
	help = "Tombé par balle, explosion, brûlure ou véhicule : le défibrillateur ne suffit pas, il faut l'amener au lit d'hôpital. Coupé, tout le monde se réanime sur place.",
})

reg({
	key = "alert_medics", type = "bool", default = true,
	label = "Prévenir les médecins à chaque chute",
	help = "Une notification et un repère à l'écran, même sans appel téléphonique.",
})

MRP.Settings.Section(ID, "soins", "Soins et bandages")

reg({
	key = "heal_amount", type = "number", default = 40, min = 1, max = 100,
	label = "Trousse : soin (PV)",
})

reg({
	key = "heal_time", type = "number", default = 1.5, min = 0.3, max = 10, decimals = 1,
	label = "Trousse : durée d'un soin (s)",
})

reg({
	key = "stable_time", type = "number", default = 120, min = 10, max = 600,
	label = "Stabilisation : durée (s)",
	help = "Toutes ses blessures soignées, le saignement est suspendu pendant ce temps : la fenêtre pour le transport.",
})

reg({
	key = "bandage_amount", type = "number", default = 20, min = 1, max = 100,
	label = "Bandage : soin (PV)",
})

reg({
	key = "bandage_time", type = "number", default = 2, min = 0.3, max = 10, decimals = 1,
	label = "Bandage : durée (s)",
})

reg({
	key = "bandage_bleed", type = "number", default = 20, min = 0, max = 120,
	label = "Bandage sur un blessé à terre (+s)",
	help = "Comprimer la plaie : le saignement gagne ce temps. Ne relève pas.",
})

MRP.Settings.Section(ID, "kitpolice", "Kit de stabilisation de la police",
	"Remis à chaque policier à sa prise de service à l'armurerie : un seul usage, sur un seul blessé à terre, dont le saignement est suspendu le temps qu'un médecin arrive. Repris à la fin du service ; un nouveau à la prise de service suivante.")

reg({
	key = "kit_on", type = "bool", default = true,
	label = "Remettre le kit aux policiers",
})

reg({
	key = "kit_time", type = "number", default = 300, min = 30, max = 1800,
	label = "Kit : saignement suspendu pendant (s)",
	help = "Le répit donné au blessé, le temps qu'un médecin arrive. Un médecin peut ensuite le stabiliser à son tour.",
})

MRP.Settings.Section(ID, "blessures", "Blessures et gestes")

reg({
	key = "wounds_enabled", type = "bool", default = true,
	label = "Blessures localisées",
	help = "Tête, torse, bras, jambes selon l'endroit touché, un geste par blessure (trois au plus). Coupé : une seule hémorragie à compresser.",
})

reg({
	key = "wound_bonus", type = "number", default = 15, min = 0, max = 120,
	label = "Blessure soignée (+s)",
	help = "Le temps que gagne le patient à chaque blessure soignée. Toutes soignées, il est stabilisé.",
})

reg({
	key = "game_penalty", type = "number", default = 3, min = 0, max = 30,
	label = "Geste raté (-s)",
	help = "Le temps que perd le patient à chaque geste raté. Le geste reprend aussitôt.",
})

reg({
	key = "game_timeout", type = "number", default = 30, min = 10, max = 120,
	label = "Geste laissé en plan (s)",
	help = "Au-delà, le geste s'arrête de lui-même.",
})

reg({
	key = "game_tolerance", type = "number", default = 150, min = 50, max = 300,
	label = "Tolérance des gestes (%)",
	help = "Zones vertes plus larges et marges d'erreur plus grandes, pour tous les gestes, bloc compris. 100 : la difficulté d'origine ; plus haut, plus facile. Les gains ne changent pas.",
})

reg({
	key = "game_length", type = "number", default = 70, min = 40, max = 150,
	label = "Longueur des gestes (%)",
	help = "Nombre de battements, de tours de garrot et de points de suture, temps à tenir la compresse. 100 : la longueur d'origine ; plus bas, plus court. Les gains ne changent pas.",
})

MRP.Settings.Section(ID, "lutte", "Rester conscient")

reg({
	key = "fight_enabled", type = "bool", default = true,
	label = "Le blessé lutte",
	help = "À terre, un clic sur chaque battement de cœur : une série réussie lui fait gagner quelques secondes.",
})

reg({
	key = "fight_period", type = "number", default = 1.0, min = 0.6, max = 2, decimals = 2,
	label = "Battement (s)",
})

reg({
	key = "fight_streak", type = "number", default = 5, min = 2, max = 20,
	label = "Battements d'affilée pour gagner",
})

reg({
	key = "fight_gain", type = "number", default = 4, min = 0, max = 30,
	label = "Gain d'une série (+s)",
})

reg({
	key = "fight_max", type = "number", default = 30, min = 0, max = 300,
	label = "Gain au plus par chute (s)",
})

MRP.Settings.Section(ID, "defibrillateur", "Défibrillateur")

reg({
	key = "revive_health", type = "number", default = 30, min = 1, max = 100,
	label = "PV après réanimation",
})

reg({
	key = "defib_hits", type = "number", default = 3, min = 1, max = 5,
	label = "Défibrillateur : chocs à réussir",
})

reg({
	key = "defib_penalty", type = "number", default = 5, min = 0, max = 60,
	label = "Défibrillateur : temps perdu par choc raté (s)",
})

do
	local D = M.Config.Defib
	local depart = {}

	for i = 1, #D.Zone do
		depart[#depart + 1] = { key = tostring(i), zone = math.Round(D.Zone[i] * 100), periode = D.Period[i] }
	end

	reg({
		key = "defib_chocs", type = "rows", default = depart, depart = true, maxrows = 5, maxkey = 1,
		label = "Défibrillateur : difficulté de chaque choc",
		help = "La largeur de la zone verte et le temps d'un aller-retour du curseur, du premier choc au dernier. "
			.. "Plus étroite et plus rapide, la réanimation est plus difficile. Un choc sans ligne reprend celle du choc d'avant.",
		addlabel = "Choisir un choc…",
		options = function()
			local out = {}
			for i = 1, 5 do out[#out + 1] = { value = tostring(i), label = i == 1 and "1er choc" or (i .. "e choc") } end
			return out
		end,
		columns = {
			{ key = "zone", label = "Zone verte", type = "number", default = 20, min = 5, max = 60, decimals = 0, suffix = " %" },
			{ key = "periode", label = "Aller-retour", type = "number", default = 2.2, min = 0.8, max = 6, decimals = 2, suffix = " s" },
		},
	})
end

reg({
	key = "range", type = "number", default = 90, min = 50, max = 150,
	label = "Portée des gestes (unités)",
})

MRP.Settings.Section(ID, "ambulance", "Ambulance")

reg({
	key = "ambulance_classes", type = "classes", kind = "vehicle", default = M.DefaultAmbulances, maxlen = 400,
	label = "Classes d'ambulance",
	help = "Les véhicules (par défaut, le Ford F-350 EMS). Vide : tout véhicule Glide sert d'ambulance.",
})

reg({
	key = "ambulance_refill", type = "number", default = 2, min = 0, max = 10, decimals = 1,
	label = "Ambulance : recharge du saignement (s par s)",
	help = "Pendant le transport, le minuteur est gelé et remonte de ce temps chaque seconde.",
})

MRP.Settings.Section(ID, "hopital", "Hôpital")

reg({
	key = "bloc_enabled", type = "bool", default = true,
	label = "Bloc opératoire",
	help = "Sur le lit, le médecin opère le blessé grave (inciser, réparer, refermer). Seulement avec « Blessures graves » ; un blessé léger couché sur un lit est soigné seul en quelques secondes, comme quand le bloc est coupé.",
})

reg({
	key = "bloc_wait", type = "number", default = 120, min = 10, max = 600,
	label = "Bloc : le lit soigne seul après (s)",
	help = "Si personne n'opère le blessé grave couché sur le lit dans ce délai, le lit le soigne seul, sans tampon.",
})

reg({
	key = "bed_time", type = "number", default = 8, min = 2, max = 60,
	label = "Lit sans bloc : durée des soins (s)",
})

reg({
	key = "guide_gps", type = "bool", default = true,
	label = "Guider le médecin jusqu'au lit",
	help = "Blessé installé dans l'ambulance : le point GPS mène au lit libre le plus proche (sinon à un point de réveil de l'hôpital). Blessé sorti de l'ambulance : le point mène au lit, et s'efface en y arrivant.",
})

reg({
	key = "call_gps", type = "bool", default = true,
	label = "Point GPS vers le blessé qui appelle",
	help = "Un blessé à terre appelle les secours ({touche:+use}) : chaque médecin en service et libre reçoit un point GPS jusqu'à lui, effacé à l'arrivée ou quand le blessé se relève.",
})

MRP.Settings.Section(ID, "missions", "Missions de la ville")

reg({
	key = "missions_enabled", type = "bool", default = true,
	label = "Missions quand la ville est calme",
	help = "Malaises, accidents, noyades : des passants à secourir sur les points posés (F7, « Lieu d'intervention »). Payées par la ville.",
})

reg({
	key = "mission_interval", type = "number", default = 300, min = 60, max = 3600,
	label = "Une mission toutes les (s)",
	help = "En moyenne, quand un médecin est en service et que personne n'est à terre.",
})

reg({
	key = "mission_max", type = "number", default = 2, min = 1, max = 6,
	label = "Missions en même temps (max)",
})

reg({
	key = "mission_calm", type = "number", default = 180, min = 0, max = 1800,
	label = "Calme depuis (s)",
	help = "Pas de mission tant qu'un joueur est à terre, ni dans ce délai après la dernière chute.",
})

reg({
	key = "mission_time", type = "number", default = 240, min = 60, max = 900,
	label = "Temps de la victime (s)",
	help = "Le temps qu'a le médecin pour arriver et la soigner.",
})

reg({
	key = "missions_genres", type = "rows", default = genresDepart, depart = true, maxrows = 8, maxkey = 16, lowerkey = true,
	label = "Genres de mission",
	help = "Malaise : arrêt cardiaque, le défibrillateur. Accident : une ou deux blessures à soigner. "
		.. "Noyade : massage cardiaque puis défibrillateur, seulement sur un lieu posé au bord de l'eau. "
		.. "Le poids compte pour les lieux « au hasard », d'où la noyade ne part jamais. Un genre retiré ou décoché ne part plus.",
	addlabel = "Choisir un genre…",
	options = CLIENT and function()
		local out = {}
		for _, id in ipairs(M.MissionGenreOrder) do out[#out + 1] = { value = id, label = M.MissionGenres[id].label } end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "prime", label = "Prime", type = "number", min = 0, max = 100000, decimals = 0, default = 900, suffix = " $" },
		{ key = "poids", label = "Poids au hasard", type = "number", min = 0, max = 100, decimals = 0, default = 50 },
	},
	 
	 
	migrer = function(ancien)
		local out, vu = {}, false

		for _, r in ipairs(genresDepart) do
			local v = ancien("mission_pay_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, actif = true, prime = tonumber(v) or r.prime, poids = r.poids }
		end

		return vu and out or nil
	end,
})

reg({
	key = "mission_xp", type = "number", default = 15, min = 0, max = 500,
	label = "XP de métier par vie sauvée",
})

MRP.Settings.Section(ID, "factures", "Factures, primes et bandages")

reg({
	key = "fee_respawn", type = "number", default = 500, min = 0, max = 100000,
	label = "Frais d'hôpital à la mort ($)",
	help = "Prélevés à la réapparition après un saignement ou un abandon. Ce qui manque est effacé.",
})

reg({
	key = "fee_revive", type = "number", default = 400, min = 0, max = 100000,  
	label = "Facture d'une réanimation ($)",
	help = "Payée par le patient au médecin.",
})

reg({
	key = "fee_bed", type = "number", default = 500, min = 0, max = 100000,  
	label = "Facture d'un passage au lit ($)",
	help = "Payée par le patient au médecin qui l'a amené.",
})

reg({
	key = "prime", type = "number", default = 200, min = 0, max = 100000,  
	label = "Prime du médecin ($)",
	help = "Versée par la ville en plus de la facture. Jamais à celui qui a blessé, une fois par patient toutes les 10 min.",
})

reg({
	key = "bandage_max", type = "number", default = 10, min = 1, max = 50,
	label = "Bandages en poche (max)",
})

MRP.Settings.Section(ID, "soigneur", "Soigneur de l'hôpital")

reg({
	key = "npc_enabled", type = "bool", default = true,
	label = "Soigneur actif",
	help = "Le PNJ qui remet la vie pleine contre de l'argent. Il se pose dans l'éditeur de pose ({touche:@mrp_pose}) et ferme tant qu'un ambulancier est en service.",
})

reg({
	key = "npc_price_hp", type = "number", default = 10, min = 0, max = 1000, decimals = 1,
	label = "Prix par PV soigné ($)",
	help = "Le soin coûte la vie à remettre multipliée par ce prix : 70 PV à 10 $, 700 $. L'argent sort du jeu.",
})

reg({
	key = "npc_price_armor", type = "number", default = 0, min = 0, max = 1000, decimals = 1,
	label = "Prix par point de gilet ($)",
	help = "Qui a un gilet à vie peut le faire remplir au soigneur, seul ou avec sa vie (boutons visibles pour eux seuls). Le prix est le gilet à remettre multiplié par ce prix. 0 : gratuit, le gilet a déjà été payé.",
})

 
 
 
 
 
 
 

local function action(key, def)
	def.key, def.type = key, "action"
	reg(def)
end

MRP.Settings.Section(ID, "staff", "Gestes du staff")

action("admin_list", {
	label = "Hôpital de cette carte",
	help = "Points de réveil, lits et blessés à terre, avec leur distance. Un clic sur une ligne la retire, ou relève le blessé.",
	button = "Voir la liste", icon = "menu", variant = "primary",
	onClick = CLIENT and function() M.AdminList() end or nil,
})

action("admin_spawn_clear", {
	label = "Retirer tous les points de réveil",
	help = "Tous ceux de cette carte. Pour n'en retirer qu'un, passez par la liste.",
	button = "Tout retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function() M.AdminSpawnClear() end or nil,
})

action("admin_mission", {
	label = "Lancer une mission",
	help = "Une victime tout de suite sur un lieu d'intervention, sans attendre que la ville soit calme. Les médecins en service sont prévenus.",
	button = "Lancer", icon = "medkit", variant = "secondary",
	onClick = CLIENT and function() M.AdminMission() end or nil,
})

action("admin_revive", {
	label = "Relever un joueur à terre",
	help = "D'office, avec toute sa vie, sans facture ni prime. Le joueur est prévenu que c'est le staff.",
	button = "Choisir", icon = "heart", variant = "secondary",
	onClick = CLIENT and function() M.AdminRevive() end or nil,
})

