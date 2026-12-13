-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/sh_settings.lua














MRP_Permis = MRP_Permis or {}

local CFG = MRP_Permis.Config

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_permis", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
 
 
 
 

 
function MRP_Permis.JobSet(raw) return MRP.JobSet(raw) end

 
function MRP_Permis.JobCommand(ply) return IsValid(ply) and MRP.JobCommand(ply) or "" end

 
 
 

function MRP_Permis.Enabled()      return setting("enabled", true) == true end
function MRP_Permis.RequireCard()  return setting("require_card", false) == true end
function MRP_Permis.GiveCard()     return setting("give_card", true) == true end
function MRP_Permis.Asked()        return math.floor(num("asked", 10, CFG.MinAsked, CFG.MaxAsked)) end
function MRP_Permis.CodeFaults()   return math.floor(num("code_faults", 3, 0, CFG.MaxAsked)) end
function MRP_Permis.QuestionTime() return math.floor(num("question_time", 45, 5, CFG.MaxSeconds)) end
function MRP_Permis.Tolerance()    return math.floor(num("tolerance", CFG.SpeedTolerance, 0, 60)) end
function MRP_Permis.StopSpeed()    return num("stop_vitesse", CFG.StopSpeed, 0.5, 15) end
function MRP_Permis.StopHold()     return num("stop_tenue", CFG.StopHold, 0.2, 5) end
function MRP_Permis.CheckDistance() return num("controle_portee", CFG.CheckDistance, 50, 600) end
function MRP_Permis.CrashForce()   return math.floor(num("crash_force", 900, 100, 20000)) end
function MRP_Permis.CrashDrop()    return math.floor(num("crash_drop", 25, 5, 200)) end
function MRP_Permis.Cooldown()     return math.floor(num("retry", 120, 0, 86400)) end

 
 
function MRP_Permis.ComputerModel() return CFG.ComputerModel end
function MRP_Permis.CodeValid()    return math.floor(num("code_valid", 0, 0, 365)) end

 
 
 

 
 
 
 
function MRP_Permis.PointsEnabled() return setting("points_enabled", false) == true end

function MRP_Permis.PointsMax()     return math.floor(num("points_max", CFG.PointsDefault, 1, CFG.PointsCeiling)) end
function MRP_Permis.Regen()         return setting("points_regen", true) == true end
function MRP_Permis.RegenMinutes()  return math.floor(num("points_regen_minutes", 120, 10, 1440)) end
function MRP_Permis.SuspendMax()    return math.floor(num("suspend_max", 120, 5, 1440)) end

 
 
 
function MRP_Permis.FinePoints()
	local raw = setting("fine_points", nil)
	local out = {}

	if not istable(raw) then raw = CFG.DefaultFinePoints end

	for _, row in ipairs(raw) do
		local id = istable(row) and tonumber(row.key)
		local pts = istable(row) and tonumber(row.value)

		if id and pts and pts == pts and pts > 0 then
			out[math.floor(id)] = math.min(math.floor(pts), CFG.PointsCeiling)
		end
	end

	return out
end

 
 
 
local function ruleValue(value)
	if not isstring(value) then return nil end

	value = string.Trim(value)

	if value == "" then return nil end
	if value == "-" or string.lower(value) == "aucun" then return false end

	local id = MRP_Permis.CleanId(value)

	return id ~= "" and id or nil
end

MRP_Permis.RuleValue = ruleValue

 
local function pairValue(raw, key)
	if not istable(raw) then return nil end

	for _, row in ipairs(raw) do
		if istable(row) and row.key == key then return ruleValue(row.value) end
	end
end

 
 
 
 
function MRP_Permis.ClassCategory(class)
	if not isstring(class) then return nil end

	return pairValue(setting("vehicle_cats", nil), string.lower(class))
end

 
 
 
 
function MRP_Permis.KindCategory(kind)
	local value = pairValue(setting("kind_cats", nil), kind)

	if value ~= nil then return value end

	for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do
		if k.id == kind then return ruleValue(k.default) or false end
	end

	return false
end

 
function MRP_Permis.DefaultKindRules()
	local out = {}

	for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do out[#out + 1] = { key = k.id, value = k.default } end

	return out
end

 
function MRP_Permis.ExemptJobs()
	return MRP_Permis.JobSet(setting("exempt_jobs", "police, motard, acu, swat, commandantswat, chief, legiste, medic, chefems, pompier, chefrfd, ouvrier, convoyeur, bucheron, chasseur, eboueur, livreur"))
end

 
function MRP_Permis.JobExempt(ply)
	local cmd = MRP_Permis.JobCommand(ply)

	if cmd == "" then return false end

	return MRP_Permis.ExemptJobs()[cmd] == true
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_permis", "Auto-école",
	"Le code, la conduite, et la carte de permis qui va avec.", "license")

