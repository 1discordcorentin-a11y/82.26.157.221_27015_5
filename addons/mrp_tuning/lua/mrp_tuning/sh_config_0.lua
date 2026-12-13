-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_config.lua

















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.Config = {
	 
	 
	 
	MechanicReach = 260,

	 
	 
	 
	WorkTime = { [2] = 6, [3] = 9, [4] = 13, [5] = 18 },
	WorkTimeChoice = 8,
	WorkTimeRemoval = 5,
	WorkTimeBySlot = { paint = 15, rims = 10, gradient = 18, gradient_custom = 18, finish = 12 },

	 
	 
	OrderLifetime = 900,

	 
	 
	 
	 
	RideRestCompression = 0.53,

	 
	 
	QuoteLifetime = 60,

	 
	 
	 
	MaxStack = 20,

	 
	 
	OpCooldown = 0.6,

	 
	 
	 
	 
	 
	 
	ApplyDelay = 1.5,
}

 
 
 














T.Grades = {
	{ id = 1, name = "Origine",     short = "Origine" },
	{ id = 2, name = "Adaptable",   short = "Adapt." },
	{ id = 3, name = "Sport",       short = "Sport" },
	{ id = 4, name = "Préparation", short = "Prépa." },
	{ id = 5, name = "Compétition", short = "Compét." },
}

T.GOLD_GRADE = 5

function T.GradeName(grade)
	local g = T.Grades[tonumber(grade) or 0]

	return g and g.name or "?"
end

 
 
 

 
 
T.Families = {
	{ id = "engine",       name = "Moteur",       icon = "gauge",    view = "engine" },
	{ id = "transmission", name = "Transmission", icon = "settings", view = "transmission" },
	{ id = "chassis",      name = "Châssis",      icon = "layers",   view = "chassis" },
	{ id = "tyres",        name = "Pneumatiques", icon = "refresh",  view = "wheel" },
	{ id = "brakes",       name = "Freinage",     icon = "warning",  view = "brake" },
	{ id = "body",         name = "Carrosserie",  icon = "edit",     view = "overview" },
	{ id = "utility",      name = "Équipement",   icon = "shield",   view = "rear" },
	 
	{ id = "bodykit",      name = "Kit carrosserie", icon = "edit",  view = "overview" },
}

 
 
 










































