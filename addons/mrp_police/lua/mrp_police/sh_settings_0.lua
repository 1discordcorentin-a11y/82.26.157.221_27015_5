-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_settings.lua








local P = MRP_Police
local ID = "mrp_police"

P.AdminPrivilege = "mrp_police_admin"
P.SetupPrivilege = "mrp_police_setup"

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

 
 
 

function P.Enabled()        return setting("enabled", true) == true end
function P.GiveCuffs()      return setting("give_cuffs", true) == true end
function P.CuffTime()       return num("cuff_time", 1.5, 0.5, 5) end
function P.CuffRange()      return num("cuff_range", 80, 50, 150) end
function P.FailCooldown()   return num("fail_cooldown", 3, 0, 30) end
function P.CuffedSpeed()    return num("cuffed_speed", 0.6, 0.2, 1) end
function P.EscortGap()      return num("escort_gap", 45, 30, 120) end
function P.EscortBreak()    return num("escort_break", 300, 150, 1000) end
function P.MaxCuffMinutes() return num("max_cuff_minutes", 15, 0, 120) end

function P.Marge()          return num("marge", 0.3, 0, 0.5) end
function P.PlafondPeine()   return num("plafond_peine", 5, 1, 60) end  
function P.PlafondAmende()  return math.floor(num("plafond_amende", 150000, 0, 500000)) end
function P.CautionActive()  return setting("caution", true) == true end
function P.CautionFacteur() return num("caution_facteur", 2, 0.5, 10) end
function P.PlafondCaution() return math.floor(num("plafond_caution", 3000000, 0, 5000000)) end
function P.PeineFuite()     return num("peine_fuite", 5, 0, 60) end
function P.GardeVie()       return setting("arrest_garde_vie", false) == true end
function P.PlainteDelai()   return num("plainte_delai", 300, 0, 3600) end
function P.AmendeDelai()    return num("amende_delai", 60, 0, 3600) end
function P.AmendeLibre()    return setting("amende_libre", true) == true end
function P.LibrePortee()    return num("libre_portee", 320, 100, 1000) end
function P.PVVoiture()      return setting("pv_voiture", true) == true end
function P.PVMax()          return math.floor(num("pv_max", 3, 1, 10)) end
 
 
function P.PVAvis()         return setting("pv_avis", true) == true end
function P.PVAvisDuree()    return math.floor(num("pv_avis_duree", 5, 1, 60) * 60) end
function P.PVAvisMotif()
	local m = setting("pv_avis_motif", "")
	return isstring(m) and string.Trim(m) ~= "" and string.Trim(m) or "Contravention impayée"
end

 
P.MotifLibreMin = 3
P.MotifLibreMax = 80

 
 
 
 
 
function P.AmendeLibreBornes()
	local lo, hi

	for _, c in ipairs(P.Contraventions and P.Contraventions() or {}) do
		local a = tonumber(c.amende) or 0

		if a > 0 then
			lo = lo and math.min(lo, a) or a
			hi = hi and math.max(hi, a) or a
		end
	end

	local min = math.floor(num("amende_libre_min", 0, 0, 500000))
	local max = math.floor(num("amende_libre_max", 0, 0, 500000))

	if min <= 0 then min = lo or 1 end
	if max <= 0 then max = hi or min end

	max = math.min(max, P.PlafondAmende())
	min = math.max(1, math.min(min, max))

	return min, math.max(min, max)
end

 
 
 
function P.MotifLibre(texte)
	if not isstring(texte) then return nil, "Motif manquant." end

	local motif = MRP.CleanLine and MRP.CleanLine(texte, P.MotifLibreMax) or string.sub(string.Trim(texte), 1, P.MotifLibreMax)
	local len = MRP.Length and MRP.Length(motif) or #motif

	if len < P.MotifLibreMin then return nil, ("Le motif fait au moins %d caractères."):format(P.MotifLibreMin) end

	local fold = MRP.Fold and MRP.Fold(motif) or string.lower(motif)

	for _, mot in ipairs(string.Explode(",", tostring(setting("amende_libre_interdits", "") or ""))) do
		mot = string.Trim(mot)

		if mot ~= "" then
			local f = MRP.Fold and MRP.Fold(mot) or string.lower(mot)

			if f ~= "" and string.find(fold, f, 1, true) then return nil, "Ce motif contient un mot refusé." end
		end
	end

	return motif
