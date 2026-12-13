-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_catalogue.lua





























local P = MRP_Peche

P.Especes = P.Especes or {}
P.EspeceById = P.EspeceById or {}

 
 
 

P.Raretes = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }

local RARETES = {}
for i, n in ipairs(P.Raretes) do RARETES[i] = { value = i, label = n } end

P.SectionsPoisson = {
	{ id = "identite", titre = "Identité", aide = "Ce que le joueur lit, et la place du poisson dans le carnet." },
	{ id = "eaux", titre = "Où il mord", aide = "Fréquence dans chaque eau, relative aux autres poissons de cette eau. 0 : il n'y vit pas." },
	{ id = "conditions", titre = "Conditions", aide = "Ce qui le rend plus ou moins fréquent : la nuit, le bateau, l'appât." },
	{ id = "gabarit", titre = "Gabarit et combat", aide = "Taille et poids tirés au hasard entre les bornes : les grands sont rares et valent plus." },
	{ id = "modele", titre = "Modèle", aide = "Le modèle, sa longueur (pour le mettre à la taille tirée) et sa rotation. « Mesurer » lit la longueur dans le modèle." },
	{ id = "vente", titre = "Vente et carnet", aide = "Prix d'un poisson de taille moyenne : un petit vaut moins, un gros plus (bornes de l'onglet Pêche)." },
}

local function F(section, def) def.section = section return def end

