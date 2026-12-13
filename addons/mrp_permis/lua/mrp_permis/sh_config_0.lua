-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/sh_config.lua













MRP_Permis = MRP_Permis or {}

MRP_Permis.Privilege = "mrp_permis_manage"    

MRP_Permis.Config = {
	 
	 
	 
	MaxCategories = 8,
	MaxQuestions  = 160,
	MaxCourses    = 16,
	MaxPoints     = 48,      
	MaxComputers  = 24,      

	 
	MaxName     = 48,
	MaxDesc     = 160,
	MaxQuestion = 240,
	MaxAnswer   = 120,
	MaxLabel    = 40,        
	MaxModel    = 160,
	MaxURL      = 250,
	MaxAnswers  = 4,         
	MinAnswers  = 2,

	 
	MinAsked   = 3,          
	MaxAsked   = 40,
	MaxSeconds = 300,        

	 
	MinRadius = 48,          
	MaxRadius = 1024,

	 
	 
	 
	ZoneHeight = 220,
	MinSpeed  = 5,           
	MaxSpeed  = 300,
	MaxFaults = 20,

	 
	 
	SpeedToKmh = 0.06858,

	 
	 
	Tick = 0.25,

	 
	 
	 
	FaultCooldown = 4,

	 
	 
	 
	SpeedTolerance = 8,

	 
	 
	FallbackVehicle = "Jeep",

	 
	 
	 
	 
	ComputerModel = "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl",

	 
	 
	Screen = {
		origin = Vector(1.6224, -14.138, 20.7215),
		right  = Vector(0, 1, 0),
		down   = Vector(0, 0, -1),
		width  = 28.276,
		height = 15.901,
	},

	 
	UseDistance = 96,

	 
	 
	PointsDefault = 12,
	PointsCeiling = 30,

	 
	 
	 
	DefaultFinePoints = {
		{ key = "17", value = "2" },
	},

	 
	 
	 
	 
	 
	 
	 
	VehicleKinds = {
		{ id = "car",   label = "Voitures et utilitaires",    default = "B" },
		{ id = "moto",  label = "Motos",                       default = "A" },
		{ id = "bike",  label = "Vélos et trottinettes",       default = "-" },
		{ id = "boat",  label = "Bateaux",                     default = "-" },
		{ id = "heli",  label = "Hélicoptères",                default = "-" },
		{ id = "plane", label = "Avions",                      default = "-" },
		{ id = "tank",  label = "Blindés",                     default = "-" },
		{ id = "other", label = "Remorques et engins sans moteur", default = "-" },
	},

	 
	 
	StopSpeed = 3,
	StopHold  = 1,

	 
	 
	CheckDistance = 200,
}

 
 
function MRP_Permis.Kinds()
	return MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {}
end

 
 
 
 
 
 
 

MRP_Permis.DefaultCategories = {
	{ id = "B", name = "Voiture", desc = "Véhicules légers", icon = "license",
	  price = 1500, enabled = true },
	{ id = "A", name = "Moto", desc = "Deux-roues motorisés", icon = "license",
	  price = 1200, enabled = true },
	{ id = "C", name = "Poids lourd", desc = "Camions, dépanneuses et engins", icon = "license",
	  price = 3000, enabled = true },
}

 
 
 
 
 
 
 