T.SlotsPrev = T.Slots
T.Slots = {
	 
	{
		id = "intake", family = "engine", kind = "tier",
		name = "Admission",
		help = "Filtre et collecteur : le moteur respire mieux, surtout en bas.",
		effects = { minTorque = { 0.04, 0.08, 0.12, 0.14 } },
		prices = { 1800, 6500, 19000, 900000 },
	},
	{
		id = "turbo", family = "engine", kind = "tier",
		name = "Turbo / compresseur",
		help = "La puissance à haut régime. Sans refroidissement à la hauteur, il plafonne.",
		effects = { maxTorque = { 0.05, 0.10, 0.16, 0.19 } },
		prices = { 3500, 12000, 34000, 1600000 },
		requires = { slot = "cooling", slack = 1 },
	},
	{
		id = "camshaft", family = "engine", kind = "tier",
		name = "Arbre à cames",
		help = "Repousse le régime maximal. Le calculateur doit suivre.",
		effects = { maxRPM = { 0.03, 0.06, 0.09, 0.105 } },
		prices = { 2500, 9000, 26000, 1200000 },
		requires = { slot = "ecu", slack = 1 },
	},
	

















	{
		id = "exhaust", family = "engine", kind = "tier",
		name = "Ligne d'échappement",
		icon = "tuning_exhaust_line",
		 
		view = "rear",
		help = "Collecteur et tubes jusqu'au silencieux : moins de contre-pression, "
			.. "plus de puissance en haut. Chaque niveau rend la voix de la voiture plus grave et plus ronde.",
		effects = { maxTorque = { 0.02, 0.035, 0.055, 0.065 } },
		prices = { 1200, 4500, 13000, 650000 },
		requires = { slot = "cooling", slack = 1 },
		 
		soundRole = "line",
		 
		notes = {
			[3] = "La voix descend un peu, on entend l'échappement s'ouvrir.",
			[4] = "Plus grave, plus ronde.",
			[5] = "Ligne complète : la voix la plus grave, l'échappement grogne.",
		},
	},
	{
		id = "muffler", family = "engine", kind = "tier",
		name = "Silencieux",
		view = "rear",
		help = "La sortie d'échappement. Un peu de souffle en plus ; chaque niveau rend la voiture plus forte, "
			.. "audible de plus loin, et elle pétarade au lever de pied dès la Préparation.",
		effects = { maxTorque = { 0.01, 0.015, 0.02, 0.025 } },
		prices = { 600, 2200, 7000, 350000 },
		 
		soundRole = "muffler",
		notes = {
			[3] = "Plus fort, s'entend de plus loin.",
			[4] = "Pétarades au lever de pied.",
			[5] = "Le plus fort, pétarades en rafales.",
		},
	},
	{
		id = "ecu", family = "engine", kind = "tier",
		name = "Calculateur (ECU)",
		help = "Cartographie : un peu de couple partout, et le rupteur qu'il faut aux cames.",
		effects = {
			minTorque = { 0.02, 0.04, 0.06, 0.07 },
			maxTorque = { 0.02, 0.04, 0.06, 0.07 },
		},
		prices = { 2000, 7500, 22000, 1000000 },
		requires = { slot = "cooling", slack = 1 },
	},
	{
		id = "cooling", family = "engine", kind = "tier",
		name = "Refroidissement",
		help = "Ne donne rien seul. Il tient la puissance dans la durée : "
			.. "turbo, échappement et calculateur ne rendent pas plus d'un cran au-dessus de lui.",
		effects = {},
		prices = { 1200, 4500, 13000, 600000 },
	},

	 
	{
		id = "clutch", family = "transmission", kind = "tier",
		name = "Embrayage",
		help = "Moins de pertes entre le moteur et les roues.",
		effects = { transmissionEfficiency = { 0.02, 0.04, 0.06, 0.07 } },
		prices = { 1500, 5000, 15000, 700000 },
	},
	{
		id = "differential", family = "transmission", kind = "choice",
		name = "Pont / différentiel",
		help = "Un choix, pas une amélioration : la reprise se paie en vitesse de pointe.",
		options = {
			{
				id = "short", name = "Pont court",
				help = "Reprise vive, vitesse de pointe plus basse.",
				effects = { differentialRatio = { mul = 1.12 } },
				price = 5000,
			},
			{
				id = "long", name = "Pont long",
				help = "Vitesse de pointe plus haute, reprise plus molle.",
				effects = { differentialRatio = { mul = 0.9 } },
				price = 5000,
			},
		},
	},
	{
		id = "drivetrain", family = "transmission", kind = "choice",
		name = "Répartition",
		help = "Quelles roues reçoivent la puissance. Chacune se conduit autrement.",
		options = {
			{
				id = "rwd", name = "Propulsion",
				help = "Tout à l'arrière : vivante, joueuse, exigeante sous la pluie de chevaux.",
				effects = { powerDistribution = { set = -1 } },
				price = 9000,
			},
			{
				id = "fwd", name = "Traction",
				help = "Tout à l'avant : stable, sous-vireuse, sans surprise.",
				effects = { powerDistribution = { set = 1 } },
				price = 9000,
			},
			{
				id = "awd", name = "Intégrale",
				help = "Partagée : la motricité, au prix d'un peu de vivacité.",
				effects = { powerDistribution = { set = 0 } },
				price = 16000,
			},
		},
	},

	 
	{
		id = "dampers", family = "chassis", kind = "tier",
		name = "Amortisseurs",
		help = "Moins de roulis, un appui plus franc en courbe.",
		effects = { springDamper = { 0.06, 0.12, 0.18, 0.21 } },
		prices = { 1600, 6000, 17000, 800000 },
	},
	{
		id = "springs", family = "chassis", kind = "tier",
		name = "Ressorts",
		help = "Plus raides : la caisse bouge moins, les bosses se sentent plus.",
		effects = { springStrength = { 0.05, 0.10, 0.15, 0.17 } },
		prices = { 1400, 5000, 15000, 700000 },
	},
	












	{
		id = "ride", family = "chassis", kind = "choice",
		name = "Hauteur de caisse",
		help = "Plus bas, la voiture roule moins en courbe ; les bosses et les trottoirs se sentent davantage.",
		options = {
			{
				id = "sport", name = "Rabaissement sport",
				help = "Quelques centimètres de moins, ressorts courts et plus fermes. "
					.. "Moins de roulis, un trottoir se passe encore.",
				effects = {
					suspensionLength = { mul = 0.75 },
					springStrength = { mul = 1.15 },
				},
				price = 6000,
			},
			{
				id = "track", name = "Rabaissement piste",
				help = "Au ras du sol : la caisse ne bouge presque plus, mais elle talonne "
					.. "sur les bosses et frotte sur les trottoirs.",
				effects = {
					suspensionLength = { mul = 0.6 },
					springStrength = { mul = 1.35 },
				},
				price = 14000,
			},
		},
	},
	{
		id = "lightweight", family = "chassis", kind = "tier",
		name = "Allègement",
		help = "Chaque kilo retiré sert l'accélération, le freinage et la tenue.",
		effects = { chassisMass = { -0.03, -0.06, -0.09, -0.105 } },
		prices = { 2500, 9000, 27000, 1300000 },
	},
	{
		id = "steering", family = "chassis", kind = "tier",
		name = "Direction",
		help = "Plus d'angle de braquage, un contre-braquage plus franc.",
		effects = {
			maxSteerAngle = { 0.03, 0.06, 0.09, 0.1 },
			counterSteer = { 0.05, 0.1, 0.15, 0.17 },
		},
		prices = { 1200, 4500, 13000, 600000 },
	},

	 
	{
		id = "tyres", family = "tyres", kind = "tier",
		name = "Gomme",
		help = "L'adhérence, en ligne droite comme en appui. Tout le reste passe par elle.",
		effects = {
			forwardTractionMax = { 0.04, 0.08, 0.12, 0.14 },
			sideTractionMax = { 0.04, 0.08, 0.12, 0.14 },
		},
		prices = { 2000, 7000, 21000, 1000000 },
	},

	{
		id = "wheels", family = "tyres", kind = "choice",
		name = "Jantes et pneus",
		help = "Plus grand, plus haut, plus long : la roue qui grandit rallonge la "
			.. "démultiplication. Vitesse de pointe, contre reprise.",
		options = {
			







			{
				id = "plus1", name = "Jantes +1 pouce",
				help = "Un cran au-dessus : un peu plus de pointe et de garde au sol.",
				effects = {
					wheelScale = { value = 1.08 },
					minTorque = { mul = 1 / 1.08 },
					maxTorque = { mul = 1 / 1.08 },
				},
				price = 7000,
			},
			{
				id = "plus2", name = "Jantes +2 pouces",
				help = "Pour la ligne droite et le regard des autres. La reprise s'en ressent.",
				effects = {
					wheelScale = { value = 1.15 },
					minTorque = { mul = 1 / 1.15 },
					maxTorque = { mul = 1 / 1.15 },
				},
				price = 15000,
			},
		},
	},

	 
	{
		id = "brakes", family = "brakes", kind = "tier",
		name = "Étriers et disques",
		help = "La distance d'arrêt. Un moteur préparé sans freins, c'est une sortie de route.",
		effects = { brakePower = { 0.08, 0.16, 0.25, 0.29 } },
		prices = { 1800, 6500, 19000, 900000 },
	},

	 
	




	{
		id = "lock", family = "utility", kind = "tier", maxGrade = 4,
		name = "Serrure renforcée",
		help = "Allonge le crochetage des portières.",
		effects = { lockpick = { 0.5, 1.0, 1.5 } },
		prices = { 3000, 9000, 24000 },
	},
	{
		id = "alarm", family = "utility", kind = "tier", maxGrade = 4,
		name = "Alarme",
		help = "Adaptable : vous êtes prévenu d'un crochetage. Sport : la voiture "
			.. "hurle aussi. Préparation : la police est prévenue.",
		effects = {},
		prices = { 2500, 7000, 18000 },
	},
	{
		id = "armor", family = "utility", kind = "tier", maxGrade = 4,
		name = "Blindage",
		help = "Encaisse une partie des dégâts. Le poids se paie en accélération.",
		effects = {
			armor = { 0.1, 0.2, 0.3 },
			chassisMass = { 0.04, 0.08, 0.12 },
		},
		prices = { 6000, 18000, 45000 },
	},
	










	{
		id = "horn", family = "utility", kind = "choice",
		name = "Klaxon", icon = "bell", view = "front",
		help = "Le son de votre klaxon. Survolez un son pour l'écouter ; une fois acheté, il se remet sur "
			.. "n'importe laquelle de vos voitures pour la main-d'œuvre.",
		unlock = true,
		options = {
			{ id = "citadine",  name = "Citadine",          group = "Classiques", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/citadine_01.wav",
				help = "Le bip nasillard d'une petite voiture de ville." },
			{ id = "berline",   name = "Berline",           group = "Classiques", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/berline_01.wav",
				help = "Deux tons d'une berline d'aujourd'hui." },
			{ id = "deuxtons",  name = "Deux tons rétro",   group = "Classiques", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/deuxtons_01.wav",
				help = "Les deux trompes chaudes d'une européenne des années 70." },
			{ id = "poire",     name = "Klaxon à poire",    group = "Classiques", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/poire_01.wav",
				help = "La poire en caoutchouc des voitures d'époque." },
			{ id = "camion",    name = "Camion",            group = "Puissants",  price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/camion_01.wav",
				help = "La trompe à air d'un poids lourd." },
			{ id = "trompe",    name = "Trompe à air",      group = "Puissants",  price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/trompe_01.wav",
				help = "Deux trompes à compresseur, perçantes." },
			{ id = "bateau",    name = "Corne de brume",    group = "Puissants",  price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/bateau_01.wav",
				help = "La corne d'un cargo, très grave." },
			{ id = "train",     name = "Locomotive",        group = "Puissants",  price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/train_01.wav",
				help = "L'accord d'une locomotive américaine." },
			{ id = "italienne", name = "Italienne",         group = "Sportifs",   price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/italienne_01.wav",
				help = "Deux tons aigus et secs d'une sportive italienne." },
			{ id = "musclecar", name = "Muscle car",        group = "Sportifs",   price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/musclecar_01.wav",
				help = "Le klaxon cuivré d'une américaine des années 60." },
			{ id = "aigu",      name = "Deux tons aigus",   group = "Sportifs",   price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/aigu_01.wav",
				help = "Un accord vif et perçant." },
			{ id = "moto",      name = "Moto sportive",     group = "Sportifs",   price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/moto_01.wav",
				help = "Le bip fin d'une moto sportive." },
			{ id = "cucaracha", name = "La Cucaracha",      group = "Musicaux et drôles", price = 2500, effects = {}, once = true,
				horn = "modernlyrp/tuning/klaxon/cucaracha_01.ogg", help = "L'air de trompes bien connu, joué en entier à chaque coup." },
			{ id = "fanfare",   name = "Fanfare",           group = "Musicaux et drôles", price = 2500, effects = {}, once = true,
				horn = "modernlyrp/tuning/klaxon/fanfare_01.ogg", help = "Une petite fanfare de trompes qui monte, jouée en entier." },
			{ id = "canard",    name = "Canard",            group = "Musicaux et drôles", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/canard_01.wav",
				help = "Coin-coin." },
			{ id = "clown",     name = "Clown",             group = "Musicaux et drôles", price = 2500, effects = {}, horn = "modernlyrp/tuning/klaxon/clown_01.wav",
				help = "La trompe du cirque." },
		},
	},
}

 
T.NW_HORN = "mrp_tuning.horn"

 
 
 