end
function P.PrisonRayon()    return num("prison_rayon", 500, 150, 3000) end
function P.AvisEvasion()    return num("avis_evasion", 600, 60, 3600) end
function P.PorteRelock()    return num("porte_relock", 20, 0, 600) end
function P.PorteGroupe()    return tostring(setting("porte_groupe", "R.P.D. - Rockford Police Department")) end

function P.MatraqueDegats() return num("matraque_degats", 4, 0, 50) end
function P.EtourdiDuree()   return num("etourdi_duree", 2.5, 0.5, 8) end
function P.EtourdiRecul()   return num("etourdi_recul", 320, 0, 1000) end
function P.EtourdiSecousse() return num("etourdi_secousse", 18, 0, 45) end
function P.EtourdiRalenti() return num("etourdi_ralenti", 0.55, 0.2, 1) end
function P.TaserMax()       return math.floor(num("taser_max", 3, 1, 20)) end

 
 
 
function P.SaisieDetruit()  return setting("saisie_detruit", true) == true end

 
 
 
 
function P.FouilleArmes()   return setting("fouille_armes", true) == true end
















P.FouilleObjetsDefaut = {}

for _, class in ipairs({
	"dsr_keys", "keys", "mrp_combat_main", "mrp_combat_poings", "mrp_phone", "weapon_physgun",
	"weapon_physcannon", "gmod_tool", "gmod_camera", "mrp_identite_carte", "mrp_permis_carte",
	"mrp_inventory", "mrp_bank_atm_card", "pocket", "tbfy_surrendered", "mrp_medic_down",
}) do
	P.FouilleObjetsDefaut[#P.FouilleObjetsDefaut + 1] = { key = class, listee = false, saisie = false }
end

local objetsRef, objetsSet

 
function P.FouilleObjets()
	local rows = setting("fouille_objets", P.FouilleObjetsDefaut)

	if rows ~= objetsRef or not objetsSet then
		objetsRef, objetsSet = rows, {}

		for _, r in ipairs(istable(rows) and rows or {}) do
			if istable(r) and isstring(r.key) and r.key ~= "" then
				objetsSet[string.lower(r.key)] = { listee = r.listee == true, saisie = r.listee == true and r.saisie == true }
			end
		end
	end

	return objetsSet
end

 
function P.EquipementDepart()
	local set = {}
	local cfg = GAMEMODE and GAMEMODE.Config

	for _, class in ipairs(cfg and istable(cfg.DefaultWeapons) and cfg.DefaultWeapons or {}) do
		if isstring(class) then set[string.lower(class)] = true end
	end

	return set
end















P.FouilleFamillesDefaut = {}

for _, class in ipairs({ "weapon_mrp_vape", "weapon_mrp_paquet", "weapon_mrp_cigarette", "mrp_boisson_base", "aptinst_drink" }) do
	P.FouilleFamillesDefaut[#P.FouilleFamillesDefaut + 1] = { key = class, listee = false }
end

local famRef, famList

 
function P.FouilleFamilles()
	local rows = setting("fouille_familles", P.FouilleFamillesDefaut)

	if rows ~= famRef or not famList then
		famRef, famList = rows, {}

		for _, r in ipairs(istable(rows) and rows or {}) do
			if istable(r) and isstring(r.key) and r.key ~= "" and r.listee ~= true then
				famList[#famList + 1] = string.lower(r.key)
			end
		end
	end

	return famList
end

 
function P.FamilleCachee(class)
	if not isstring(class) or class == "" then return false end

	class = string.lower(class)

	for _, base in ipairs(P.FouilleFamilles()) do
		if class == base or weapons.IsBasedOn(class, base) then return true end
	end

	return false
end

function P.FouilleMetier() return setting("fouille_metier", false) == true end
function P.FouilleCommun() return setting("fouille_commun", true) ~= false end

 
 
 
 
function P.ReglageFouille(class)
	if not isstring(class) or class == "" then return false, false end

	class = string.lower(class)

	if class == string.lower(P.Config.CuffedHold or "") then return false, false end

	local r = P.FouilleObjets()[class]

	if r then return r.listee, r.saisie end
	if P.EquipementDepart()[class] then return false, false end
	if P.FamilleCachee(class) then return false, false end

	return true, true
end

 
 
 
 
 
 
 
 

P.EffectifDefaut = "police,motard,swat,commandantswat,chief"

local effectifRaw, effectifSet

 
function P.EffectifMetiers()
	local raw = setting("effectif_metiers", P.EffectifDefaut)
	if not isstring(raw) then raw = "" end

	if raw ~= effectifRaw then
		effectifRaw = raw
		effectifSet = {}

		for _, piece in ipairs(string.Explode(",", raw)) do
			local cmd = string.lower(string.Trim(piece))
			if cmd ~= "" then effectifSet[cmd] = true end
		end
	end

	return effectifSet
end

 
function P.EffectifActif()
	return next(P.EffectifMetiers()) ~= nil
end

 
 
 
 
function P.Effectif(list)
	local set = P.EffectifMetiers()
	if next(set) == nil then return 0 end

	local n = 0

	for _, ply in ipairs(list or player.GetAll()) do
		if IsValid(ply) then
			local job = RPExtraTeams and RPExtraTeams[ply:Team()]
			local cmd = job and job.command and string.lower(job.command)

			if cmd and set[cmd] then n = n + 1 end
		end
	end

	return n
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

function P.BelierSansMandat() return setting("belier_sans_mandat", true) == true end
function P.BelierBatiments()  return setting("belier_batiments", true) == true end
function P.BelierProps()      return setting("belier_props", true) == true end
function P.MandatsActifs()    return setting("mandats", false) == true end






P.BRECHE_MUNITION = "mrp_breche"
P.BRECHE_METIERS = "swat, commandantswat"

game.AddAmmoType({ name = P.BRECHE_MUNITION, dmgtype = DMG_BLAST, maxcarry = 6 })
if CLIENT then language.Add(P.BRECHE_MUNITION .. "_ammo", "Charges de brèche") end

local METRE = 52.49

local function nombre(key, defaut, min, max)
	local v = tonumber(setting(key, defaut))
	if not v or v ~= v then return defaut end

	return math.Clamp(v, min, max)
end

function P.BrechePose()    return nombre("breche_pose", 2.5, 0.5, 15) end
function P.BrecheDelai()   return nombre("breche_delai", 6, 2, 60) end
function P.BrecheRayon()   return nombre("breche_rayon", 3.5, 0.5, 15) * METRE end
function P.BrecheDegats()  return math.floor(nombre("breche_degats", 45, 0, 500)) end
function P.BrechePorte()   return nombre("breche_porte", 90, 10, 1800) end
function P.BrecheForce()   return nombre("breche_force", 700, 0, 3000) end
function P.BrecheDebris()  return nombre("breche_debris", 12, 2, 120) end

 
function P.BrecheMetier(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local job = ply.getJobTable and ply:getJobTable()
	local cmd = job and string.lower(job.command or "") or ""
	if cmd == "" then return false end

	for c in string.gmatch(tostring(setting("breche_metiers", P.BRECHE_METIERS)), "[^,%s]+") do
		if string.lower(c) == cmd then return true end
	end

	return false
end

 
function P.BelierLibre(ply)
	return P.BelierSansMandat() and P.EstAgent ~= nil and P.EstAgent(ply)
end

 
function P.AppliquerPerquisition()
	local cfg = GAMEMODE and GAMEMODE.Config
	if cfg then cfg.doorwarrants = not P.BelierSansMandat() end
end

hook.Add("MRP.SettingChanged", "MRP_Police.Perquisition", function(addon)
	if addon == ID then P.AppliquerPerquisition() end
end)

hook.Add("MRP.SettingsLoaded", "MRP_Police.Perquisition", function() P.AppliquerPerquisition() end)
hook.Add("InitPostEntity", "MRP_Police.Perquisition", function() P.AppliquerPerquisition() end)


 
 
 

MRP.Settings.Addon(ID, "Police", "Menottes, escorte, greffe, prison, caution et casier", "shield")

MRP.RegisterPrivilege(P.AdminPrivilege, "admin", "Libérer un joueur menotté ou détenu, lire le journal et les casiers")
MRP.RegisterPrivilege(P.SetupPrivilege, "superadmin", "Mettre en place le commissariat : postes, cellules, accueil, portes de prison")

local function reg(def) MRP.Settings.Register(ID, def) end
local function section(id, label, help) MRP.Settings.Section(ID, id, label, help) end

 
 
MRP.Settings.PoseButton(ID, "Postes informatiques, cellules, portes de prison, PNJ d'accueil et PNJ des cellules " ..
	"se posent, se déplacent, se renomment et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Police active",
	help = "Coupé, plus personne ne peut être menotté. Les joueurs déjà menottés sont libérés.",
})

section("menottes", "Menottes et escorte")

reg({
	key = "give_cuffs", type = "bool", default = true,
	label = "Donner les menottes aux agents",
	help = "À chaque apparition, tout agent reçoit les menottes. Coupé, elles se déclarent dans l'équipement du métier.",
})

reg({
	key = "cuff_time", type = "number", default = 1.5, min = 0.5, max = 5, decimals = 1,
	label = "Durée de pose (s)",
	help = "Le temps pendant lequel la cible doit rester à portée. Si elle s'éloigne ou sort du champ, c'est raté.",
})

reg({
	key = "cuff_range", type = "number", default = 80, min = 50, max = 150,
	label = "Portée de pose (unités)",
	help = "Environ une longueur de bras. Au-delà de 1,25 fois cette distance pendant la pose, c'est raté.",
})

reg({
	key = "fail_cooldown", type = "number", default = 3, min = 0, max = 30,
	label = "Délai après un raté (s)",
	help = "Empêche de retenter en rafale sur quelqu'un qui s'échappe.",
})

reg({
	key = "cuffed_speed", type = "number", default = 0.6, min = 0.2, max = 1, decimals = 2,
	label = "Vitesse d'un menotté",
	help = "Part de la vitesse de marche. Un menotté ne court pas et ne saute pas.",
})

reg({
	key = "escort_gap", type = "number", default = 45, min = 30, max = 120,
	label = "Distance d'escorte (unités)",
	help = "L'écart que le suspect garde avec l'agent qui l'escorte.",
})

reg({
	key = "escort_break", type = "number", default = 300, min = 150, max = 1000,
	label = "Rupture d'escorte (unités)",
	help = "Au-delà, l'escorte est lâchée : le suspect est resté coincé derrière un obstacle.",
})

reg({
	key = "max_cuff_minutes", type = "number", default = 15, min = 0, max = 120,
	label = "Libération automatique (min)",
	help = "Un menotté oublié est libéré au bout de ce temps. 0 : jamais. Protège d'un agent qui se déconnecte avec son suspect.",
})

reg({
	key = "fouille_armes", type = "bool", default = true,
	label = "Fouille : armes et permis seulement",
	help = "Menottes en main, « Fouiller » montre les armes que porte la personne (sélecteur d'armes, jamais son sac) "
		.. "et si elle a un permis de port d'arme, rien d'autre : ni argent, ni cartes, ni objets. Chaque arme se saisit, "
		.. "sauf celles du métier, les prêts de l'armurerie et les armes à vie (listées, non saisissables). "
		.. "Un agent n'ouvre plus l'inventaire d'un suspect. Coupé : la fouille de l'inventaire revient.",
})

reg({
	key = "fouille_objets", type = "rows", default = P.FouilleObjetsDefaut,
	maxrows = 96, maxkey = 64, lowerkey = true, allowfree = true,
	label = "Fouille : objets réglés",
	help = "Tout ce que porte la personne (sélecteur d'armes) est listé à la fouille et se saisit, sauf les classes de "
		.. "cette liste : « Listée » la montre à l'agent, « Saisissable » lui permet de la prendre. Par défaut, les outils "
		.. "de tout le monde (clés, mains, poings, téléphone, physgun, outil, cartes, inventaire) ne sont pas listés. "
		.. "L'équipement de départ de DarkRP n'est jamais listé. Les armes du métier, les prêts de l'armurerie et les "
		.. "armes à vie sont listés sans saisie.",
	columns = {
		{ key = "listee", label = "Listée à la fouille", type = "bool", default = false },
		{ key = "saisie", label = "Saisissable", type = "bool", default = false },
	},
	addlabel = "Régler une arme…",
	emptylabel = "Toutes les armes sont réglées",
	keylabel = "… ou saisir une classe d'arme, puis Entrée",
	options = CLIENT and function()
		local out = {}

		for _, w in ipairs(weapons.GetList()) do
			local class = w.ClassName

			if isstring(class) and class ~= "" and not string.find(class, "_base", 1, true) then
				local name = MRP_Armory and MRP_Armory.WeaponName and MRP_Armory.WeaponName(class) or w.PrintName or class

				if isstring(name) and string.sub(name, 1, 1) == "#" then name = language.GetPhrase(name) end

				out[#out + 1] = { value = string.lower(class), label = ("%s (%s)"):format(tostring(name), class) }
			end
		end

		table.sort(out, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

		return out
	end or nil,
})

reg({
	key = "fouille_familles", type = "rows", default = P.FouilleFamillesDefaut,
	maxrows = 64, maxkey = 64, lowerkey = true, allowfree = true,
	label = "Fouille : familles non listées",
	help = "Une classe d'objet et tout ce qui en dérive (les vapes de toutes les couleurs, les paquets, les boissons...) "
		.. "ne se listent pas à la fouille. Cocher « Listée » la remet. Une classe réglée dans « Fouille : objets réglés » "
		.. "suit sa ligne de là-bas.",
	columns = {
		{ key = "listee", label = "Listée à la fouille", type = "bool", default = false },
	},
	addlabel = "Ajouter une famille…",
	emptylabel = "Aucune famille cachée",
	keylabel = "… ou saisir une classe de base, puis Entrée",
	options = CLIENT and function()
		local out = {}

		for _, w in ipairs(weapons.GetList()) do
			local class = w.ClassName

			if isstring(class) and class ~= "" then
				local name = w.PrintName or class
				if isstring(name) and string.sub(name, 1, 1) == "#" then name = language.GetPhrase(name) end

				out[#out + 1] = { value = string.lower(class), label = ("%s (%s)"):format(tostring(name), class) }
			end
		end

		table.sort(out, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

		return out
	end or nil,
})

reg({
	key = "fouille_metier", type = "bool", default = false,
	label = "Fouille : lister les armes du métier",
	help = "Coché : ce que le métier de la personne fouillée lui donne (armes du métier, outils, prêts de l'armurerie) "
		.. "est listé, sans saisie. Décoché : seules les armes en plus (achetées, volées) apparaissent.",
})

reg({
	key = "fouille_commun", type = "bool", default = true,
	label = "Fouille : cacher l'équipement de tout le monde",
	help = "Ce que le serveur voit donner à l'apparition à des joueurs d'au moins deux métiers différents (téléphone, "
		.. "clés, cartes...) n'est pas listé, sans avoir à passer par le bouton ci-dessous. Le relevé repart à chaque démarrage.",
})

reg({
	key = "fouille_completer", type = "action",
	label = "Compléter avec l'équipement de tout le monde",
	help = "Ajoute aux objets réglés, ni listés ni saisissables, l'équipement de départ de DarkRP et ce que le serveur a vu "
		.. "donner à l'apparition à des joueurs d'au moins deux métiers différents (hors armes du métier et armes TFA). "
		.. "Rien n'est retiré ; chaque ligne ajoutée se relit et se décoche ici.",
	button = "Compléter", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_police.Staff")
			MRP.Net.WriteString("fouille_kit", 16)
		net.SendToServer()
	end or nil,
})

reg({
	key = "saisie_detruit", type = "bool", default = true,
	label = "Fouille : les armes saisies disparaissent",
	help = "Une arme qu'un agent prend pendant une fouille est détruite : elle ne rejoint jamais son sac. "
		.. "La saisie reste au journal de la police. Une arme volée à l'armurerie revient à son stock. "
		.. "Coupé, l'arme prise va dans le sac de l'agent.",
})

section("effectif", "Compteur de policiers",
	"Le nombre de policiers en ville, affiché dans le tableau des joueurs et sur l'accueil du menu F4.")

reg({
	key = "effectif_metiers", type = "jobs", default = P.EffectifDefaut, maxlen = 400,
	label = "Métiers comptés",
	help = "Les métiers qui comptent comme policiers dans le compteur. L'A.C.U. n'y est pas par défaut : "
		.. "un agent en civil ne se trahit pas par un chiffre. Aucun métier coché : le compteur disparaît.",
})

section("greffe", "Greffe, peines et amendes")

reg({
	key = "marge", type = "number", default = 0.3, min = 0, max = 0.5, decimals = 2,
	label = "Marge de l'agent au greffe",
	help = "L'agent ajuste la peine calculée par le code, dans cette proportion (0,3 : plus ou moins 30 %).",
})

reg({
	key = "plafond_peine", type = "number", default = 5, min = 1, max = 60,  
	label = "Plafond de peine (min)",
	help = "En minutes de jeu connecté. Le cumul des chefs ne le dépasse jamais.",
})

reg({
	key = "plafond_amende", type = "number", default = 150000, min = 0, max = 500000,  
	label = "Plafond d'amende ($)",
	help = "L'amende est prélevée sur le portefeuille, puis sur le compte en banque pour ce qui manque. "
		.. "Ce que les deux ne couvrent pas reste impayé au casier.",
})

reg({
	key = "caution", type = "bool", default = true,
	label = "Caution",
	help = "Le détenu, ou n'importe qui à l'accueil du commissariat, peut payer pour une sortie immédiate.",
})

reg({
	key = "caution_facteur", type = "number", default = 2, min = 0.5, max = 10, decimals = 1,
	label = "Caution par défaut (× amende)",
	help = "Pour un délit sans caution propre dans le code pénal : sa caution vaut son amende multipliée par ce chiffre.",
})

reg({
	key = "plafond_caution", type = "number", default = 3000000, min = 0, max = 5000000,
	label = "Plafond de caution ($)",
	help = "La caution additionne celles des chefs retenus (code pénal), ajustées comme la peine. Jamais plus que ce plafond.",
})

reg({
	key = "peine_fuite", type = "number", default = 5, min = 0, max = 60,
	label = "Se déconnecter menotté (min)",
	help = "Peine appliquée à la reconnexion de qui a quitté le serveur menotté. 0 : rien.",
})

reg({
	key = "plainte_delai", type = "number", default = 300, min = 0, max = 3600,
	label = "Délai entre deux plaintes (s)",
	help = "Par plaignant. Trois plaintes ouvertes au plus à la fois.",
})

reg({
	key = "amende_delai", type = "number", default = 60, min = 0, max = 3600,
	label = "Délai entre deux contraventions (s)",
	help = "Pour un même agent et une même personne : on ne verbalise pas en rafale.",
})

reg({
	key = "amende_libre", type = "bool", default = true,
	label = "Contravention à motif libre",
	help = "Au carnet et au menu « Verbaliser », sous les contraventions du code : « Autre motif… » fait écrire le motif "
		.. "et choisir le montant, entre les bornes ci-dessous. Noté au casier et au journal comme les autres.",
})

reg({
	key = "amende_libre_min", type = "number", default = 0, min = 0, max = 500000,
	label = "Motif libre : montant minimum ($)",
	help = "0 : la plus petite contravention du code.",
})

reg({
	key = "amende_libre_max", type = "number", default = 0, min = 0, max = 500000,
	label = "Motif libre : montant maximum ($)",
	help = "0 : la plus forte contravention du code. Jamais plus que le plafond d'amende.",
})

 
reg({
	key = "libre_portee", type = "number", default = 320, min = 100, max = 1000,
	label = "Motif libre : portée (unités)",
	help = "La personne ou la voiture visée à l'ouverture du menu doit encore être à cette distance quand l'agent valide le motif.",
})

reg({
	key = "amende_libre_interdits", type = "text", default = "", maxlen = 400,
	label = "Motif libre : mots refusés",
	help = "Séparés par des virgules, sans tenir compte des majuscules ni des accents. Un motif qui en contient un est refusé.",
})

reg({
	key = "pv_voiture", type = "bool", default = true,
	label = "Contravention sur une voiture garée",
	help = "Au carnet, sur une voiture vide qui a un propriétaire : la contravention reste sur le pare-brise. "
		.. "La fenêtre Payer / Refuser s'ouvre quand le propriétaire reprend le volant, avant celle du sabot de la fourrière.",
})

reg({
	key = "pv_max", type = "number", default = 3, min = 1, max = 10,
	label = "Contraventions en attente par voiture",
	help = "Au-delà, le carnet refuse. Une même contravention (même motif) ne se laisse qu'une fois sur une voiture.",
})

reg({
	key = "pv_avis", type = "bool", default = true,
	label = "Avis de recherche si le pare-brise n'est pas payé",
	help = "Le propriétaire qui refuse la contravention laissée sur sa voiture, ou ne répond pas, est recherché : "
		.. "l'avis de recherche de DarkRP, vu des seuls agents. Une contravention présentée en face n'en lance pas, "
		.. "l'agent peut l'arrêter sur place.",
})

reg({
	key = "pv_avis_duree", type = "number", default = 5, min = 1, max = 60, suffix = " min",
	label = "Durée de cet avis de recherche",
})

reg({
	key = "pv_avis_motif", type = "text", default = "Contravention impayée", maxlen = 60,
	label = "Motif de cet avis de recherche",
})

section("prison", "Prison", "Les cellules et les portes se posent dans l'éditeur de pose.")

reg({
	key = "prison_rayon", type = "number", default = 500, min = 150, max = 3000,
	label = "Rayon de la prison (unités)",
	help = "Autour des cellules. Un détenu qui reste plus de 3 s au-delà s'est évadé : avis de recherche, alerte, et le reste de sa peine s'ajoute à la suivante.",
})

reg({
	key = "avis_evasion", type = "number", default = 600, min = 60, max = 3600,
	label = "Avis de recherche d'un évadé (s)",
})

reg({
	key = "arrest_garde_vie", type = "bool", default = false,
	label = "Le détenu garde sa vie et son armure",
	help = "Décoché : il entre en cellule soigné, vie pleine (l'arrestation DarkRP le fait réapparaître). "
		.. "Coché : il garde la vie et l'armure qu'il avait au moment de l'arrestation.",
})

reg({
	key = "porte_groupe", type = "choice", default = "R.P.D. - Rockford Police Department", maxlen = 64,
	choices = function() return MRP.Settings.DoorGroupChoices(false) end,
	label = "Groupe des portes de prison",
	help = "Groupe de portes DarkRP (doorgroups.lua) donné aux portes de prison marquées dans l'éditeur de pose : seuls ses métiers en ont la clé.",
})

reg({
	key = "porte_relock", type = "number", default = 20, min = 0, max = 600,
	label = "Refermeture des portes de prison (s)",
	help = "Une porte de prison déverrouillée se reverrouille seule après ce délai. 0 : jamais.",
})

section("perquisition", "Perquisitions",
	"Le bélier se range dans le coffre des véhicules de police (onglet Inventaire, matériel des coffres). " ..
	"La solidité des portes et l'ouverture en un coup se règlent dans l'onglet Clés, crochet et menottes ; " ..
	"le blindage qu'un propriétaire achète au panneau, dans l'onglet Immobilier.")

reg({
	key = "belier_sans_mandat", type = "bool", default = true,
	label = "Le bélier entre sans mandat",
	help = "Un agent qui tient le bélier enfonce toutes les portes, fading doors et claviers compris, sans mandat ni " ..
		"avis de recherche : les identités étant cachées, on ne demande pas de mandat contre un inconnu. Hors police, " ..
		"la règle de DarkRP reste : seulement chez un recherché, un détenu ou une personne visée par un mandat.",
})

reg({
	key = "belier_batiments", type = "bool", default = true,
	label = "Aussi les bâtiments des métiers",
	help = "Les portes réservées à un groupe de métiers : mairie, banque, casino, commissariat, hôpital, caserne. " ..
		"Décoché, l'agent n'y entre au bélier qu'avec la règle de DarkRP.",
})

reg({
	key = "belier_props", type = "bool", default = true,
	label = "Aussi les props figés",
	help = "Le bélier débloque sans mandat un prop figé qui barre le passage (DarkRP décide s'il le détache aussi).",
})

reg({
	key = "mandats", type = "bool", default = false,
	label = "Mandats de perquisition",
	help = "Coupé : plus de demande de mandat nulle part (téléphone, poste de police, F4, C devant une porte, /warrant), " ..
		"et les mandats en cours sont levés. Allumé : ils reviennent, accordés par le maire, sinon le chef, sinon les " ..
		"gradés (onglet Mairie).",
})

section("matraque", "Matraque")

reg({
	key = "matraque_degats", type = "number", default = 4, min = 0, max = 50,
	label = "Matraque : dégâts d'un coup",
	help = "Peu : la matraque sert à repousser et étourdir, pas à tuer.",
})

reg({
	key = "etourdi_duree", type = "number", default = 2.5, min = 0.5, max = 8, decimals = 1,
	label = "Matraque : durée de l'étourdissement (s)",
	help = "Vue qui vacille, image troublée, pas ralentis. Un nouveau coup relance la durée.",
})

reg({
	key = "etourdi_recul", type = "number", default = 320, min = 0, max = 1000,
	label = "Matraque : recul de la cible",
	help = "Vitesse donnée à la cible, à l'opposé de l'agent. 320 : un grand pas en arrière.",
})

reg({
	key = "etourdi_secousse", type = "number", default = 18, min = 0, max = 45,
	label = "Matraque : secousse de la vue (degrés)",
	help = "La tête de la cible part en arrière de cet angle : sa visée en est déviée.",
})

reg({
	key = "etourdi_ralenti", type = "number", default = 0.55, min = 0.2, max = 1, decimals = 2,
	label = "Matraque : vitesse pendant l'étourdissement",
	help = "Fraction de la vitesse normale. 1 : pas de ralentissement.",
})

section("taser", "Taser")

reg({
	key = "taser_max", type = "number", default = 3, min = 1, max = 20, decimals = 0,
	label = "Taser : cartouches au plus",
	help = "Chargée comprise. Le taser arrive plein à l'apparition ; ensuite il se recharge à l'armurerie "
		.. "(Ravitaillement, ou onglet Munitions sur le taser porté). Au-delà, l'excédent est retiré chaque seconde.",
})

section("breche", "Charge de brèche",
	"L'arme du S.W.A.T. pour faire sauter une porte : elle se pose en maintenant le clic gauche sur la porte, " ..
	"bipe, puis souffle la porte, qui s'envole sans blesser personne en retombant. Elle se donne à l'armurerie " ..
	"(article « Charge de brèche » : nombre de charges, grade). Elle suit les règles du bélier ci-dessus.")

reg({
	key = "breche_metiers", type = "jobs", default = P.BRECHE_METIERS, maxlen = 300,
	label = "Métiers qui posent une charge",
	help = "Les autres peuvent tenir l'arme, mais pas la poser.",
})

reg({
	key = "breche_pose", type = "number", default = 2.5, min = 0.5, max = 15, decimals = 1, suffix = " s",
	label = "Temps pour poser la charge",
	help = "Le clic gauche se maintient sur la porte ; lâcher ou détourner le regard annule.",
})

reg({
	key = "breche_delai", type = "number", default = 6, min = 2, max = 60, decimals = 1, suffix = " s",
	label = "Compte à rebours",
	help = "Entre la pose et l'explosion. Les bips s'accélèrent jusqu'à la fin.",
})

reg({
	key = "breche_rayon", type = "number", default = 3.5, min = 0.5, max = 15, decimals = 1, suffix = " m",
	label = "Rayon du souffle",
	help = "Tout le monde dans ce rayon prend des dégâts, les agents compris : on se met à couvert.",
})

reg({
	key = "breche_degats", type = "number", default = 45, min = 0, max = 500, decimals = 0,
	label = "Dégâts au centre",
	help = "Ils diminuent avec la distance. 0 : la charge ne blesse personne.",
})

reg({
	key = "breche_force", type = "number", default = 700, min = 0, max = 3000, decimals = 0,
	label = "Force qui projette la porte",
	help = "La vitesse donnée au battant. La porte projetée traverse les joueurs : elle ne blesse personne. " ..
		"Les portes de la carte qui ne sont pas des battants (portes coulissantes, grilles) s'ouvrent simplement.",
})

reg({
	key = "breche_debris", type = "number", default = 12, min = 2, max = 120, decimals = 0, suffix = " s",
	label = "Durée du battant au sol",
	help = "Le battant projeté disparaît ensuite.",
})

reg({
	key = "breche_porte", type = "number", default = 90, min = 10, max = 1800, decimals = 0, suffix = " s",
	label = "Remise en place de la porte",
	help = "La porte revient, ouverte et déverrouillée, après ce délai (pas tant que quelqu'un se tient dans l'encadrement).",
})

section("staff", "Gestes du staff")

reg({
	key = "cell_list", type = "action",
	label = "Cellules de la prison",
	help = "Toutes les cellules de cette carte, libres ou occupées, et qui les occupe. Elles se posent, se renomment et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).",
	button = "Voir la liste", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() MRP_Police.StaffCellules() end or nil,
})

reg({
	key = "staff_liberer", type = "action",
	label = "Libérer un joueur menotté",
	help = "Ouvre d'office les menottes du joueur choisi (agent déconnecté, abus, joueur coincé). Noté au journal.",
	button = "Choisir", icon = "user", variant = "secondary",
	onClick = CLIENT and function() MRP_Police.StaffLiberer() end or nil,
})

reg({
	key = "staff_relacher", type = "action",
	label = "Relâcher un détenu",
	help = "Sort de prison le détenu choisi, tout de suite ; sa peine est close au casier comme libérée. Noté au journal.",
	button = "Choisir", icon = "lock", variant = "secondary",
	onClick = CLIENT and function() MRP_Police.StaffRelacher() end or nil,
})

reg({
	key = "staff_journal", type = "action",
	label = "Journal de la police",
	help = "Les 50 derniers événements : menottes, escortes, incarcérations, libérations, évasions.",
	button = "Ouvrir", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() MRP_Police.StaffJournal() end or nil,
})

reg({
	key = "staff_casier", type = "action",
	label = "Casier d'un joueur",
	help = "Les condamnations d'un joueur connecté : chefs, durée, amende, impayés et issue.",
	button = "Choisir", icon = "shield", variant = "secondary",
	onClick = CLIENT and function() MRP_Police.StaffCasier() end or nil,
})

reg({
	key = "code_edit", type = "action",
	label = "Code pénal",
	help = "Délits (durée et amende) et contraventions (amende seule). Chaque entrée garde son numéro au casier.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Police.OuvrirEditeurCode() end or nil,
})

P.AppliquerPerquisition()

