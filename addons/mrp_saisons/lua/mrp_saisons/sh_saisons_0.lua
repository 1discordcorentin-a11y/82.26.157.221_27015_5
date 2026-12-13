-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/sh_saisons.lua

















MRP_Saisons = MRP_Saisons or {}

local S = MRP_Saisons
local ID = "mrp_saisons"

S.ID = ID
S.Priv = "mrp_saisons_manage"

S.NetAdmin = "mrp_saisons.Admin"       
S.NetData = "mrp_saisons.Data"         
S.NetAsk = "mrp_saisons.Ask"           
S.NetStatus = "mrp_saisons.Status"
S.NetFlash = "mrp_saisons.Flash"       
S.NetHint = "mrp_saisons.Hint"

S.VarActives = "mrp_saisons.actives"

S.WeaponClass = "mrp_boule_neige"
S.BallClass = "mrp_boule_neige_proj"
S.SnowmanClass = "mrp_bonhomme_neige"
S.SyncEcrases = "mrp_saisons.ecrases"    
S.NetBuild = "mrp_saisons.Build"
S.NetCiel = "mrp_saisons.Ciel"          
S.NetSuie = "mrp_saisons.Suie"          
S.NetLargage = "mrp_saisons.Largage"    
S.RudolphClass = "mrp_saisons_rudolph"

MRP.RegisterPrivilege(S.Priv, "superadmin", "Fêtes et saisons : allumer une fête, poser le décor et les lumières (mrp_saisons)")

for _, n in ipairs({ S.NetAdmin, S.NetData, S.NetAsk, S.NetStatus, S.NetFlash, S.NetHint, S.NetBuild, S.NetCiel, S.NetSuie, S.NetLargage }) do MRP.Net.Register(n) end

 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local v = MRP.Settings.Get(ID, key)

	if v == nil then return fallback end

	return v
end

local function num(key, fallback, min, max)
	local v = tonumber(setting(key, fallback))

	if not v or v ~= v then return fallback end

	return math.Clamp(v, min, max)
end

S.Setting = setting
S.Num = num

 
function S.DecorDistance()  return num("decor_distance", 2000, 500, 12000) end

 
function S.LightDistance()  return num("lum_distance", 2500, 500, 12000) end
function S.LightCap()       return math.floor(num("lum_plafond", 200, 20, 3000)) end
function S.LightDay()       return num("lum_jour", 0.8, 0, 2) end
function S.LightNight()     return num("lum_nuit", 1, 0, 2) end
function S.LightWire()      return setting("lum_cable", true) == true end

 
function S.BallsOn()        return setting("boules_on", true) == true end
function S.BallsMax()       return math.floor(num("boules_max", 6, 1, 50)) end
function S.BallsScoop()     return num("boules_ramasser", 1.2, 0.2, 10) end
function S.BallsRate()      return num("boules_cadence", 0.7, 0.2, 5) end
function S.BallsForce()     return num("boules_force", 1100, 300, 3000) end
function S.BallsPush()      return num("boules_poussee", 90, 0, 600) end
function S.BallsFlash()     return num("boules_flash", 1, 0, 5) end
function S.BallsHits()      return math.floor(num("boules_touches", 4, 0, 30)) end
function S.BallsWindow()    return num("boules_fenetre", 8, 1, 60) end
function S.BallsDown()      return num("boules_sol", 4, 1, 30) end
function S.BallsImmune()    return num("boules_protection", 8, 0, 120) end

 
function S.SkyAltitude()    return num("ciel_altitude", 1400, 300, 4000) end
function S.SkyZigAmp()      return num("ciel_zigzag", 450, 0, 3000) end
function S.SkyZigWave()     return num("ciel_zigzag_onde", 3200, 800, 20000) end
function S.SkySpeed()       return num("ciel_vitesse", 450, 200, 3000) end
function S.SkyWreckLife()   return num("ciel_epave_vie", 10, 1, 120) end
function S.SkySearch()      return num("ciel_fouille", 8, 0, 60) end
function S.SkyGiftMin()     return math.floor(num("ciel_cadeau_min", 1000, 0, 1e7)) end
function S.SkyGiftMax()     return math.max(S.SkyGiftMin(), math.floor(num("ciel_cadeau_max", 3000, 0, 1e7))) end
function S.SkyGiftModel()
	local m = setting("ciel_cadeau_modele", "models/mrp_saisons/noel/cadeau.mdl")
	return (isstring(m) and string.match(m, "^models/mrp_saisons/[%w_]+/[%w_]+%.mdl$")) and m or "models/mrp_saisons/noel/cadeau.mdl"
end
function S.SkyMinPlayers()  return math.floor(num("ciel_joueurs", 1, 0, 128)) end
function S.SkyTrap()        return num("ciel_piege", 20, 0, 100) / 100 end
function S.SkyDrops()       return math.floor(num("ciel_largage", 3, 0, 10)) end
function S.RudolphOn()      return setting("rudolph_on", true) == true end
function S.RudolphMin()     return math.floor(num("rudolph_min", 3000, 0, 1e7)) end
function S.RudolphMax()     return math.max(S.RudolphMin(), math.floor(num("rudolph_max", 8000, 0, 1e7))) end
function S.RudolphLife()    return num("rudolph_vie", 8, 1, 60) end
function S.RudolphSpeed()   return num("rudolph_vitesse", 330, 100, 800) end

 
function S.BattleLength()   return num("bataille_duree", 10, 1, 60) end
function S.BattleAuto()     return num("bataille_auto", 0, 0, 600) end
function S.BattleMin()      return math.floor(num("bataille_joueurs", 4, 2, 128)) end
function S.BattleHitPts()   return math.floor(num("bataille_touche", 1, 0, 100)) end
function S.BattleKoPts()    return math.floor(num("bataille_ko", 3, 0, 100)) end
function S.BattlePrize()    return math.floor(num("bataille_prime", 2000, 0, 1e7)) end
function S.BattleMsg()      return tostring(setting("bataille_msg", "Bataille de boules de neige : la police contre les citoyens, {minutes} minutes !")) end

 
 
function S.BattleSide(ply)
	if not IsValid(ply) then return "civils" end
	if MRP.Settings and MRP.Settings.HasJob then
		return MRP.Settings.HasJob(ID, "bataille_police", ply) and "police" or "civils"
	end
	return (ply.isCP and ply:isCP()) and "police" or "civils"
end
function S.SkyVolume()      return num("ciel_volume", 0.8, 0, 1) end
function S.SkyMsgCrash()    return tostring(setting("ciel_msg_chute", "Le traîneau du Père Noël s'est écrasé ({lieu}) ! Ses cadeaux sont éparpillés.")) end
function S.SkyMsgTaken()    return tostring(setting("ciel_msg_pris", "{joueur} a fouillé l'épave du traîneau du Père Noël.")) end
function S.SkyMsgGone()     return tostring(setting("ciel_msg_fin", "L'épave du traîneau a été déblayée.")) end

 
function S.SnowmenOn()      return setting("bonhomme_on", true) == true end
function S.SnowmenMax()     return math.floor(num("bonhomme_max", 12, 0, 100)) end
function S.SnowmenPer()     return math.floor(num("bonhomme_pelletees", 2, 1, 20)) end
function S.SnowmenDelay()   return num("bonhomme_delai", 1, 0.3, 10) end
function S.SnowmenLife()    return num("bonhomme_vie", 20, 1, 600) end
function S.SnowmenIdle()    return num("bonhomme_abandon", 3, 1, 60) end
function S.SnowmenReward()  return math.floor(num("bonhomme_recompense", 0, 0, 100000)) end
function S.SnowmenMinWork() return math.floor(num("bonhomme_min_pelletees", 3, 0, 100)) end
function S.SnowmenCrush()   return setting("bonhomme_ecraser", true) == true end
function S.SnowmenRespawn() return num("bonhomme_retour", 5, 0.5, 240) end
function S.SnowmenPile()    return num("bonhomme_tas", 30, 5, 600) end






S.SnowmanModel = "models/mrp_saisons/noel/bonhomme_neige_grand.mdl"
S.SnowmanParts = {
	{ bg = "middle", label = "le ventre" },
	{ bg = "head", label = "la tête" },
	{ bg = "eyes", label = "les yeux" },
	{ bg = "nose", label = "le nez" },
	{ bg = "mouth", label = "la bouche" },
	{ bg = "buttons_base", label = "les boutons du bas" },
	{ bg = "buttons", label = "les boutons" },
	{ bg = "scarf", label = "l'écharpe" },
	{ bg = "hand_1", label = "un bras" },
	{ bg = "hand_2", label = "l'autre bras" },
}





S.SeedFetes = {
	{ key = "noel", nom = "Noël", debut = "01/12", fin = "31/12", auto = true },
	{ key = "saint_valentin", nom = "Saint-Valentin", debut = "10/02", fin = "15/02", auto = true },
	{ key = "paques", nom = "Pâques", debut = "", fin = "", auto = false },
	{ key = "ete", nom = "Été", debut = "01/07", fin = "31/08", auto = true },
	{ key = "halloween", nom = "Halloween", debut = "24/10", fin = "02/11", auto = true },
}