T.ExhaustLooks = {
	













	carbon = {
		name = "Silencieux carbone",
		model = "models/akrapovic/carbon_exhaust.mdl",
		tip = Vector(0, 4.5, 0),
		angle = Angle(0, 90, 0),
	},
	






	titanium = {
		name = "Ligne titane complète",
		model = "models/titanium_exhaust/full_line.mdl",
		showcase = true,
	},
}



















T.ExhaustAnchors = {
	 
	 
	 
	mrp_tdm_for_focus_rs16 = {
		tips = {
			{ pos = Vector(-107, 19.6, 18), scale = 2.05 },
			{ pos = Vector(-107, -19.6, 18), scale = 2.05 },
		},
	},

	 
	mrp_tdm_mustanggt = {
		tips = {
			{ pos = Vector(-114.7, 31, 18), scale = 2 },
			{ pos = Vector(-114.7, -31, 18), scale = 2 },
		},
	},

	 
	 
	 
	 
	mrp_tdm_for_she_gt500 = {
		tips = {
			{ pos = Vector(-116.2, 23.5, 7.5), scale = 1.6 },
			{ pos = Vector(-116.2, -23.5, 7.5), scale = 1.6 },
			{ pos = Vector(-114.2, 28.5, 8), scale = 1.2 },
			{ pos = Vector(-114.2, -28.5, 8), scale = 1.2 },
		},
	},
}












