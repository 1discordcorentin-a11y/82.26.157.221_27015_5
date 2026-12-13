-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_textes.lua
























MRP_GROWOP = MRP_GROWOP or {}

local NB = "\194\160"         
local FINE = "\226\128\175"   

 
 
 

local L = {
	 
	["Close"] = "Fermer",
	["Back"] = "Retour",
	["Delete"] = "Supprimer",
	["Cancel"] = "Annuler",
	["Confirm"] = "Confirmer",
	["Yes"] = "Oui",
	["No"] = "Non",
	["Remove"] = "Retirer",
	["Start"] = "Lancer",
	["Choose"] = "Choisir",
	["Purchase"] = "Acheter",
	["Sell"] = "Vendre",
	["Share"] = "Partager",
	["Place"] = "Poser",
	["Drop"] = "Déposer",
	["Connect"] = "Brancher",
	["Disconnect"] = "Débrancher",
	["Chooseposition"] = "Choisir l'emplacement",
	["StartPoint"] = "Poser le point de départ",
	["EndPoint"] = "Poser le point d'arrivée",
	["Loading"] = "Chargement",
	["Amount"] = "Quantité",
	["Select Amount"] = "Choisir la quantité",
	["Cooldown"] = "Patientez encore",
	["Water"] = "Arroser",
	["Plant"] = "Planter",

	 
	["WrongJob"] = "Seuls les citoyens peuvent faire ça.",
	["WrongRank"] = "Votre rang ne le permet pas.",
	["NotEnoughMoney"] = "Vous n'avez pas assez d'argent.",
	["Spawnlimit"] = "Vous en avez déjà le nombre maximum.",
	["Backpack_pickup_blocked"] = "Cet objet ne se range pas dans le sac.",
	["Backpack_pickup_notowner"] = "Cet objet n'est pas à vous.",
	["No free socket found!"] = "Plus de douille libre sur cette lampe.",
	["ConnectionLimitReached"] = "Cette pompe alimente déjà le maximum de pots.",
	["PotsToRackRequierment"] = "Posez le pot sur une étagère ou dans une tente.",
	["PotMissingRack"] = "Posez d'abord le pot sur une étagère ou dans une tente.",
	["LampsToTentRequierment"] = "Cette lampe ne se pose que dans une tente.",
	["MotorToClipper"] = "Le moteur ne s'installe que sur une effeuilleuse.",
	["BulbToSodiumLamp"] = "L'ampoule ne se visse que sur une lampe au sodium.",
	["BatteryToMachine"] = "La batterie se branche sur une lampe ou une effeuilleuse.",
	["ClipperNeedsMotor"] = "Installez d'abord le moteur.",
	["DryFirst"] = "Faites d'abord sécher la branche.",
	["Missing Weed"] = "Il manque de l'herbe.",
	["Missing Jar"] = "Il manque un bocal.",
	["WrongWeedTypeJar"] = "Ce bocal contient une autre variété.",
	["Packer_NeedMoreWeed"] = "Il faut plus d'herbe pour presser un bloc.",
	["InvalidPlantData"] = "Cette variété n'existe plus.",

	 
	["Harvest Ready"] = "Prête à récolter",
	["Missing Light!"] = "Manque de lumière",
	["Wrong Color!"] = "Mauvaise couleur de lumière",
	["Overheat!"] = "Surchauffe",
	["Is cramped!"] = "Trop serrée",
	["Missing Water!"] = "Manque d'eau",

	 
	["Grow Time"] = "Pousse",
	["Harvest Amount"] = "Récolte",
	["Light Color"] = "Couleur de la lumière",
	["Speed Boost"] = "Pousse accélérée",
	["Harvest Boost"] = "Récolte accrue",
	["Capacity"] = "Contenance",
	["RefillRate"] = "Remplissage",
	["Fuel Capacity"] = "Réservoir",
	["PowerRate"] = "Puissance",

	 
	["Seeds"] = "graines",
	["Soil"] = "Sac de terreau",
	["Jar Crate"] = "Caisse à bocaux",
	["Drying Line"] = "Fil de séchage",
	["Dryline Rope"] = "Fil de séchage",
	["Weed Clipper"] = "Effeuilleuse",
	["Weed Clipper - Motor"] = "Moteur d'effeuilleuse",
	["Weed Packer"] = "Presse à blocs",
	["Palette"] = "Palette",
	["Jar"] = "Bocal",
	["Transport Crate"] = "Caisse de transport",
	["Log Book"] = "Carnet de comptes",
	["Logbook"] = "Carnet de comptes",
	["Water Pump"] = "Pompe à eau",
	["Battery"] = "Batterie",
	["Fuel"] = "Jerrican",
	["Sodium Bulb"] = "Ampoule au sodium",
	["Generator - Small"] = "Groupe électrogène, petit",
	["Generator - Large"] = "Groupe électrogène, grand",
	["Sodium - Small"] = "Lampe au sodium, petite",
	["Sodium - Medium"] = "Lampe au sodium, moyenne",
	["Sodium - Big"] = "Lampe au sodium, grande",
	["LED - Small"] = "Lampe LED, petite",
	["LED - Medium"] = "Lampe LED, moyenne",
	["LED - Big"] = "Lampe LED, grande",
	["Tent - Sodium"] = "Lampe de tente, sodium",
	["Tent - LED"] = "Lampe de tente, LED",
	["Rack"] = "Étagère",
	["Tent - Small"] = "Tente de culture, petite",
	["Tent - Big"] = "Tente de culture, grande",
	["Watertank - Small"] = "Cuve d'eau, petite",
	["Watertank - Big"] = "Cuve d'eau, grande",
	["DoobyTable"] = "Table à rouler",
	["Splicer"] = "Hybrideur",
	["Mixer"] = "Batteur",
	["Oven"] = "Four",
	["Backpack"] = "Sac de transport",
	["SeedLibary"] = "Grainothèque",
	["Bongs"] = "Bongs",

	 
	["Weed Dealer"] = "Revendeur",
	["Export Manager"] = "Exportateur",
	["Buy Bongs"] = "Acheter un bong",
	["Buy Bongs Tooltip"] = "Le choix de la maison.",
	["Quick Sell"] = "Vente rapide",
	["Quick Sell Tooltip"] = "Il rachète les bocaux posés près de lui, à prix cassé.",
	["Quick Sell Cooldown"] = "Pas maintenant. Repasse plus tard.",
	["Quick Sell Failed"] = "Reviens quand tu auras quelque chose pour moi.",
	["Cargo Info"] = "Ce qui s'exporte",
	["Cargo Info Tooltip"] = "La marchandise que vous pouvez faire partir d'ici.",
	["Request Pickup"] = "Demander un enlèvement",
	["Request Pickup Tooltip"] = "Un point de dépôt pour que ses passeurs embarquent votre marchandise.",
	["Marketplace"] = "Marchés",
	["Marketplace Tooltip"] = "Vos stocks à l'étranger, les cours, les contrats.",
	["RequestPickup_failed"] = "Aucun point de dépôt libre pour l'instant. Repasse plus tard.",
	["RequestPickup_failed02"] = "Je t'ai déjà donné un point de dépôt.",
	["RequestPickup_accepted"] = "Dépose ta marchandise au point indiqué, mes passeurs s'en chargent.",
	["RequestPickup_completed"] = "Votre marchandise est arrivée à $Location.",
	["NoCargoToSell"] = "Rien que vous puissiez exporter.",

	 
	["Contracts"] = "Contrats",
	["Fee"] = "Engagement",
	["Choose Mule"] = "Choisir un passeur",
	["Speed"] = "Vitesse",
	["Spillage"] = "Pertes",
	["Export"] = "Expédier",
	["Export_tooltip"] = "Expédier la marchandise avec ce passeur.",
	["Select Destination"] = "Choisir la destination",
	["Shipping Cost"] = "Frais d'expédition",
	["transfer_limit"] = "Vous avez déjà le maximum d'expéditions en cours.",
	["no_selection"] = "Choisissez d'abord la marchandise.",
	["invalid_cargo_destination"] = "La marchandise est déjà sur ce marché.",
	["cargo_export_tooltip"] = "Expédier la sélection vers un autre marché.",
	["cargo_sell_tooltip"] = "Vendre la sélection sur ce marché, au cours du jour.",
	["NoCargo"] = "Aucune marchandise ici.",
	["California"] = "Californie", ["Jamaica"] = "Jamaïque", ["Amsterdam"] = "Amsterdam",
	["Tokyo"] = "Tokyo", ["Sydney"] = "Sydney", ["Taiwan"] = "Taïwan", ["Tansania"] = "Tanzanie",
	["Chile"] = "Chili", ["Paris"] = "Paris", ["Kiev"] = "Kiev", ["Moscow"] = "Moscou",
	["New York"] = "New York", ["Beijing"] = "Pékin",

	 
	["Logbook_share_tooltip"] = "Partager vos comptes avec un autre joueur.",
	["Logbook_reset_tooltip"] = "Effacer vos comptes.",
	["Expenses"] = "Dépenses",
	["Earnings"] = "Recettes",
	["Splice"] = "Hybrider",
	["Splicing"] = "Hybridation",
	["SplicerNotEnoughData"] = "Il faut plus de branches pour hybrider.",
	["EnterPlantName"] = "Nom de la nouvelle variété",
	["InvalidName"] = "Ce nom n'est pas valable.",
	["NameToShort"] = "Nom trop court.",
	["NameToLong"] = "Nom trop long.",
	["ToomanyPlants"] = "Trop de variétés existent déjà" .. NB .. ":",
	["Tryagainlater"] = "Réessayez plus tard.",
	["Created by"] = "Créée par",
	["seedlibary_reset_tooltip"] = "Garder en vie vos variétés hybrides rangées ici.",
}

 
MRP_GROWOP.NB, MRP_GROWOP.FINE = NB, FINE

 
 
 

