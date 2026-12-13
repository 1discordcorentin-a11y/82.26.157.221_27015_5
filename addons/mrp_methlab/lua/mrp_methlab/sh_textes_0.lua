-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/sh_textes.lua

















local L = {
	YouDontOwnThis = "Cet objet ne vous appartient pas.",
	Minutes = "min",
	Seconds = "s",
	CratePickupFail = "La caisse est vide.",
	CratePickupSuccess = "$MethAmount de $MethName récupérés, qualité $MethQuality %",
	Interaction_Fail_Job = "Votre métier ne vous permet pas d'utiliser ce matériel.",
	Interaction_Fail_Dropoff = "Ce point de livraison ne vous est pas attribué.",
	Dropoff_assinged = "Point de livraison attribué : suivez le repère.",
	Dropoff_cooldown = "Aucune nouvelle livraison avant",
	Equipment = "Caisse d'équipement",
	Equipment_Build = "Construire",
	Equipment_Move = "Déplacer",
	Equipment_Repair = "Réparer",
	Equipment_Remove = "Démonter",
	NotEnoughMoney = "Vous n'avez pas assez d'argent.",
	ExtinguisherFail = "Cet objet n'est pas en feu.",
	Start = "Lancer",
	Drop = "Retirer",
	["Move Liquid"] = "Pomper",
	Frezzer_NeedTray = "Aucune plaque de meth liquide à congeler.",
	ERROR = "Incident",
	SPACE = "Appuyez sur Espace",
	NPC_InteractionFail01 = "Je ne traite pas avec vous.",
	NPC_InteractionFail02 = "Vous n'avez pas de meth sur vous.",
	NPC_InteractionFail03 = "Aucun point de livraison libre pour l'instant. Repassez plus tard.",
	PoliceWanted = "Vente de méthamphétamine",
	MissingCrate = "Posez une caisse",
	Storage = "Dépôt",
	ItemLimit = "Vous avez atteint la limite pour : $ItemName.",
	TentFoldInfo01 = "Plier la tente ?",
	TentFoldInfo02 = "Les machines installées dedans seront démontées.",
	TentFoldAction = "Plier la tente",
	TentType_None = "Aucune",
	TentAction_Build = "Monter la tente",
	TentBuild_Info = "Montage d'une tente : dégagez la zone.",
	TentBuild_Abort = "Montage interrompu : quelque chose gêne.",
	Enabled = "En marche",
	Disabled = "À l'arrêt",
	MethTypeRestricted = "Vous n'êtes pas autorisé à produire ce type de meth.",
	SelectMethType = "Type de meth",
	SelectTentType = "Modèle de tente",
	LightColor = "Couleur de l'éclairage",
	Cancel = "Annuler",
	Deconstruct = "Démonter",
	Construct = "Construire",
	Choosepostion = "Choisissez l'emplacement",
	ChooseMachine = "Choisissez la machine à déplacer",
	Extinguish = "Éteindre",
	PumpTo = "Pomper vers",
	ConstructionCompleted = "Tente montée.",
	Duration = "Durée",
	Amount = "Rendement",
	Difficulty = "Difficulté",
	Money = "Valeur",
	Difficulty_Easy = "Facile",
	Difficulty_Medium = "Moyenne",
	Difficulty_Hard = "Difficile",
	Difficulty_Expert = "Expert",
	Difficulty_Extreme = "Extrême",
	Connected = "Raccordé",
	Missed = "Raté",

	tent01_title = "Tente Vamonos, petite",
	tent01_desc = "Six emplacements de machine.",
	tent02_title = "Tente Vamonos, moyenne",
	tent02_desc = "Neuf emplacements de machine.",
	tent03_title = "Tente Vamonos, grande",
	tent03_desc = "Seize emplacements de machine.",
	tent04_title = "Chapiteau",
	tent04_desc = "Un chapiteau de cirque volé : vingt-quatre emplacements.",
	tent05_title = "Tente ronde",
	tent05_desc = "Huit emplacements : exactement une chaîne complète.",

	ventilation_title = "Ventilation",
	ventilation_desc = "Aspire la pollution autour d'elle. Indispensable sous une tente.",
	storage_title = "Dépôt",
	storage_desc = "Vend les produits chimiques et le matériel du laboratoire.",
	furnace_title = "Four",
	furnace_desc = "Chauffe l'acide. La justesse de la chauffe fixe la qualité de départ.",
	mixer_title = "Mélangeur",
	mixer_desc = "Cuve de réaction : acide, méthylamine puis aluminium.",
	filter_title = "Filtre",
	filter_desc = "Affine le mélange pour en relever la qualité.",
	filler_title = "Remplisseuse",
	filler_desc = "Verse le mélange sur les plaques de congélation.",
	frezzer_title = "Congélateur",
	frezzer_desc = "Fige la meth liquide sur ses plaques.",
	packingtable_title = "Table d'emballage",
	packingtable_desc = "Casse la glace et remplit les caisses. Accepte le brise-glace automatique.",

	acid_title = "Acide fluorhydrique",
	acid_desc = "Catalyseur. Le four en consomme trois par chauffe.",
	methylamine_title = "Méthylamine",
	methylamine_desc = "L'ingrédient principal, versé dans le mélangeur.",
	aluminum_title = "Aluminium",
	aluminum_desc = "Réducteur, ajouté au mélangeur en seconde phase.",
	lox_title = "Oxygène liquide",
	lox_desc = "Alimente le congélateur pour cinq cycles.",
	crate_title = "Caisse de transport",
	crate_desc = "Contient jusqu'à 2 500 g de meth.",
	palette_title = "Palette",
	palette_desc = "Transporte jusqu'à 32 caisses d'un coup.",
	crusher_title = "Brise-glace",
	crusher_desc = "Se pose sur la table d'emballage : casse et emballe tout seul.",

	Won = "Réussi",
	Lost = "Raté",
	Remember = "Retenez la séquence",
	Repeat = "À vous",
}

 
 