local function reg(def) MRP.Settings.Register("mrp_permis", def) end

 
 
MRP.Settings.PoseButton("mrp_permis", "Les ordinateurs d'examen se posent, se déplacent et se retirent " ..
	"dans l'éditeur de pose ({touche:@mrp_pose}). Les points des parcours restent dans « Questions et parcours ».")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Auto-école active",
	help = "Décoché, plus personne ne peut passer d'examen. Les permis " ..
		"déjà délivrés restent valides.",
})

reg({
	key = "require_card", type = "bool", default = false,
	label = "Bloquer la conduite sans permis",
	help = "Coché, sans permis de la bonne catégorie le joueur ne peut pas " ..
		"prendre le volant. Décoché (par défaut), il conduit quand même, mais " ..
		"c'est illégal : la police contrôle la carte et verbalise.",
})

reg({
	key = "controle_portee", type = "number", default = CFG.CheckDistance, min = 50, max = 600,
	label = "Contrôle de la carte : portée (unités)",
	help = "La distance à laquelle un agent lit la carte du conducteur qu'il vise.",
})

reg({
	key = "exempt_jobs", type = "jobs", empty = "none", default = "police, motard, acu, swat, commandantswat, chief, legiste, medic, chefems, pompier, chefrfd, ouvrier, convoyeur, bucheron, chasseur, eboueur, livreur", maxlen = 240,
	label = "Métiers dispensés de permis",
	help = "Ceux-là conduisent sans permis, sans être en infraction : " ..
		"police, secours, dépanneur, élus.",
})


reg({
	key = "points_enabled", type = "bool", default = false,
	label = "Permis à points",
	help = "Décoché (par défaut, comme aux États-Unis) : pas de points du tout. " ..
		"Une contravention ne coûte que son amende, et la police peut " ..
		"suspendre le permis. Coché : une contravention retire des points et " ..
		"le permis est annulé à 0 ; ses réglages apparaissent en dessous " ..
		"(rouvrir l'onglet après avoir coché).",
})

reg({
	key = "points_max", type = "number", default = CFG.PointsDefault, min = 1, max = CFG.PointsCeiling,
	label = "Points du permis",
	help = "Le capital d'un permis neuf, et le plafond de la récupération. " ..
		"À 0 point, le permis est annulé : il faut repasser le code et la conduite.",
})

reg({
	key = "points_regen", type = "bool", default = true,
	label = "Récupérer les points avec le temps",
	help = "Coché, le conducteur regagne un point après un temps de jeu sans " ..
		"infraction, jusqu'au maximum.",
})

reg({
	key = "points_regen_minutes", type = "number", default = 120, min = 10, max = 1440,
	label = "Minutes de jeu sans infraction pour un point",
	help = "Le compteur repart de zéro à chaque point retiré. Ne compte que " ..
		"le temps connecté.",
})

reg({
	key = "suspend_max", type = "number", default = 120, min = 5, max = 1440,
	label = "Suspension maximale, en minutes",
	help = "La plus longue suspension qu'un agent peut prononcer. Elle ne " ..
		"s'écoule que connecté.",
})

reg({
	key = "fine_points", type = "pairlist", default = CFG.DefaultFinePoints,
	maxrows = 64, maxkey = 6, maxlen = 2, allowfree = false,
	label = "Points retirés par contravention",
	help = "Les contraventions du code pénal (onglet Police) qui retirent des " ..
		"points quand un agent verbalise un titulaire du permis. Une " ..
		"contravention absente de la liste ne retire que l'amende.",
	valuelabel = "Points",
	addlabel = "Ajouter une contravention…",
	options = CLIENT and function() return MRP_Permis.FineOptions() end or nil,
})

reg({
	key = "give_card", type = "bool", default = true,
	label = "Donner la carte à l'apparition",
	help = "Le joueur titulaire retrouve sa carte dans ses armes à chaque " ..
		"réapparition. Décoché, il doit la demander à l'auto-école.",
})

reg({
	key = "asked", type = "number", default = 10, min = CFG.MinAsked, max = CFG.MaxAsked,
	label = "Questions tirées par examen",
	help = "Tirées au hasard parmi celles de la catégorie. S'il y en a " ..
		"moins en réserve, l'examen porte sur tout ce qui existe.",
})

reg({
	key = "code_faults", type = "number", default = 3, min = 0, max = CFG.MaxAsked,
	label = "Fautes tolérées au code",
	help = "Au-delà, le code est ajourné.",
})

reg({
	key = "question_time", type = "number", default = 45, min = 5, max = CFG.MaxSeconds,
	label = "Secondes par question",
	help = "Le temps écoulé compte comme une mauvaise réponse.",
})

reg({
	key = "code_valid", type = "number", default = 0, min = 0, max = 365,
	label = "Validité du code, en jours",
	help = "0 : le code obtenu ne périme jamais. Sinon, il faut repasser " ..
		"le code au-delà de ce délai sans avoir décroché la conduite.",
})