local ARMES = {
	zgo2_multitool = "Tablette de culture",
	zgo2_backpack = "Sac de transport",
	zgo2_bong = "Bong",
	zgo2_joint = "Joint",
	zgo2_sniffer = "Détecteur de stupéfiants",
}

local ENTITES = {
	zgo2_pot = "Pot", zgo2_plant = "Plant", zgo2_seed = "Graines", zgo2_soil = "Sac de terreau",
	zgo2_lamp = "Lampe", zgo2_bulb = "Ampoule au sodium", zgo2_battery = "Batterie",
	zgo2_watertank = "Cuve d'eau", zgo2_pump = "Pompe à eau", zgo2_generator = "Groupe électrogène",
	zgo2_fuel = "Jerrican", zgo2_tent = "Tente de culture", zgo2_rack = "Étagère",
	zgo2_dryline = "Fil de séchage", zgo2_weedbranch = "Branche", zgo2_clipper = "Effeuilleuse",
	zgo2_motor = "Moteur d'effeuilleuse", zgo2_jar = "Bocal", zgo2_jarcrate = "Caisse à bocaux",
	zgo2_crate = "Caisse de transport", zgo2_packer = "Presse à blocs", zgo2_weedblock = "Bloc d'herbe",
	zgo2_palette = "Palette", zgo2_baggy = "Sachet", zgo2_joint_ent = "Joint",
	zgo2_doobytable = "Table à rouler", zgo2_splicer = "Hybrideur", zgo2_seedlibary = "Grainothèque",
	zgo2_logbook = "Carnet de comptes", zgo2_npc = "Revendeur", zgo2_npc_export = "Exportateur",
	zgo2_mixer = "Batteur", zgo2_mixerbowl = "Bol", zgo2_oven = "Four", zgo2_backmix = "Préparation",
	zgo2_edible = "Gâteau", zgo2_backpack_ent = "Sac de transport",
}

 
 
 

