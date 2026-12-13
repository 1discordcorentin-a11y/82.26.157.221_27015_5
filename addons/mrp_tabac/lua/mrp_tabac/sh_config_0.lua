-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/sh_config.lua











local T = MRP_Tabac

T.Config = {
	 
	 
	 
	 
	Contenu = {
		"models/interactive_cigarette/", "models/interactive_vape/",
		"materials/interactive_cigarette/", "materials/interactive_vape/",
		"sound/interactive_cigarette/", "sound/interactive_vape/",
		"models/modernlyrp/tabac/", "materials/modernlyrp/tabac/",
	},
	Icones = {
		"materials/entities/weapon_interactive_cigarette.jpg",
		"materials/entities/iv_cartridge.png",
		"materials/entities/weapon_interactive_vape*.png",
		"materials/entities/weapon_mrp_paquet_*.png",
	},

	 
	DistanceEffets = 1800,

	 
	 
	DistanceBras = 500,

	Cigarette = {
		 
		 
		Combustion = 180,

		 
		Toux = 4,

		 
		 
		 
		RoulisBouche = -135,

		 
		MegotVie = 45,
		MegotMax = 32,
	},

	Paquet = {
		 
		Cigarettes = 10,
	},

	Vape = {
		 
		 
		Capacite = 2,
		Debit = 0.025,

		Toux = 4,
	},
}

 
 
T.Couleurs = {
	{ id = "bleu",   nom = "Bleu",   skin = 0, icone = "entities/weapon_interactive_vape.png" },
	{ id = "noir",   nom = "Noir",   skin = 1, icone = "entities/weapon_interactive_vape_black.png" },
	{ id = "argent", nom = "Argent", skin = 2, icone = "entities/weapon_interactive_vape_silver.png" },
	{ id = "blanc",  nom = "Blanc",  skin = 3, icone = "entities/weapon_interactive_vape_white.png" },
	{ id = "rouge",  nom = "Rouge",  skin = 4, icone = "entities/weapon_interactive_vape_red.png" },
	{ id = "vert",   nom = "Vert",   skin = 5, icone = "entities/weapon_interactive_vape_green.png" },
	{ id = "violet", nom = "Violet", skin = 6, icone = "entities/weapon_interactive_vape_purple.png" },
	{ id = "rose",   nom = "Rose",   skin = 7, icone = "entities/weapon_interactive_vape_pink.png" },
	{ id = "or",     nom = "Or",     skin = 8, icone = "entities/weapon_interactive_vape_gold.png" },
}

 
 
T.PaquetCouleurs = {
	{ id = "rouge", nom = "Rouge", skin = 0 },
	{ id = "or",    nom = "Or",    skin = 1 },
	{ id = "bleu",  nom = "Bleu",  skin = 2 },
}

 
T.PUFF, T.TOUX, T.CENDRE, T.RONDS = 0, 1, 2, 3

 
 
 

local ID = "mrp_tabac"
local C = T.Config
local NUM = {}

 
function T.Num(key)
	local d = NUM[key]
	local v = MRP and MRP.Settings and tonumber(MRP.Settings.Get(ID, key))
	if not v or v ~= v then return d.default end

	return math.Clamp(v, d.min, d.max)
end

 
function T.Bool(key)
	local v = MRP and MRP.Settings and MRP.Settings.Get(ID, key)
	if v == nil then return true end

	return v == true
end

local function num(key, default, min, max, label, help, decimals, suffix)
	NUM[key] = { default = default, min = min, max = max }

	if MRP and MRP.Settings and MRP.Settings.Register then
		MRP.Settings.Register(ID, { key = key, type = "number", default = default, min = min, max = max,
			decimals = decimals or 0, suffix = suffix, label = label, help = help })
	end
end

if MRP and MRP.Settings and MRP.Settings.Addon then
	MRP.Settings.Addon(ID, "Tabac", "Cigarette, paquet et vape : durées, contenance, fumée", "box")
	MRP.Settings.Section(ID, "effets", "Fumée")
	MRP.Settings.Register(ID, { key = "fumee", type = "bool", default = true,
		label = "Fumée visible",
		help = "Décoché : plus de panache de cigarette ni de nuage de vape chez les joueurs (les gestes restent). "
			.. "À couper si la fumée pèse sur les images par seconde." })
end

num("effets_distance", C.DistanceEffets, 300, 5000, "Fumée et objets dessinés jusqu'à",
	"Au-delà de cette distance, ni la cigarette allumée ni la fumée ne se dessinent.", 0, " u")
num("bras_distance", C.DistanceBras, 150, 5000, "Bras posés jusqu'à",
	"Jusqu'à cette distance, le bras d'un fumeur se plie pour porter la cigarette, le paquet ou la vape à la bouche. "
		.. "Au-delà, l'objet reste dans la main de l'animation : le calcul des bras pèse sur les images par seconde.", 0, " u")

if MRP and MRP.Settings and MRP.Settings.Section then MRP.Settings.Section(ID, "cigarette", "Cigarette et paquet") end

num("cig_combustion", C.Cigarette.Combustion, 30, 900, "Une cigarette allumée dure",
	"Chaque bouffée la raccourcit en plus.", 0, " s")
num("cig_toux", C.Cigarette.Toux, 1, 15, "Bouffée de cigarette : toux après", nil, 1, " s")
num("megot_vie", C.Cigarette.MegotVie, 5, 600, "Un mégot reste au sol", nil, 0, " s")
num("megot_max", C.Cigarette.MegotMax, 1, 128, "Mégots sur la carte, au plus",
	"Au-delà, le plus ancien disparaît.")
num("paquet_cigarettes", C.Paquet.Cigarettes, 1, 40, "Cigarettes dans un paquet neuf")

if MRP and MRP.Settings and MRP.Settings.Section then MRP.Settings.Section(ID, "vape", "Vape") end

num("vape_capacite", C.Vape.Capacite, 0.5, 10, "Contenance d'un pod", nil, 1, " ml")
num("vape_debit", C.Vape.Debit, 0.005, 0.2, "Consommation en tirant",
	"Par seconde tirée. 2 ml à 0,025 : environ 80 secondes d'aspiration.", 3, " ml/s")
num("vape_toux", C.Vape.Toux, 1, 15, "Bouffée de vape : toux après", nil, 1, " s")

