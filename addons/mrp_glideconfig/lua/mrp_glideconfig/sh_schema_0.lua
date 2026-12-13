-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/sh_schema.lua



























MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

 
 
 
GC.KMH_PER_UPS = 3600 * 0.0000254 * 0.75    
GC.M_PER_UNIT = 0.01905

 
 
 
 
GC.RPM_PER_RADS = (60 / (2 * math.pi)) ^ 2

 
 
 
 
GC.FORCE_TO_ACCEL = 600 / 9
GC.STATIC_LOAD = 9

GC.MAX_GEARS = 10

 
 
 
 
GC.PHYS_MAX_SPEED = 5000

 
 
 

GC.Categories = {
	{ id = "engine",    label = "Moteur",           icon = "gauge",
	  desc = "Ce que le moteur produit, comment il monte en régime, et s'il est thermique ou électrique." },
	{ id = "gearbox",   label = "Boîte de vitesses", icon = "settings",
	  desc = "Les rapports, le pont, et le régime auquel chaque rapport passe au suivant." },
	{ id = "speed",     label = "Vitesse & motricité", icon = "flag",
	  desc = "Les limiteurs, et les roues qui reçoivent le couple." },
	{ id = "brakes",    label = "Freinage",         icon = "shield",
	  desc = "La force des freins, leur répartition, et le frein moteur." },
	{ id = "suspension", label = "Suspension",      icon = "layers",
	  desc = "Ferme ou souple : la raideur, l'amortissement et la course." },
	{ id = "grip",      label = "Tenue de route",   icon = "target",
	  desc = "L'adhérence des pneus, en ligne droite, en virage et hors du bitume." },
	{ id = "steering",  label = "Direction",        icon = "refresh",
	  desc = "Le braquage en manœuvre, la force du virage à fond, l'appui qui fait tourner vite, le virage en freinant, et la vivacité du volant." },
	{ id = "chassis",   label = "Châssis",          icon = "box",
	  desc = "La masse, et la façon dont la caisse roule, tangue et pivote." },
	{ id = "armor",     label = "Blindage",         icon = "lock",
	  desc = "Ce que les balles font au véhicule, ce qui atteint ceux qui sont dedans (un fourgon de convoyeurs, une voiture d'escorte), si l'on peut tirer par la fenêtre, s'il se ferme à clé, et le choc qu'il encaisse avant que son moteur cale." },
}

 
 
 
 
 
 
 
 
 
 
 
 
 
 

GC.Fields = {}
GC.Order = {}

