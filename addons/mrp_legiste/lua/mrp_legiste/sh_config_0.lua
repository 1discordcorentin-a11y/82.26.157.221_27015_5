-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/sh_config.lua







local L = MRP_Legiste

L.Addon = "mrp_legiste"
L.Privilege = "mrp_legiste"
L.Tag = "[mrp_legiste]"

L.JobCommand = "legiste"
L.Trousse = "mrp_legiste_trousse"      
L.Appareil = "mrp_legiste_appareil"    
L.Housse = "mrp_legiste_housse"        
L.Mallette = L.Trousse                 

L.Net = {
	Geste = "mrp_legiste.Geste",          
	Appel = "mrp_legiste.Appel",          
	Scenes = "mrp_legiste.Scenes",        
	Labo = "mrp_legiste.Labo",            
	LaboAct = "mrp_legiste.LaboAct",      
	Affaires = "mrp_legiste.Affaires",    
	AffairesAsk = "mrp_legiste.AffairesAsk",  
	Admin = "mrp_legiste.Admin",          
}

 
L.NW = {
	 
	Act = "mrp_leg_act",         
	ActT0 = "mrp_leg_act_t0",    
	ActDur = "mrp_leg_act_dur",  
	ActEnt = "mrp_leg_act_ent",  
	Sachets = "mrp_leg_sachets",  
	 
	Type = "mrp_leg_type",       
	Etape = "mrp_leg_etape",     
	Num = "mrp_leg_num",         
	Scene = "mrp_leg_scene",     
	Emballable = "mrp_leg_emballable",  
	Housse = "mrp_leg_housse",   
	Porteur = "mrp_leg_porteur",   
	Sacs = "mrp_leg_sacs",       
	Porte = "mrp_leg_porte",     
	Model = "mrp_leg_model",     
	 
	Ruban = "mrp_leg_ruban",     
	 
	LaboFin = "mrp_leg_labo_fin",    
	LaboDur = "mrp_leg_labo_dur",    
}

 
 
 
L.Gestes = {
	photo    = { label = "Photographier", icon = "camera", duree = 1.2, outil = "mrp_legiste_appareil", touche = "clic" },
	prelever = { label = "Prélever l'ADN", icon = "medkit", duree = 2.5, outil = "mrp_legiste_trousse", touche = "use" },
	scelles  = { label = "Mettre sous scellés", icon = "box", duree = 2.0, outil = "mrp_legiste_trousse", touche = "use" },
	examen   = { label = "Examiner le corps", icon = "search", duree = 3.0, outil = "mrp_legiste_trousse", touche = "use" },
	emballer = { label = "Emballer le corps", icon = "user", duree = 3.0, outil = "mrp_legiste_housse", touche = "use" },
}

 
L.Outils = {
	mrp_legiste_appareil = "l'appareil photo",
	mrp_legiste_trousse = "la trousse",
	mrp_legiste_housse = "la housse",
}

 
L.Types = {
	corps   = { nom = "Corps", suite = "examen", icon = "user" },
	sang    = { nom = "Sang", suite = "prelever", icon = "heart" },
	douille = { nom = "Douille", suite = "scelles", icon = "ammo" },
	arme    = { nom = "Arme abandonnée", suite = "scelles", icon = "weapon" },
	objet   = { nom = "Objet", suite = "scelles", icon = "box" },
}

 
 
 
 
 
function L.GesteDe(typ, etape, emballable)
	local t = L.Types[typ]
	if not t then return nil end
	etape = etape or 0
	if etape == 0 then return "photo" end
	if etape == 1 then return t.suite end
	if typ == "corps" and emballable and etape == 2 then return "emballer" end
	return nil
end

 
function L.GesteIndice(ent)
	return L.GesteDe(ent:GetNW2String(L.NW.Type, ""), ent:GetNW2Int(L.NW.Etape, 0), ent:GetNW2Bool(L.NW.Emballable, false))
end

 
L.Causes = {
	balle = "Blessure par balle",
	lame = "Arme blanche",
	coup = "Coups",
	vehicule = "Choc avec un véhicule",
	overdose = "Overdose",
}

 
L.CausesQuiz = {
	{ "balle", "Balle" },
	{ "coups", "Coups ou arme blanche" },
	{ "vehicule", "Véhicule" },
	{ "overdose", "Overdose" },
}