MRP_Permis.DefaultQuestions = {
	{ cat = "B", txt = "Vous arrivez à une intersection sans signalisation. Qui passe en premier ?",
	  answers = { "Celui qui vient de votre droite", "Celui qui vient de votre gauche",
		"Le plus rapide", "Celui qui klaxonne" }, ok = 1 },

	{ cat = "B", txt = "Que signifie un panneau rouge triangulaire pointe en bas ?",
	  answers = { "Cédez le passage", "Stop", "Sens interdit", "Fin d'interdiction" }, ok = 1 },

	{ cat = "B", txt = "À quelle distance minimale se garer d'un passage piéton ?",
	  answers = { "5 mètres", "1 mètre", "20 mètres", "Aucune distance imposée" }, ok = 1 },

	{ cat = "B", txt = "Un feu orange fixe signifie :",
	  answers = { "S'arrêter si on peut le faire sans danger", "Accélérer pour passer",
		"Klaxonner", "Passer sans condition" }, ok = 1 },

	{ cat = "B", txt = "En ville, quelle est la vitesse maximale par défaut ?",
	  answers = { "50 km/h", "30 km/h", "70 km/h", "90 km/h" }, ok = 1 },

	{ cat = "B", txt = "Vous croisez un véhicule prioritaire en intervention. Que faites-vous ?",
	  answers = { "Vous vous rangez et vous le laissez passer", "Vous accélérez",
		"Vous vous arrêtez au milieu de la voie", "Vous le suivez" }, ok = 1 },

	{ cat = "B", txt = "Le clignotant sert à :",
	  answers = { "Annoncer un changement de direction", "Remercier un automobiliste",
		"Signaler un danger uniquement", "Demander la priorité" }, ok = 1 },

	{ cat = "B", txt = "Sur route mouillée, la distance de freinage :",
	  answers = { "Augmente", "Diminue", "Ne change pas", "Dépend de la couleur du véhicule" }, ok = 1 },

	{ cat = "B", txt = "Qu'est-ce qu'un refus de priorité ?",
	  answers = { "Passer alors qu'un autre usager était prioritaire",
		"Rouler trop lentement", "Oublier son clignotant", "Stationner en double file" }, ok = 1 },

	{ cat = "B", txt = "Après un accident matériel sans blessé, vous devez :",
	  answers = { "Vous arrêter et constater les dégâts", "Continuer votre route",
		"Accélérer pour dégager la voie", "Attendre que l'autre parte" }, ok = 1 },

	{ cat = "B", txt = "Une ligne blanche continue au sol :",
	  answers = { "Ne doit pas être franchie", "Peut être franchie pour doubler",
		"Indique une zone de stationnement", "Marque la fin de l'agglomération" }, ok = 1 },

	{ cat = "B", txt = "La conduite sous l'emprise de l'alcool est :",
	  answers = { "Interdite et sanctionnée", "Tolérée en journée",
		"Autorisée hors agglomération", "Autorisée si on roule lentement" }, ok = 1 },

	{ cat = "A", txt = "Le casque à moto est :",
	  answers = { "Obligatoire pour le conducteur et le passager", "Obligatoire hors agglomération seulement",
		"Conseillé mais facultatif", "Obligatoire pour le conducteur seulement" }, ok = 1 },

	{ cat = "A", txt = "Dans un virage, le motard regarde :",
	  answers = { "Vers la sortie du virage", "Sa roue avant", "Le bord de la route", "Son rétroviseur" }, ok = 1 },

	{ cat = "A", txt = "Remonter une file de voitures arrêtées entre deux voies :",
	  answers = { "Se fait lentement et prudemment, si c'est autorisé", "Se fait à pleine vitesse",
		"Est obligatoire", "Se fait sur le trottoir" }, ok = 1 },

	{ cat = "A", txt = "Sur chaussée mouillée, à moto, on freine :",
	  answers = { "Progressivement, des deux freins", "Uniquement de l'avant, d'un coup",
		"En bloquant la roue arrière", "En débrayant sans freiner" }, ok = 1 },

	{ cat = "A", txt = "Un motard se rend plus visible :",
	  answers = { "Avec ses feux allumés et un équipement voyant", "En roulant au milieu des voitures",
		"En klaxonnant en continu", "En roulant très près du véhicule de devant" }, ok = 1 },

	{ cat = "C", txt = "Un poids lourd prend un virage serré à droite :",
	  answers = { "Il s'écarte et surveille l'arrière de sa remorque", "Il serre le trottoir au plus près",
		"Il accélère pour passer vite", "Il ne regarde que devant lui" }, ok = 1 },

	{ cat = "C", txt = "Les angles morts d'un camion sont :",
	  answers = { "Plus grands que ceux d'une voiture", "Inexistants grâce aux rétroviseurs",
		"Identiques à ceux d'une voiture", "Seulement à l'avant" }, ok = 1 },

	{ cat = "C", txt = "Dans une longue descente, un poids lourd :",
	  answers = { "Rétrograde et utilise le frein moteur", "Freine en continu avec la pédale",
		"Roule au point mort", "Accélère pour garder l'élan" }, ok = 1 },

	{ cat = "C", txt = "Un chargement mal arrimé :",
	  answers = { "Peut tomber et provoquer un accident", "N'a aucune importance en ville",
		"Est autorisé sur de courts trajets", "Ne concerne que les bennes" }, ok = 1 },

	{ cat = "C", txt = "Avant de reculer avec un camion, on :",
	  answers = { "S'assure que la voie est libre, au besoin avec un guide", "Klaxonne et recule aussitôt",
		"Recule vite pour ne pas gêner", "Compte uniquement sur les rétroviseurs" }, ok = 1 },
}