function S.Fetes()
	local out = {}

	for _, row in ipairs(setting("fetes", S.SeedFetes) or {}) do
		if istable(row) and isstring(row.key) and row.key ~= "" then
			out[#out + 1] = {
				id = row.key,
				nom = (isstring(row.nom) and row.nom ~= "") and row.nom or row.key,
				debut = row.debut, fin = row.fin,
				auto = row.auto ~= false,
			}
		end
	end

	return out
end

function S.Fete(id)
	for _, f in ipairs(S.Fetes()) do
		if f.id == id then return f end
	end
end

function S.FeteName(id)
	local f = S.Fete(id)

	return f and f.nom or tostring(id)
end

 
function S.FeteChoices()
	local out = {}

	for _, f in ipairs(S.Fetes()) do out[#out + 1] = { value = f.id, label = f.nom } end

	return out
end

 
function S.ParseDay(text)
	local d, m = string.match(tostring(text or ""), "^%s*(%d%d?)%s*[/%.%-]%s*(%d%d?)%s*$")

	d, m = tonumber(d), tonumber(m)

	if not d or not m or m < 1 or m > 12 or d < 1 or d > 31 then return nil end

	return m * 100 + d
end

 
function S.InPeriod(fete, time)
	local a, b = S.ParseDay(fete.debut), S.ParseDay(fete.fin)

	if not a or not b then return false end

	local t = os.date("*t", time)
	local today = t.month * 100 + t.day

	if a <= b then return today >= a and today <= b end

	return today >= a or today <= b
end

 
 
 
 
 
local activesRaw, activesSet

function S.Actives()
	local raw = GetGlobal2String(S.VarActives, "")

	if raw ~= activesRaw or not activesSet then
		local set = {}

		for id in string.gmatch(raw, "[^,]+") do set[id] = true end

		activesRaw, activesSet = raw, set
	end

	return activesSet
end

 
 
 

S.Colors = {
	{ value = "blanc_chaud", label = "Blanc chaud", rgb = { 255, 205, 140 } },
	{ value = "blanc_froid", label = "Blanc froid", rgb = { 200, 225, 255 } },
	{ value = "multicolore", label = "Multicolore" },
	{ value = "rouge", label = "Rouge", rgb = { 255, 50, 40 } },
	{ value = "vert", label = "Vert", rgb = { 60, 230, 90 } },
	{ value = "bleu", label = "Bleu", rgb = { 70, 120, 255 } },
	{ value = "or", label = "Or", rgb = { 255, 180, 50 } },
	{ value = "rose", label = "Rose", rgb = { 255, 110, 190 } },
	{ value = "violet", label = "Violet", rgb = { 170, 90, 255 } },
	{ value = "orange", label = "Orange", rgb = { 255, 120, 20 } },
}

 
S.Multi = { { 255, 50, 40 }, { 60, 230, 90 }, { 70, 120, 255 }, { 255, 180, 50 }, { 255, 110, 190 } }

S.Anims = {
	{ value = "fixe", label = "Fixe" },
	{ value = "scintille", label = "Scintillement doux" },
	{ value = "chenillard", label = "Chenillard" },
	{ value = "couleurs", label = "Couleurs qui tournent" },
	{ value = "clignote", label = "Clignotement" },
}

S.ColorByValue = {}
for _, c in ipairs(S.Colors) do S.ColorByValue[c.value] = c end

 
S.Styles = {
	{ value = "ampoules", label = "Guirlande lumineuse (fil et ampoules de verre)" },
	{ value = "sapin", label = "Guirlande de sapin (branches, ampoules, noeuds)" },
	{ value = "stalactites", label = "Rideau de stalactites (pampilles lumineuses)" },
	{ value = "halo", label = "Halos seuls (le plus léger)" },
}

S.StyleByValue = {}
for _, st in ipairs(S.Styles) do S.StyleByValue[st.value] = st end

 
 
 















S.Motifs = {
	{ value = "couronne", label = "Couronne de sapin" },
	{ value = "hasard", label = "Motif lumineux, un de chaque en alternance" },
	{ value = "flocon", label = "Flocon" },
	{ value = "etoile", label = "Étoile" },
	{ value = "sucre_orge", label = "Sucre d'orge" },
	{ value = "sapin", label = "Sapin" },
	{ value = "aucun", label = "Aucun" },
}

S.LampGarlands = {
	{ value = "sapin", label = "Branches de sapin et ampoules" },
	{ value = "ampoules", label = "Fil et ampoules" },
	{ value = "aucune", label = "Aucune" },
}

 
S.ColorsOrNone = { { value = "aucune", label = "Aucune" } }
for _, c in ipairs(S.Colors) do S.ColorsOrNone[#S.ColorsOrNone + 1] = { value = c.value, label = c.label } end

S.LampModel = "models/props_c17/lamppost03a_on.mdl"
S.CaneModel = "models/mrp_saisons/noel/sucre_orge.mdl"

 
 
S.WreathModel = "models/mrp_saisons/noel/couronne.mdl"
 
S.GiantCaneModel = "models/mrp_saisons/noel/sucre_orge_geant2.mdl"
S.PlazaTreeModel = "models/mrp_saisons/noel/sapin_place.mdl"







S.ModelFallback = {
	[S.GiantCaneModel] = { m = S.CaneModel, s = 10.3, relever = true },
	[S.PlazaTreeModel] = { m = "models/mrp_saisons/noel/sapin_decore.mdl", s = 2.85 },
}

 
 
 
 
 
S.SeedLamps = {
	{ key = S.LampModel, actif = true, guirlande = "sapin", couleur = "multicolore", anim = "scintille",
	  bas = 60, haut = 290, motif = "couronne", motif_couleur = "or", motif_haut = 348, motif_taille = 46,
	  entre = "sapin", entre_max = 1700,
	  pied = S.GiantCaneModel, pied_un_sur = 0, pied_taille = 1.3 },
}

 
 
 
 
 
function S.PoleRadius(radii, z)
	local n = istable(radii) and #radii or 0
	if n == 0 then return 6 end

	local r = tonumber(radii[math.Clamp(math.floor(z / 20 + 0.5) + 1, 1, n)]) or 0

	return (r > 0.5 and r < 40) and r or 6
end

local function choiceOr(v, list, fallback)
	for _, c in ipairs(list) do if c.value == v then return v end end
	return fallback
end

S.GiftModel = "models/mrp_saisons/noel/cadeau.mdl"
S.SnowmanModel = "models/mrp_saisons/noel/bonhomme_neige.mdl"

 
 
S.SeedDecorLit = {
	 
	 
	{ key = S.PlazaTreeModel, etoile = "or", etoile_haut = 420, etoile_avance = 0, etoile_taille = 26,
	  guirlande = "aucune", relever = false, cadeaux = 0, teinte = "aucune" },
	{ key = "models/mrp_saisons/noel/sapin_decore.mdl", etoile = "or", etoile_haut = 146, etoile_avance = 8, etoile_taille = 11,
	  guirlande = "multicolore", relever = false, cadeaux = 6, teinte = "aucune" },
	{ key = S.CaneModel, etoile = "aucune", etoile_haut = 0, etoile_avance = 0, etoile_taille = 11, guirlande = "aucune", relever = true,
	  cadeaux = 0, teinte = "aucune" },
	{ key = S.GiftModel, etoile = "aucune", etoile_haut = 0, etoile_avance = 0, etoile_taille = 11, guirlande = "aucune", relever = false,
	  cadeaux = 0, teinte = "hasard" },
}

S.Teintes = { { value = "aucune", label = "Aucune" }, { value = "hasard", label = "Au hasard, une par pièce" } }
for _, c in ipairs(S.Colors) do
	if c.rgb then S.Teintes[#S.Teintes + 1] = { value = c.value, label = c.label } end
end

 
S.GiftColors = {
	{ 200, 28, 36 }, { 28, 130, 60 }, { 230, 175, 40 }, { 40, 90, 200 }, { 150, 50, 170 }, { 235, 235, 235 }, { 220, 90, 30 },
}







S.TreeShapes = {
	{ value = "boule", label = "Feuillu (boule)" },
	{ value = "cone", label = "Sapin (cône)" },
}

S.SeedTrees = {
	{ key = "models/props_foliage/ah_medium_pine.mdl", actif = true, forme = "cone", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/props_foliage/maple_001_l.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/props_foliage/urban_streettree01.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/props_foliage/r_maple1.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/props/de_nuke/hr_nuke/foliage/tree_small_beech_02.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/uc/props_foliage/oaktree_a.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
	{ key = "models/props_campus/maple01.mdl", actif = true, forme = "boule", couleur = "blanc_chaud", anim = "scintille" },
}

S.SeedBenches = {
	{ key = "models/unioncity2/props_street/street_bench.mdl", actif = true, dessus = S.GiftModel, dessus_un_sur = 3,
	  dessus_taille = 1, cote = S.SnowmanModel, cote_un_sur = 4, cote_taille = 0.8 },
	{ key = "models/props/de_piranesi/pi_bench.mdl", actif = true, dessus = S.GiftModel, dessus_un_sur = 3,
	  dessus_taille = 1, cote = S.SnowmanModel, cote_un_sur = 4, cote_taille = 0.8 },
	{ key = "models/props/de_inferno/bench_wood.mdl", actif = true, dessus = S.GiftModel, dessus_un_sur = 3,
	  dessus_taille = 1, cote = S.SnowmanModel, cote_un_sur = 4, cote_taille = 0.8 },
}

function S.CityRadius()   return num("ville_rayon", 700, 100, 5000) end
function S.DecorStartOn() return setting("decor_depart", true) == true end

local MODEL_PAT = "^models/[%w_%-/]+%.mdl$"

local treeRaw, treeRows

 
function S.TreeRows()
	local raw = setting("arbres", S.SeedTrees) or {}

	if raw == treeRaw and treeRows then return treeRows end

	local out = {}

	for _, row in ipairs(raw) do
		if istable(row) and isstring(row.key) and row.actif ~= false and string.match(row.key, MODEL_PAT) then
			out[row.key] = {
				forme = (row.forme == "cone") and "cone" or "boule",
				couleur = S.ColorByValue[row.couleur] and row.couleur or "blanc_chaud",
				anim = choiceOr(row.anim, S.Anims, "scintille"),
			}
		end
	end

	treeRaw, treeRows = raw, out

	return out
end

local benchRaw, benchRows

 
function S.BenchRows()
	local raw = setting("bancs", S.SeedBenches) or {}

	if raw == benchRaw and benchRows then return benchRows end

	local out = {}

	local function mdl(v) return (isstring(v) and string.match(v, MODEL_PAT)) and v or "" end

	for _, row in ipairs(raw) do
		if istable(row) and isstring(row.key) and row.actif ~= false and string.match(row.key, MODEL_PAT) then
			out[row.key] = {
				dessus = mdl(row.dessus),
				dessus_un_sur = math.Clamp(math.floor(tonumber(row.dessus_un_sur) or 0), 0, 20),
				dessus_taille = math.Clamp(tonumber(row.dessus_taille) or 1, 0.1, 10),
				cote = mdl(row.cote),
				cote_un_sur = math.Clamp(math.floor(tonumber(row.cote_un_sur) or 0), 0, 20),
				cote_taille = math.Clamp(tonumber(row.cote_taille) or 1, 0.1, 10),
			}
		end
	end

	benchRaw, benchRows = raw, out

	return out
end











S.SeedFacades = {
	{ key = "bank_door_f_ex_1", nom = "Banque, angle", actif = true },
	{ key = "bank_door_f_ex_3", nom = "Banque, nord", actif = true },
	{ key = "slidding_door_police", nom = "Commissariat", actif = true },
	{ key = "door_firestation", nom = "Caserne des pompiers", actif = true },
	{ key = "hospent", nom = "Hôpital", actif = true },
	{ key = "door_station2_auto", nom = "Supérette de la station", actif = true },
	{ key = "models/unikzozo/lossantosrp/porte_concess.mdl", nom = "Concession", actif = true },
	{ key = "doorshops5", nom = "Boutique de la place, est", actif = true },
	{ key = "doorshops6", nom = "Boutique de la place, ouest", actif = true },
	 
	 
	 
	 
	{ key = "hdv_door_1", nom = "Casino", actif = true },
	{ key = "@-1225,6573,536,180", nom = "Gun shop", actif = true, largeur = 80, hauteur = 113 },
	{ key = "@-14610,1920,391,0", nom = "Motel, accueil", actif = true, largeur = 70, hauteur = 108 },
	 
	{ key = "@-4096,-1086,0,270", nom = "Concession, showroom", actif = true, largeur = 140, hauteur = 120 },
}

for _, r in ipairs(S.SeedFacades) do
	r.guirlande, r.couleur, r.couronne, r.pied, r.pied_taille, r.largeur, r.hauteur =
		"sapin", "multicolore", true, S.GiantCaneModel, 0.9, r.largeur or 0, r.hauteur or 0
end

 
S.FacadeKeyPat = "^[%w_%-%./@,]+$"

local facadeRaw, facadeRows

 
function S.FacadeRows()
	local raw = setting("facades", S.SeedFacades) or {}

	if raw == facadeRaw and facadeRows then return facadeRows end

	local out = {}

	for _, row in ipairs(raw) do
		if istable(row) and isstring(row.key) and row.actif ~= false and string.match(row.key, S.FacadeKeyPat) then
			out[row.key] = {
				guirlande = choiceOr(row.guirlande, S.LampGarlands, "sapin"),
				couleur = S.ColorByValue[row.couleur] and row.couleur or "multicolore",
				couronne = row.couronne ~= false,
				pied = (isstring(row.pied) and string.match(row.pied, MODEL_PAT)) and row.pied or "",
				pied_taille = math.Clamp(tonumber(row.pied_taille) or 0.9, 0.1, 10),
				largeur = math.Clamp(tonumber(row.largeur) or 0, 0, 2000),
				hauteur = math.Clamp(tonumber(row.hauteur) or 0, 0, 1000),
			}
		end
	end

	facadeRaw, facadeRows = raw, out

	return out
end

 
function S.FacadePoint(key)
	local x, y, z, yaw = string.match(key or "", "^@(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+)$")
	if not x then return nil end

	return Vector(tonumber(x), tonumber(y), tonumber(z)), tonumber(yaw)
end

function S.SnowBanksOn() return setting("congeres", true) == true end
function S.TreeSnowOn() return setting("arbres_neige", true) == true end

 
 
S.SeedSnowSpare = {
	{ key = "models/props/foliage/bush_wide_01_fix.mdl", actif = true },
	{ key = "models/props/foliage/bush_wide_02_fix.mdl", actif = true },
}

local spareRaw, spareSet

 
function S.SnowSpareModels()
	local raw = setting("arbres_sans_neige", S.SeedSnowSpare) or {}

	if raw == spareRaw and spareSet then return spareSet end

	local out = {}

	for _, row in ipairs(raw) do
		if istable(row) and isstring(row.key) and row.actif ~= false and string.match(row.key, "^models/[%w_%-/]+%.mdl$") then
			out[row.key] = true
		end
	end

	spareRaw, spareSet = raw, out

	return out
end

 
function S.GroundWhite()
	local M = MRP_Cycle and MRP_Cycle.Meteo
	return M ~= nil and (tonumber(M.Snowed) or 0) > 0
end

function S.LampsOn()   return setting("lampes_on", true) == true end
function S.LampFete()  local v = setting("lampes_fete", "noel") return isstring(v) and v ~= "" and v or "noel" end
function S.LampCap()   return math.floor(num("lampes_plafond", 400, 0, 5000)) end
 
 
function S.GarlandSag()   return num("guirlandes_mou", 3, 0, 10) / 100 end
function S.GarlandClear() return num("guirlandes_libre", 260, 0, 600) end

local lampRowsRaw, lampRows

 
 
function S.LampRows()
	local raw = setting("lampadaires", S.SeedLamps) or {}

	if raw == lampRowsRaw and lampRows then return lampRows end

	local out = {}

	for _, row in ipairs(raw) do
		if istable(row) and isstring(row.key) and row.actif ~= false and string.match(row.key, "^models/[%w_%-/]+%.mdl$") then
			local bas = math.Clamp(tonumber(row.bas) or 60, 0, 3000)

			out[row.key] = {
				guirlande = choiceOr(row.guirlande, S.LampGarlands, "sapin"),
				couleur = S.ColorByValue[row.couleur] and row.couleur or "multicolore",
				anim = choiceOr(row.anim, S.Anims, "scintille"),
				bas = bas,
				haut = math.Clamp(tonumber(row.haut) or 290, bas, 3000),
				motif = choiceOr(row.motif, S.Motifs, "couronne"),
				motif_couleur = S.ColorByValue[row.motif_couleur] and row.motif_couleur or "blanc_froid",
				motif_haut = math.Clamp(tonumber(row.motif_haut) or 348, 0, 3000),
				motif_taille = math.Clamp(tonumber(row.motif_taille) or 46, 10, 200),
				entre = choiceOr(row.entre, S.LampGarlands, "sapin"),
				entre_max = math.Clamp(tonumber(row.entre_max) or 1700, 0, 5000),
				pied = (isstring(row.pied) and string.match(row.pied, "^models/[%w_%-/]+%.mdl$")) and row.pied or "",
				pied_un_sur = math.Clamp(math.floor(tonumber(row.pied_un_sur) or 0), 0, 20),
				pied_taille = math.Clamp(tonumber(row.pied_taille) or 10, 0.1, 30),
			}
		end
	end

	lampRowsRaw, lampRows = raw, out

	return out
end

local litRaw, litRows

 
function S.DecorLit(model)
	local raw = setting("decor_illumine", S.SeedDecorLit) or {}

	if raw ~= litRaw or not litRows then
		local out = {}

		 
		local seedOf = {}
		for _, r in ipairs(S.SeedDecorLit) do seedOf[r.key] = r end

		for _, row in ipairs(raw) do
			if istable(row) and isstring(row.key) then
				local seed = seedOf[row.key] or {}
				local teinte = row.teinte
				if teinte == nil then teinte = seed.teinte end

				out[row.key] = {
					etoile = (row.etoile ~= "aucune" and S.ColorByValue[row.etoile]) and row.etoile or nil,
					etoile_haut = math.Clamp(tonumber(row.etoile_haut) or 0, 0, 2000),
					etoile_avance = math.Clamp(tonumber(row.etoile_avance) or 0, -500, 500),
					etoile_taille = math.Clamp(tonumber(row.etoile_taille) or 11, 1, 200),
					guirlande = (row.guirlande ~= "aucune" and S.ColorByValue[row.guirlande]) and row.guirlande or nil,
					relever = row.relever == true,
					cadeaux = math.Clamp(math.floor(tonumber(row.cadeaux) or tonumber(seed.cadeaux) or 0), 0, 16),
					teinte = (teinte == "hasard" or (S.ColorByValue[teinte] and S.ColorByValue[teinte].rgb)) and teinte or nil,
				}
			end
		end

		litRaw, litRows = raw, out
	end

	return litRows[model]
end

 
 
 









S.SeedSky = {
	{ key = "models/mrp_saisons/noel/traineau.mdl", nom = "Traîneau du Père Noël", actif = true,
	  attelage = "models/modernlyrp/chasse/cerf_v2.mdl", betes = 8, tourner = -90,
	  passage = 15, chute = 60, cadeaux = 6 },
}

 
function S.SkyModels()
	if S._skyModels then return S._skyModels end

	local out = {}
	local _, dirs = file.Find("models/mrp_saisons/*", "GAME")

	for _, dir in ipairs(dirs or {}) do
		for _, f in ipairs(file.Find("models/mrp_saisons/" .. dir .. "/*.mdl", "GAME") or {}) do
			if not string.find(f, "_morceau", 1, true) then
				out[#out + 1] = { value = "models/mrp_saisons/" .. dir .. "/" .. f, fete = dir }
			end
		end
	end

	for _, r in ipairs(S.SeedSky) do
		local known = false
		for _, o in ipairs(out) do if o.value == r.key then known = true end end
		if not known then out[#out + 1] = { value = r.key, fete = string.match(r.key, "^models/mrp_saisons/([%w_]+)/") } end
	end

	S._skyModels = out

	return out
end

local MODEL_PATH = "^models/mrp_saisons/[%w_]+/[%w_]+%.mdl$"







S.SeedLoot = {
	{ key = "argent", actif = true, chance = 100, min = 10000, max = 25000 },
}

function S.WreckLoot()
	local out = {}

	for _, row in ipairs(setting("epave_butin", S.SeedLoot) or {}) do
		if istable(row) and isstring(row.key) then
			local kind, class = row.key, nil
			if string.sub(kind, 1, 5) == "arme:" then kind, class = "arme", string.sub(row.key, 6)
			elseif string.sub(kind, 1, 7) == "entite:" then kind, class = "entite", string.sub(row.key, 8) end

			if kind == "argent" or kind == "gold" or ((kind == "arme" or kind == "entite") and class ~= "") then
				local lo = math.max(0, tonumber(row.min) or 0)
				out[#out + 1] = {
					key = row.key, kind = kind, class = class, actif = row.actif ~= false,
					chance = math.Clamp(tonumber(row.chance) or 100, 0, 100),
					min = lo, max = math.max(lo, tonumber(row.max) or lo),
				}
			end
		end
	end

	return out
end

 
function S.LootChoices()
	local out = { { value = "argent", label = "Argent ($)" } }

	if MRP_Gold then out[#out + 1] = { value = "gold", label = "Gold (G)" } end

	local wl = {}
	for _, w in ipairs(weapons.GetList()) do
		local c = w.ClassName
		if isstring(c) and c ~= "" and not string.find(c, "base", 1, true) then
			wl[#wl + 1] = { value = "arme:" .. c, label = "Arme : " .. ((isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName) or c) }
		end
	end
	table.sort(wl, function(a, b) return a.label < b.label end)
	for _, v in ipairs(wl) do out[#out + 1] = v end

	local el = {}
	for _, e in pairs(DarkRPEntities or {}) do
		if istable(e) and isstring(e.ent) then
			el[#el + 1] = { value = "entite:" .. e.ent, label = "Entité : " .. (e.name or e.ent) }
		end
	end
	table.sort(el, function(a, b) return a.label < b.label end)
	for _, v in ipairs(el) do out[#out + 1] = v end

	return out
end

function S.SkyRows()
	local out = {}

	for _, row in ipairs(setting("ciel_passages", S.SeedSky) or {}) do
		if istable(row) and isstring(row.key) and string.match(row.key, MODEL_PATH) then
			local fete = string.match(row.key, "^models/mrp_saisons/([%w_]+)/")
			local team = isstring(row.attelage) and string.match(row.attelage, "^models/[%w_/]+%.mdl$") and row.attelage or ""

			out[#out + 1] = {
				key = row.key,
				nom = (isstring(row.nom) and row.nom ~= "") and row.nom or string.match(row.key, "([%w_]+)%.mdl$"),
				fete = fete,
				actif = row.actif ~= false,
				attelage = team,
				betes = math.Clamp(math.floor(tonumber(row.betes) or 0), 0, 12),
				tourner = math.Clamp(tonumber(row.tourner) or 0, -180, 180),
				passage = math.Clamp(tonumber(row.passage) or 15, 1, 600),
				chute = math.Clamp(tonumber(row.chute) or 0, 0, 1440),
				cadeaux = math.Clamp(math.floor(tonumber(row.cadeaux) or 0), 0, 20),
			}
		end
	end

	return out
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon(ID, "Fêtes et saisons",
	"Les fêtes du calendrier et tout ce qui va avec : décor, guirlandes, passages dans le ciel (le traîneau du Père Noël), "
	.. "boules et bonshommes de neige. Éteindre une fête retire tout ce qui lui appartient.", "star")

local function reg(def) MRP.Settings.Register(ID, def) end

local function send(op, a, b)
	net.Start(S.NetAdmin)
	net.WriteString(op)
	net.WriteString(a or "")
	net.WriteString(b or "")
	net.SendToServer()
end

MRP.Settings.PoseButton(ID, "Le décor (sapins, cadeaux, rennes…), les guirlandes et les points de chute du traîneau "
	.. "se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Chaque pièce appartient à une fête : "
	.. "éteindre la fête retire tout, d'un coup.")

 
MRP.Settings.Section(ID, "fetes", "Fêtes",
	"Une fête automatique s'allume toute seule entre ses deux dates (JJ/MM). On peut aussi en forcer une, allumée ou éteinte.")

reg({ key = "forcer", type = "action",
	label = "Allumer ou éteindre une fête",
	help = "Tout de suite, quelle que soit la date. « Selon le calendrier » rend la main aux dates.",
	button = "Choisir", icon = "star", variant = "primary",
	onClick = CLIENT and function()
		local choices = {}

		for _, f in ipairs(S.Fetes()) do
			choices[#choices + 1] = { label = f.nom .. (S.Actives()[f.id] and " (allumée)" or ""), data = f.id }
		end

		MRP.Choose("Quelle fête ?", choices, function(_, _, id)
			MRP.Choose(S.FeteName(id), {
				{ label = "Allumée", data = "on" },
				{ label = "Éteinte", data = "off" },
				{ label = "Selon le calendrier", data = "auto" },
			}, function(_, _, state) send("force", id, state) end)
		end)
	end or nil })

reg({ key = "etat", type = "action",
	label = "État des fêtes",
	help = "Les fêtes allumées, pourquoi, et combien de pièces de décor et de lumières chacune porte.",
	button = "Afficher", icon = "info", variant = "secondary",
	onClick = CLIENT and function() send("status") end or nil })

reg({ key = "apercu", type = "action",
	label = "Voir le décor de toutes les fêtes (moi seul)",
	help = "Pour préparer une fête à l'avance : chez toi seulement, le décor et les lumières de toutes les fêtes s'affichent.",
	button = "Basculer", icon = "eye", variant = "secondary",
	onClick = CLIENT and function()
		local cv = GetConVar("mrp_saisons_apercu")

		if cv then
			RunConsoleCommand("mrp_saisons_apercu", cv:GetBool() and "0" or "1")
			MRP.Notify(cv:GetBool() and "Aperçu coupé : seulement les fêtes allumées." or "Aperçu : le décor de toutes les fêtes s'affiche chez toi.", "info")
		end
	end or nil })

reg({ key = "fetes", type = "rows", default = S.SeedFetes,
	maxrows = 32, maxkey = 32, lowerkey = true, allowfree = true,
	label = "Calendrier des fêtes",
	keylabel = "… ou un identifiant de fête (carnaval, nouvel_an), puis Entrée",
	help = "Identifiant à gauche (sans espace), puis le nom affiché, les dates JJ/MM (la fin peut tomber l'année suivante) "
		.. "et « Automatique ». Dates vides : la fête ne s'allume qu'à la main.",
	addlabel = "Remettre une fête de départ…",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 32, default = "" },
		{ key = "debut", label = "Du (JJ/MM)", type = "text", maxlen = 5, default = "" },
		{ key = "fin", label = "Au (JJ/MM)", type = "text", maxlen = 5, default = "" },
		{ key = "auto", label = "Automatique", type = "bool", default = true },
	},
	options = CLIENT and function()
		local out = {}
		for _, f in ipairs(S.SeedFetes) do out[#out + 1] = { value = f.key, label = f.nom } end
		return out
	end or nil,
	seed = function(key)
		for _, f in ipairs(S.SeedFetes) do
			if f.key == key then return { nom = f.nom, debut = f.debut, fin = f.fin, auto = f.auto } end
		end
	end })

 
MRP.Settings.Section(ID, "decor", "Décor et lumières",
	"Ce que chaque joueur voit : rien n'est solide, rien ne passe sur le réseau en jeu. Chaque joueur peut couper chez lui "
	.. "(mrp_saisons_decor 0, mrp_saisons_lumieres 0).")

reg({ key = "decor_distance", type = "number", default = 2000, min = 500, max = 12000, decimals = 0, suffix = " u",
	label = "Décor affiché jusqu'à",
	help = "Au-delà, la pièce n'est pas chargée chez le joueur (2 000 u ≈ 40 m)." })

reg({ key = "lum_distance", type = "number", default = 2500, min = 500, max = 12000, decimals = 0, suffix = " u",
	label = "Lumières affichées jusqu'à" })

reg({ key = "lum_plafond", type = "number", default = 200, min = 20, max = 3000, decimals = 0,
	label = "Ampoules affichées au plus",
	help = "Chez chaque joueur, les plus proches d'abord : c'est ce qui garantit que les lumières ne font pas ramer." })

reg({ key = "lum_jour", type = "number", default = 0.8, min = 0, max = 2, decimals = 2,
	label = "Éclat des lumières le jour" })

reg({ key = "lum_nuit", type = "number", default = 1, min = 0, max = 2, decimals = 2,
	label = "Éclat des lumières la nuit" })

reg({ key = "lum_cable", type = "bool", default = true,
	label = "Câble des guirlandes visible" })

 
MRP.Settings.Section(ID, "illuminations", "Illuminations et décor automatiques",
	"Rien à poser : les lampadaires de la carte se décorent seuls (guirlande en spirale, motif lumineux, sucre d'orge géant "
	.. "à leur pied), les arbres de la ville s'illuminent, des bancs reçoivent un cadeau ou un bonhomme de neige, et le décor "
	.. "posé au F7 s'allume selon son modèle (étoile, guirlande et cadeaux du sapin).")

reg({ key = "lampes_on", type = "bool", default = true,
	label = "Décorer les lampadaires de la carte",
	help = "Chaque lampadaire d'un modèle de la liste ci-dessous, partout sur la carte." })

reg({ key = "lampes_fete", type = "choice", default = "noel", choices = S.FeteChoices,
	label = "Pendant la fête",
	help = "Les lampadaires ne sont décorés que pendant cette fête." })

 
local DECOR_CHOICES = { { value = "", label = "Rien" } }
for _, m in ipairs(S.SkyModels()) do
	DECOR_CHOICES[#DECOR_CHOICES + 1] = { value = m.value, label = ("%s (%s)"):format(string.match(m.value, "([%w_]+)%.mdl$") or m.value, m.fete) }
end
 
do
	local known = false
	for _, c in ipairs(DECOR_CHOICES) do if c.value == S.GiantCaneModel then known = true end end
	if not known then DECOR_CHOICES[#DECOR_CHOICES + 1] = { value = S.GiantCaneModel, label = "sucre_orge_geant (noel)" } end
end

reg({ key = "lampadaires", type = "rows", default = S.SeedLamps, depart = true,
	maxrows = 24, maxkey = 128, lowerkey = true,
	label = "Lampadaires décorés",
	keylabel = "Ajouter un modèle de lampadaire de la carte…",
	help = "Un modèle de lampadaire de la carte par ligne (le nombre trouvé est entre parenthèses). Hauteurs en unités depuis le pied "
		.. "(le lampadaire de Rockford fait 450 u) : « Spirale du / au », « Motif à » (son centre), « Motif : taille » (son rayon). "
		.. "« Vers le suivant » : une guirlande tendue en haut de la spirale jusqu'au lampadaire suivant du même trottoir, "
		.. "s'il est à moins de « Jusqu'à » et que rien ne la coupe. « Au pied » : un décor posé à côté d'un lampadaire sur N (0 : aucun).",
	addlabel = "Ajouter un lampadaire…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "guirlande", label = "Guirlande", type = "choice", choices = S.LampGarlands, default = "sapin" },
		{ key = "couleur", label = "Couleur", type = "choice", choices = S.Colors, default = "multicolore" },
		{ key = "anim", label = "Animation", type = "choice", choices = S.Anims, default = "scintille" },
		{ key = "bas", label = "Spirale du (u)", type = "number", min = 0, max = 3000, decimals = 0, default = 60 },
		{ key = "haut", label = "Spirale au (u)", type = "number", min = 0, max = 3000, decimals = 0, default = 290 },
		{ key = "motif", label = "Motif", type = "choice", choices = S.Motifs, default = "couronne" },
		{ key = "motif_couleur", label = "Couleur du motif", type = "choice", choices = S.Colors, default = "blanc_froid" },
		{ key = "motif_haut", label = "Motif à (u)", type = "number", min = 0, max = 3000, decimals = 0, default = 348 },
		{ key = "motif_taille", label = "Motif : taille (u)", type = "number", min = 10, max = 200, decimals = 0, default = 46 },
		{ key = "entre", label = "Vers le suivant", type = "choice", choices = S.LampGarlands, default = "sapin" },
		{ key = "entre_max", label = "Jusqu'à (u)", type = "number", min = 0, max = 5000, decimals = 0, default = 1700 },
		{ key = "pied", label = "Au pied", type = "choice", choices = DECOR_CHOICES, default = S.GiantCaneModel },
		{ key = "pied_un_sur", label = "Un lampadaire sur", type = "number", min = 0, max = 20, decimals = 0, default = 0 },
		{ key = "pied_taille", label = "Taille du décor au pied", type = "number", min = 0.1, max = 30, decimals = 1, default = 1.3 },
	},
	options = CLIENT and function()
		local out = {}
		for _, c in ipairs(S.Data and S.Data.lmod or {}) do
			if istable(c) and isstring(c.m) then
				out[#out + 1] = { value = c.m, label = ("%s (%d)"):format(string.match(c.m, "([%w_%-]+)%.mdl$") or c.m, tonumber(c.n) or 0) }
			end
		end
		return out
	end or nil,
	seed = function(key)
		for _, r in ipairs(S.SeedLamps) do
			if r.key == key then return table.Copy(r) end
		end
		local row = table.Copy(S.SeedLamps[1])
		row.key, row.pied_un_sur = nil, 0
		return row
	end })

reg({ key = "lampes_plafond", type = "number", default = 400, min = 0, max = 5000, decimals = 0,
	label = "Halos des illuminations au plus",
	help = "Chez chaque joueur, les plus proches d'abord (lampadaires, sapins). Les ampoules plus loin restent allumées, sans halo." })

reg({ key = "guirlandes_mou", type = "number", default = 3, min = 0, max = 10, decimals = 1, suffix = " %",
	label = "Mou des guirlandes entre lampadaires",
	help = "Creux au milieu, en pourcentage de la longueur (60 u au plus). 0 : tendue droite." })

reg({ key = "guirlandes_libre", type = "number", default = 260, min = 0, max = 600, decimals = 0, suffix = " u",
	label = "Hauteur libre sous les guirlandes",
	help = "Le point le plus bas d'une guirlande entre deux lampadaires reste à cette hauteur au-dessus du sol : les voitures passent dessous (260 u ≈ 5 m)." })

reg({ key = "lampe_epargner", type = "action",
	label = "Épargner le lampadaire visé",
	help = "Vise un lampadaire : il perd ses décorations (ou les retrouve s'il était déjà épargné). Pour un lampadaire dans un tunnel ou collé à un mur.",
	button = "Basculer", icon = "target", variant = "secondary",
	privilege = S.Priv,
	run = SERVER and function(ply) return S.ToggleAimedLamp(ply) end or nil })

reg({ key = "lampe_toutes", type = "action",
	label = "Redécorer tous les lampadaires",
	help = "Rend leurs décorations à tous les lampadaires épargnés de cette carte.",
	button = "Redécorer", icon = "star", variant = "secondary",
	privilege = S.Priv, confirm = "Rendre leurs décorations à tous les lampadaires épargnés ?",
	run = SERVER and function(ply) return S.ClearSparedLamps(ply) end or nil })

reg({ key = "decor_illumine", type = "rows", default = S.SeedDecorLit, depart = true,
	maxrows = 64, maxkey = 128, lowerkey = true,
	label = "Décor qui s'illumine",
	keylabel = "Ajouter un modèle de décor…",
	help = "Ce que fait chaque modèle une fois posé au F7 : une étoile lumineuse à la pointe, une guirlande en spirale (pour un sapin), "
		.. "ou « Relever » pour un modèle couché (le sucre d'orge du Workshop). Un sucre d'orge géant : taille 10 dans la fiche.",
	addlabel = "Ajouter un modèle…",
	columns = {
		{ key = "etoile", label = "Étoile lumineuse", type = "choice", choices = S.ColorsOrNone, default = "aucune" },
		{ key = "etoile_haut", label = "Étoile à (u, 0 : au sommet)", type = "number", min = 0, max = 2000, decimals = 0, default = 0 },
		{ key = "etoile_avance", label = "Étoile : décalage (u)", type = "number", min = -500, max = 500, decimals = 0, default = 0 },
		{ key = "etoile_taille", label = "Étoile : taille (u)", type = "number", min = 1, max = 200, decimals = 0, default = 11 },
		{ key = "guirlande", label = "Guirlande", type = "choice", choices = S.ColorsOrNone, default = "aucune" },
		{ key = "relever", label = "Relever", type = "bool", default = false },
		{ key = "cadeaux", label = "Cadeaux au pied", type = "number", min = 0, max = 16, decimals = 0, default = 0 },
		{ key = "teinte", label = "Teinte", type = "choice", choices = S.Teintes, default = "aucune" },
	},
	options = CLIENT and function()
		local out = {}
		for _, m in ipairs(S.SkyModels()) do
			out[#out + 1] = { value = m.value, label = ("%s (%s)"):format(string.match(m.value, "([%w_]+)%.mdl$") or m.value, S.FeteName(m.fete)) }
		end
		return out
	end or nil,
	seed = function(key)
		for _, r in ipairs(S.SeedDecorLit) do
			if r.key == key then return table.Copy(r) end
		end
		return { etoile = "aucune", guirlande = "aucune", relever = false, cadeaux = 0, teinte = "aucune" }
	end })

reg({ key = "ville_rayon", type = "number", default = 700, min = 100, max = 5000, decimals = 0, suffix = " u",
	label = "En ville : à moins de",
	help = "Les arbres et les bancs de la carte ne sont ornés qu'à cette distance d'un lampadaire décoré : "
		.. "ceux des rues, pas ceux des forêts et des collines." })

 
local function mapModelOptions(list)
	local out = {}
	for _, c in ipairs(list or {}) do
		if istable(c) and isstring(c.m) then
			out[#out + 1] = { value = c.m, label = ("%s (%d)"):format(string.match(c.m, "([%w_%-]+)%.mdl$") or c.m, tonumber(c.n) or 0) }
		end
	end
	return out
end

reg({ key = "arbres", type = "rows", default = S.SeedTrees, depart = true,
	maxrows = 32, maxkey = 128, lowerkey = true,
	label = "Arbres illuminés",
	keylabel = "Ajouter un modèle d'arbre de la carte…",
	help = "Les arbres de ces modèles, en ville, reçoivent une guirlande de petites perles en spirale : autour du feuillage "
		.. "(« Feuillu ») ou de la pointe à la base (« Sapin »).",
	addlabel = "Ajouter un arbre…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "forme", label = "Forme", type = "choice", choices = S.TreeShapes, default = "boule" },
		{ key = "couleur", label = "Couleur", type = "choice", choices = S.Colors, default = "blanc_chaud" },
		{ key = "anim", label = "Animation", type = "choice", choices = S.Anims, default = "scintille" },
	},
	options = CLIENT and function() return mapModelOptions(S.Data and S.Data.amod) end or nil,
	seed = function(key)
		for _, r in ipairs(S.SeedTrees) do
			if r.key == key then return table.Copy(r) end
		end
		return { actif = true, forme = string.find(key or "", "pine", 1, true) and "cone" or "boule", couleur = "blanc_chaud", anim = "scintille" }
	end })

reg({ key = "bancs", type = "rows", default = S.SeedBenches, depart = true,
	maxrows = 16, maxkey = 128, lowerkey = true,
	label = "Bancs garnis",
	keylabel = "Ajouter un modèle de banc de la carte…",
	help = "Un banc sur N, en ville, reçoit un décor posé sur son assise (un cadeau), un autre un décor à côté de lui, "
		.. "tourné vers la rue (un bonhomme de neige). 0 : jamais.",
	addlabel = "Ajouter un banc…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "dessus", label = "Sur l'assise", type = "choice", choices = DECOR_CHOICES, default = S.GiftModel },
		{ key = "dessus_un_sur", label = "Un banc sur", type = "number", min = 0, max = 20, decimals = 0, default = 3 },
		{ key = "dessus_taille", label = "Taille", type = "number", min = 0.1, max = 10, decimals = 1, default = 1 },
		{ key = "cote", label = "À côté", type = "choice", choices = DECOR_CHOICES, default = S.SnowmanModel },
		{ key = "cote_un_sur", label = "Un banc sur", type = "number", min = 0, max = 20, decimals = 0, default = 4 },
		{ key = "cote_taille", label = "Taille", type = "number", min = 0.1, max = 10, decimals = 1, default = 0.8 },
	},
	options = CLIENT and function() return mapModelOptions(S.Data and S.Data.bmod) end or nil,
	seed = function(key)
		local row = table.Copy(S.SeedBenches[1])
		row.key = nil
		return row
	end })

reg({ key = "facades", type = "rows", default = S.SeedFacades, depart = true,
	maxrows = 48, maxkey = 96, lowerkey = true,
	label = "Façades décorées",
	keylabel = "Ajouter une entrée de la carte…",
	help = "L'entrée d'un grand bâtiment reçoit une guirlande en festons au-dessus de la porte, une couronne au milieu sur le mur "
		.. "et un décor de chaque côté. Une entrée : les portes nommées de la carte (choisies dans la liste), ou visée avec le bouton "
		.. "ci-dessous. Largeur et haut de la porte : 0 = mesurés sur la porte.",
	addlabel = "Ajouter une entrée…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "nom", label = "Bâtiment", type = "text", maxlen = 40, default = "" },
		{ key = "guirlande", label = "Guirlande", type = "choice", choices = S.LampGarlands, default = "sapin" },
		{ key = "couleur", label = "Couleur", type = "choice", choices = S.Colors, default = "multicolore" },
		{ key = "couronne", label = "Couronne", type = "bool", default = true },
		{ key = "pied", label = "De chaque côté", type = "choice", choices = DECOR_CHOICES, default = S.GiantCaneModel },
		{ key = "pied_taille", label = "Taille", type = "number", min = 0.1, max = 10, decimals = 1, default = 0.9 },
		{ key = "largeur", label = "Largeur (u)", type = "number", min = 0, max = 2000, decimals = 0, default = 0 },
		{ key = "hauteur", label = "Haut de la porte (u)", type = "number", min = 0, max = 1000, decimals = 0, default = 0 },
	},
	options = CLIENT and function() return mapModelOptions(S.Data and S.Data.fmod) end or nil,
	seed = function()
		return { actif = true, nom = "", guirlande = "sapin", couleur = "multicolore", couronne = true, pied = S.GiantCaneModel,
			pied_taille = 0.9, largeur = 0, hauteur = 0 }
	end })

reg({ key = "facade_viser", type = "action",
	label = "Décorer l'entrée visée",
	help = "Vise le mur juste au-dessus de la porte d'entrée, en son milieu : elle rejoint « Façades décorées » "
		.. "(une porte nommée de la carte, sous son nom ; sinon le point visé, largeur 120 u à régler dans la liste).",
	button = "Décorer", icon = "target", variant = "secondary",
	privilege = S.Priv,
	run = SERVER and function(ply) return S.AddAimedFacade(ply) end or nil })

reg({ key = "congeres", type = "bool", default = true,
	label = "Neige poussée au bord des trottoirs",
	help = "Le long des rues aux lampadaires décorés, des amas de neige contre la bordure, côté chaussée, "
		.. "tant que la météo blanchit le sol. Rien sur les passages piétons ni aux carrefours." })

reg({ key = "arbres_neige", type = "bool", default = true,
	label = "Neige sur les arbres de la carte",
	help = "Tant que le sol est blanc, le feuillage de tous les arbres et buissons de la carte (forêts comprises) se couvre "
		.. "de plaques de neige (l'écorce reste nue). Rien à poser." })

reg({ key = "arbres_sans_neige", type = "rows", default = S.SeedSnowSpare, depart = true,
	maxrows = 64, maxkey = 128, lowerkey = true,
	label = "Arbres sans neige",
	keylabel = "Ajouter un arbre ou un buisson de la carte…",
	help = "Ces arbres et buissons de la carte gardent leur feuillage d'origine quand il neige (un modèle par ligne ; "
		.. "le nombre trouvé sur la carte est entre parenthèses). Les arbres plats du décor lointain le gardent d'office.",
	addlabel = "Ajouter un modèle…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
	options = CLIENT and function() return mapModelOptions(S.Data and S.Data.ncand) end or nil,
	seed = function() return { actif = true } end })

reg({ key = "decor_depart", type = "bool", default = true,
	label = "Décor de départ des cartes",
	help = "Une fois par carte, du décor bien placé est posé d'office (sur Rockford : le village de Noël de la place de la mairie, "
		.. "grand sapin, traîneau, cadeaux, bonshommes de neige). Ce sont des pièces ordinaires : elles se déplacent ou se retirent "
		.. "au F7 et ne reviennent pas d'elles-mêmes." })

reg({ key = "decor_depart_remettre", type = "action",
	label = "Replacer le décor de départ",
	help = "Remet les pièces du décor de départ retirées depuis (celles encore en place ne bougent pas).",
	button = "Replacer", icon = "star", variant = "secondary",
	privilege = S.Priv, confirm = "Remettre les pièces du décor de départ retirées de cette carte ?",
	run = SERVER and function(ply) return S.ReseedMapDecor(ply) end or nil })

 
MRP.Settings.Section(ID, "ciel", "Passages dans le ciel",
	"Pendant sa fête, le traîneau du Père Noël traverse le ciel de la ville ; à son heure, il tombe sur un point de chute "
	.. "(posé au F7, « Point de chute ») : épave à fouiller et cadeaux à ramasser, comme le fourgon abandonné. "
	.. "Éteindre la fête l'arrête net.")

reg({ key = "ciel_passer", type = "action",
	label = "Faire passer le traîneau maintenant",
	help = "Une traversée du ciel, sans chute.",
	button = "Faire passer", icon = "star", variant = "primary",
	onClick = CLIENT and function() send("ciel_passe") end or nil })

reg({ key = "ciel_tomber", type = "action",
	label = "Faire tomber le traîneau maintenant",
	help = "Il pique sur un point de chute libre, au hasard, et s'y écrase (épave et cadeaux).",
	button = "Faire tomber", icon = "warning", variant = "secondary",
	onClick = CLIENT and function() send("ciel_chute") end or nil })

reg({ key = "ciel_retirer", type = "action",
	label = "Retirer l'épave et les cadeaux",
	button = "Retirer", icon = "trash", variant = "secondary",
	onClick = CLIENT and function() send("ciel_retirer") end or nil })

reg({ key = "ciel_etat", type = "action",
	label = "État des passages",
	help = "Le prochain passage, la prochaine chute, les points de chute de la carte.",
	button = "Afficher", icon = "info", variant = "secondary",
	onClick = CLIENT and function() send("ciel_etat") end or nil })

 
local SKY_CHOICES = { { value = "", label = "Aucun" } }
for _, m in ipairs(S.SkyModels()) do
	SKY_CHOICES[#SKY_CHOICES + 1] = { value = m.value, label = ("%s (%s)"):format(string.match(m.value, "([%w_]+)%.mdl$") or m.value, m.fete) }
end
 
for _, m in ipairs(file.Find("models/modernlyrp/chasse/*.mdl", "GAME") or {}) do
	SKY_CHOICES[#SKY_CHOICES + 1] = { value = "models/modernlyrp/chasse/" .. m, label = string.match(m, "([%w_]+)%.mdl$") .. " (chasse)" }
end
for _, r in ipairs(S.SeedSky) do
	local known = false
	for _, c in ipairs(SKY_CHOICES) do if c.value == r.attelage then known = true end end
	if not known and r.attelage ~= "" then SKY_CHOICES[#SKY_CHOICES + 1] = { value = r.attelage, label = string.match(r.attelage, "([%w_]+)%.mdl$") } end
end

reg({ key = "ciel_passages", type = "rows", default = S.SeedSky, depart = true,
	maxrows = 16, maxkey = 96, lowerkey = true,
	label = "Ce qui passe dans le ciel",
	keylabel = "Ajouter un passage (un modèle de fête)…",
	help = "Un passage ne vole que pendant sa fête (celle du dossier du modèle) : le modèle choisi, suivi de son attelage. « Passe toutes les » : une "
		.. "traversée ; « Tombe toutes les » : une chute (0 : jamais), qui laisse le modèle renversé à fouiller et des cadeaux "
		.. "autour (le butin de l'épave se choisit plus bas). « Tourner » : si le modèle vole de travers, 90 ou -90.",
	addlabel = "Ajouter un passage…",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 40, default = "" },
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "attelage", label = "Attelage", type = "choice", choices = SKY_CHOICES, default = "" },
		{ key = "betes", label = "Bêtes", type = "number", min = 0, max = 12, decimals = 0, default = 8 },
		{ key = "tourner", label = "Tourner (°)", type = "number", min = -180, max = 180, decimals = 0, default = 0 },
		{ key = "passage", label = "Passe toutes les (min)", type = "number", min = 1, max = 600, decimals = 0, default = 15 },
		{ key = "chute", label = "Tombe toutes les (min)", type = "number", min = 0, max = 1440, decimals = 0, default = 60 },
		{ key = "cadeaux", label = "Cadeaux éparpillés", type = "number", min = 0, max = 20, decimals = 0, default = 6 },
	},
	options = CLIENT and function()
		local out = {}
		for _, m in ipairs(S.SkyModels()) do
			out[#out + 1] = { value = m.value, label = ("%s (%s)"):format(string.match(m.value, "([%w_]+)%.mdl$") or m.value, S.FeteName(m.fete)) }
		end
		return out
	end or nil,
	seed = function(key)
		for _, r in ipairs(S.SeedSky) do
			if r.key == key then return table.Copy(r) end
		end
		return { nom = string.match(key, "([%w_]+)%.mdl$") or "", actif = true, attelage = "", betes = 0, tourner = 0,
			passage = 15, chute = 60, cadeaux = 6 }
	end })

reg({ key = "ciel_zigzag", type = "number", default = 450, min = 0, max = 3000, decimals = 0, suffix = " u",
	label = "Zigzags : écart",
	help = "Le traîneau traverse la ville par son milieu en ondulant de part et d'autre de sa ligne. 0 : tout droit." })

reg({ key = "ciel_zigzag_onde", type = "number", default = 3200, min = 800, max = 20000, decimals = 0, suffix = " u",
	label = "Zigzags : longueur d'un aller-retour" })

reg({ key = "ciel_altitude", type = "number", default = 1400, min = 300, max = 4000, decimals = 0, suffix = " u",
	label = "Hauteur au-dessus des toits",
	help = "Toujours sous le plafond du ciel de la carte : 1 400 u le fait voler au plus haut presque partout." })

reg({ key = "ciel_vitesse", type = "number", default = 450, min = 200, max = 3000, decimals = 0, suffix = " u/s",
	label = "Vitesse",
	help = "Il traverse la ville par son milieu : 450 u/s, une minute environ d'un bout à l'autre." })

reg({ key = "ciel_volume", type = "number", default = 0.8, min = 0, max = 1, decimals = 2,
	label = "Volume des grelots" })

reg({ key = "ciel_joueurs", type = "number", default = 1, min = 0, max = 128, decimals = 0,
	label = "Joueurs connectés requis",
	help = "En dessous, rien ne passe ni ne tombe." })

reg({ key = "ciel_fouille", type = "number", default = 8, min = 0, max = 60, decimals = 0, suffix = " s",
	label = "Temps de fouille de l'épave",
	help = "Rester appuyé sur E à côté. Un seul gagnant." })

reg({ key = "ciel_epave_vie", type = "number", default = 10, min = 1, max = 120, decimals = 0, suffix = " min",
	label = "L'épave et les cadeaux restent",
	help = "Ensuite, ce qui n'a pas été pris disparaît." })

reg({ key = "ciel_cadeau_modele", type = "choice", default = "models/mrp_saisons/noel/cadeau.mdl",
	label = "Modèle des cadeaux éparpillés",
	help = "Un modèle des fêtes ; chaque cadeau prend une couleur au hasard.",
	choices = SKY_CHOICES })

reg({ key = "ciel_cadeau_min", type = "number", default = 1000, min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "Chaque cadeau : de" })

reg({ key = "ciel_cadeau_max", type = "number", default = 3000, min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "… à" })

reg({ key = "epave_butin", type = "rows", default = S.SeedLoot, depart = true,
	maxrows = 24, maxkey = 96,
	label = "Butin de l'épave",
	keylabel = "Ajouter une récompense (argent, Gold, une arme, une entité)…",
	help = "Ce que gagne celui qui fouille l'épave. Chaque ligne active est tirée à part, selon sa chance : on peut tout "
		.. "gagner, ou rien. « De / À » : le montant ($ ou G) ; pour une entité, le nombre posé au sol ; une arme se donne en main.",
	addlabel = "Ajouter une récompense…",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "chance", label = "Chance (%)", type = "number", min = 0, max = 100, decimals = 0, default = 100 },
		{ key = "min", label = "De", type = "number", min = 0, max = 10000000, decimals = 3, default = 1 },
		{ key = "max", label = "À", type = "number", min = 0, max = 10000000, decimals = 3, default = 1 },
	},
	options = CLIENT and function() return S.LootChoices() end or nil,
	seed = function(key)
		if key == "argent" then return { actif = true, chance = 100, min = 10000, max = 25000 } end
		if key == "gold" then return { actif = true, chance = 25, min = 0.005, max = 0.02 } end
		return { actif = true, chance = 50, min = 1, max = 1 }
	end })

reg({ key = "ciel_msg_chute", type = "text", maxlen = 160,
	default = "Le traîneau du Père Noël s'est écrasé ({lieu}) ! Ses cadeaux sont éparpillés.",
	label = "Annonce de la chute",
	help = "À tout le serveur. {lieu} : le nom du point de chute, ou l'adresse." })

reg({ key = "ciel_msg_pris", type = "text", maxlen = 160,
	default = "{joueur} a fouillé l'épave du traîneau du Père Noël.",
	label = "Annonce de la fouille" })

reg({ key = "ciel_msg_fin", type = "text", maxlen = 160,
	default = "L'épave du traîneau a été déblayée.",
	label = "Annonce de la fin" })

 
MRP.Settings.Section(ID, "bataille", "Bataille de boules de neige",
	"La police contre les citoyens : tout le monde reçoit des boules (même sans neige au sol), chaque touche sur l'autre camp "
	.. "rapporte des points, un K.O. davantage. Score en haut à gauche, tampons aux beaux coups. Le camp gagnant touche la prime.")

reg({ key = "bataille_lancer", type = "action",
	label = "Lancer une bataille maintenant",
	button = "Lancer", icon = "star", variant = "primary",
	onClick = CLIENT and function() send("bataille_go") end or nil })

reg({ key = "bataille_arreter", type = "action",
	label = "Arrêter la bataille en cours",
	help = "Elle se termine tout de suite, au score du moment.",
	button = "Arrêter", icon = "warning", variant = "secondary",
	onClick = CLIENT and function() send("bataille_stop") end or nil })

reg({ key = "bataille_duree", type = "number", default = 10, min = 1, max = 60, decimals = 0, suffix = " min",
	label = "Durée d'une bataille" })

reg({ key = "bataille_auto", type = "number", default = 0, min = 0, max = 600, decimals = 0, suffix = " min",
	label = "Une bataille toutes les",
	help = "Pendant Noël seulement. 0 : jamais toute seule, seulement par le bouton." })

reg({ key = "bataille_joueurs", type = "number", default = 4, min = 2, max = 128, decimals = 0,
	label = "Joueurs connectés requis",
	help = "Pour une bataille automatique ; il faut aussi au moins un policier en service." })

reg({ key = "bataille_police", type = "jobs", empty = "none", default = "@forces_ordre", maxlen = 240,
	label = "Camp de la police",
	help = "Les métiers qui se battent avec la police ; tous les autres sont avec les citoyens. " ..
		"La prime va au camp de la dernière touche de chacun." })

reg({ key = "bataille_touche", type = "number", default = 1, min = 0, max = 100, decimals = 0,
	label = "Points par touche" })

reg({ key = "bataille_ko", type = "number", default = 3, min = 0, max = 100, decimals = 0,
	label = "Points par K.O.",
	help = "Celui qui met un adversaire à terre (boules reçues en peu de temps)." })

reg({ key = "bataille_prime", type = "number", default = 2000, min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "Prime de chaque joueur du camp gagnant",
	help = "Seulement à ceux qui ont touché au moins une fois. 0 : rien, juste la gloire." })

reg({ key = "bataille_msg", type = "text", maxlen = 160,
	default = "Bataille de boules de neige : la police contre les citoyens, {minutes} minutes !",
	label = "Annonce du début",
	help = "{minutes} : la durée." })

 
MRP.Settings.Section(ID, "boules", "Boules de neige",
	"Quand le sol est blanc, chaque joueur reçoit des boules de neige : clic droit pour ramasser de la neige, clic gauche pour lancer. "
	.. "Aucun dégât. Trop de boules reçues en peu de temps : on tombe à la renverse quelques secondes.")

reg({ key = "boules_on", type = "bool", default = true,
	label = "Boules de neige",
	help = "Décoché : personne n'en reçoit, et celles en main disparaissent." })

reg({ key = "boules_max", type = "number", default = 6, min = 1, max = 50, decimals = 0,
	label = "Boules en main au plus" })

reg({ key = "boules_ramasser", type = "number", default = 1.2, min = 0.2, max = 10, decimals = 1, suffix = " s",
	label = "Temps pour ramasser de la neige" })

reg({ key = "boules_cadence", type = "number", default = 0.7, min = 0.2, max = 5, decimals = 1, suffix = " s",
	label = "Délai entre deux lancers" })

reg({ key = "boules_force", type = "number", default = 1100, min = 300, max = 3000, decimals = 0,
	label = "Force du lancer" })

reg({ key = "boules_poussee", type = "number", default = 90, min = 0, max = 600, decimals = 0,
	label = "Poussée d'une boule reçue",
	help = "Le petit recul de celui qui est touché. 0 : aucun." })

reg({ key = "boules_flash", type = "number", default = 1, min = 0, max = 5, decimals = 1, suffix = " s",
	label = "Écran blanc après une boule en pleine figure" })

reg({ key = "boules_touches", type = "number", default = 4, min = 0, max = 30, decimals = 0,
	label = "Boules reçues pour tomber",
	help = "0 : on ne tombe jamais." })

reg({ key = "boules_fenetre", type = "number", default = 8, min = 1, max = 60, decimals = 0, suffix = " s",
	label = "… en moins de" })

reg({ key = "boules_sol", type = "number", default = 4, min = 1, max = 30, decimals = 0, suffix = " s",
	label = "Temps au sol" })

reg({ key = "boules_protection", type = "number", default = 8, min = 0, max = 120, decimals = 0, suffix = " s",
	label = "Protection après s'être relevé",
	help = "Le temps pendant lequel on ne peut pas retomber." })

 
MRP.Settings.Section(ID, "bonhommes", "Bonshommes de neige",
	"Avec les boules de neige en main, R sur un sol enneigé commence un bonhomme ; E à côté y ajoute de la neige, "
		.. "morceau par morceau, à plusieurs si on veut. Il fond quand le sol redevient normal, ou après sa durée de vie.")

reg({ key = "bonhomme_on", type = "bool", default = true,
	label = "Bonshommes de neige" })

reg({ key = "bonhomme_max", type = "number", default = 12, min = 0, max = 100, decimals = 0,
	label = "Bonshommes sur la carte au plus",
	help = "Commencés ou finis. Un joueur n'en commence qu'un à la fois." })

reg({ key = "bonhomme_pelletees", type = "number", default = 2, min = 1, max = 20, decimals = 0,
	label = "Pelletées par morceau",
	help = "Dix morceaux : ventre, tête, yeux, nez, bouche, boutons, écharpe, bras. 2 : une vingtaine d'appuis seul." })

reg({ key = "bonhomme_delai", type = "number", default = 1, min = 0.3, max = 10, decimals = 1, suffix = " s",
	label = "Délai entre deux pelletées (par joueur)" })

reg({ key = "bonhomme_vie", type = "number", default = 20, min = 1, max = 600, decimals = 0, suffix = " min",
	label = "Un bonhomme fini fond après" })

reg({ key = "bonhomme_abandon", type = "number", default = 3, min = 1, max = 60, decimals = 0, suffix = " min",
	label = "Un bonhomme laissé en plan fond après" })

reg({ key = "bonhomme_recompense", type = "number", default = 0, min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Récompense de chaque bâtisseur",
	help = "Versée à la fin à chacun de ceux qui ont mis assez de neige (réglage suivant). 0 : rien, juste pour le plaisir." })

reg({ key = "bonhomme_min_pelletees", type = "number", default = 3, min = 0, max = 100, decimals = 0, suffix = " pelletées",
	label = "Pelletées pour toucher la récompense",
	help = "Ce qu'un bâtisseur doit avoir mis lui-même pour être payé. Une pelletée de passage sur le bonhomme "
		.. "d'un autre ne suffit plus. 0 : tout contributeur est payé." })

reg({ key = "bonhomme_ecraser", type = "bool", default = true,
	label = "On peut écraser les bonshommes",
	help = "En voiture seulement, en roulant dessus. Ceux du décor reviennent, ceux des joueurs deviennent un tas de neige qui fond." })

reg({ key = "bonhomme_retour", type = "number", default = 5, min = 0.5, max = 240, decimals = 1, suffix = " min",
	label = "Un bonhomme du décor écrasé revient après" })

reg({ key = "bonhomme_tas", type = "number", default = 30, min = 5, max = 600, decimals = 0, suffix = " s",
	label = "Le tas de neige d'un bonhomme écrasé reste" })