L.AgresseursQuiz = { { 0, "Aucun" }, { 1, "Un seul" }, { 2, "Deux" } }

 
 
L.Histoires = {
	{ id = "reglement", nom = "Règlement de comptes", cause = "balle", quiz = "balle", agresseurs = 2,
		deroule = "Un règlement de comptes : deux tireurs ont ouvert le feu." },
	{ id = "cambriolage", nom = "Cambriolage qui a mal tourné", cause = "balle", quiz = "balle", agresseurs = 1,
		deroule = "Un cambrioleur surpris a tiré, puis a fui en lâchant son arme." },
	{ id = "bagarre", nom = "Bagarre de bar", cause = "coup", quiz = "coups", agresseurs = 1,
		deroule = "Une bagarre a dégénéré : la victime a été rouée de coups." },
	{ id = "overdose", nom = "Overdose", cause = "overdose", quiz = "overdose", agresseurs = 0,
		deroule = "Une overdose, sans personne d'autre." },
	{ id = "accident", nom = "Accident, chauffeur en fuite", cause = "vehicule", quiz = "vehicule", agresseurs = 1,
		deroule = "Un piéton renversé, le chauffeur a pris la fuite." },
}

L.HistoireParId = {}
for _, h in ipairs(L.Histoires) do L.HistoireParId[h.id] = h end

 
L.Modeles = {
	douille_pistol = "models/viper/mw/shells/fx_pistol_shell_lod0.mdl",
	douille_rifle = "models/viper/mw/shells/vfx_rifle_shell_lod0.mdl",
	douille_shotgun = "models/viper/mw/shells/vfx_sg_shell.mdl",
	seringue = "models/medicmod/syringe/w_syringe.mdl",
	debris = "models/gibs/glass_shard04.mdl",
	labo = "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl",    
	mallette = "models/sterling/w_enhanced_firstaidkit.mdl",
	mallette_vue = "models/sterling/c_enhanced_firstaidkit.mdl",
}

 
 
L.Ecran = {
	origin = Vector(1.6224, -14.138, 20.7215),
	right  = Vector(0, 1, 0),
	down   = Vector(0, 0, -1),
	width  = 28.276,
	height = 15.901,
}

L.MorgueRayon = 450      
L.ArriereRayon = 120     
L.Portee = 110           
L.SachetsMax = 12        
L.RubanMin = 120         
L.RubanMax = 300

 
 
 

L.Defaults = L.Defaults or {}

function L.Get(key)
	local v = MRP and MRP.Settings and MRP.Settings.Get(L.Addon, key)
	if v == nil then return L.Defaults[key] end
	return v
end

function L.Num(key)
	local v = tonumber(L.Get(key)) or tonumber(L.Defaults[key]) or 0
	if v ~= v then return 0 end
	return v
end

local function register(def)
	L.Defaults[def.key] = def.default
	MRP.Settings.Register(L.Addon, def)
end

local function section(id, label, help)
	MRP.Settings.Section(L.Addon, id, label, help)
end

 
L.OrdreGestes = { "photo", "prelever", "scelles", "examen", "emballer" }

 
 
local dureesSource, durees = false, {}

function L.DureeGeste(kind)
	local rows = L.Get("gestes")

	if rows ~= dureesSource then
		dureesSource, durees = rows, {}
		for _, r in ipairs(istable(rows) and rows or {}) do
			if istable(r) and isstring(r.key) then durees[r.key] = tonumber(r.duree) end
		end
	end

	local d = durees[kind] or (L.Gestes[kind] and L.Gestes[kind].duree) or 2

	return math.Clamp(d, 0.3, 15)
end

L.ADMIN_SCENES = 1       
L.ADMIN_EFFACER = 2      
L.ADMIN_GENERER = 3      