T.SoundProfiles = {
	race = {
		name = "Ligne de course",
		kv = {
			volume = { mul = 1.25 },             
			pitch = { set = 0.94 },              
			fadeDist = { mul = 1.5 },            
			redlineStrength = { add = 0.12 },    
			wa_PunchStrength = { mul = 1.6 },    
		},
		pops = {
			level = 85,
			sounds = {
				"glide/streams/gauntlet_classic/exhaust_pop_1.wav",
				"glide/streams/gauntlet_classic/exhaust_pop_2.wav",
				"glide/streams/gauntlet_classic/exhaust_pop_3.wav",
				"glide/engines/back_fire_pop_4.wav",
				"glide/engines/back_fire_pop_6.wav",
			},
			minRpm = 0.5,      
			chance = 0.8,
			burst = 3,
		},
	},
}













T.Paints = {
	{ id = "white",    name = "Blanc glacier",    rgb = { 238, 238, 234 } },
	{ id = "black",    name = "Noir profond",     rgb = { 20, 20, 22 } },
	{ id = "silver",   name = "Gris argent",      rgb = { 170, 174, 180 } },
	{ id = "graphite", name = "Gris anthracite",  rgb = { 62, 66, 72 } },
	{ id = "red",      name = "Rouge course",     rgb = { 178, 24, 30 } },
	{ id = "bordeaux", name = "Bordeaux",         rgb = { 96, 18, 30 } },
	{ id = "orange",   name = "Orange brûlé",     rgb = { 222, 108, 26 } },
	{ id = "yellow",   name = "Jaune soleil",     rgb = { 230, 190, 32 } },
	{ id = "green",    name = "Vert anglais",     rgb = { 22, 70, 46 } },
	{ id = "blue",     name = "Bleu électrique",  rgb = { 30, 110, 200 } },
	{ id = "navy",     name = "Bleu nuit",        rgb = { 22, 38, 88 } },
	{ id = "sand",     name = "Beige sable",      rgb = { 192, 170, 128 } },
}







