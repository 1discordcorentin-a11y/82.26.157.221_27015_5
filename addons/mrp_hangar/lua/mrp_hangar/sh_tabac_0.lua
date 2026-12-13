-- oink.industries
-- lua source: addons/mrp_hangar/lua/mrp_hangar/sh_tabac.lua

























local H = MRP_Hangar
local T = H.Tabac or {}
H.Tabac = T

T.DEF = {
	tabac_on = true,
	graines_sachet = 6,     
	prix_sachet = 1800,     
	pousse = 7,             
	feuilles = 6,           
	feuilles_ecime = 9,     
	arrosage = 8,           
	sechage = 4,            
	etendoir1 = 30,         
	etendoir2 = 60,
	etendoir3 = 120,
	machine1 = 15,          
	machine2 = 8,
	machine3 = 4,
	carton_petit = 20,      
	carton = 20,            
	palette = 6,            
	prix_paquet = 220,      
	prix_expedition = 220,  
	part_coffre = 10,       
	poche_paquets = 60,     
	plafond_paquets = 600,  
	prime_paquet = 40,      
	abandon = 10,           
	trophees_on = true,
	seuil_rare = 3,         
}

local function setting(key)
	local v = MRP.Settings and MRP.Settings.Get("mrp_hangar", key)
	if v == nil then return T.DEF[key] end
	return v
end

local function num(key, min, max)
	return math.Clamp(tonumber(setting(key)) or T.DEF[key], min, max)
end

local C = {}
T.Cfg = C
function C.On() return setting("tabac_on") ~= false end
function C.GrainesSachet() return math.floor(num("graines_sachet", 1, 100)) end
function C.PrixSachet() return math.floor(num("prix_sachet", 0, 1000000)) end
function C.Pousse() return math.floor(num("pousse", 1, 240) * 60) end
function C.Feuilles() return math.floor(num("feuilles", 1, 20)) end
function C.FeuillesEcime() return math.max(C.Feuilles(), math.floor(num("feuilles_ecime", 1, 20))) end
function C.Arrosage() return math.floor(num("arrosage", 1, 120) * 60) end
function C.Sechage() return math.floor(num("sechage", 1, 240) * 60) end
function C.Etendoir(lv) return math.floor(num("etendoir" .. math.Clamp(lv or 1, 1, 3), 1, 400)) end
function C.Cadence(lv) return num("machine" .. math.Clamp(lv or 1, 1, 3), 1, 600) end
function C.CartonPetit() return math.floor(num("carton_petit", 1, 100)) end
function C.Carton() return math.floor(num("carton", 1, 200)) end
function C.Palette() return math.floor(num("palette", 1, 40)) end
function C.Prix() return math.floor(num("prix_paquet", 0, 100000)) end
function C.PrixExpedition() return math.floor(num("prix_expedition", 0, 100000)) end
function C.PartCoffre() return num("part_coffre", 0, 100) / 100 end
function C.PocheMax() return math.floor(num("poche_paquets", 1, 1000)) end
function C.PlafondHeure() return math.floor(num("plafond_paquets", 0, 100000)) end
function C.PrimeSaisie() return math.floor(num("prime_paquet", 0, 100000)) end
function C.Abandon() return math.floor(num("abandon", 1, 60) * 60) end
 
function C.CartonDe(lv) return (lv or 1) <= 1 and C.CartonPetit() or C.Carton() end
function C.TropheesOn() return setting("trophees_on") ~= false end
function C.SeuilRare() return math.floor(num("seuil_rare", 2, 50)) end

 
 
 
 
 
 