reg({
	key = "tolerance", type = "number", default = CFG.SpeedTolerance, min = 0, max = 60,
	label = "Tolérance de vitesse, en km/h",
	help = "La faute n'est prononcée qu'au-delà de la limite du segment " ..
		"plus cette marge.",
})

 
reg({
	key = "stop_vitesse", type = "number", default = CFG.StopSpeed, min = 0.5, max = 15, decimals = 1,
	label = "Stop : vitesse d'arrêt, en km/h",
	help = "Au panneau STOP de l'examen, le véhicule est arrêté sous cette vitesse (le moteur ne rend jamais 0 pile).",
})

reg({
	key = "stop_tenue", type = "number", default = CFG.StopHold, min = 0.2, max = 5, decimals = 1,
	label = "Stop : temps d'arrêt, en secondes",
	help = "Le temps à tenir sous la vitesse d'arrêt dans la zone du STOP pour qu'elle compte.",
})

reg({
	key = "crash_force", type = "number", default = 900, min = 100, max = 20000,
	label = "Choc comptant comme accident",
	help = "Intensité du choc à partir de laquelle une faute est " ..
		"prononcée. Plus bas, le moindre frottement compte.",
})

reg({
	key = "crash_drop", type = "number", default = 25, min = 5, max = 200,
	label = "Chute de vitesse comptant comme choc",
	help = "En km/h perdus d'un coup. Un vrai choc casse la vitesse ; le " ..
		"contrôleur du véhicule, lui, absorbe une partie des contacts et " ..
		"ne les signale pas toujours.",
})

reg({
	key = "retry", type = "number", default = 120, min = 0, max = 86400,
	label = "Délai avant de repasser, en secondes",
	help = "Après un échec. 0 : on repasse immédiatement.",
})

reg({
	key = "edit", type = "action",
	label = "Questions et parcours",
	help = "Le code de la route, les parcours de conduite, leurs points et " ..
		"la limite de vitesse de chaque segment.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Permis.OpenEditor() end or nil,
})

MRP.Settings.Section("mrp_permis", "vehicules", "Permis selon le véhicule",
	"Les types de permis (A, B, C, bateau, hélicoptère...), et celui que demande chaque véhicule.")

reg({
	key = "types", type = "action",
	label = "Types de permis",
	help = "Créer un type (une lettre et un nom : « H » Hélicoptère), le renommer, " ..
		"changer son prix ou le retirer. Chaque type a son code et ses parcours. " ..
		"Retirer un type ne retire rien aux joueurs : les permis obtenus restent " ..
		"en base et reviennent si le type est recréé avec la même lettre.",
	button = "Gérer les types", icon = "license", variant = "primary",
	onClick = CLIENT and function() MRP_Permis.OpenEditor(nil, "cats") end or nil,
})

reg({
	key = "vehicles", type = "action",
	label = "Permis par véhicule",
	help = "Tous les véhicules du serveur (concession, métiers, services, vélos, " ..
		"trottinettes), rangés par famille. Chaque famille a son permis par " ..
		"défaut (voitures : B, motos : A, vélos et trottinettes : aucun), et " ..
		"chaque véhicule peut en demander un autre, ou aucun.",
	button = "Ouvrir la liste", icon = "key", variant = "secondary",
	onClick = CLIENT and function() MRP_Permis.OpenEditor(nil, "veh") end or nil,
})

 
 
reg({
	key = "kind_cats", type = "pairlist", default = MRP_Permis.DefaultKindRules(), hidden = true,
	maxrows = 16, maxkey = 16, maxlen = 8, lowerkey = true, allowfree = false,
	label = "Permis par famille de véhicules",
	valuelabel = "Permis",
})

reg({
	key = "vehicle_cats", type = "pairlist", default = {}, hidden = true,
	maxrows = 256, maxkey = 64, maxlen = 8, lowerkey = true, allowfree = true,
	label = "Permis demandé par véhicule",
	help = "Les exceptions à la règle de la famille : une lettre (A, B, C...), " ..
		"ou « - » pour aucun permis.",
	valuelabel = "Permis",
})

 
 
 
 
 

local POINTS_KEYS = { "points_max", "points_regen", "points_regen_minutes", "fine_points" }

local function syncPointsHidden()
	local off = not MRP_Permis.PointsEnabled()

	for _, key in ipairs(POINTS_KEYS) do
		local def = MRP.Settings.Def("mrp_permis", key)

		if def then def.hidden = off end
	end
end

syncPointsHidden()

hook.Add("MRP.SettingChanged", "MRP_Permis.PointsHidden", function(addon, key)
	if addon == "mrp_permis" and key == "points_enabled" then syncPointsHidden() end
end)