local PAINT_PRICE = 3500

do
	local options = {}

	for _, p in ipairs(T.Paints) do
		options[#options + 1] = {
			id = p.id, name = p.name,
			help = "Une teinte unie, carrosserie seule : vitres, pneus et chromes ne changent pas.",
			effects = { paint = { value = p.rgb } },
			price = PAINT_PRICE,
			swatch = p.rgb,
		}
	end

	T.Slots[#T.Slots + 1] = {
		id = "paint", family = "body", kind = "choice",
		carScaled = true,
		name = "Peinture",
		help = "Repeindre la carrosserie. La couleur de la vente revient si on la dépose.",
		options = options,
		group = "paint",
	}
end




























 
T.GradientDirs = {
	{ id = 1, name = "De l'avant vers l'arrière" },
	{ id = 2, name = "Du bas vers le haut" },
	{ id = 3, name = "En diagonale" },
}

T.Gradients = {
	{ id = "ruban",    name = "Ruban",           a = { 245, 162, 125 }, b = { 237, 107, 82 }, dir = 1 },
	{ id = "sunset",   name = "Coucher de soleil", a = { 240, 120, 40 }, b = { 110, 30, 120 }, dir = 1 },
	{ id = "ocean",    name = "Océan",           a = { 30, 180, 190 },  b = { 20, 40, 110 },  dir = 1 },
	{ id = "ember",    name = "Braise",          a = { 170, 20, 20 },   b = { 240, 180, 40 }, dir = 2 },
	{ id = "aurora",   name = "Aurore boréale",  a = { 40, 200, 120 },  b = { 50, 70, 200 },  dir = 3 },
	{ id = "neon",     name = "Néon",            a = { 235, 40, 150 },  b = { 30, 210, 230 }, dir = 3 },
	{ id = "steel",    name = "Acier",           a = { 45, 48, 54 },    b = { 185, 188, 194 }, dir = 2 },
	{ id = "shadow",   name = "Ombre rouge",     a = { 18, 18, 20 },    b = { 178, 24, 30 },  dir = 1 },
	{ id = "mint",     name = "Menthe glacée",   a = { 236, 240, 238 }, b = { 80, 195, 165 }, dir = 1 },
	{ id = "desert",   name = "Désert",          a = { 150, 70, 40 },   b = { 215, 185, 135 }, dir = 2 },
	{ id = "dusk",     name = "Crépuscule",      a = { 22, 38, 88 },    b = { 130, 50, 140 }, dir = 3 },
}

T.GradientPrice = 7500
T.GradientCustomPrice = 12000

 
T.GradientCustomMax = 8

 
local function gradientLook(a, b, dir)
	return { a = { a[1], a[2], a[3] }, b = { b[1], b[2], b[3] }, dir = dir }