T.PLANT_MODEL = "models/modernlyrp/hangar/tabac/plant2.mdl"
T.PLANT_OLD = "models/modernlyrp/hangar/tabac/plant.mdl"
T.PLANT_FALLBACK = "models/props/de_inferno/bushgreensmall.mdl"
T.TERRE_MODEL = "models/modernlyrp/hangar/tabac/terreau.mdl"
T.LATTE_MODEL = "models/modernlyrp/hangar/tabac/latte.mdl"
 
 
T.POT_MODEL = "models/modernlyrp/hangar/tabac/pot.mdl"
T.POT_ZGO2 = "models/zerochain/props_growop2/zgo2_pot04.mdl"
T.POT_FALLBACK = "models/props_junk/terracotta01.mdl"
 
 
T.ETENDOIR_MODEL = {
	"models/modernlyrp/hangar/tabac/rack1.mdl",
	"models/modernlyrp/hangar/tabac/rack2.mdl",
	"models/modernlyrp/hangar/tabac/rack3.mdl",
}
T.ETENDOIR_OLD = {
	"models/modernlyrp/hangar/tabac/etendoir1.mdl",
	"models/modernlyrp/hangar/tabac/etendoir2.mdl",
	"models/modernlyrp/hangar/tabac/etendoir3.mdl",
}
T.BARRE_MODEL = "models/modernlyrp/hangar/tabac/barre.mdl"
T.ARROSOIR_MODEL = "models/modernlyrp/hangar/tabac/arrosoir.mdl"
T.BOTTE_MODEL = "models/modernlyrp/hangar/tabac/botte.mdl"
T.ETENDOIR_FALLBACK = "models/zerochain/props_growop2/zgo2_rack.mdl"
T.MACHINE_MODEL = {
	"models/modernlyrp/hangar/tabac/machine1.mdl",
	"models/modernlyrp/hangar/tabac/machine2.mdl",
	"models/modernlyrp/hangar/tabac/machine3.mdl",
}
T.MACHINE_FALLBACK = "models/props_c17/TrapPropeller_Engine.mdl"
T.CARTON_MODEL = "models/modernlyrp/hangar/tabac/carton.mdl"
T.CARTON_PETIT_MODEL = "models/modernlyrp/hangar/tabac/carton_petit.mdl"
T.CARTON_FALLBACK = "models/props_junk/cardboard_box004a.mdl"
T.PALETTE_FALLBACK = "models/props_junk/wood_pallet001a.mdl"
T.PALETTE_MODEL = "models/modernlyrp/hangar/tabac/palette.mdl"
T.FILM_MODEL = "models/modernlyrp/hangar/tabac/film.mdl"
T.PUPITRE_MODEL = "models/modernlyrp/hangar/v2/pupitre.mdl"

 
 