function L.Settings()
	if SERVER then
		MRP.RegisterPrivilege(L.Privilege, "superadmin",
			"Médecin légiste : poser le labo et les lieux, voir et effacer les scènes, en déclencher")
	end

	MRP.Settings.Addon(L.Addon, "Médecin légiste",
		"Scènes de crime, relevés à la mallette, analyses ADN au labo, affaires du fichier", "search")
	MRP.Settings.PoseButton(L.Addon,
		"Le labo et les lieux des scènes générées se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

	register({ key = "actif", type = "bool", default = true,
		label = "Légiste en service", help = "Décoché : plus aucune scène ne naît, la mallette et le labo ne font plus rien." })

	section("scenes", "Scènes de crime", "Elles ne naissent que si un légiste est en service.")
	register({ key = "scene_minutes", type = "number", default = 20, min = 5, max = 60,
		label = "Durée d'une scène (minutes)", help = "Après, les indices disparaissent." })
	register({ key = "generees", type = "bool", default = true,
		label = "Scènes générées par la ville",
		help = "Quand la ville est calme et qu'un légiste est en service, une scène apparaît sur un lieu posé au F7." })
	register({ key = "generee_intervalle", type = "number", default = 600, min = 120, max = 3600,
		label = "Délai entre deux scènes générées (secondes)" })
	register({ key = "generee_calme", type = "number", default = 180, min = 0, max = 1800,
		label = "Calme exigé (secondes)", help = "Personne à terre depuis ce temps, comme les missions des ambulanciers." })

	section("labo", "Labo et paie")
	register({ key = "analyse_duree", type = "number", default = 120, min = 10, max = 900,
		label = "Durée d'une analyse (secondes)", help = "Le légiste peut partir : le résultat lui est annoncé." })
	register({ key = "prime", type = "number", default = 800, min = 0, max = 10000,
		label = "Prime par scène rendue ($)",
		help = "Scène générée : au prorata des bonnes réponses de la reconstitution." })
	register({ key = "primes_heure", type = "number", default = 6, min = 0, max = 30,
		label = "Primes par heure au plus", help = "Par compte. Au-delà, le rapport est enregistré sans prime." })
	register({ key = "xp", type = "number", default = 20, min = 0, max = 500, label = "XP par scène rendue" })

	 
	section("gestes", "Gestes", "Le temps qu'il faut tenir la touche pour chaque geste, mallette ou appareil en main.")

	local depart = {}
	for _, kind in ipairs(L.OrdreGestes) do depart[#depart + 1] = { key = kind, duree = L.Gestes[kind].duree } end

	register({ key = "gestes", type = "rows", default = depart, depart = true, maxrows = 16, maxkey = 16,
		label = "Durée de chaque geste",
		help = "En secondes. Un geste retiré de la liste garde sa durée d'origine.",
		addlabel = "Choisir un geste…",
		options = function()
			local out = {}
			for _, kind in ipairs(L.OrdreGestes) do out[#out + 1] = { value = kind, label = L.Gestes[kind].label } end
			return out
		end,
		columns = {
			{ key = "duree", label = "Durée", type = "number", default = 2, min = 0.3, max = 15, decimals = 1, suffix = " s" },
		} })

	section("staff", "Équipe", "Gestes du staff. La scène visée est la plus proche du réticule.")

	local function geste(n)
		return function()
			net.Start(L.Net.Admin)
				net.WriteUInt(n, 4)
			net.SendToServer()
		end
	end

	MRP.Settings.Register(L.Addon, { key = "staff_scenes", type = "action",
		label = "Scènes en cours", help = "Où elles sont, depuis quand, ce qui a été relevé.",
		button = "Voir la liste", icon = "layers", variant = "secondary", onClick = geste(L.ADMIN_SCENES) })
	MRP.Settings.Register(L.Addon, { key = "staff_effacer", type = "action",
		label = "Effacer la scène visée", help = "Retire ses indices, son ruban et son corps de PNJ.",
		button = "Effacer", icon = "trash", variant = "danger", onClick = geste(L.ADMIN_EFFACER) })
	MRP.Settings.Register(L.Addon, { key = "staff_generer", type = "action",
		label = "Déclencher une scène générée ici",
		help = "Là où vous visez, pour tester ou animer. Les légistes en service sont appelés.",
		button = "Déclencher", icon = "play", variant = "secondary", onClick = geste(L.ADMIN_GENERER) })
end

