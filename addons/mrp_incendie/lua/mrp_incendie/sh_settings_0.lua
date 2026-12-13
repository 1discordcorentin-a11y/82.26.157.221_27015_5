-- oink.industries
-- lua source: addons/mrp_incendie/lua/mrp_incendie/sh_settings.lua








local I = MRP_Incendie
local ID = "mrp_incendie"

I.SettingsID = ID

MRP.Settings.Addon(ID, "Incendies", "Départs de feu, pompiers, lance, citernes et Molotov", "warning")
MRP.RegisterPrivilege(I.Privilege, "admin", "Gérer les incendies (poser les points, allumer, éteindre)")

MRP.Settings.PoseButton(ID,
	"Les points de départ de feu (nommés) et les bornes à incendie se posent, se déplacent, se renomment et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

local NUM = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	NUM[key] = { default = default, min = min, max = max }
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

local function staff(action)
	net.Start("mrp_incendie.Staff")
		MRP.Net.WriteString(action, 16)
	net.SendToServer()
end

 
 
 

MRP.Settings.Section(ID, "equipe", "Interventions", "Allumer, éteindre, vérifier ce qui est posé.")

reg({ key = "act_wave", type = "action",
	label = "Lancer un incendie",
	help = "Un départ de feu sur un point posé, choisi au hasard, sans attendre la prochaine vague ni le nombre de pompiers. La nature se choisit, ou se tire au hasard selon les poids.",
	button = "Lancer", icon = "play", variant = "primary",
	onClick = CLIENT and function()
		local choices = { { label = "Au hasard (selon les poids)", data = "" } }
		for _, id in ipairs(I.NatureOrder) do choices[#choices + 1] = { label = I.Natures[id].label, data = id } end

		MRP.Choose("Nature du feu", choices, function(_, _, data)
			staff(data ~= nil and data ~= "" and ("wave " .. data) or "wave")
		end)
	end or nil })

reg({ key = "act_here", type = "action",
	label = "Allumer un foyer où je vise",
	help = "Un foyer isolé, comme un départ de feu ordinaire : il paie la prime aux pompiers.",
	button = "Allumer", icon = "target", variant = "secondary",
	onClick = CLIENT and function() staff("here") end or nil })

reg({ key = "act_off", type = "action",
	label = "Tout éteindre",
	help = "Éteint tous les foyers de la carte, sans prime.",
	button = "Éteindre", icon = "close", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Tout éteindre", "Tous les foyers de la carte s'éteignent, sans prime.", function() staff("off") end,
			{ confirmLabel = "Éteindre", variant = "danger" })
	end or nil })

reg({ key = "act_list", type = "action",
	label = "État des incendies",
	help = "Foyers en cours, incendies, pompiers en service, points et bornes posés.",
	button = "Voir", icon = "eye", variant = "ghost",
	onClick = CLIENT and function() staff("list") end or nil })

 
 
 

MRP.Settings.Section(ID, "general", "Général")

reg({ key = "enabled", type = "bool", default = true,
	label = "Incendies actifs",
	help = "Coupé : plus aucun foyer ne s'allume (vagues, Molotov, équipe)." })

reg({ key = "jobs", type = "jobs", default = I.DefaultJobs, maxlen = 200,
	label = "Métiers pompiers",
	help = "Ils éteignent contre la prime, voient les repères et reçoivent les alertes." })

reg({ key = "engines", type = "classes", kind = "vehicle", default = I.DefaultEngines, maxlen = 400,
	label = "Engins à citerne",
	help = "Les véhicules Glide qui portent de l'eau pour la lance." })

 
 
 

MRP.Settings.Section(ID, "departs", "Départs de feu")

num("wave_minutes", 20, 2, 180, "Un départ de feu toutes les (min)",
	"Un point posé au hasard. Pas de nouveau départ tant que le précédent incendie brûle.")
num("min_pompiers", 1, 0, 10, "Pompiers en service pour qu'un feu parte")
num("wave_fires", 3, 1, 10, "Foyers au départ d'un incendie")
num("spread_seconds", 240, 30, 1800, "Un foyer gagne un voisin toutes les (s)")
num("max_fires", 30, 5, 100, "Foyers sur la carte, au plus",
	"Au-delà, plus de propagation ni de départ. Un Molotov passe outre.")
reg({ key = "extinguish_on_leave", type = "bool", default = true,
	label = "Tout s'éteint au départ du dernier pompier" })
num("orphan_life", 90, 10, 1800, "Sans pompier en service, un foyer s'éteint après (s)",
	"Un Molotov lancé quand personne n'est de garde ne brûle pas indéfiniment.")

 
 
 

MRP.Settings.Section(ID, "natures", "Natures de feu",
	"Tirée au hasard à chaque départ de feu, selon ces poids. Un Molotov allume toujours un feu ordinaire.")

 
 
 
local naturesDepart = {}
for _, id in ipairs(I.NatureOrder) do
	local n = I.Natures[id]
	naturesDepart[#naturesDepart + 1] = { key = id, actif = true, poids = n.poids or 0, modele = n.modele or "" }
end

local ANCIEN_MODELE = { electrique = "model_coffret", gaz = "model_vanne" }

reg({ key = "natures", type = "rows", default = naturesDepart, depart = true, maxrows = 8, maxkey = 16, lowerkey = true,
	label = "Natures de feu",
	help = "Feu ordinaire : l'eau suffit. Feu électrique : un coffret est posé près du feu, la lance n'y fait rien tant que le courant n'est pas coupé, l'extincteur marche. Fuite de gaz : une bouteille est posée près du feu, un foyer éteint se rallume tant que la vanne est ouverte. Une nature retirée, décochée ou à poids 0 ne part jamais. Modèle de la coupure introuvable sur le serveur : le feu devient ordinaire.",
	addlabel = "Choisir une nature…",
	options = CLIENT and function()
		local out = {}
		for _, id in ipairs(I.NatureOrder) do out[#out + 1] = { value = id, label = I.Natures[id].label } end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Active", type = "bool", default = true },
		{ key = "poids", label = "Poids", type = "number", min = 0, max = 100, decimals = 0, default = 25 },
		{ key = "modele", label = "Modèle de la coupure", type = "text", maxlen = 120, default = "",
			placeholder = "models/….mdl (électrique et gaz)" },
	},
	migrer = function(ancien)
		local out, vu = {}, false

		for _, r in ipairs(naturesDepart) do
			local poids = ancien("nat_" .. r.key)
			local modele = ANCIEN_MODELE[r.key] and ancien(ANCIEN_MODELE[r.key])

			if poids ~= nil or modele ~= nil then vu = true end

			out[#out + 1] = { key = r.key, actif = true, poids = tonumber(poids) or r.poids,
				modele = isstring(modele) and modele ~= "" and modele or r.modele }
		end

		return vu and out or nil
	end,
})
num("cut_seconds", 3, 1, 15, "Couper le courant ou fermer la vanne : touche d'usage maintenue (s)")
num("gaz_reprise", 6, 2, 60, "Vanne ouverte : un foyer éteint se rallume après (s)")

MRP.Settings.Section(ID, "braises", "Braises",
	"Un foyer éteint couve un moment : une seconde passe d'eau le noie. Laissé seul, il peut reprendre, et un feu repris ne paie plus.")

reg({ key = "braise_on", type = "bool", default = true,
	label = "Un foyer éteint couve avant de s'éteindre pour de bon" })
num("braise_seconds", 20, 5, 120, "Il couve pendant (s)")
num("braise_points", 30, 5, 100, "Eau pour noyer les braises (points)",
	"Un foyer en flammes tient 100 points.")
num("reprise_chance", 30, 0, 100, "Braises laissées seules : chance que le feu reprenne (%)")

 
 
 

MRP.Settings.Section(ID, "degats", "Dégâts")

num("dmg_player", 4, 0, 50, "Dégâts aux joueurs (toutes les 0,5 s)")
num("dmg_pompier", 2, 0, 50, "Dégâts aux pompiers (toutes les 0,5 s)")
num("burn_seconds", 10, 0, 30, "Joueur dans les flammes : brûle pendant (s)")
reg({ key = "smoke", type = "bool", default = true,
	label = "La fumée blesse aussi autour du foyer" })
num("dmg_vehicle", 6, 0, 100, "Dégâts aux véhicules dans les flammes (toutes les 0,5 s)")

 
 
 

MRP.Settings.Section(ID, "lutte", "Lance, extincteur et hache")

num("hose_power", 5, 1, 50, "Lance : efficacité par jet",
	"Un foyer tient 100 points, et en regagne 1 toutes les 10 s.")
num("hose_range", 700, 200, 3000, "Lance : longueur du tuyau (unités)",
	"Distance maximale entre le pompier et sa borne ou son engin. 52 unités = 1 m.")
num("tank_seconds", 120, 20, 900, "Citerne : secondes de jet")
num("refill_seconds", 30, 5, 600, "Citerne : remplissage complet à une borne (s)")
num("refill_range", 400, 100, 1500, "Borne : portée de remplissage (unités)",
	"Un engin à l'arrêt dans ce rayon se remplit ; un extincteur aussi, près d'un engin.")
num("ext_power", 3, 1, 50, "Extincteur : efficacité par jet")
num("ext_seconds", 30, 5, 300, "Extincteur : secondes de jet par charge")
num("axe_range", 450, 100, 2000, "Hache : force les portes à moins de (unités) d'un foyer")
num("axe_damage", 5, 0, 100, "Hache : dégâts aux joueurs")

 
 
 

MRP.Settings.Section(ID, "primes", "Primes", "Un foyer allumé par un joueur (Molotov) ne paie rien, un civil ne touche rien.")

num("prime", 75, 0, 2000, "Prime par foyer éteint ($)")
num("xp_fire", 20, 0, 500, "XP par foyer éteint",
	"Au barème des autres métiers : 25 l'arbre abattu, 20 la commande du B.T.P.")

 
 
 

function I.Num(key)
	local def = NUM[key]
	if not def then error("[mrp_incendie] réglage inconnu : " .. tostring(key)) end

	local v = tonumber(MRP.Settings.Get(ID, key))
	if not v or v ~= v then return def.default end

	return math.Clamp(v, def.min, def.max)
end

function I.Int(key) return math.floor(I.Num(key)) end

function I.Enabled(key)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return true end
	return v == true
end

function I.Text(key, default)
	local v = MRP.Settings.Get(ID, key)
	if not isstring(v) or string.Trim(v) == "" then return default end
	return string.Trim(v)
end

 
 
 
 
local naturesSource, naturesIndex = false, {}

function I.NatureLigne(id)
	local rows = MRP.Settings.Get(ID, "natures")

	if rows ~= naturesSource then
		naturesSource, naturesIndex = rows, {}
		for _, r in ipairs(istable(rows) and rows or naturesDepart) do
			if istable(r) and isstring(r.key) then naturesIndex[r.key] = r end
		end
	end

	return naturesIndex[id]
end

 
function I.NaturePoids(id)
	local r = I.Natures[id] and I.NatureLigne(id)
	if not r or r.actif == false then return 0 end

	return math.Clamp(tonumber(r.poids) or 0, 0, 100)
end

 
 
function I.NatureModele(id)
	local r = I.NatureLigne(id)
	local m = r and isstring(r.modele) and string.Trim(r.modele) or ""

	if m == "" then m = I.Natures[id] and I.Natures[id].modele or "" end

	return m ~= "" and m or nil
end

 
local cache = {}

local function listSetting(key, default)
	local raw = MRP.Settings.Get(ID, key)
	if raw == nil then raw = default end

	if cache[key] == nil or cache[key].raw ~= raw then
		cache[key] = { raw = raw, set = I.ParseList(raw) }
	end

	return cache[key].set
end

function I.JobSet() return listSetting("jobs", I.DefaultJobs) end
function I.EngineSet() return listSetting("engines", I.DefaultEngines) end

 
hook.Add("MRP.SettingChanged", "MRP_Incendie.Settings", function(addon, key)
	if addon == ID and key == "wave_minutes" and SERVER and I.ScheduleWaves then I.ScheduleWaves() end
end)