local function lattes(levels, ys)
	local out = {}
	for _, z in ipairs(levels) do
		for _, y in ipairs(ys) do out[#out + 1] = Vector(0, y, z + 0.7) end
	end
	return out
end
local Y8 = { -42, -30, -18, -6, 6, 18, 30, 42 }
T.LATTES = {
	lattes({ 68 }, { -18, -6, 6, 18 }),
	lattes({ 68 }, Y8),
	lattes({ 76, 46 }, Y8),
}
T.PAR_LATTE = 6

 
 
T.RACK_MODULES = { 1, 2, 4 }
T.RACK_STEP = 46
function T.RackOffsets(lv)
	local n = T.RACK_MODULES[math.Clamp(lv or 1, 1, 3)]
	local out = {}
	for i = 1, n do out[i] = (i - 1 - (n - 1) / 2) * T.RACK_STEP end
	return out
end
T.RACK_BARS = {}
for lv = 1, 3 do
	local bars = {}
	for _, oy in ipairs(T.RackOffsets(lv)) do
		for _, x in ipairs({ -7, 0, 7 }) do bars[#bars + 1] = Vector(x, oy, 77) end
		for _, x in ipairs({ -5, 5 }) do bars[#bars + 1] = Vector(x, oy, 50) end
	end
	T.RACK_BARS[lv] = bars
end

 
 
 
T.OUVRIER = {
	vitesse = 75,
	planter = 3.0, arroser = 3.5, ecimer = 2.0, cueillir = 3.0, accrocher = 2.5, attente = 1.5,
	allee = 32,            
	rack = 24,             
	asseoir = 0.8,         
	pause = 6,             
}

 
 
 
 
 
 
T.REPOS = {
	canapes = {
		{ model = "models/props_c17/FurnitureCouch001a.mdl", fwd = 0, right = -40 },
		{ model = "models/props_c17/FurnitureCouch002a.mdl", fwd = -7, right = 42 },
	},
	places = { { fwd = 4, right = -21 }, { fwd = 4, right = -59 }, { fwd = -3, right = 28 }, { fwd = -3, right = 56 } },
	assis_z = 13,
	devant = 24,           
}
T.PHONE_MODEL = "models/iphone17pro/iphone17pro.mdl"    

 
 
 
T.CARTONS = {
	petit = { model = T.CARTON_PETIT_MODEL, size = Vector(8, 14, 7), nx = 1 },
	grand = { model = T.CARTON_MODEL, size = Vector(14, 14, 8), nx = 2 },
}
T.PALETTE_TOP = 3.8
T.PAQUET_SIZE = Vector(1.35, 2.9, 5.5)

T.POT_SOIL_Z = 13.5           
T.DRY_RATE = 0.5              
T.FLOWER_AT = 0.5             

 
 
 
function T.Grown(g0, t0, wetUntil, now)
	local dt = math.max(0, now - t0)
	local wet = math.Clamp(math.min(now, wetUntil) - t0, 0, dt)
	return g0 + wet + (dt - wet) * T.DRY_RATE
end

 
function T.TimeToGrow(need, wetLeft)
	if need <= 0 then return 0 end
	wetLeft = math.max(0, wetLeft)
	if need <= wetLeft then return need end
	return wetLeft + (need - wetLeft) / T.DRY_RATE
end
T.PAQUET_MODEL = "models/modernlyrp/tabac/paquet.mdl"
T.SOCLE_MODEL = "models/props_junk/wood_crate001a.mdl"
T.PLAQUE_MODEL = "models/hunter/plates/plate1x2.mdl"

 
H.Sites = {
	{ id = "banque", nom = "Banque" },
	{ id = "bijouterie", nom = "Bijouterie" },
	{ id = "casino", nom = "Casino" },
}
H.SiteNom = {}
for _, s in ipairs(H.Sites) do H.SiteNom[s.id] = s.nom end

H.Raretes = { "Commun", "Peu commun", "Rare", "Très rare" }

 
 
H.Trophees = {
	{ id = "liasse", nom = "La première liasse", site = "banque", rarete = 1,
		modele = "models/props/cs_assault/money.mdl", taille = 10 },
	{ id = "perceuse", nom = "La perceuse thermique", site = "banque", rare = true, rarete = 3,
		modele = "models/thermal_drill/industrial_drill_animated.mdl", taille = 16 },
	{ id = "rubis", nom = "La bague au rubis", site = "bijouterie", rarete = 2,
		modele = "models/jewelry_shop/ring_ruby.mdl", taille = 7 },
	{ id = "couronne", nom = "La couronne", site = "bijouterie", rare = true, rarete = 4,
		modele = "models/crown_diamond/crown_diamond.mdl", taille = 12 },
	{ id = "enseigne", nom = "L'enseigne du Royal Ace", site = "casino", rarete = 2,
		modele = "models/modernlyrp/casino/royalace_logo.mdl", taille = 18 },
	{ id = "chelem", nom = "Le grand chelem", site = "tous", rarete = 4,
		modele = "models/sportbag3/sportbag3.mdl", taille = 16 },
}
H.TropheeById = {}
for i, t in ipairs(H.Trophees) do
	t.index = i
	H.TropheeById[t.id] = t
end

 
function H.TropheeCondition(t)
	if t.site == "tous" then return "Réussir la banque, la bijouterie et le casino" end
	local site = string.lower(H.SiteNom[t.site] or t.site)
	if t.rare then return ("Réussir %d braquages : %s"):format(C.SeuilRare(), site) end
	return "Réussir un braquage : " .. site
end

 
function H.TropheeAcquis(t, counts)
	counts = counts or {}
	if t.site == "tous" then
		for _, s in ipairs(H.Sites) do
			if (counts[s.id] or 0) < 1 then return false end
		end
		return true
	end
	return (counts[t.site] or 0) >= (t.rare and C.SeuilRare() or 1)
end

 
 
 
 
if MRP.Receleur and MRP.Receleur.Objets then MRP.Receleur.Objets.tabac_graines = nil end

if not MRP.Settings then return end

local function reg(def) MRP.Settings.Register("mrp_hangar", def) end
local function n(key, label, help, min, max, decimals, suffix)
	reg({ key = key, type = "number", default = T.DEF[key], min = min, max = max, decimals = decimals or 0,
		suffix = suffix, label = label, help = help })
end

MRP.Settings.Section("mrp_hangar", "tabac", "Culture de tabac",
	"Planter dans les pots du hangar, cueillir les feuilles (elles partent sur l'étendoir) ; sèches, elles tombent " ..
	"d'elles-mêmes dans la machine à cigarettes, qui remplit des cartons de paquets. Rouleuse du départ : on emporte " ..
	"le petit carton et le receleur rachète les paquets (sa fenêtre, « Il rachète »). " ..
	"Machines suivantes : les cartons vont sur une palette, expédiée pleine, payée au coffre de l'organisation. " ..
	"Les pots, l'étendoir et la machine s'achètent au pupitre du tabac ; leurs prix en Gold se règlent dans " ..
	"l'éditeur de prix de la boutique (rayon Organisation).")
reg({ key = "tabac_on", type = "bool", default = T.DEF.tabac_on, label = "Culture ouverte",
	help = "Coupée : on ne plante plus, les machines s'arrêtent, le receleur ne rachète plus les paquets." })
n("graines_sachet", "Graines par sachet", "Un sachet commandé au pupitre du tabac est livré au hangar de " ..
	"l'organisation ; chaque plant en consomme une.", 1, 100)
n("prix_sachet", "Prix d'un sachet", "Payé par le membre qui commande un sachet de graines au pupitre du tabac.",
	0, 1000000, 0, " $")
n("pousse", "Pousse", "Temps entre la plantation et la récolte.", 1, 240, 0, " min")
n("feuilles", "Feuilles par plant", "Ce qu'un plant donne à la récolte, cueilli feuille à feuille.", 1, 20)
n("feuilles_ecime", "Feuilles d'un plant écimé", "Ce que donne un plant dont on a coupé la fleur à mi-pousse.", 1, 20)
n("arrosage", "Arrosage", "Temps pendant lequel la terre reste humide après un arrosage. Terre sèche : le plant " ..
	"pousse deux fois moins vite, sans jamais mourir.", 1, 120, 0, " min")
n("sechage", "Séchage", "Temps passé par les feuilles sur l'étendoir.", 1, 240, 0, " min")
n("etendoir1", "Petit étendoir", "Feuilles qui sèchent en même temps sur l'étendoir de départ : au-delà, on ne " ..
	"cueille plus.", 1, 400)
n("etendoir2", "Étendoir moyen", "Feuilles qui sèchent en même temps sur l'étendoir moyen.", 1, 400)
n("etendoir3", "Grand étendoir", "Feuilles qui sèchent en même temps sur le grand étendoir.", 1, 400)
n("machine1", "Rouleuse d'atelier", "Temps pour un paquet, machine de départ (une feuille sèche fait un paquet).",
	1, 600, 0, " s")
n("machine2", "Machine semi-automatique", "Temps pour un paquet, machine de niveau 2.", 1, 600, 0, " s")
n("machine3", "Ligne automatique", "Temps pour un paquet, machine de niveau 3.", 1, 600, 0, " s")
n("carton_petit", "Petit carton", "Paquets du carton de la rouleuse : plein, la machine attend qu'on l'emporte " ..
	"pour le revendre au receleur.", 1, 100)
n("carton", "Carton", "Paquets d'un carton des machines 2 et 3 : plein, il part sur la palette.", 1, 200)
n("palette", "Palette", "Cartons d'une palette : pleine, elle est filmée et part en expédition.", 1, 40)
n("prix_paquet", "Prix chez le receleur", "Ce que paie le receleur par paquet, avant la part du coffre.",
	0, 100000, 0, " $")
n("part_coffre", "Part du coffre", "Part de la vente au receleur versée au coffre de l'organisation du vendeur.",
	0, 100, 0, " %")
n("prix_expedition", "Prix de l'expédition", "Ce que rapporte chaque paquet d'une palette expédiée, versé au " ..
	"coffre de l'organisation.", 0, 100000, 0, " $")
n("poche_paquets", "Paquets sur soi", "Ce qu'un joueur peut porter au plus.", 1, 1000)
n("plafond_paquets", "Achats par heure", "Paquets que le receleur rachète au plus, sur une heure glissante, " ..
	"tous vendeurs confondus. 0 : sans plafond.", 0, 100000)
n("prime_paquet", "Prime de saisie", "Versée au policier par paquet saisi (carton au sol, arrestation).",
	0, 100000, 0, " $")
n("abandon", "Carton abandonné", "Un carton de paquets tombé au sol disparaît après ce délai.", 1, 60, 0, " min")

MRP.Settings.Section("mrp_hangar", "trophees", "Mur des trophées",
	"Chaque braquage réussi par des membres de l'organisation s'inscrit au palmarès de son hangar et débloque " ..
	"des trophées exposés le long du mur.")
reg({ key = "trophees_on", type = "bool", default = T.DEF.trophees_on, label = "Palmarès ouvert",
	help = "Coupé : les braquages réussis ne s'inscrivent plus." })
n("seuil_rare", "Trophée rare", "Réussites sur un même site pour débloquer son trophée rare.", 2, 50)

MRP.Settings.Section("mrp_hangar", "emplacements", "Emplacements dans le hangar",
	"Les pots, l'étendoir, la machine à cigarettes, le pupitre du tabac et le mur des trophées se placent depuis " ..
	"l'intérieur d'un hangar : ils valent pour tous les hangars.")
local function action(key, label, help, button, icon, act, variant)
	reg({ key = key, type = "action", label = label, help = help, button = button, icon = icon,
		variant = variant or "secondary",
		onClick = CLIENT and function() if T.StaffAction then T.StaffAction(act) end end or nil })
end
action("a_place", "Placer ici", "Dans un hangar : pose l'élément choisi là où vous vous tenez, face à votre regard.",
	"Choisir l'élément", "pin", "place", "primary")
action("a_place_reset", "Emplacements d'origine", "Remet les pots, l'étendoir, la machine, le pupitre et le mur à leur place " ..
	"d'origine.", "Remettre", "refresh", "place_reset")
action("a_coup_undo", "Effacer un coup", "Retire du palmarès le dernier braquage réussi d'une organisation " ..
	"(inscrit par erreur).", "Choisir l'organisation", "trash", "coup_undo", "danger")


