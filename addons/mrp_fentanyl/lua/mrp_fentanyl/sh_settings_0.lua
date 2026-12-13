-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_settings.lua








local F = MRP_Fentanyl
local ID = "mrp_fentanyl"

MRP.Settings.Addon(ID, "Fentanyl", "Laboratoire clandestin, overdoses et Naloxone", "warning")
MRP.RegisterPrivilege(F.Privilege, "superadmin", "Gérer le fentanyl (poser les PNJ, outils de test)")

local R = MRP.Settings.Reader(ID)

 
 
 
local BORNES = {}

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({
		key = key, type = "number", default = default, min = min, max = max,
		decimals = decimals, label = label, help = help,
	})
end

 
 
MRP.Settings.PoseButton(ID,
	"Les acheteurs de cachets se posent, se déplacent, changent de modèle et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

 
 
 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Laboratoires actifs",
	help = "Coupé : le fournisseur ne vend plus, les appareils posés s'arrêtent. Les effets en cours continuent.",
})

reg({
	key = "manual", type = "bool", default = true,
	label = "Gestes à la main (vue de poste, à la souris)",
	help = "Verser, ouvrir la vanne, enfourner, sortir un plateau, ensacher : le joueur le fait lui-même. Coupé : l'appareil joue l'animation seul, comme avant.",
})

 
 
 

reg({
	key = "category_lab", type = "text", default = "Laboratoire", maxlen = 32,
	label = "Catégorie du F4 (laboratoire)",
})

 
 
 
local articles, ARTICLE = {}, {}

