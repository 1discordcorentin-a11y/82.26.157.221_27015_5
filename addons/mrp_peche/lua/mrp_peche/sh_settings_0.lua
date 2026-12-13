-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_settings.lua







local P = MRP_Peche
local ID = "mrp_peche"

P.SettingsID = ID

MRP.Settings.Addon(ID, "Pêche", "Coins de pêche, poissons, duel et criée", "tool")
MRP.RegisterPrivilege(P.Privilege, "superadmin", "Gérer la pêche (poser les coins de pêche et la criée)")

 
 
local R = MRP.Settings.Reader(ID)

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

MRP.Settings.PoseButton(ID,
	"Les coins de pêche (zones, avec leur eau : lac, rivière, mer ou large, et leur richesse) et le poissonnier de la criée se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({ key = "act_catalogue", type = "action",
	label = "Catalogue des poissons",
	help = "Chaque poisson et tout ce qui le règle : où il mord, sa rareté, sa taille, sa force, son modèle, son prix. Ajouter, dupliquer, couper ou retirer un poisson.",
	button = "Ouvrir", icon = "layers", variant = "primary",
	onClick = CLIENT and function() if P.OuvrirCatalogue then P.OuvrirCatalogue() end end or nil })

 
 
 

MRP.Settings.Section(ID, "general", "Général")

reg({ key = "enabled", type = "bool", default = true,
	label = "Pêche active",
	help = "Coupé : la canne ne lance plus et la criée n'achète plus." })

reg({ key = "hors_coin", type = "bool", default = true,
	label = "Pêcher hors des coins posés",
	help = "Allumé : toute eau de la carte se pêche, en « eau libre » (poissons communs, touche plus lente). Éteint : seulement dans les coins posés." })

num("libre_attente", 150, 100, 400, "Eau libre : attente (%)",
	"Hors d'un coin posé, l'attente de la touche est multipliée par ce pourcentage.")

num("bourriche_max", 12, 1, 40, "Poissons dans la glacière",
	"Au-delà, il faut passer à la criée avant de relancer.")

reg({ key = "bateaux", type = "classes", kind = "vehicle", default = "", maxlen = 200,
	label = "Bateaux en plus",
	help = "Les bateaux Glide sont reconnus d'office. Les autres véhicules qui comptent comme bateau se cochent dans la liste des véhicules du jeu (audit du 29/11, D3-27)." })

MRP.Settings.Section(ID, "poissons", "Poissons dans l'eau")

reg({ key = "poissons_visibles", type = "bool", default = true,
	label = "Poissons visibles dans les coins",
	help = "Chaque joueur voit quelques poissons nager dans l'eau des coins de pêche posés dans l'éditeur de pose ({touche:@mrp_pose}) (leur eau, leur rayon). Décor seulement : la pêche n'en dépend pas." })

num("poissons_par_coin", 6, 0, 20, "Poissons par coin",
	"Pour un coin de 800 u de rayon ; un coin plus petit en a moins, un plus grand davantage (20 au plus).")

num("poissons_distance", 2500, 500, 8000, "Distance d'affichage (u)",
	"Au-delà, les poissons d'un coin ne sont pas créés chez le joueur.")

 
 
 

MRP.Settings.Section(ID, "lancer", "Lancer et touche")

num("portee_min", 250, 50, 1500, "Portée au plus bas de la jauge", "En unités, canne de départ.")
num("portee_max", 700, 100, 3000, "Portée au plus haut de la jauge", "En unités, canne de départ (l'amélioration la multiplie).")
num("jauge_periode", 1.6, 0.6, 4, "Aller-retour de la jauge (s)", "Plus court : plus dur de viser.", 1)
num("vol_duree", 0.9, 0.2, 3, "Vol du bouchon (s)", nil, 1)
num("attente_min", 10, 1, 120, "Attente de la touche, au moins (s)")
num("attente_max", 20, 2, 240, "Attente de la touche, au plus (s)")
num("fenetre_ferrer", 1.2, 0.3, 4, "Temps pour ferrer (s)", "Le bouchon plonge : il faut cliquer dans ce délai.", 1)
num("ligne_max", 1600, 300, 5000, "Ligne au plus (unités)", "Au-delà (on s'éloigne du bouchon), la ligne se rembobine.")
 
 
 
num("eau_niveau", 2, 1, 3, "Ligne coupée dans l'eau à partir de",
	"1 : les pieds dans l'eau ; 2 : à la taille, nage comprise ; 3 : sous l'eau. Sur un bateau, jamais. Le même seuil interdit de lancer.")
