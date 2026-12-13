-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/zmlab2/sh_meth_config.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

/*
	///////////////////////////////////////////////////////////////////////////
	ModernlyRP — Types de méthamphétamine (cinq recettes, 10/10/2026)
	Dérivé de design/ECONOMIE.md, §11.6 (charte économique)
	///////////////////////////////////////////////////////////////////////////

	Cinq recettes : quatre ouvertes à tous, la cinquième (l'Aurum) réservée à
	l'Ultra. Chaque type est un contrat entre ces variables :

		price            prix par gramme à 100 % de qualité
		batch_size       grammes par fournée (une plaque de congélation = 250 g)
		difficulty       mini-jeux : fréquence (15 + 8 × d %), dureté, et sanction
		                 (pollution dès 1, feu dès 3, EXPLOSION dès 7)
		quality_penalty  ModernlyRP (mrp_methlab) : qualité perdue par mini-jeu raté
		quality_reward   ModernlyRP (mrp_methlab) : qualité gagnée par mini-jeu réussi
		recipe_*         méthylamine et aluminium par fournée (logistique)
		*_time           mélanges, ventilation, filtrage : la durée du cycle

	Le principe (Daykew, 10/10/2026) : la meth facile est rapide et petite, la
	difficile longue, grosse et risquée. Plus une meth est difficile, MOINS elle
	sort de grammes par minute — sinon la dernière serait la plus facile à
	rentabiliser — et c'est son prix au gramme qui paie le temps et le risque.

	Grille — un joueur, une chaîne, cycle complet en série (achats, chauffe,
	mélanges, filtre, plaques, congélation, cassage, mini-jeux, marche) :

	  Type          Diff.  Fournée  Cycle    g/min   $/g    Net/h (bon joueur)
	  Sel de rue      2    1 500 g   7 min    203    1,80    17 900
	  Cristal Bleu    4    2 250 g  12 min    190    4,80    48 600
	  Kalaxian        7    3 000 g  17 min    181   15,50   111 500
	  Kronole         8    3 500 g  20 min    174   26,50   182 000
	  Aurum (Ultra)  10    4 000 g  24 min    167   36,00   203 500

	Recalage du 26/10/2026 (Daykew) : tous les prix au gramme × 1,65 environ,
	machines et tentes plus chères (sh_equipment_config.lua, sh_tent_config.lua).
	Le net retranche une explosion au prix du nouveau mélangeur (25 000 $). Labo
	complet, deux chaînes en décalé tenues par un joueur seul (× 1,4) : ~255 k$/h
	en Kronole, pour 316 000 $ de matériel.

	« Bon joueur » : 90 % de qualité sortie du four, 95 − 2 × d % de mini-jeux
	réussis ; le net retranche les matières ET l'espérance de perte (une
	explosion détruit la fournée et la machine de 2 500 $). Un joueur ordinaire
	gagne moins sur les trois explosives (50 k, 72 k, 58 k), un expert plus
	(87 k, 146 k, 183 k) : c'est la maîtrise que paient ces recettes. Calcul,
	hypothèses et écart VIP : ECONOMIE.md §11.6.

	Apparence : `crystal_mdl` est la vignette du menu « Type de meth », un
	modèle maison texturé (mrp_content, models/modernlyrp/meth/v1). En jeu,
	l'apparence du produit tient à `material` et `color`, qui teinte aussi le
	liquide dans les machines.
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
zmlab2.config.MethTypes = {}
local function AddMeth(data) return table.insert(zmlab2.config.MethTypes,data) end

// L'ordre fait foi : l'addon range le type d'une caisse ou d'un sachet par son
// NUMÉRO. Les quatre premiers gardent leur place d'avant le 10/10/2026.


///////////////////////////////////////////////////////////////////////////////
// [1] SEL DE RUE — facile, la porte d'entrée
///////////////////////////////////////////////////////////////////////////////
// Le plus court du labo : 1 bidon, 1 aluminium, mélanges de 10 s, une seule
// congélation (6 plaques). Aucun risque d'incendie ; un mini-jeu raté ne coûte
// que 10 points de qualité. Le prix au gramme le plus bas : 17 % de la vente
// repart en matières.
///////////////////////////////////////////////////////////////////////////////
AddMeth({
	name = "Sel de rue",
	desc = "Cristal jaunâtre, concassé à la va-vite. Une seule congélation, presque aucun incident, rien qui brûle : la recette pour apprendre le métier. Elle se cuisine vite, mais elle se vend mal.",

	price = 4, // ModernlyRP : grille corrective (Daykew, 22/11/2026)

	color = Color(222, 205, 160, 255),

	crystal_mdl = "models/modernlyrp/meth/v1/cristal_sel.mdl",

	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type03_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type03_nrm",
	},

	difficulty = 2,
	quality_penalty = 10,
	quality_reward = 10,

	// 1 500 g = 6 plaques = un tour de congélateur
	batch_size = 1500,

	recipe_barrel = 1,
	recipe_alu = 1,

	mix_time = 10,
	vent_time = 15,
	filter_time = 35,

	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.3
		ply.zmlab2_Effect_DMG = 0.8
	end,

	OnEffectEnd = function(ply) end,

	visuals = {
		music = "zmlab2/meth_music_glitter.wav",
		effect = "zmlab2_high_effect03",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_yellow",
		effect_filling = "zmlab2_meth_filling_yellow",
		effect_exploding = "zmlab2_meth_explo_yellow",
		effect_mixer_liquid = "zmlab2_mixer_liquid_yellow",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_yellow",
	},
})


///////////////////////////////////////////////////////////////////////////////
// [2] CRISTAL BLEU — moyenne, le premier vrai métier
///////////////////////////////////////////////////////////////////////////////
// 3 bidons, 2 aluminium, deux congélations. Dès la difficulté 3, un mini-jeu
// raté peut mettre le feu à la machine. Pas encore d'explosion.
///////////////////////////////////////////////////////////////////////////////
AddMeth({
	name = "Cristal Bleu",
	desc = "Des éclats de verre bleu, purs et tranchants. Une logistique déjà réelle et un procédé qui peut prendre feu, mais pas encore de quoi faire sauter le labo : c'est là que la meth devient un métier.",

	price = 5.5, // ModernlyRP : grille corrective (Daykew, 22/11/2026)

	color = Color(40, 201, 230, 255),

	crystal_mdl = "models/modernlyrp/meth/v1/cristal_bleu.mdl",

	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type02_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type02_nrm",
	},

	difficulty = 4,
	quality_penalty = 12,
	quality_reward = 10,

	// 2 250 g = 9 plaques = deux tours de congélateur
	batch_size = 2250,

	recipe_barrel = 3,
	recipe_alu = 2,

	mix_time = 30,
	vent_time = 40,
	filter_time = 75,

	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.6
		ply.zmlab2_Effect_DMG = 0.6
	end,

	OnEffectEnd = function(ply) end,

	visuals = {
		music = "zmlab2/meth_music_blue.wav",
		effect = "zmlab2_high_effect01",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_blue",
		effect_filling = "zmlab2_meth_filling_blue",
		effect_exploding = "zmlab2_meth_explo_blue",
		effect_mixer_liquid = "zmlab2_mixer_liquid_blue",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_blue",
	},
})


///////////////////////////////////////////////////////////////////////////////
// [3] KALAXIAN — difficile, la première qui explose
///////////////////////////////////////////////////////////////////////////////
// Difficulté 7 : le seuil de l'explosion. 6 bidons (une pleine charge du
// dépôt), 12 plaques, un filtrage de 2 min 35. Un bon joueur perd une
// fournée sur six ; c'est ce risque, pas la recette, qui fait son coût.
///////////////////////////////////////////////////////////////////////////////
AddMeth({
	name = "Kalaxian",
	desc = "Une druse d'aiguilles roses qui pousse en étoile. Elle se vend trois fois le prix du Bleu, mais c'est la première recette qui peut faire sauter la machine : chaque incident se joue sur le fil.",

	price = 15.5, // ModernlyRP : grille corrective (Daykew, 22/11/2026)

	color = Color(255, 60, 170, 255),

	crystal_mdl = "models/modernlyrp/meth/v1/cristal_kalaxian.mdl",

	difficulty = 7,
	quality_penalty = 15,
	quality_reward = 10,

	// 3 000 g = 12 plaques = deux tours de congélateur
	batch_size = 3000,

	recipe_barrel = 6,
	recipe_alu = 3,

	mix_time = 55,
	vent_time = 75,
	filter_time = 155,

	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.5
		ply.zmlab2_Effect_DMG = 0.5

		ply:SetJumpPower( 200 + ((100 / 100) * meth_quality) )
	end,

	OnEffectEnd = function(ply)
		ply:SetJumpPower( 200 )
	end,

	visuals = {
		music = "zmlab2/meth_music_kalaxian.wav",
		effect = "zmlab2_high_effect02",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_pink",
		effect_filling = "zmlab2_meth_filling_pink",
		effect_exploding = "zmlab2_meth_explo_pink",
		effect_mixer_liquid = "zmlab2_mixer_liquid_pink",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_pink",
	},
})


///////////////////////////////////////////////////////////////////////////////
// [4] KRONOLE — expert, le sommet ouvert à tous
///////////////////////////////////////////////////////////////////////////////
// 8 bidons (deux voyages au dépôt, qui n'en délivre que 6), 14 plaques, trois
// congélations, 20 minutes. Un raté coûte 17 points de qualité et peut faire
// exploser la machine ; une réussite n'en rend que 9.
///////////////////////////////////////////////////////////////////////////////
AddMeth({
	name = "Kronole",
	desc = "Une pierre claire comme la glace, taillée par la chimie. Vingt minutes de cuisine, deux voyages au dépôt et des incidents qui ne pardonnent rien : le produit le plus cher qu'on puisse fabriquer sans l'Ultra.",

	price = 26.5, // ModernlyRP : grille corrective (Daykew, 22/11/2026)

	// Blanc bleuté : le « cristal pur ». Le shader désature le produit selon sa
	// qualité, et une couleur déjà pâle ne peut pas beaucoup pâlir : sur ce
	// type, la qualité se lit à la brillance plus qu'à la teinte.
	color = Color(225, 240, 255, 255),

	crystal_mdl = "models/modernlyrp/meth/v1/cristal_kronole.mdl",

	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type02_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type02_nrm",
	},

	difficulty = 8,
	quality_penalty = 17,
	quality_reward = 9,

	// 3 500 g = 14 plaques = trois tours de congélateur
	batch_size = 3500,

	recipe_barrel = 8,
	recipe_alu = 5,

	mix_time = 70,
	vent_time = 90,
	filter_time = 180,

	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.1
		ply.zmlab2_Effect_DMG = 0.25
	end,

	OnEffectEnd = function(ply) end,

	visuals = {
		music = "zmlab2/meth_music_kronole.wav",
		effect = "zmlab2_high_effect04",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_darkblue",
		effect_filling = "zmlab2_meth_filling_darkblue",
		effect_exploding = "zmlab2_meth_explo_darkblue",
		effect_mixer_liquid = "zmlab2_mixer_liquid_blue",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_blue",
	},
})


///////////////////////////////////////////////////////////////////////////////
// [5] AURUM — extrême, réservée à l'Ultra
///////////////////////////////////////////////////////////////////////////////
// Difficulté 10 : un incident à chaque phase, les mini-jeux les plus courts.
// 10 bidons, 16 plaques, 24 minutes ; un raté coûte 20 points et une réussite
// n'en rend que 8. Un bon joueur y gagne 11 % de plus qu'au Kronole, un expert
// 25 % — sous le plafond de la charte pour un avantage VIP (× 1,3, §9). Un
// joueur ordinaire y gagne MOINS qu'au Kronole : l'Ultra ouvre la recette, il
// ne la rend pas facile.
//
// Accès : MRP_METHLAB.AccesUltra (mrp_methlab, sh_meth.lua) : le statut Ultra
// (MRP.IsVIP, mrp_core), ou le privilège CAMI « mrp_methlab_ultra » donné au
// staff pour les essais. Sans la surcouche, MRP.IsVIP seul. Le serveur revoit
// ce test au choix du type (zmlab2_Mixer_SetMethType).
///////////////////////////////////////////////////////////////////////////////
AddMeth({
	name = "Aurum",
	desc = "Des cristaux d'or en escalier, comme le bismuth, qui ne poussent que dans un labo tenu à la perfection. Vingt-quatre minutes sans droit à l'erreur : la recette la plus chère de la ville, et la plus exigeante.",

	price = 36, // ModernlyRP : grille corrective (Daykew, 22/11/2026)

	color = Color(240, 182, 60, 255),

	crystal_mdl = "models/modernlyrp/meth/v1/cristal_aurum.mdl",

	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type03_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type03_nrm",
	},

	difficulty = 10,
	quality_penalty = 20,
	quality_reward = 8,

	// 4 000 g = 16 plaques = trois tours de congélateur
	batch_size = 4000,

	recipe_barrel = 10,
	recipe_alu = 6,

	mix_time = 95,
	vent_time = 125,
	filter_time = 250,

	// Lu par le menu « Type de meth » : la carte porte la marque Ultra, et
	// reste visible (verrouillée) pour qui ne l'a pas.
	ultra = true,

	customcheck = function(ply)
		if MRP_METHLAB and MRP_METHLAB.AccesUltra then return MRP_METHLAB.AccesUltra(ply) end
		return MRP ~= nil and MRP.IsVIP ~= nil and MRP.IsVIP(ply) == true
	end,

	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.35
		ply.zmlab2_Effect_DMG = 0.35
	end,

	OnEffectEnd = function(ply) end,

	visuals = {
		music = "zmlab2/meth_music_glitter.wav",
		effect = "zmlab2_high_effect03",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_yellow",
		effect_filling = "zmlab2_meth_filling_yellow",
		effect_exploding = "zmlab2_meth_explo_yellow",
		effect_mixer_liquid = "zmlab2_mixer_liquid_yellow",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_yellow",
	},
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- dace75c38278955e9b6829ac0aa918f8e1f080a681fd1091e834ec100cf10042
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198129410338
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 52caa4c45f65b955d86a3dd447b2aa8f6da6fd8b1907af6db2d44429eaff8976
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198129410363
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d4017eb3b7b26512eafbb1af6200972ed7f40ae99d81a0d87f6f5ccd176cd0fb