end

 
function T.EncodeGradient(a, b, dir)
	local function c(v) return math.Clamp(math.floor(tonumber(v) or 0), 0, 255) end

	dir = math.Clamp(math.floor(tonumber(dir) or 1), 1, #T.GradientDirs)

	return ("g%02x%02x%02x%02x%02x%02x%d"):format(c(a[1]), c(a[2]), c(a[3]), c(b[1]), c(b[2]), c(b[3]), dir)
end

 
function T.ParseGradient(code)
	if not isstring(code) then return nil end

	code = string.lower(code)

	local h = { string.match(code, "^g(%x%x)(%x%x)(%x%x)(%x%x)(%x%x)(%x%x)(%d)$") }
	if #h ~= 7 then return nil end

	local dir = tonumber(h[7])
	if not T.GradientDirs[dir] then return nil end

	local a = { tonumber(h[1], 16), tonumber(h[2], 16), tonumber(h[3], 16) }
	local b = { tonumber(h[4], 16), tonumber(h[5], 16), tonumber(h[6], 16) }

	return gradientLook(a, b, dir), code
end

do
	local options = {}

	for _, g in ipairs(T.Gradients) do
		options[#options + 1] = {
			id = g.id, name = g.name,
			help = T.GradientDirs[g.dir].name .. ". Carrosserie seule.",
			effects = { gradient = { value = gradientLook(g.a, g.b, g.dir) } },
			price = T.GradientPrice,
			gradient = gradientLook(g.a, g.b, g.dir),
		}
	end

	T.Slots[#T.Slots + 1] = {
		id = "gradient", family = "body", kind = "choice",
		carScaled = true,
		name = "Dégradés",
		icon = "tuning_paint",
		help = "Une peinture en dégradé, d'une couleur à l'autre. Remplace la teinte unie ; la couleur de la vente revient si on la dépose.",
		options = options,
		group = "paint",
	}

	




	T.Slots[#T.Slots + 1] = {
		id = "gradient_custom", family = "body", kind = "choice",
		carScaled = true,
		name = "Dégradé sur mesure",
		icon = "tuning_paint",
		help = "Composez votre dégradé : deux couleurs et un sens. Chaque création reste dans votre stock et se remonte quand vous voulez.",
		options = { { id = "custom", name = "Dégradé sur mesure", price = T.GradientCustomPrice, template = true } },
		group = "paint",
		dynamic = true,
		parse = function(id)
			local look, code = T.ParseGradient(id)
			if not look then return nil end

			local function hex(c) return ("#%02X%02X%02X"):format(c[1], c[2], c[3]) end

			return {
				id = code,
				name = ("Sur mesure %s → %s"):format(hex(look.a), hex(look.b)),
				help = T.GradientDirs[look.dir].name .. ". Votre création.",
				effects = { gradient = { value = look } },
				gradient = look,
				priceKey = "custom",
			}
		end,
	}

	T.Finishes = {
		{ id = "matte",  name = "Mat",              price = 5000,
			help = "Aucun reflet : la teinte absorbe la lumière." },
		{ id = "satin",  name = "Satiné",           price = 4000,
			help = "Un reflet doux et diffus, entre mat et brillant." },
		{ id = "mirror", name = "Brillant intense", price = 6000,
			help = "Un vernis épais : reflets nets, comme sortie de cabine." },
	}

	local finishes = {}

	for _, f in ipairs(T.Finishes) do
		finishes[#finishes + 1] = {
			id = f.id, name = f.name,
			help = f.help .. " Garde la teinte ou le dégradé monté.",
			effects = { finish = { value = f.id } },
			price = f.price,
		}
	end

	T.Slots[#T.Slots + 1] = {
		id = "finish", family = "body", kind = "choice",
		name = "Finition",
		icon = "tuning_paint",
		help = "Le vernis : mat, satiné ou brillant intense. L'origine est le brillant d'usine.",
		options = finishes,
	}
end

















T.Rims = {
	{ id = "5z1", code = "5Z", n = 1, model = "models/5z/wheel_5z1.mdl" },
	{ id = "5z2", code = "5Z", n = 2, model = "models/5z/wheel_5z2.mdl" },
	{ id = "5z3", code = "5Z", n = 3, model = "models/5z/wheel_5z3.mdl" },
	{ id = "adv1", code = "ADV", n = 1, model = "models/adv/wheel_adv1.mdl" },
	{ id = "adv2", code = "ADV", n = 2, model = "models/adv/wheel_adv2.mdl" },
	{ id = "am1", code = "AM", n = 1, model = "models/am/wheel_am1.mdl" },
	{ id = "am2", code = "AM", n = 2, model = "models/am/wheel_am2.mdl" },
	{ id = "asa1", code = "ASA", n = 1, model = "models/asa/wheel_asa1.mdl" },
	{ id = "asa2", code = "ASA", n = 2, model = "models/asa/wheel_asa2.mdl" },
	{ id = "asa3", code = "ASA", n = 3, model = "models/asa/wheel_asa3.mdl" },
	{ id = "bbs1", code = "BBS", n = 1, model = "models/bbs/wheel_bbs1.mdl" },
	{ id = "bbs2", code = "BBS", n = 2, model = "models/bbs/wheel_bbs2.mdl" },
	{ id = "bbs3", code = "BBS", n = 3, model = "models/bbs/wheel_bbs3.mdl" },
	{ id = "bl1", code = "BL", n = 1, model = "models/bl/wheel_bl1.mdl" },
	{ id = "bl2", code = "BL", n = 2, model = "models/bl/wheel_bl2.mdl" },
	{ id = "bor1", code = "BOR", n = 1, model = "models/bor/wheel_bor1.mdl" },
	{ id = "bor2", code = "BOR", n = 2, model = "models/bor/wheel_bor2.mdl" },
	{ id = "boy1", code = "BOY", n = 1, model = "models/boy/wheel_boy1.mdl" },
	{ id = "bra1", code = "BRA", n = 1, model = "models/bra/wheel_bra1.mdl" },
	{ id = "bra2", code = "BRA", n = 2, model = "models/bra/wheel_bra2.mdl" },
	{ id = "bra3", code = "BRA", n = 3, model = "models/bra/wheel_bra3.mdl" },
	{ id = "bud1", code = "BUD", n = 1, model = "models/bud/wheel_bud1.mdl" },
	{ id = "cen1", code = "CEN", n = 1, model = "models/cen/wheel_cen1.mdl" },
	{ id = "com1", code = "COM", n = 1, model = "models/com/wheel_com1.mdl" },
	{ id = "com2", code = "COM", n = 2, model = "models/com/wheel_com2.mdl" },
	{ id = "com3", code = "COM", n = 3, model = "models/com/wheel_com3.mdl" },
	{ id = "com4", code = "COM", n = 4, model = "models/com/wheel_com4.mdl" },
	{ id = "cra1", code = "CRA", n = 1, model = "models/cra/wheel_cra1.mdl" },
	{ id = "cra2", code = "CRA", n = 2, model = "models/cra/wheel_cra2.mdl" },
	{ id = "cra3", code = "CRA", n = 3, model = "models/cra/wheel_cra3.mdl" },
	{ id = "cra4", code = "CRA", n = 4, model = "models/cra/wheel_cra4.mdl" },
	{ id = "dev1", code = "DEV", n = 1, model = "models/dev/wheel_dev1.mdl" },
	{ id = "dro1", code = "DRO", n = 1, model = "models/dro/wheel_dro1.mdl" },
	{ id = "dub1", code = "DUB", n = 1, model = "models/dub/wheel_dub1.mdl" },
	{ id = "dub2", code = "DUB", n = 2, model = "models/dub/wheel_dub2.mdl" },
	{ id = "dym1", code = "DYM", n = 1, model = "models/dym/wheel_dym1.mdl" },
	{ id = "enk1", code = "ENK", n = 1, model = "models/enk/wheel_enk1.mdl" },
	{ id = "enk2", code = "ENK", n = 2, model = "models/enk/wheel_enk2.mdl" },
	{ id = "enk3", code = "ENK", n = 3, model = "models/enk/wheel_enk3.mdl" },
	{ id = "enk4", code = "ENK", n = 4, model = "models/enk/wheel_enk4.mdl" },
	{ id = "fik1", code = "FIK", n = 1, model = "models/fik/wheel_fik1.mdl" },
	{ id = "fik2", code = "FIK", n = 2, model = "models/fik/wheel_fik2.mdl" },
	{ id = "fik3", code = "FIK", n = 3, model = "models/fik/wheel_fik3.mdl" },
	{ id = "gem1", code = "GEM", n = 1, model = "models/gem/wheel_gem1.mdl" },
	{ id = "gem2", code = "GEM", n = 2, model = "models/gem/wheel_gem2.mdl" },
	{ id = "gra1", code = "GRA", n = 1, model = "models/gra/wheel_gra1.mdl" },
	{ id = "gra2", code = "GRA", n = 2, model = "models/gra/wheel_gra2.mdl" },
	{ id = "gra3", code = "GRA", n = 3, model = "models/gra/wheel_gra3.mdl" },
	{ id = "hal1", code = "HAL", n = 1, model = "models/hal/wheel_hal1.mdl" },
	{ id = "hol1", code = "HOL", n = 1, model = "models/hol/wheel_hol1.mdl" },
	{ id = "hol2", code = "HOL", n = 2, model = "models/hol/wheel_hol2.mdl" },
	{ id = "hol3", code = "HOL", n = 3, model = "models/hol/wheel_hol3.mdl" },
	{ id = "hol4", code = "HOL", n = 4, model = "models/hol/wheel_hol4.mdl" },
	{ id = "hre1", code = "HRE", n = 1, model = "models/hre/wheel_hre1.mdl" },
	{ id = "hre2", code = "HRE", n = 2, model = "models/hre/wheel_hre2.mdl" },
	{ id = "ifo1", code = "IFO", n = 1, model = "models/ifo/wheel_ifo1.mdl" },
	{ id = "ifo2", code = "IFO", n = 2, model = "models/ifo/wheel_ifo2.mdl" },
	{ id = "kos1", code = "KOS", n = 1, model = "models/kos/wheel_kos1.mdl" },
	{ id = "kos2", code = "KOS", n = 2, model = "models/kos/wheel_kos2.mdl" },
	{ id = "low1", code = "LOW", n = 1, model = "models/low/wheel_low1.mdl" },
	{ id = "mic1", code = "MIC", n = 1, model = "models/mic/wheel_mic1.mdl" },
	{ id = "mic2", code = "MIC", n = 2, model = "models/mic/wheel_mic2.mdl" },
	{ id = "mod1", code = "MOD", n = 1, model = "models/mod/wheel_mod1.mdl" },
	{ id = "mod2", code = "MOD", n = 2, model = "models/mod/wheel_mod2.mdl" },
	{ id = "mom1", code = "MOM", n = 1, model = "models/mom/wheel_mom1.mdl" },
	{ id = "mom2", code = "MOM", n = 2, model = "models/mom/wheel_mom2.mdl" },
	{ id = "tsw1", code = "TSW", n = 1, model = "models/tsw/wheel_tsw1.mdl" },
	{ id = "tsw2", code = "TSW", n = 2, model = "models/tsw/wheel_tsw2.mdl" },
	{ id = "tsw3", code = "TSW", n = 3, model = "models/tsw/wheel_tsw3.mdl" },
}

 
T.RimPrice = 8000

do
	local options = {}

	for _, r in ipairs(T.Rims) do
		options[#options + 1] = {
			id = r.id, name = ("Jantes %s %d"):format(r.code, r.n),
			help = "Un jeu de quatre jantes, à la taille des roues montées.",
			effects = { rimModel = { value = r.model } },
			price = T.RimPrice,
		}
	end

	T.Slots[#T.Slots + 1] = {
		id = "rims", family = "tyres", kind = "choice",
		carScaled = true,         
		name = "Modèle de jantes",
		icon = "tuning_wheels",
		help = "Changer le dessin des jantes. Ne change rien à la conduite.",
		options = options,
	}
end

 
 
 







for _, slot in ipairs(T.SlotsPrev or {}) do
	if slot.paintLayer or slot.ultraKey or slot.external then T.Slots[#T.Slots + 1] = slot end
end

T.SlotByID = {}
T.FamilyByID = {}

for i, slot in ipairs(T.Slots) do
	slot.order = i
	slot.maxGrade = slot.maxGrade or T.GOLD_GRADE

	 
	 
	slot.icon = slot.icon or ("tuning_" .. slot.id)
	T.SlotByID[slot.id] = slot

	if slot.kind == "choice" then
		slot.optionByID = {}

		for _, opt in ipairs(slot.options) do slot.optionByID[opt.id] = opt end
	end
end

for i, fam in ipairs(T.Families) do
	fam.order = i
	T.FamilyByID[fam.id] = fam
end

 
function T.SlotsOf(familyID)
	local out = {}

	for _, slot in ipairs(T.Slots) do
		if slot.family == familyID then out[#out + 1] = slot end
	end

	return out
end