num("loin_bonus", 60, 0, 300, "Bonus des poissons rares au loin (%)",
	"Un lancer au bout de la portée multiplie la chance des espèces rares (rareté 3 et 4) d'autant.")

MRP.Settings.Section(ID, "molette", "Molette et approche",
	"À la molette, le pêcheur ramène sa ligne cran par cran : doucement, ça attire le poisson ; trop vite, ça l'effraie. Avant de mordre, le poisson vient voir l'hameçon (petite vue sous l'eau chez le pêcheur).")

num("molette_pas", 12, 3, 60, "Ligne ramenée par cran (u)", "Le bouchon glisse d'autant vers le pêcheur ; arrivé au bord, la ligne est rentrée.")
num("molette_calme", 4, 1, 15, "Crans par seconde sans effrayer", "Au-delà, sur une seconde, c'est trop vite.")
num("molette_attire", 0.5, 0, 5, "Touche avancée par cran (s)",
	"Chaque cran tourné calmement rapproche la touche d'autant, multiplié par l'appât (un leurre ramené attire plus que du maïs).", 1)
num("molette_peur", 6, 0, 60, "Recul de la touche si trop vite (s)", "Le poisson qui approchait s'enfuit, et la touche recule d'autant.")
num("approche_duree", 4, 1, 12, "Approche du poisson (s)",
	"Le poisson vient voir l'hameçon et le goûte pendant ce temps avant la vraie touche ; ferrer avant le fait fuir.", 1)

 
 
 

MRP.Settings.Section(ID, "duel", "Duel de tension",
	"Clic tenu : on remonte, la tension monte. Relâché : elle redescend, mais le poisson repart.")

num("tension_montee", 0.55, 0.1, 3, "Montée de la tension", "Par seconde de moulinet, multipliée par la force du poisson.", 2)
num("tension_baisse", 0.7, 0.1, 3, "Baisse de la tension", "Par seconde, clic relâché.", 2)
num("remontee", 0.35, 0.05, 2, "Vitesse de remontée", "Part de la ligne remontée par seconde (moulinet de départ).", 2)
num("fuite", 0.25, 0, 2, "Fuite du poisson", "Part de la ligne qu'il reprend par seconde, clic relâché.", 2)
num("decroche", 1.35, 1.05, 3, "Décroché au-delà de", "Le poisson se décroche quand la ligne dépasse ce multiple de la longueur de départ.", 2)

 
 
 

MRP.Settings.Section(ID, "criee", "Criée et prix",
	"Un petit poisson vaut moins que le prix moyen de sa fiche (catalogue), un grand plus (bornes ci-dessous). La nuit compte via le bonus de nuit.")

num("criee_rayon", 160, 60, 600, "Rayon de la criée", "Distance au poissonnier pour vendre (unités).")
num("taille_min_pct", 70, 10, 100, "Petit poisson (%)", "Prix du plus petit, en % du prix moyen.")
num("taille_max_pct", 150, 100, 400, "Gros poisson (%)", "Prix du plus gros, en % du prix moyen.")
num("xp_poisson", 2, 0, 50, "XP par poisson vendu")

 
 

MRP.Settings.Section(ID, "richesse", "Richesse des coins",
	"Chaque coin de pêche posé dans l'éditeur de pose ({touche:@mrp_pose}) a sa richesse. Dans un bon coin, les poissons rares mordent plus souvent : le bonus vaut par cran de rareté (peu commun 1 cran, légendaire 4).")

num("richesse_bon", 25, 0, 300, "Bon coin : bonus par cran de rareté (%)",
	"25 : un rare (2 crans) mord 1,5 fois plus, un légendaire 2 fois plus.")
num("richesse_exception", 75, 0, 600, "Coin d'exception : bonus par cran de rareté (%)",
	"75 : un rare mord 2,5 fois plus, un légendaire 4 fois plus.")

 
 
 

function P.Num(key) return R.Num(key) end

function P.Int(key) return R.Int(key) end

function P.Enabled() return MRP.Settings.Get(ID, "enabled") ~= false end
function P.HorsCoin() return MRP.Settings.Get(ID, "hors_coin") ~= false end

 
function P.BateauxEnPlus()
	local raw = MRP.Settings.Get(ID, "bateaux")
	local out = {}

	if isstring(raw) then
		for c in string.gmatch(raw, "[^,%s]+") do out[string.lower(c)] = true end
	end

	return out
end

 
 
function P.Jauge(tenu)
	local per = P.Num("jauge_periode")
	local x = (tenu % per) / per
	return x < 0.5 and x * 2 or (1 - x) * 2
end