local function F(def)
	def.k = def.k or 1
	def.o = def.o or 0
	def.decimals = def.decimals or 0
	GC.Fields[def.key] = def
	GC.Order[#GC.Order + 1] = def.key
end

 

F({ key = "minRPM", cat = "engine", kind = "nw", nw = "MinRPM",
	label = "Régime de ralenti", unit = "tr/min", min = 300, max = 8000, step = 50,
	help = "Régime plancher du moteur. C'est aussi le point de départ de la courbe de couple : en dessous, la boîte rétrograde ou l'embrayage patine." })

F({ key = "maxRPM", cat = "engine", kind = "nw", nw = "MaxRPM",
	label = "Régime maximal (rupteur)", unit = "tr/min", min = 2000, max = 30000, step = 100,
	help = "Le rupteur. Au-delà, le moteur coupe ; à 20 % au-delà, le couple tombe à zéro. Avec le pont et les rapports, il fixe la vitesse atteignable sur chaque rapport." })

F({ key = "minTorque", cat = "engine", kind = "nw", nw = "MinRPMTorque",
	label = "Couple à bas régime", unit = "", min = 10, max = 30000, step = 50,
	help = "Couple fourni au ralenti. Glide trace une droite entre ce couple et celui du rupteur : un couple bas élevé donne des reprises franches, un moteur « coupleux »." })

F({ key = "maxTorque", cat = "engine", kind = "nw", nw = "MaxRPMTorque",
	label = "Couple à haut régime", unit = "", min = 10, max = 30000, step = 50,
	help = "Couple fourni au rupteur. Plus haut que le couple bas, le moteur « pousse » en montant dans les tours, comme un moteur pointu ; plus bas, il s'essouffle en haut." })

F({ key = "turbo", cat = "engine", kind = "bool", nw = "TurboCharged",
	label = "Turbocompresseur",
	help = "Jusqu'à +30 % de couple, croissant avec le régime (nul au ralenti, plein au rupteur). Ajoute aussi le sifflement et la décharge du turbo." })

F({ key = "inertia", cat = "engine", kind = "field", field = "flywheelMass",
	label = "Inertie du volant moteur", unit = "", min = 10, max = 400, step = 5,
	help = "Masse du volant moteur simulé. Plus elle est faible, plus le régime monte et redescend vite (moteur vif, de course) ; plus elle est forte, plus il est paresseux (diesel, utilitaire)." })

F({ key = "startup", cat = "engine", kind = "field", field = "StartupTime",
	label = "Temps de démarrage", unit = "s", min = 0.1, max = 5, step = 0.1, decimals = 1,
	help = "Durée du démarreur avant que le moteur prenne. Un moteur endommagé met en plus une à deux secondes." })

 
 
F({ key = "electric", cat = "engine", kind = "field", field = "MRPElectric", bool = true, default = false,
	label = "Motorisation électrique",
	help = "Le véhicule roule à l'électricité : une batterie au lieu d'un réservoir (affichée en % au tableau de bord), rechargée à une borne de recharge ; la pompe à carburant le refuse. Décoché : il fait le plein à la pompe." })

 

F({ key = "differentialRatio", cat = "gearbox", kind = "nw", nw = "DifferentialRatio",
	label = "Rapport de pont", unit = "", min = 0.05, max = 12, step = 0.01, decimals = 2,
	help = "Multiplie tous les rapports à la fois. Plus haut : accélérations plus fortes et vitesse au rupteur plus basse sur chaque rapport ; plus bas : l'inverse." })

F({ key = "transmissionEfficiency", cat = "gearbox", kind = "nw", nw = "TransmissionEfficiency",
	label = "Rendement de transmission", unit = "%", min = 0.2, max = 1, step = 0.01, k = 100, decimals = 0,
	help = "Part du couple moteur qui arrive aux roues. C'est un multiplicateur pur de la poussée, sans effet sur les régimes." })

F({ key = "fastShift", cat = "gearbox", kind = "bool", nw = "FastTransmission",
	label = "Boîte rapide",
	help = "Divise par deux le temps de passage (sauf vers la première). Pendant un passage, l'embrayage est ouvert et aucun couple n'arrive aux roues." })

F({ key = "shiftTime", cat = "gearbox", kind = "field", field = "switchBaseDelay",
	label = "Temps de passage", unit = "s", min = 0.05, max = 1.5, step = 0.05, decimals = 2,
	help = "Coupure de couple à chaque changement de rapport, avant l'effet de la boîte rapide. 0,3 s par défaut dans Glide." })

F({ key = "customShift", cat = "gearbox", kind = "behave",
	label = "Carte de passage personnalisée", bool = true,
	help = "Remplace la logique automatique de Glide par les régimes de passage du tableau ci-dessous, rapport par rapport. Désactivée, Glide passe au rapport supérieur vers 95 % du rupteur à pleine charge." })

F({ key = "lowLoad", cat = "gearbox", kind = "behave",
	label = "Passages anticipés à faible charge", unit = "%", min = 0.3, max = 1, step = 0.01, k = 100,
	help = "À accélérateur partiel, les régimes de passage (montée ET descente) sont ramenés vers ce pourcentage : à 60 %, une boîte qui passe à 6 000 tr/min à fond passe à 3 600 en roulant tranquillement. 100 % : toujours aux régimes du tableau." })

 

F({ key = "limitFwd", cat = "speed", kind = "behave",
	label = "Vitesse maximale (limiteur)", unit = "km/h", min = 0, max = 450, step = 1,
	help = "Le couple est coupé progressivement dans les 8 derniers km/h, sans à-coup. 0 : pas de limiteur, la vitesse n'est bornée que par le rupteur sur le dernier rapport." })

F({ key = "limitRev", cat = "speed", kind = "behave",
	label = "Vitesse maximale en marche arrière", unit = "km/h", min = 0, max = 120, step = 1,
	help = "Même principe en marche arrière. 0 : bornée par le rupteur sur le rapport de marche arrière." })

F({ key = "powerDistribution", cat = "speed", kind = "nw", nw = "PowerDistribution",
	label = "Répartition du couple vers l'avant", unit = "%", min = -1, max = 1, step = 0.01, k = 50, o = 50,
	help = "0 % : propulsion pure (survireur, dérive au gaz). 100 % : traction pure (sous-vireur, stable). Entre les deux : transmission intégrale. Décide aussi de l'essieu qui patine en burnout." })

F({ key = "forwardTractionBias", cat = "speed", kind = "nw", nw = "ForwardTractionBias",
	label = "Équilibre d'adhérence longitudinale", unit = "", min = -1, max = 1, step = 0.01, decimals = 2,
	help = "Retire de l'adhérence longitudinale à un essieu : négatif, l'avant perd en motricité et en freinage ; positif, c'est l'arrière. 0 : équilibré." })

F({ key = "burnout", cat = "speed", kind = "field", field = "BurnoutForce",
	label = "Force de pivot en burnout", unit = "", min = 0, max = 120, step = 1,
	help = "Accélérateur et frein ensemble à l'arrêt : couple de rotation appliqué à la caisse quand on braque pendant le burnout. 0 : le burnout ne fait pas pivoter." })

 

F({ key = "brakePower", cat = "brakes", kind = "nw", nw = "BrakePower",
	label = "Puissance de freinage", unit = "", min = 200, max = 20000, step = 50,
	help = "Force de freinage par roue à pédale enfoncée. Au-delà de l'adhérence du pneu, la roue bloque et glisse : plus de puissance ne raccourcit alors plus l'arrêt." })

F({ key = "brakeBias", cat = "brakes", kind = "behave",
	label = "Répartition du freinage vers l'avant", unit = "%", min = 0.2, max = 0.8, step = 0.01, k = 100,
	help = "Glide freine à 50/50. Vers l'avant : arrêt stable, le nez plonge. Vers l'arrière : l'arrière bloque le premier et la voiture peut partir en tête-à-queue au freinage." })

F({ key = "engineBrake", cat = "brakes", kind = "field", field = "engineBrakeTorque",
	label = "Frein moteur", unit = "", min = 0, max = 10000, step = 50,
	help = "Couple de retenue quand on lâche l'accélérateur, multiplié par le rapport engagé : fort sur les petits rapports, faible en haut. 2 000 par défaut dans Glide." })

 

F({ key = "springStrength", cat = "suspension", kind = "nw", nw = "SpringStrength",
	label = "Raideur des ressorts", unit = "", min = 50, max = 10000, step = 10,
	help = "Plus raide : la caisse prend moins de roulis et de tangage, la voiture répond vite mais tape sur les bosses. Plus souple : confort, la caisse se couche en virage." })

F({ key = "springDamper", cat = "suspension", kind = "nw", nw = "SpringDamper",
	label = "Amortissement", unit = "", min = 50, max = 20000, step = 50,
	help = "Freine le mouvement du ressort. Trop faible : la voiture rebondit plusieurs fois après une bosse. Trop fort : la suspension se fige et les roues décollent sur le bosselé." })

F({ key = "suspensionLength", cat = "suspension", kind = "nw", nw = "SuspensionLength",
	label = "Course de suspension", unit = "u", min = 2, max = 60, step = 0.5, decimals = 1,
	help = "Débattement disponible. Plus longue : la caisse est plus haute et avale les obstacles (tout-terrain) ; plus courte : la voiture est basse, et talonne si le ressort est souple." })

 

F({ key = "forwardTractionMax", cat = "grip", kind = "nw", nw = "ForwardTractionMax",
	label = "Adhérence longitudinale", unit = "", min = 300, max = 20000, step = 50,
	help = "Force maximale qu'un pneu transmet au sol en ligne droite, en accélération comme au freinage. Sous la poussée moteur, les roues patinent ; sous la force des freins, elles bloquent." })

F({ key = "sideTractionMax", cat = "grip", kind = "nw", nw = "SideTractionMax",
	label = "Adhérence latérale maximale", unit = "", min = 100, max = 15000, step = 50,
	help = "Le pic de grip en virage, atteint quand le pneu dérive peu. C'est la vitesse de passage en courbe." })

F({ key = "sideTractionMin", cat = "grip", kind = "nw", nw = "SideTractionMin",
	label = "Adhérence en glisse", unit = "", min = 100, max = 15000, step = 50,
	help = "Ce qu'il reste de grip une fois la voiture partie en glisse. Proche du maximum : la glisse se rattrape sans effort. Très en dessous : la voiture décroche net, c'est le réglage du drift." })

F({ key = "sideTractionMaxAng", cat = "grip", kind = "nw", nw = "SideTractionMaxAng",
	label = "Angle de dérive au décrochage", unit = "°", min = 0, max = 90, step = 1,
	help = "Jusqu'à cet angle de glisse, le pneu garde son grip maximal ; au-delà, son grip descend en ligne droite vers le grip de glisse, atteint à 90°. Petit : décrochage tôt et brutal ; grand : la voiture tient, puis se laisse placer." })

F({ key = "sideTractionMultiplier", cat = "grip", kind = "nw", nw = "SideTractionMultiplier",
	label = "Rigidité latérale du pneu", unit = "", min = 1, max = 150, step = 1,
	help = "La force avec laquelle le pneu s'oppose à la dérive, avant d'atteindre sa limite. Haute : direction précise, la voiture suit le volant. Basse : flou, la voiture « flotte »." })

F({ key = "offroadGrip", cat = "grip", kind = "behave",
	label = "Adhérence hors bitume", unit = "%", min = 0.3, max = 1.6, step = 0.01, k = 100,
	help = "Multiplie le grip sur terre, herbe, sable, neige, feuillage et flaques (90 % ou 80 % du bitume par défaut dans Glide). Un 4x4 monte vers 120 %, une sportive descend vers 70 %." })

F({ key = "offroadDrag", cat = "grip", kind = "behave",
	label = "Résistance au roulement hors bitume", unit = "%", min = 0.2, max = 2, step = 0.01, k = 100,
	help = "Multiplie la résistance qui freine les roues sur les mêmes surfaces (trois à quatre fois celle du bitume). Plus bas : la voiture garde sa vitesse dans l'herbe." })

F({ key = "counterSteer", cat = "grip", kind = "nw", nw = "CounterSteer",
	label = "Rattrapage automatique des glisses", unit = "%", min = 0, max = 1, step = 0.01, k = 100,
	help = "Quand la voiture glisse vite et que le volant est lâché, Glide contre-braque tout seul de cette proportion, sans jamais dépasser l'angle de la glisse. Haut : les glisses se rattrapent seules ; 0 : tout est au conducteur." })

 
 
 
 
 
 
 
 
 

F({ key = "maxSteerAngle", cat = "steering", kind = "nw", nw = "MaxSteerAngle",
	label = "Braquage à l'arrêt", unit = "°", min = 5, max = 80, step = 1,
	help = "Braquage des roues avant volant en butée, en manœuvre et au pas. Fixe le rayon de braquage pour se garer ou faire demi-tour ; dès 20-30 km/h, ce sont les deux valeurs suivantes qui décident." })

F({ key = "steerGrip", cat = "steering", kind = "field", field = "MRPSteerGrip",
	label = "Force du virage à fond", unit = "%", min = 0.4, max = 1.6, step = 0.01, k = 100,
	help = "En roulant, la direction se ferme toute seule avec la vitesse pour que la voiture ne décroche pas : touche enfoncée, elle braque juste assez pour le virage le plus serré que les pneus tiennent. Cette valeur dit jusqu'où aller, à toutes les vitesses. 100 % : la limite des pneus. 110-120 % : on tourne plus fort, l'arrière commence à glisser (arcade, poursuites). 80 % : virage sage et large. Voir le rayon obtenu dans le second graphique." })

F({ key = "downforce", cat = "steering", kind = "field", field = "MRPDownforce",
	label = "Appui à haute vitesse", unit = "%", min = 0, max = 2.5, step = 0.01, k = 100,
	help = "Le réglage qui fait tourner VITE. Plaque les pneus au sol à mesure que la vitesse monte, comme l'aileron d'une sportive : l'adhérence (en virage et au freinage) gagne cette part à 200 km/h, le quart à 100 km/h, presque rien en ville. La direction s'ouvre d'autant : le virage à fond ne s'élargit plus autant avec la vitesse. 0 % : Glide d'origine. 130-150 % : sportive, hypercar ; 90-100 % : berline, SUV ; 40-60 % : pick-up, utilitaire ; 30 % : camion." })

F({ key = "trailBrake", cat = "steering", kind = "field", field = "MRPTrailBrake",
	label = "Freinage en virage", unit = "%", min = 0, max = 1, step = 0.01, k = 100,
	help = "Pour tourner en freinant. Pédale enfoncée, les pneus avant gagnent cette part d'adhérence (comme le poids qui bascule vers l'avant dans une vraie voiture), la direction s'ouvre d'autant et, volant à fond, le freinage s'allège un peu : la voiture pivote avant de s'arrêter. En ligne droite, le freinage ne change pas. 0 % : Glide d'origine (la voiture s'arrête sans tourner). 40-55 % : voiture ; trop haut, l'arrière peut décrocher en freinant fort dans un virage rapide." })

F({ key = "arcade", cat = "steering", kind = "field", field = "MRPArcade",
	label = "Agilité en ville", unit = "×", min = 1, max = 5, step = 0.1, decimals = 1,
	help = "Combien de braquage la voiture garde en roulant, par rapport à ce que ses pneus tiennent. 1 : réaliste, le braquage se ferme vite avec la vitesse (la voiture élargit). 3 : arcade, comme GTA (un angle droit à 70-80 km/h). Redescend tout seul au-dessus de 90 km/h : la ligne droite rapide reste stable. Poids lourds : 1,5 à 2." })

F({ key = "yawAssist", cat = "steering", kind = "field", field = "MRPYawAssist",
	label = "Aide au virage", unit = "%", min = 0, max = 2, step = 0.05, k = 100,
	help = "Fait pivoter la voiture vers où les roues braquent, sans attendre que les pneus le fassent : elle entre franchement dans le virage. Volant lâché, elle redresse la voiture. Pleine en ville, presque nulle au-delà de 150 km/h. 100 % : voiture ; 50 % : camion ; 0 % : désactivée." })

F({ key = "slipMax", cat = "steering", kind = "field", field = "MRPSlipMax",
	label = "Glisse permise (anti-tête-à-queue)", unit = "°", min = 5, max = 60, step = 1,
	help = "Jusqu'où la voiture peut se mettre en travers (angle entre le capot et la direction où elle va) avant que l'anti-tête-à-queue la ramène. 25° : drift facile mais rattrapé ; 15° : camion, presque pas de glisse ; 40° et plus : drift libre, tête-à-queue possible." })

F({ key = "steerConeChangeRate", cat = "steering", kind = "nw", nw = "SteerConeChangeRate",
	label = "Vivacité du volant", unit = "", min = 1, max = 30, step = 0.5, decimals = 1,
	help = "Vitesse à laquelle les roues rejoignent la position demandée. Haute : direction vive et directe ; basse : direction douce, qui pardonne un appui trop long sur la touche. Le jeu la double à l'arrêt et la divise par deux vers 200 km/h. 5 à 6 pour une voiture, 4 pour un camion." })

 

F({ key = "chassisMass", cat = "chassis", kind = "mass",
	label = "Masse", unit = "", min = 50, max = 20000, step = 10,
	help = "Masse du corps physique (unité du moteur physique, environ 0,53 × les kilos réels). Elle divise toutes les forces : accélération, freinage et grip en virage baissent quand elle monte. Les ressorts doivent suivre." })

F({ key = "rollDamp", cat = "chassis", kind = "field", field = "AngularDrag", axis = 1, negate = true,
	label = "Amortissement du roulis", unit = "", min = 0, max = 30, step = 0.1, decimals = 1,
	help = "Freine la rotation de la caisse sur son axe longitudinal : moins de roulis en virage, moins de risque de tonneau. Joue le rôle d'une barre antiroulis." })

F({ key = "cdgDrop", cat = "chassis", kind = "field", field = "MRPCdgDrop", default = 0,
	label = "Abaisser le centre de gravité", unit = "u", min = 0, max = 20, step = 0.5, decimals = 1,
	help = "Contre le tonneau en virage rapide. Le centre de gravité vient du modèle : trop haut, la voiture se couche dès qu'elle tourne fort. Ce réglage le descend d'autant d'unités, sans toucher à l'adhérence ni au virage. 0 : d'origine. Ne pas dépasser la hauteur réelle du centre de gravité (environ 18 pour la CLS), sinon la caisse penche à l'intérieur du virage." })

F({ key = "pitchDamp", cat = "chassis", kind = "field", field = "AngularDrag", axis = 2, negate = true,
	label = "Amortissement du tangage", unit = "", min = 0, max = 30, step = 0.1, decimals = 1,
	help = "Freine la plongée au freinage et le cabrage à l'accélération, et les sauts qui piquent du nez." })

F({ key = "yawDamp", cat = "chassis", kind = "field", field = "AngularDrag", axis = 3, negate = true,
	label = "Stabilité en lacet", unit = "", min = 0, max = 30, step = 0.1, decimals = 1,
	help = "Freine la rotation de la voiture sur elle-même, d'autant plus fort qu'elle va vite (nul en marche arrière). Haut : stable en ligne droite, réticente à pivoter ; bas : agile, part plus facilement en tête-à-queue." })

 
 
 
 
 

F({ key = "bulletDamage", cat = "armor", kind = "field", field = "MRPBulletDamage",
	label = "Dégâts des balles sur le véhicule", unit = "%", min = 0, max = 2, step = 0.05, k = 100,
	help = "Part des dégâts d'une balle que prennent la carrosserie et le moteur (les pneus ont leur propre réglage). 100 % : normal ; 25 % : véhicule blindé, il faut quatre fois plus de balles pour l'arrêter ; 0 % : les balles ne lui font rien. Les explosions ne changent pas. Le blindage de la préparation (mrp_tuning) s'y ajoute." })

F({ key = "occupantDamage", cat = "armor", kind = "field", field = "MRPOccupantDamage",
	label = "Dégâts reçus par les occupants", unit = "%", min = 0, max = 1, step = 0.05, k = 100,
	help = "Part des balles et des explosions qui atteint ceux qui sont assis dedans. 100 % : on est touché comme à pied ; 0 % : personne n'est blessé à l'intérieur, même par les vitres (fourgon de convoyeurs). Celui qui se penche à la fenêtre pour tirer reste touché." })

F({ key = "tyreDamage", cat = "armor", kind = "field", field = "MRPTyreDamage", default = 1,
	label = "Dégâts subis par les pneus", unit = "%", min = 0, max = 2, step = 0.05, k = 100,
	help = "Part des dégâts (balles, explosions) que prennent les pneus. 100 % : normal, un pneu crève en quelques balles ; 25 % : il en faut quatre fois plus ; 0 % : increvables (pneus pleins d'un véhicule blindé)." })

F({ key = "driveBy", cat = "armor", kind = "field", field = "MRPDriveBy", bool = true, default = true,
	label = "Tir par la fenêtre",
	help = "Les passagers peuvent sortir le buste par la fenêtre pour tirer (mrp_driveby). Désactivé : personne ne sort, on reste à l'abri dans l'habitacle (Lenco BearCat, fourgon blindé)." })

F({ key = "lockable", cat = "armor", kind = "field", field = "MRPLockable", bool = true, default = true,
	label = "Se ferme à clé",
	help = "Le propriétaire peut le verrouiller avec ses clés ou depuis le siège. Désactivé : il reste toujours ouvert, n'importe qui peut monter dessus (BMX, trottinette, vélo)." })

F({ key = "crashResist", cat = "armor", kind = "field", field = "MRPCrashResist",
	label = "Résistance au calage", unit = "%", min = 0.5, max = 5, step = 0.1, k = 100,
	help = "Le choc qu'il faut pour que le moteur cale, par rapport au réglage général (mrp_config, Véhicules : 50 km/h). 100 % : le réglage général ; 200 % : le véhicule ne cale qu'au-delà de 100 km/h, sur un choc deux fois plus fort (voiture de police, poursuites) ; 50 % : il cale dès 25 km/h ; 500 % : presque jamais." })

 
 
 

function GC.ToDisplay(key, raw)
	local def = GC.Fields[key]
	if not def or not isnumber(raw) then return raw end

	return raw * def.k + def.o
end

function GC.FromDisplay(key, disp)
	local def = GC.Fields[key]
	if not def or not isnumber(disp) then return disp end

	return (disp - def.o) / def.k
end

 
function GC.Format(key, raw)
	local def = GC.Fields[key]
	if not def then return tostring(raw) end

	if def.kind == "bool" or def.bool then
		return raw and "Oui" or "Non"
	end

	if not isnumber(raw) then return "-" end

	if (key == "limitFwd" or key == "limitRev") and raw <= 0 then return "Libre" end

	local d = GC.ToDisplay(key, raw)
	local text = def.decimals > 0 and string.format("%." .. def.decimals .. "f", d) or tostring(math.Round(d))

	text = string.gsub(text, "%.", ",")

	if def.unit and def.unit ~= "" then
		text = text .. (def.unit == "°" and "" or " ") .. def.unit
	end

	return text
end

 
 
 
 
 
 
 
 

local function finite(n)
	return isnumber(n) and n == n and n ~= math.huge and n ~= -math.huge
end

local function cleanNumber(def, v)
	v = tonumber(v)
	if not finite(v) then return nil end

	return math.Clamp(v, def.min, def.max)
end

 
 
 
 
function GC.CleanProfile(p)
	local out = { values = {} }
	if not istable(p) then return out end

	local values = istable(p.values) and p.values or {}

	for key, def in pairs(GC.Fields) do
		local v = values[key]

		if v ~= nil then
			if def.kind == "bool" or def.bool then
				out.values[key] = tobool(v)
			else
				out.values[key] = cleanNumber(def, v)
			end
		end
	end

	 
	 
	local minR, maxR = out.values.minRPM, out.values.maxRPM
	if minR and maxR and minR > maxR - 500 then
		out.values.minRPM = math.max(500, maxR - 500)
	end

	 
	 
	if istable(p.gears) then
		local gears = {}
		local rev = tonumber(p.gears[-1] or p.gears["-1"])

		if finite(rev) then gears[-1] = math.Clamp(rev, 0.05, 20) end

		for i = 1, GC.MAX_GEARS do
			local r = tonumber(p.gears[i] or p.gears[tostring(i)])
			if not finite(r) then break end
			gears[i] = math.Clamp(r, 0.05, 20)
		end

		if gears[1] then out.gears = gears end
	end

	 
	 
	local function rpmList(src, from, to)
		if not istable(src) then return nil end

		local list, any = {}, false

		for i = from, to do
			local r = tonumber(src[i] or src[tostring(i)])
			if finite(r) then
				list[i] = math.Clamp(math.Round(r), 300, 30000)
				any = true
			end
		end

		return any and list or nil
	end

	out.up = rpmList(p.up, 1, GC.MAX_GEARS - 1)
	out.down = rpmList(p.down, 2, GC.MAX_GEARS)

	if isstring(p.note) and p.note ~= "" then
		out.note = MRP.CleanLine and MRP.CleanLine(p.note, 140) or string.sub(p.note, 1, 140)
	end

	return out
end

 
function GC.IsEmptyProfile(p)
	return not istable(p)
		or (next(p.values or {}) == nil and not p.gears and not p.up and not p.down)
end