P.ChampsPoisson = {
	F("identite", { key = "nom", type = "text", default = "Nouveau poisson", maxlen = 48, label = "Nom" }),
	F("identite", { key = "actif", type = "bool", default = true, label = "Pêchable",
		help = "Coupé : il ne mord plus, mais garde sa fiche et sa place dans les carnets." }),
	F("identite", { key = "type", type = "choice", default = "douce", label = "Type",
		help = "Le type a servi à pré-remplir la fiche ; il range aussi la liste.",
		choices = function() local out = {} for _, t in ipairs(P.TypesPoisson) do out[#out + 1] = { value = t.id, label = t.nom } end return out end }),
	F("identite", { key = "rarete", type = "choice", default = 1, label = "Rareté", choices = RARETES,
		help = "Dessinée au carnet et sur la carte de prise. Les bons coins et le lancer au loin favorisent les rares." }),
	F("identite", { key = "description", type = "text", default = "", maxlen = 160, label = "Description du carnet" }),

	F("eaux", { key = "eau_lac", type = "number", default = 0, min = 0, max = 100, decimals = 1, label = "Lac" }),
	F("eaux", { key = "eau_riviere", type = "number", default = 0, min = 0, max = 100, decimals = 1, label = "Rivière" }),
	F("eaux", { key = "eau_mer", type = "number", default = 0, min = 0, max = 100, decimals = 1, label = "Mer (côte)" }),
	F("eaux", { key = "eau_large", type = "number", default = 0, min = 0, max = 100, decimals = 1, label = "Large",
		help = "Les coins « Large » se posent loin en mer, là où l'on va en bateau." }),
	F("eaux", { key = "eau_libre", type = "number", default = 0, min = 0, max = 100, decimals = 1, label = "Eau libre (hors de tout coin)" }),

	F("conditions", { key = "nuit", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "La nuit : ×",
		help = "1 : pareil qu'en journée. 3 : trois fois plus fréquent la nuit." }),
	F("conditions", { key = "bateau", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "Depuis un bateau : ×" }),
	F("conditions", { key = "bateau_seul", type = "bool", default = false, label = "Seulement depuis un bateau",
		help = "Depuis la berge ou un ponton, il ne mord jamais." }),
	F("conditions", { key = "appat_mais", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "Maïs doux : ×" }),
	F("conditions", { key = "appat_vers", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "Vers de terre : ×" }),
	F("conditions", { key = "appat_cuillere", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "Cuillère tournante : ×" }),
	F("conditions", { key = "appat_traine", type = "number", default = 1, min = 0, max = 10, decimals = 2, label = "Leurre de traîne : ×" }),

	F("gabarit", { key = "taille_min", type = "number", default = 20, min = 1, max = 800, label = "Taille minimale (cm)" }),
	F("gabarit", { key = "taille_max", type = "number", default = 40, min = 1, max = 800, label = "Taille maximale (cm)" }),
	F("gabarit", { key = "poids_min", type = "number", default = 0.2, min = 0.01, max = 3000, decimals = 2, label = "Poids minimal (kg)" }),
	F("gabarit", { key = "poids_max", type = "number", default = 1, min = 0.01, max = 3000, decimals = 2, label = "Poids maximal (kg)" }),
	F("gabarit", { key = "force", type = "number", default = 0.5, min = 0.05, max = 1.5, decimals = 2, label = "Force au combat",
		help = "Ce qu'il tire : la tension monte d'autant. 1 : le lépisosté, les requins. Au-delà, un moulinet amélioré devient nécessaire." }),
	F("gabarit", { key = "endurance", type = "number", default = 5, min = 1, max = 60, decimals = 1, label = "Endurance (s de traction)",
		help = "Sa réserve : plus elle est grande, plus le combat dure." }),

	F("modele", { key = "modele", type = "text", default = "", maxlen = 160, label = "Modèle", picker = "modele",
		help = "Chemin du .mdl. « Choisir le modèle » liste les modèles de poissons installés." }),
	F("modele", { key = "longueur", type = "number", default = 16, min = 1, max = 2000, decimals = 1, label = "Longueur du modèle (unités)",
		help = "Sa longueur à l'échelle 1 : le jeu le grandit ou le rétrécit à la taille tirée." }),
	F("modele", { key = "roulis", type = "number", default = 0, min = -180, max = 180, label = "Rotation sur sa longueur (°)",
		help = "Pour le mettre d'aplomb s'il est modélisé couché : -90 pour les poissons d'eau douce de départ." }),
	F("modele", { key = "skin", type = "number", default = 0, min = 0, max = 31, label = "Skin" }),

	F("vente", { key = "prix", type = "number", default = 100, min = 0, max = 100000, label = "Prix d'un poisson moyen ($)" }),
	F("vente", { key = "carnet", type = "bool", default = true, label = "Entre au carnet de pêche",
		help = "Pris une première fois, il s'inscrit au carnet (collection par personnage), avec ses records de taille et de poids." }),
	F("vente", { key = "gold", type = "number", default = 0, min = 0, max = 1, decimals = 3, label = "Gold de la première prise",
		help = "Versé une fois, quand il entre au carnet. 0 : rien." }),
}

P.ChampParCle = {}
for _, f in ipairs(P.ChampsPoisson) do P.ChampParCle[f.key] = f end

 
 
 

P.TypesPoisson = {
	{ id = "douce", nom = "Eau douce", valeurs = {
		rarete = 1, eau_lac = 20, eau_riviere = 20, eau_libre = 10, taille_min = 20, taille_max = 45,
		poids_min = 0.2, poids_max = 2, force = 0.45, endurance = 4, longueur = 16, roulis = 0, prix = 120 } },
	{ id = "mer", nom = "Mer", valeurs = {
		rarete = 1, eau_mer = 30, eau_large = 15, taille_min = 25, taille_max = 60,
		poids_min = 0.3, poids_max = 3, force = 0.5, endurance = 5, longueur = 24, roulis = 0, prix = 150 } },
	{ id = "large", nom = "Grand poisson du large", valeurs = {
		rarete = 4, eau_large = 4, bateau_seul = true, taille_min = 150, taille_max = 300,
		poids_min = 40, poids_max = 200, force = 0.95, endurance = 13, longueur = 100, roulis = 0, prix = 1500, gold = 0.03 } },
}

P.TypeParId = {}
for _, t in ipairs(P.TypesPoisson) do P.TypeParId[t.id] = t end

 
function P.FicheNeuve(typeId, nom)
	local f = {}
	for _, ch in ipairs(P.ChampsPoisson) do f[ch.key] = ch.default end
	local t = P.TypeParId[typeId] or P.TypesPoisson[1]
	for k, v in pairs(t.valeurs) do f[k] = v end
	f.type = t.id
	if nom then f.nom = nom end
	return f
end

 
function P.ValeurChamp(key, v)
	local ch = P.ChampParCle[key]
	if not ch then return nil, "champ inconnu" end

	if ch.type == "bool" then
		if not isbool(v) then return nil, "oui ou non attendu" end
		return v
	elseif ch.type == "number" then
		v = tonumber(v)
		if not v or v ~= v then return nil, "nombre attendu" end
		local d = 10 ^ (ch.decimals or 0)
		return math.Clamp(math.Round(v * d) / d, ch.min, ch.max)
	elseif ch.type == "text" then
		if not isstring(v) then return nil, "texte attendu" end
		v = string.Trim(v):gsub("[%c]", "")
		if not utf8.len(v) then return nil, "texte illisible" end
		return v:sub(1, ch.maxlen or 160)
	elseif ch.type == "choice" then
		local choices = isfunction(ch.choices) and ch.choices() or ch.choices
		for _, c in ipairs(choices or {}) do
			if c.value == v then return v end
		end
		return nil, "choix inconnu"
	end
	return nil, "type inconnu"
end

 
 
 

local function ordonne(a, b) if a > b then return b, a end return a, b end

function P.Compiler(id, f)
	local tmin, tmax = ordonne(f.taille_min or 20, f.taille_max or 20)
	local pmin, pmax = ordonne(f.poids_min or 0.2, f.poids_max or 0.2)
	local appats = {}
	for _, a in ipairs(P.Appats) do appats[a.id] = tonumber(f["appat_" .. a.id]) or 1 end

	return {
		id = id, fiche = f,
		nom = (f.nom or "") ~= "" and f.nom or id, actif = f.actif ~= false, type = f.type,
		rarete = math.Clamp(math.floor(tonumber(f.rarete) or 1), 1, 5), description = f.description or "",
		eau = { lac = f.eau_lac or 0, riviere = f.eau_riviere or 0, mer = f.eau_mer or 0,
			large = f.eau_large or 0, libre = f.eau_libre or 0 },
		nuit = f.nuit or 1, bateau = f.bateau or 1, bateauSeul = f.bateau_seul == true, appats = appats,
		taille = { tmin, tmax }, poids = { pmin, pmax },
		force = f.force or 0.5, endurance = f.endurance or 5,
		modele = f.modele or "", longueur = math.max(1, f.longueur or 16), roulis = f.roulis or 0,
		skin = math.floor(f.skin or 0),
		prix = math.max(0, math.floor(f.prix or 0)), collection = f.carnet ~= false, gold = f.gold or 0,
	}
end








function P.AppliquerFiches(cat)
	table.Empty(P.Especes)
	table.Empty(P.EspeceById)
	for _, id in ipairs(cat.ordre or {}) do
		local f = cat.fiches and cat.fiches[id]
		if f then
			local e = P.Compiler(id, f)
			e.index = #P.Especes + 1
			P.Especes[e.index] = e
			P.EspeceById[id] = e
		end
	end
	P.CatalogueApplique = true
	hook.Run("MRP_Peche.Catalogue")
end

 
 
 




















local S03 = "models/modernlyrp/metiers/peche/"
local TSBB = "models/tsbb/fishes/"
local V2 = "models/modernlyrp/metiers/peche/v2/"

local function fiche(typeId, t)
	local f = P.FicheNeuve(typeId)
	for k, v in pairs(t) do f[k] = v end
	return f
end

P.CatalogueDefaut = {
	ordre = { "crapet", "achigan", "barbue", "truite", "maskinonge", "mene", "barbotte", "carpe",
		"carpe_koi", "brochet", "poisson_rouge", "anguille", "lamproie", "saumon", "tete_serpent", "lepisoste",
		"sardine", "maquereau", "mulet", "bar", "sebaste", "vivaneau", "labre", "barracuda", "poisson_guitare",
		"requin_leopard", "merou", "requin_nourrice", "morue", "goberge", "exocet", "remora", "thon", "fletan",
		"pecheur_abysses", "poisson_lune", "requin_mako", "requin_tigre", "requin_marteau", "requin_renard",
		"marlin", "requin_blanc", "regalec", "coelacanthe" },
	fiches = {
		crapet = fiche("douce", { nom = "Crapet arlequin", rarete = 1, prix = 90, gold = 0,
			eau_lac = 40, eau_riviere = 30, eau_mer = 0, eau_large = 0, eau_libre = 50,
			nuit = 0.7, bateau = 0.6, bateau_seul = false, appat_mais = 1, appat_vers = 0.6, appat_cuillere = 0.5, appat_traine = 0.3,
			taille_min = 14, taille_max = 24, poids_min = 0.1, poids_max = 0.4, force = 0.3, endurance = 3,
			modele = V2 .. "crapet.mdl", longueur = 21.4, roulis = 0, skin = 0 }),
		achigan = fiche("douce", { nom = "Achigan à grande bouche", rarete = 1, prix = 140, gold = 0,
			eau_lac = 30, eau_riviere = 14, eau_mer = 0, eau_large = 0, eau_libre = 30,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 1, appat_vers = 1.3, appat_cuillere = 1, appat_traine = 0.6,
			taille_min = 25, taille_max = 55, poids_min = 0.5, poids_max = 3.5, force = 0.5, endurance = 5,
			modele = TSBB .. "bass.mdl", longueur = 40.0, roulis = 0, skin = 0 }),
		barbue = fiche("douce", { nom = "Barbue de rivière", rarete = 2, prix = 230, gold = 0,
			eau_lac = 8, eau_riviere = 16, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 3, bateau = 1, bateau_seul = false, appat_mais = 1, appat_vers = 2.5, appat_cuillere = 1, appat_traine = 1,
			taille_min = 35, taille_max = 80, poids_min = 1, poids_max = 7, force = 0.6, endurance = 6,
			modele = V2 .. "barbue.mdl", longueur = 63.0, roulis = 0, skin = 0 }),
		truite = fiche("douce", { nom = "Truite arc-en-ciel", rarete = 2, prix = 260, gold = 0,
			eau_lac = 4, eau_riviere = 18, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 0.5, bateau = 0.8, bateau_seul = false, appat_mais = 1, appat_vers = 1, appat_cuillere = 2.2, appat_traine = 1,
			taille_min = 30, taille_max = 65, poids_min = 0.6, poids_max = 4, force = 0.7, endurance = 6,
			modele = TSBB .. "trout.mdl", longueur = 39.4, roulis = 0, skin = 0 }),
		maskinonge = fiche("douce", { nom = "Maskinongé", rarete = 3, prix = 700, gold = 0.01,
			eau_lac = 3, eau_riviere = 1.5, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 1, bateau = 2.5, bateau_seul = false, appat_mais = 1, appat_vers = 1, appat_cuillere = 2.5, appat_traine = 1.6,
			taille_min = 70, taille_max = 130, poids_min = 4, poids_max = 18, force = 0.85, endurance = 9,
			modele = V2 .. "maskinonge.mdl", longueur = 58.4, roulis = 0, skin = 0 }),
		mene = fiche("douce", { nom = "Méné", rarete = 1, prix = 40, gold = 0,
			eau_lac = 14, eau_riviere = 18, eau_mer = 0, eau_large = 0, eau_libre = 20,
			nuit = 0.7, bateau = 1, bateau_seul = false, appat_mais = 1.2, appat_vers = 1.3, appat_cuillere = 0.4, appat_traine = 0.1,
			taille_min = 6, taille_max = 14, poids_min = 0.01, poids_max = 0.05, force = 0.2, endurance = 2,
			modele = TSBB .. "minnow.mdl", longueur = 16.1, roulis = 0, skin = 0,
			description = "Petit, mais il ne se fait jamais prier." }),
		barbotte = fiche("douce", { nom = "Barbotte brune", rarete = 1, prix = 110, gold = 0,
			eau_lac = 10, eau_riviere = 6, eau_mer = 0, eau_large = 0, eau_libre = 8,
			nuit = 2.2, bateau = 0.8, bateau_seul = false, appat_mais = 1.2, appat_vers = 2, appat_cuillere = 0.4, appat_traine = 0.3,
			taille_min = 20, taille_max = 40, poids_min = 0.2, poids_max = 1.5, force = 0.45, endurance = 4,
			modele = TSBB .. "catfish.mdl", longueur = 63, roulis = 0, skin = 0,
			description = "Elle sort à la nuit tombée et mord à tout ce qui sent fort." }),
		carpe = fiche("douce", { nom = "Carpe commune", rarete = 2, prix = 220, gold = 0,
			eau_lac = 7, eau_riviere = 4, eau_mer = 0, eau_large = 0, eau_libre = 4,
			nuit = 1.2, bateau = 1, bateau_seul = false, appat_mais = 2.4, appat_vers = 1, appat_cuillere = 0.2, appat_traine = 0.2,
			taille_min = 40, taille_max = 90, poids_min = 1.5, poids_max = 14, force = 0.75, endurance = 9,
			modele = TSBB .. "carp.mdl", longueur = 40.1, roulis = 0, skin = 0,
			description = "Le maïs, toujours le maïs." }),
		carpe_koi = fiche("douce", { nom = "Carpe koï", rarete = 4, prix = 1100, gold = 0.03,
			eau_lac = 0.4, eau_riviere = 0, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 2.5, appat_vers = 1, appat_cuillere = 0.2, appat_traine = 0.2,
			taille_min = 35, taille_max = 75, poids_min = 1, poids_max = 8, force = 0.7, endurance = 8,
			modele = TSBB .. "carp.mdl", longueur = 40.1, roulis = 0, skin = 1,
			description = "Quelqu'un a vidé son bassin dans le lac." }),
		brochet = fiche("douce", { nom = "Grand brochet", rarete = 2, prix = 290, gold = 0,
			eau_lac = 5, eau_riviere = 3, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 0.8, appat_cuillere = 2.4, appat_traine = 1.8,
			taille_min = 45, taille_max = 110, poids_min = 1, poids_max = 10, force = 0.75, endurance = 7,
			modele = TSBB .. "pike.mdl", longueur = 58.4, roulis = 0, skin = 0,
			description = "Il attend dans les herbes et frappe d'un coup." }),
		poisson_rouge = fiche("douce", { nom = "Poisson rouge", rarete = 2, prix = 150, gold = 0,
			eau_lac = 1.5, eau_riviere = 0, eau_mer = 0, eau_large = 0, eau_libre = 1.5,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 1.6, appat_vers = 1, appat_cuillere = 0.2, appat_traine = 0,
			taille_min = 8, taille_max = 20, poids_min = 0.03, poids_max = 0.3, force = 0.2, endurance = 2,
			modele = TSBB .. "goldfish.mdl", longueur = 4.4, roulis = 0, skin = 0,
			description = "Il a bien grandi depuis qu'il a quitté son bocal." }),
		anguille = fiche("douce", { nom = "Anguille d'Amérique", rarete = 2, prix = 240, gold = 0,
			eau_lac = 2, eau_riviere = 6, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 3, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 2.5, appat_cuillere = 0.3, appat_traine = 0.3,
			taille_min = 40, taille_max = 120, poids_min = 0.3, poids_max = 3, force = 0.6, endurance = 7,
			modele = TSBB .. "eel.mdl", longueur = 84, roulis = 0, skin = 0,
			description = "Elle se tortille jusque dans la glacière." }),
		lamproie = fiche("douce", { nom = "Lamproie marine", rarete = 2, prix = 160, gold = 0,
			eau_lac = 1, eau_riviere = 3, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 2.5, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 1.6, appat_cuillere = 0.5, appat_traine = 0.5,
			taille_min = 30, taille_max = 80, poids_min = 0.2, poids_max = 2, force = 0.5, endurance = 5,
			modele = TSBB .. "lamprey.mdl", longueur = 50.3, roulis = 0, skin = 0,
			description = "Pas de mâchoire : une ventouse pleine de dents." }),
		saumon = fiche("douce", { nom = "Saumon rouge", rarete = 3, prix = 650, gold = 0.01,
			eau_lac = 0.3, eau_riviere = 1.3, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 0.6, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 0.8, appat_cuillere = 2.4, appat_traine = 1.4,
			taille_min = 50, taille_max = 85, poids_min = 2, poids_max = 7, force = 0.85, endurance = 9,
			modele = TSBB .. "sockeye_salmon2.mdl", longueur = 49.4, roulis = 0, skin = 0,
			description = "Il remonte la rivière en robe de noces." }),
		tete_serpent = fiche("douce", { nom = "Tête-de-serpent", rarete = 3, prix = 600, gold = 0.01,
			eau_lac = 1, eau_riviere = 0.5, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 1.2, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 1, appat_cuillere = 2, appat_traine = 1.2,
			taille_min = 50, taille_max = 90, poids_min = 2, poids_max = 7, force = 0.85, endurance = 8,
			modele = TSBB .. "snakehead.mdl", longueur = 80.1, roulis = 0, skin = 0,
			description = "Une espèce invasive : la sortir de l'eau rend service au lac." }),
		lepisoste = fiche("douce", { nom = "Lépisosté alligator", rarete = 4, prix = 1500, gold = 0.05,
			eau_lac = 0.6, eau_riviere = 0.8, eau_mer = 0, eau_large = 0, eau_libre = 0,
			nuit = 1.3, bateau = 3, bateau_seul = false, appat_mais = 0.3, appat_vers = 1.5, appat_cuillere = 1, appat_traine = 1.6,
			taille_min = 120, taille_max = 250, poids_min = 20, poids_max = 110, force = 1, endurance = 13,
			modele = TSBB .. "alligator_gar.mdl", longueur = 99.3, roulis = 0, skin = 0,
			description = "Un museau d'alligator et des écailles comme une armure." }),
		sardine = fiche("mer", { nom = "Sardine", rarete = 1, prix = 45, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 24, eau_large = 8, eau_libre = 0,
			nuit = 0.8, bateau = 1, bateau_seul = false, appat_mais = 0.6, appat_vers = 1, appat_cuillere = 1.4, appat_traine = 0.3,
			taille_min = 12, taille_max = 22, poids_min = 0.03, poids_max = 0.12, force = 0.2, endurance = 2,
			modele = TSBB .. "sardine.mdl", longueur = 8.6, roulis = 0, skin = 0,
			description = "Elles passent par milliers, et on en prend une." }),
		maquereau = fiche("mer", { nom = "Maquereau bleu", rarete = 1, prix = 100, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 30, eau_large = 18, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.5, appat_vers = 1, appat_cuillere = 1.5, appat_traine = 1,
			taille_min = 25, taille_max = 45, poids_min = 0.3, poids_max = 1.2, force = 0.35, endurance = 3,
			modele = TSBB .. "mackerel.mdl", longueur = 47.7, roulis = 0, skin = 0,
			description = "Il passe en bancs le long de la côte." }),
		mulet = fiche("mer", { nom = "Mulet cabot", rarete = 1, prix = 110, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 20, eau_large = 0, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 1.6, appat_vers = 1.2, appat_cuillere = 0.4, appat_traine = 0.2,
			taille_min = 30, taille_max = 60, poids_min = 0.5, poids_max = 3, force = 0.5, endurance = 5,
			modele = TSBB .. "mullet.mdl", longueur = 29.7, roulis = 0, skin = 0,
			description = "Il fouille la vase des ports." }),
		bar = fiche("mer", { nom = "Bar argenté", rarete = 2, prix = 320, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 12, eau_large = 4, eau_libre = 0,
			nuit = 1.5, bateau = 1, bateau_seul = false, appat_mais = 1, appat_vers = 1.5, appat_cuillere = 1.5, appat_traine = 1,
			taille_min = 45, taille_max = 100, poids_min = 1.5, poids_max = 14, force = 0.65, endurance = 7,
			modele = TSBB .. "barramundi.mdl", longueur = 75, roulis = 0, skin = 0,
			description = "Le poisson des jetées, qui chasse au crépuscule." }),
		sebaste = fiche("mer", { nom = "Sébaste rouge", rarete = 2, prix = 230, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 12, eau_large = 7, eau_libre = 0,
			nuit = 1.2, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 1.5, appat_cuillere = 1.1, appat_traine = 1,
			taille_min = 30, taille_max = 60, poids_min = 0.5, poids_max = 4, force = 0.55, endurance = 6,
			modele = TSBB .. "rockfish.mdl", longueur = 60, roulis = 0, skin = 0,
			description = "Il vit dans les rochers, sous la jetée." }),
		vivaneau = fiche("mer", { nom = "Vivaneau rouge", rarete = 2, prix = 300, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 8, eau_large = 6, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 1.3, appat_cuillere = 1.3, appat_traine = 1.1,
			taille_min = 35, taille_max = 80, poids_min = 1, poids_max = 10, force = 0.65, endurance = 7,
			modele = TSBB .. "snapper.mdl", longueur = 48.6, roulis = 0, skin = 0,
			description = "Rouge vif, et très recherché des restaurants." }),
		labre = fiche("mer", { nom = "Labre à tête de mouton", rarete = 2, prix = 280, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 7, eau_large = 0, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 2, appat_cuillere = 0.6, appat_traine = 0.3,
			taille_min = 30, taille_max = 80, poids_min = 1, poids_max = 7, force = 0.6, endurance = 7,
			modele = TSBB .. "sheephead.mdl", longueur = 48.8, roulis = 0, skin = 0,
			description = "Des dents de chien, pour croquer les oursins." }),
		barracuda = fiche("mer", { nom = "Barracuda", rarete = 3, prix = 750, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 1.6, eau_large = 2.5, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.1, appat_vers = 0.6, appat_cuillere = 2.5, appat_traine = 2,
			taille_min = 60, taille_max = 150, poids_min = 3, poids_max = 20, force = 0.85, endurance = 9,
			modele = TSBB .. "barracuda.mdl", longueur = 95, roulis = 0, skin = 0,
			description = "Il frappe le leurre comme une flèche." }),
		poisson_guitare = fiche("mer", { nom = "Poisson-guitare", rarete = 3, prix = 650, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 1.5, eau_large = 0.5, eau_libre = 0,
			nuit = 1.3, bateau = 1, bateau_seul = false, appat_mais = 0.3, appat_vers = 1.6, appat_cuillere = 0.5, appat_traine = 0.5,
			taille_min = 80, taille_max = 150, poids_min = 5, poids_max = 20, force = 0.75, endurance = 9,
			modele = TSBB .. "guitarfish.mdl", longueur = 119.5, roulis = 0, skin = 0,
			description = "Mi-requin, mi-raie, il dort sur le sable." }),
		requin_leopard = fiche("mer", { nom = "Requin-léopard", rarete = 3, prix = 800, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 1.3, eau_large = 0.4, eau_libre = 0,
			nuit = 1.5, bateau = 1, bateau_seul = false, appat_mais = 0.2, appat_vers = 1.5, appat_cuillere = 0.6, appat_traine = 0.8,
			taille_min = 90, taille_max = 160, poids_min = 8, poids_max = 18, force = 0.85, endurance = 10,
			modele = TSBB .. "leopard_shark.mdl", longueur = 80, roulis = 0, skin = 0,
			description = "Inoffensif, il patrouille en bande près du bord." }),
		merou = fiche("mer", { nom = "Mérou géant", rarete = 3, prix = 900, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 1, eau_large = 1.6, eau_libre = 0,
			nuit = 1, bateau = 2, bateau_seul = false, appat_mais = 0.2, appat_vers = 1.6, appat_cuillere = 0.8, appat_traine = 1.2,
			taille_min = 60, taille_max = 180, poids_min = 5, poids_max = 150, force = 0.95, endurance = 12,
			modele = TSBB .. "grouper.mdl", longueur = 78.8, roulis = 0, skin = 0,
			description = "Il file se cacher dans son trou : tirez avant qu'il y entre." }),
		requin_nourrice = fiche("mer", { nom = "Requin-nourrice", rarete = 4, prix = 1300, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0.6, eau_large = 0.5, eau_libre = 0,
			nuit = 2, bateau = 1, bateau_seul = false, appat_mais = 0.2, appat_vers = 1.6, appat_cuillere = 0.5, appat_traine = 0.8,
			taille_min = 150, taille_max = 280, poids_min = 40, poids_max = 110, force = 0.95, endurance = 12,
			modele = TSBB .. "nurse_shark.mdl", longueur = 129.4, roulis = 0, skin = 0,
			description = "Il dort au fond le jour, et chasse la nuit." }),
		morue = fiche("mer", { nom = "Morue franche", rarete = 1, prix = 180, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 3, eau_large = 22, eau_libre = 0,
			nuit = 1.1, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 1.5, appat_cuillere = 1.2, appat_traine = 1,
			taille_min = 40, taille_max = 100, poids_min = 1, poids_max = 12, force = 0.6, endurance = 6,
			modele = TSBB .. "cod.mdl", longueur = 63.7, roulis = 0, skin = 0,
			description = "Le poisson des chalutiers, au large." }),
		goberge = fiche("mer", { nom = "Goberge", rarete = 1, prix = 150, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 5, eau_large = 22, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 1, appat_cuillere = 1.5, appat_traine = 1.2,
			taille_min = 35, taille_max = 90, poids_min = 0.5, poids_max = 8, force = 0.55, endurance = 6,
			modele = TSBB .. "pollock.mdl", longueur = 63.3, roulis = 0, skin = 0,
			description = "Elle chasse en bancs entre deux eaux." }),
		exocet = fiche("mer", { nom = "Exocet", rarete = 2, prix = 170, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0.5, eau_large = 7, eau_libre = 0,
			nuit = 1.4, bateau = 1, bateau_seul = false, appat_mais = 0.4, appat_vers = 0.8, appat_cuillere = 1.3, appat_traine = 0.6,
			taille_min = 18, taille_max = 35, poids_min = 0.1, poids_max = 0.6, force = 0.35, endurance = 3,
			modele = TSBB .. "flying_fish.mdl", longueur = 20.9, roulis = 0, skin = 0,
			description = "Il plane au-dessus des vagues pour échapper aux thons." }),
		remora = fiche("mer", { nom = "Rémora", rarete = 2, prix = 140, gold = 0,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 5, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.5, appat_vers = 1.2, appat_cuillere = 1, appat_traine = 1,
			taille_min = 30, taille_max = 70, poids_min = 0.3, poids_max = 2, force = 0.4, endurance = 4,
			modele = TSBB .. "remora.mdl", longueur = 18.6, roulis = 0, skin = 0,
			description = "Il voyage collé aux requins : un requin n'est jamais loin." }),
		thon = fiche("large", { nom = "Thon rouge", rarete = 3, prix = 900, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 4, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = false, appat_mais = 0.2, appat_vers = 1, appat_cuillere = 1, appat_traine = 2.5,
			taille_min = 100, taille_max = 250, poids_min = 30, poids_max = 250, force = 0.9, endurance = 11,
			modele = TSBB .. "tuna.mdl", longueur = 53.2, roulis = 0, skin = 0,
			description = "Une torpille : il faut un bon moulinet pour le tenir." }),
		fletan = fiche("large", { nom = "Flétan de l'Atlantique", rarete = 3, prix = 1000, gold = 0.01,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 1.8, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = true, appat_mais = 0.2, appat_vers = 1.5, appat_cuillere = 0.8, appat_traine = 1.2,
			taille_min = 80, taille_max = 200, poids_min = 10, poids_max = 150, force = 0.9, endurance = 11,
			modele = TSBB .. "halibut.mdl", longueur = 84.7, roulis = -90, skin = 0,
			description = "Un poisson plat grand comme une porte." }),
		pecheur_abysses = fiche("large", { nom = "Pêcheur des abysses", rarete = 4, prix = 1200, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.25, eau_libre = 0,
			nuit = 5, bateau = 1, bateau_seul = false, appat_mais = 0.2, appat_vers = 1.5, appat_cuillere = 1.5, appat_traine = 1,
			taille_min = 10, taille_max = 20, poids_min = 0.05, poids_max = 0.4, force = 0.3, endurance = 3,
			modele = TSBB .. "anglerfish.mdl", longueur = 10.6, roulis = 0, skin = 0,
			description = "Il pêche lui aussi, avec sa lanterne. Il ne remonte que la nuit." }),
		poisson_lune = fiche("large", { nom = "Poisson-lune", rarete = 4, prix = 1600, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.6, eau_libre = 0,
			nuit = 0.6, bateau = 1, bateau_seul = true, appat_mais = 0.3, appat_vers = 1, appat_cuillere = 0.8, appat_traine = 1,
			taille_min = 150, taille_max = 300, poids_min = 250, poids_max = 1000, force = 0.7, endurance = 14,
			modele = TSBB .. "sunfish.mdl", longueur = 119.6, roulis = 0, skin = 0,
			description = "Une tonne de poisson qui se chauffe au soleil." }),
		requin_mako = fiche("large", { nom = "Requin mako", rarete = 4, prix = 1700, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.8, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 0.8, appat_cuillere = 1, appat_traine = 2,
			taille_min = 180, taille_max = 320, poids_min = 60, poids_max = 400, force = 1, endurance = 14,
			modele = TSBB .. "mako_shark.mdl", longueur = 86.1, roulis = 0, skin = 0,
			description = "Le plus rapide des requins : il saute hors de l'eau." }),
		requin_tigre = fiche("large", { nom = "Requin-tigre", rarete = 4, prix = 1800, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.6, eau_libre = 0,
			nuit = 1.6, bateau = 1, bateau_seul = true, appat_mais = 0.2, appat_vers = 1.5, appat_cuillere = 0.6, appat_traine = 1.5,
			taille_min = 250, taille_max = 450, poids_min = 150, poids_max = 600, force = 1, endurance = 15,
			modele = TSBB .. "tiger_shark.mdl", longueur = 133, roulis = 0, skin = 0,
			description = "Il mange tout, même ce qui tombe des bateaux." }),
		requin_marteau = fiche("large", { nom = "Requin-marteau", rarete = 4, prix = 1800, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.55, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 1.2, appat_cuillere = 0.8, appat_traine = 1.8,
			taille_min = 250, taille_max = 450, poids_min = 100, poids_max = 450, force = 1, endurance = 15,
			modele = TSBB .. "hammerhead_shark.mdl", longueur = 140.1, roulis = 0, skin = 0,
			description = "Sa tête en marteau lui sert à fouiller le sable." }),
		requin_renard = fiche("large", { nom = "Requin-renard", rarete = 4, prix = 1700, gold = 0.03,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.55, eau_libre = 0,
			nuit = 1.3, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 0.8, appat_cuillere = 1.2, appat_traine = 1.8,
			taille_min = 250, taille_max = 500, poids_min = 100, poids_max = 350, force = 1, endurance = 14,
			modele = TSBB .. "thresher_shark.mdl", longueur = 187.3, roulis = 0, skin = 0,
			description = "Sa queue est aussi longue que lui : il assomme ses proies avec." }),
		marlin = fiche("large", { nom = "Marlin bleu", rarete = 4, prix = 2200, gold = 0.05,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.4, eau_libre = 0,
			nuit = 1, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 0.4, appat_cuillere = 1, appat_traine = 3,
			taille_min = 250, taille_max = 400, poids_min = 100, poids_max = 550, force = 1, endurance = 16,
			modele = TSBB .. "blue_marlin.mdl", longueur = 180, roulis = 0, skin = 0,
			description = "Le trophée de la pêche au gros. Il se bat des heures." }),
		requin_blanc = fiche("large", { nom = "Grand requin blanc", rarete = 5, prix = 4000, gold = 0.1,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.35, eau_libre = 0,
			nuit = 1.5, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 1, appat_cuillere = 1, appat_traine = 2,
			taille_min = 350, taille_max = 550, poids_min = 600, poids_max = 1500, force = 1, endurance = 16,
			modele = TSBB .. "great_white_shark.mdl", longueur = 167.8, roulis = 0, skin = 0,
			description = "La légende du large. Peu de pêcheurs l'ont seulement vu." }),
		regalec = fiche("large", { nom = "Régalec", rarete = 5, prix = 3500, gold = 0.1,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.2, eau_libre = 0,
			nuit = 3, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 1, appat_cuillere = 1.5, appat_traine = 1.5,
			taille_min = 300, taille_max = 800, poids_min = 50, poids_max = 270, force = 0.8, endurance = 15,
			modele = TSBB .. "oarfish.mdl", longueur = 155.3, roulis = 0, skin = 0,
			description = "Le serpent de mer des vieilles légendes. Personne ne vous croira." }),
		coelacanthe = fiche("large", { nom = "Cœlacanthe", rarete = 5, prix = 3800, gold = 0.1,
			eau_lac = 0, eau_riviere = 0, eau_mer = 0, eau_large = 0.15, eau_libre = 0,
			nuit = 3, bateau = 1, bateau_seul = true, appat_mais = 0.1, appat_vers = 1.5, appat_cuillere = 0.6, appat_traine = 0.8,
			taille_min = 150, taille_max = 200, poids_min = 60, poids_max = 90, force = 0.85, endurance = 13,
			modele = TSBB .. "coelacanth.mdl", longueur = 88.2, roulis = 0, skin = 0,
			description = "On le croyait disparu depuis 66 millions d'années." }),
	},
}

 
 
 
if not P.CatalogueApplique then P.AppliquerFiches(P.CatalogueDefaut) end

 
 
 

local function num(key, def)
	return P.Num and P.Num(key) or def
end

 
function P.BonusRichesse(richesse, rarete)
	local pct = richesse == 3 and num("richesse_exception", 75) or (richesse == 2 and num("richesse_bon", 25) or 0)
	return 1 + (pct / 100) * ((rarete or 1) - 1)
end

 
 
 
 
function P.Poids(eau, nuit, bateau, appat, loin, richesse)
	local out, total = {}, 0
	local a = P.Appats[appat] or P.Appats[1]
	local bonusLoin = 1 + (num("loin_bonus", 60) / 100) * (loin or 0)

	for _, e in ipairs(P.Especes) do
		local w = e.actif and (e.eau[eau] or 0) or 0

		if e.bateauSeul and not bateau then w = 0 end
		if bateau then w = w * e.bateau end
		if nuit then w = w * e.nuit end

		w = w * (e.appats[a.id] or 1) * P.BonusRichesse(richesse, e.rarete)
		if e.rarete >= 3 then w = w * bonusLoin end

		if w > 0 then
			out[e.id] = w
			total = total + w
		end
	end

	return out, total
end

function P.Tirer(eau, nuit, bateau, appat, loin, richesse)
	local poids, total = P.Poids(eau, nuit, bateau, appat, loin, richesse)
	if total <= 0 then return nil end

	local r = math.Rand(0, total)
	local dernier
	for _, e in ipairs(P.Especes) do
		local w = poids[e.id]
		if w then
			dernier = e
			if r <= w then return e end
			r = r - w
		end
	end

	return dernier
end

 
 
 

 
function P.ModeleEspece(e, tailleCm)
	local m = e and e.modele
	tailleCm = tailleCm or (e and (e.taille[1] + e.taille[2]) / 2) or 30
	if isstring(m) and m ~= "" and util.IsValidModel(m) then
		return m, math.Clamp((tailleCm / 2.54) / (e.longueur or 16), 0.1, 12), true
	end
	return P.Model("poisson"), math.Clamp(tailleCm / 40, 0.4, 4), false
end