local FAMILLES_NOMMEES = { "Lamps", "Generators", "Tents", "Watertanks", "Racks", "Pots", "Mules", "Edibles", "Bongs" }

function MRP_GROWOP.PoserTextes()
	if not zgo2 or not zgo2.config or not zgo2.language then return false end

	 
	 
	if not MRP_GROWOP.LangueOrigine then
		MRP_GROWOP.LangueOrigine = table.Copy(zgo2.language)
	end
	local origine = MRP_GROWOP.LangueOrigine

	if zgo2.config.SelectedLanguage ~= "fr" then
		zgo2.config.SelectedLanguage = "fr"
		pcall(include, "zgo2/languages/sh_fr.lua")
	end

	for k, v in pairs(L) do zgo2.language[k] = v end

	 
	local cleDe = {}
	for k, v in pairs(origine) do
		if isstring(v) then cleDe[v] = k end
	end

	local function renommer(entree)
		if not istable(entree) or not isstring(entree.name) then return end
		local k = cleDe[entree.name]
		if k and zgo2.language[k] then entree.name = zgo2.language[k] end
	end

	for _, famille in ipairs(FAMILLES_NOMMEES) do
		for _, entree in pairs(zgo2.config[famille] or {}) do renommer(entree) end
	end

	if zgo2.Marketplace and zgo2.Marketplace.List then
		for _, marche in pairs(zgo2.Marketplace.List) do renommer(marche) end
	end

	for classe, nom in pairs(ARMES) do
		local t = weapons.GetStored(classe)
		if t then t.PrintName = nom end
	end

	 
	 
	local recharger = (CLIENT and MRP and MRP.Keys and MRP.Keys.Bind) and MRP.Keys.Bind("+reload") or "Recharger"
	local CONSIGNES = {
		zgo2_bong = { "Clic gauche maintenu" .. NB .. ": fumer | Clic droit" .. NB .. ": ajouter de l'herbe | Clic molette" .. NB .. ": poser ou partager | " .. recharger .. NB .. ": vider le bong", "Pour fumer de l'herbe." },
		zgo2_joint = { "Clic gauche maintenu" .. NB .. ": fumer | " .. recharger .. NB .. ": jeter le joint | Clic molette" .. NB .. ": poser ou partager", "Pour fumer de l'herbe." },
		zgo2_sniffer = { "Clic gauche" .. NB .. ": flairer les stupéfiants autour de vous", "Détecte les activités illégales." },
		zgo2_backpack = { "Clic gauche" .. NB .. ": ramasser | Clic droit" .. NB .. ": ouvrir le sac", "Clic gauche" .. NB .. ": ramasser | Clic droit" .. NB .. ": ouvrir le sac" },
		zgo2_multitool = { "", "L'outil à tout faire de la culture." },
	}
	for classe, c in pairs(CONSIGNES) do
		local t = weapons.GetStored(classe)
		if t then t.Instructions, t.Purpose = c[1], c[2] end
	end

	for classe, nom in pairs(ENTITES) do
		local s = scripted_ents.GetStored(classe)
		if s and s.t then s.t.PrintName = nom end
	end

	 
	 
	return true
end