local EQUIPEMENT = {
	zmlab2_machine_ventilation = "ventilation", zmlab2_storage = "storage",
	zmlab2_machine_furnace = "furnace", zmlab2_machine_mixer = "mixer",
	zmlab2_machine_filter = "filter", zmlab2_machine_filler = "filler",
	zmlab2_machine_frezzer = "frezzer", zmlab2_table = "packingtable",
}

local DEPOT = {
	zmlab2_item_acid = "acid", zmlab2_item_methylamine = "methylamine",
	zmlab2_item_aluminium = "aluminum", zmlab2_item_lox = "lox",
	zmlab2_item_crate = "crate", zmlab2_item_palette = "palette",
	zmlab2_item_autobreaker = "crusher",
}

 
local NOMS = {
	zmlab2_dropoff = "Point de livraison", zmlab2_equipment = "Caisse d'équipement",
	zmlab2_item_acid = "Acide", zmlab2_item_aluminium = "Aluminium",
	zmlab2_item_autobreaker = "Brise-glace", zmlab2_item_crate = "Caisse de transport",
	zmlab2_item_frezzertray = "Plaque de congélation", zmlab2_item_lox = "Oxygène liquide",
	zmlab2_item_meth = "Sachet de meth", zmlab2_item_methylamine = "Méthylamine",
	zmlab2_item_palette = "Palette", zmlab2_machine_filler = "Remplisseuse",
	zmlab2_machine_filter = "Filtre", zmlab2_machine_frezzer = "Congélateur",
	zmlab2_machine_furnace = "Four", zmlab2_machine_mixer = "Mélangeur",
	zmlab2_machine_ventilation = "Ventilation", zmlab2_npc = "Acheteur",
	zmlab2_storage = "Dépôt", zmlab2_table = "Table d'emballage",
	zmlab2_tent = "Tente de laboratoire", zmlab2_tent_door = "Porte de tente",
}

MRP_METHLAB.Textes = L
MRP_METHLAB.NomPNJ = "Acheteur"

 
function MRP_METHLAB.T(cle)
	return L[cle] or (zmlab2 and zmlab2.language and zmlab2.language[cle]) or cle
end

local function recopier(liste, table_cles)
	for _, e in pairs(liste or {}) do
		local p = istable(e) and table_cles[e.class]
		if p then
			e.name = L[p .. "_title"] or e.name
			e.desc = L[p .. "_desc"] or e.desc
		end
	end
end

function MRP_METHLAB.PoserTextes()
	local lang = zmlab2.language
	for k, v in pairs(L) do lang[k] = v end

	local cfg = zmlab2.config
	recopier(cfg.Equipment and cfg.Equipment.List, EQUIPEMENT)
	recopier(cfg.Storage and cfg.Storage.Shop, DEPOT)

	for i, t in pairs(cfg.Tent or {}) do
		if istable(t) and L[("tent%02d_title"):format(i)] then
			t.name = L[("tent%02d_title"):format(i)]
			t.desc = L[("tent%02d_desc"):format(i)]
		end
	end

	cfg.NPC.Name = MRP_METHLAB.NomPNJ
	if cfg.Lockpick then cfg.Lockpick.Wanted_msg = "Crochetage d'une tente" end

	 
	 

	for classe, nom in pairs(NOMS) do
		local stored = scripted_ents.GetStored(classe)
		if stored and stored.t then stored.t.PrintName = nom end
	end
end