for _, kind in ipairs(F.StationOrder) do
	local def = F.Stations[kind]
	BORNES["price_" .. kind] = { default = def.price, min = 0, max = 100000 }
	BORNES["max_" .. kind] = { default = def.max, min = 1, max = 6 }
	ARTICLE[kind] = def.name
	articles[#articles + 1] = { key = kind, prix = def.price, max = def.max }
end

for _, kind in ipairs(F.ItemOrder) do
	local def = F.Items[kind]
	if def.buy then
		BORNES["price_" .. kind] = { default = def.price, min = 0, max = 20000 }
		BORNES["max_" .. kind] = { default = def.max or 3, min = 1, max = 10 }
		ARTICLE[kind] = def.name
		articles[#articles + 1] = { key = kind, prix = def.price, max = def.max or 3 }
	end
end

F.ArticleNoms = ARTICLE

reg({
	key = "articles", type = "rows", default = articles, depart = true, maxrows = 32, maxkey = 32,
	label = "Prix et quantités du F4",
	help = "Le prix de chaque poste et de chaque produit, et combien un joueur en a au plus (un fût vidé libère sa place).",
	options = CLIENT and function()
		local out = {}
		for _, r in ipairs(articles) do out[#out + 1] = { value = r.key, label = ARTICLE[r.key] or r.key } end
		return out
	end or nil,
	columns = {
		{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 100000, decimals = 0, default = 1000 },
		{ key = "max", label = "Au plus", type = "number", min = 1, max = 10, decimals = 0, default = 2 },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(articles) do
			local p, m = ancien("price_" .. r.key), ancien("max_" .. r.key)
			if p ~= nil or m ~= nil then vu = true end
			out[#out + 1] = { key = r.key, prix = tonumber(p) or r.prix, max = tonumber(m) or r.max }
		end
		return vu and out or nil
	end,
})

 
 
 

num("load_time",    4,   1, 20,   "Versement d'un ingrédient (s)",
	"À la main : la durée d'une charge versée à plein débit, sans relâcher.")
num("spill_penalty", 40, 0, 100,  "Versé à côté : qualité perdue pour un versement entièrement renversé (points)",
	"Gestes à la main. Réacteur : la moyenne de ses versements. Balance et presse : chaque versement compte. Un bac de vidange qui déborde perd la même chose, au prorata.")
num("heat_time",    60,  10, 600, "Réacteur : chauffe (s)")
num("react_time",   180, 20, 1800, "Réacteur : réaction d'une charge (s)")
num("react_extra",  33,  0, 100,  "Réacteur : réaction allongée par charge en plus (%)",
	"Trois charges à 33 % : 3 min, 4 min, 5 min. Plus de volume, un peu plus d'attente, et tout perdu d'un coup en cas de surchauffe.")
num("window_time",  90,  10, 600, "Réacteur : fenêtre à qualité pleine (s)")
num("overdone_time", 100, 10, 600, "Réacteur : de 100 % à 50 % de qualité (s)",
	"Après la fenêtre, la qualité baisse ; à 50 % le lot est perdu et fume.")
num("drain_time",   6,   2, 30,   "Vidange du réacteur (s)")
num("hood_penalty", 15,  0, 50,   "Réaction sans hotte : qualité perdue (points)")
num("dry_time",     180, 20, 1800, "Étuve : séchage (s)")
num("press_time",   90,  10, 900, "Presse : pressage (s)")
num("pills_low",    60,  5, 300,  "Cachets par bocal : dosage faible")
num("pills_normal", 40,  5, 300,  "Cachets par bocal : dosage normal")
num("pills_high",   26,  5, 300,  "Cachets par bocal : dosage fort")
num("purge_time",   8,   2, 30,   "Purger un lot perdu (s tenues)")
num("shake_effort", 12000, 2000, 60000, "Secousse du bocal : effort à fournir",
	"Somme des à-coups (u/s) à imprimer au bocal tenu en main, en secouant la souris. 12 000 : environ 4 s de secousse franche.")

 
 
 

num("pill_value", 700,  1, 5000, "Valeur d'un cachet (dosage normal, 100 %) ($)",
	"Calée pour environ 400 k$/h avec un labo complet tenu par un joueur seul et trois acheteurs (24 bocaux par heure). Voir CONCEPTION.md.")
num("npc_rate",   0.75, 0.1, 1.5, "Rachat PNJ (part de la valeur)", nil, 2)
num("mult_low",   0.7, 0.1, 3, "Multiplicateur dosage faible", nil, 2)
num("mult_high",  1.55, 0.1, 3, "Multiplicateur dosage fort", nil, 2)
num("demand_max", 120,  1, 1000, "Demande d'un acheteur PNJ (cachets)")
num("demand_regen", 10, 1, 600, "Un cachet de demande revient toutes les (s)",
	"10 s : 360 cachets par heure et par acheteur. Trois acheteurs absorbent un labo complet (environ 960 cachets par heure).")
num("npc_od_chance", 15, 0, 100, "Dosage fort : chance d'overdose d'un client PNJ (%)",
	"Par vente. La police reçoit alors une alerte près de l'acheteur.")
num("xp_batch", 60, 0, 1000, "XP par lot pressé")

 
 
 

num("halflife",     240, 30, 1800, "Charge : demi-vie (s)")
num("charge_low",   22, 1, 150, "Charge d'un cachet faible")
num("charge_normal", 32, 1, 150, "Charge d'un cachet normal")
num("charge_high",  48, 1, 150, "Charge d'un cachet fort")
num("fume_charge",  6,  0, 50,  "Vapeurs sans hotte (charge / 5 s)")
num("smoke_charge", 10, 0, 50,  "Fumée d'un lot perdu (charge / 5 s)")
num("powder_charge", 18, 0, 100, "Poudre manipulée sans protection (charge / geste)")
num("dismantle_charge", 12, 0, 100, "Démantèlement sans protection (charge)")
num("ppe_minutes",  30, 1, 240, "Durée du kit de protection (min)")
num("od_time",      90, 15, 600, "Overdose : temps avant la mort (s)")
num("revive_charge", 40, 0, 95, "Charge après la Naloxone")
num("revive_health", 25, 1, 100, "Santé après la Naloxone")

 
 
 

reg({
	key = "rescue_jobs", type = "jobs", default = "medic, chefems", maxlen = 200,
	label = "Métiers des secours",
	help = "Ils ne produisent pas, et reçoivent la Naloxone à chaque apparition.",
})

num("naloxone_price", 600, 0, 20000, "Prix de la Naloxone au F4 ($)")

reg({
	key = "category", type = "text", default = "Santé", maxlen = 32,
	label = "Catégorie du F4 (Naloxone)",
})

num("dismantle_time", 6, 1, 30, "Démanteler (s tenues, police)")
num("revive_time", 3, 1, 15, "Administrer la Naloxone (s tenues)")

 
 
 

num("sound_range", -10, -30, 10, "Sons : portée (dB)",
	"Ajouté au niveau de chaque son du labo (machines, gestes, alertes). -10 : on l'entend à peu près deux fois moins loin qu'à l'origine ; 0 : la portée d'origine. Effet immédiat.")
num("sound_volume", 80, 0, 150, "Sons : volume (%)",
	"Volume de tous les sons du labo, de près comme de loin. 100 : le volume d'origine.")
num("sound_reach", 1500, 300, 4000, "Sons : distance où le labo se tait (unités)",
	"Au-delà, la hotte, le réacteur, l'étuve, la presse et les gestes ne s'entendent plus du tout, en fondu sur les 500 dernières unités. 2 500 à l'origine.")

 
 
 

function F.Num(key)
	local b = BORNES[key]
	if not b then return R.Num(key) end

	local pref, kind = string.match(key, "^(%a+)_(.+)$")
	local r = (pref == "price" or pref == "max") and F.ArticleNoms and F.ArticleNoms[kind] and R.Row("articles", kind)

	return MRP.Settings.Bound(r and r[pref == "price" and "prix" or "max"], b.default, b.min, b.max)
end

function F.Int(key) return math.floor(F.Num(key)) end

function F.Enabled() return R.Bool("enabled", true) end

 
function F.ManualOn() return R.Bool("manual", true) end

function F.Text(key, fallback) return R.Text(key, fallback) end

 
function F.JobList(key)
	local out = {}
	for part in string.gmatch(F.Text(key, ""), "[^,]+") do
		local cmd = string.lower(string.Trim(part))
		if cmd ~= "" then out[cmd] = true end
	end
	return out
end

function F.StationPrice(kind) return F.Int("price_" .. kind) end
function F.ItemPrice(kind) return F.Int("price_" .. kind) end

function F.DoseCharge(dose)
	local d = F.Doses[dose]
	return d and F.Num("charge_" .. d.key) or 0
end

function F.DoseMult(dose)
	if dose == F.DOSE_LOW then return F.Num("mult_low") end
	if dose == F.DOSE_HIGH then return F.Num("mult_high") end
	return 1
end

 
function F.PillsPerJar(dose)
	local d = F.Doses[dose]
	return F.Int("pills_" .. (d and d.key or "normal"))
end

 
function F.ReactTime(n)
	return F.Num("react_time") * (1 + F.Num("react_extra") / 100 * (math.max(1, n) - 1))
end

 
function F.PillValue(dose, quality)
	return F.Num("pill_value") * F.DoseMult(dose) * math.Clamp(quality or 0, 0, 100) / 100
end

