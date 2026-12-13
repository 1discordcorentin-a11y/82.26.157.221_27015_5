-- oink.industries
-- lua source: addons/mrp_pets/lua/mrp_pets/sh_config.lua





local C = {}
MRP_Pets.Config = C






C.Species = {}
C.SpeciesOrder = { "cat", "dog" }







C.Species.cat = {
	label = "Chat", article = "le chat", icon = "cat", defaultName = "Minou",
	model = "models/jeezy/animals/siamese_cat/siamese_cat.mdl",
	modelYaw = 0,            
	scale = 0.8,             
	walkSpeed = 38,          
	walkRate = 1.0,
	head = 24,               
	headBone = "Head",       
	 
	 
	skins = { "Siamois", "Gris ardoise", "Cuivré", "Crème", "Bleu nuit", "Sarcelle", "Vert sapin", "Tigré clair", "Tigré gris", "Bengal" },
	collars = { "Aucun", "Collier", "Collier clouté" },    
	headWear = { "Rien", "Nœud papillon", "Fleur" },       
	seq = {
		walk = "walk", idle = { "idle01", "idle02" }, eat = "headdown",
		standtosit = "standtosit", sitting = "sitting01", sittostand = "sittostand",
		sittolay = "sittolaydown", laying = "layingdown", laytosit = "laydowntosit",
		hindlegs = "hindlegs", hindlegsdown = "hindlegsdown",
	},
	seqTime = { standtosit = 0.5, sittostand = 0.5, sittolay = 0.8, laytosit = 0.8, hindlegs = 1, hindlegsdown = 1 },
	canLay = true,
	voice = { "jeezy/animals/cat/meow01.ogg", "jeezy/animals/cat/meow02.ogg" },
	petVoice = { "jeezy/animals/cat/meow01.ogg", "jeezy/animals/cat/meow02.ogg" },
	eatSounds = nil,
	voiceEvery = { 45, 120 },  
	pitch = { 95, 110 },
}



















C.Species.dog = {
	label = "Chien", article = "le chien", icon = "dog", defaultName = "Rex",
	model = "models/mrp_pets/dog/shepherd.mdl",
	modelYaw = 0,
	scale = 0.85,
	walkSpeed = 40,
	walkRate = 1.0,
	head = 38,
	headBone = "Bip01 Head",
	skins = { "Berger allemand" },
	collars = nil, headWear = nil,
	seq = {
		walk = "Walk", idle = { "idle", "look_left", "look_right", "idle_scratch" },
		sit = "idle_sit", sitDown = { 0, 0.3 }, sitHold = 0.45, sitUp = { 0.6, 1 },
		eat = "walk_sniff", eatAt = 0.2,
		pet = "idle_happypant",
	},
	seqTime = { sitDown = 1.27, sitUp = 1.7 },
	canLay = false,
	voice = { "mrp_pets/dog/bark01.ogg", "mrp_pets/dog/bark02.ogg", "mrp_pets/dog/bark03.ogg", "mrp_pets/dog/bark04.ogg" },
	petVoice = { "mrp_pets/dog/happy01.ogg" },
	eatSounds = { "mrp_pets/dog/eat01.ogg", "mrp_pets/dog/eat02.ogg", "mrp_pets/dog/eat03.ogg", "mrp_pets/dog/eat04.ogg" },
	voiceEvery = { 60, 150 },
	pitch = { 95, 105 },
}

 
function C.Of(species) return C.Species[species] or C.Species.cat end

C.BowlModel = "models/props/jeezy/catfood_bowl/catfood_bowl.mdl"
C.WaterModel = "models/props/jeezy/pet_waterbowl/pet_waterbowl.mdl"

C.TurnTime = 0.25        
C.MaxName = 20
















local GTA = {
	route = {
		{ pos = Vector(40, 400, -24), act = "eat", t = 10 },
		{ pos = Vector(40, 520, -24) },
		{ pos = Vector(40, 640, -24) },
		{ pos = Vector(-40, 700, -24) },
		{ pos = Vector(-80, 780, -32) },
		{ pos = Vector(-80, 960, -32) },
		{ pos = Vector(-120, 1040, -32), act = "lay", t = 45 },   
		{ pos = Vector(-40, 1080, -31) },
		{ pos = Vector(160, 1080, -32), act = "sit", t = 20 },    
		{ pos = Vector(200, 960, -32) },
		{ pos = Vector(160, 860, -32), act = "idle", t = 8 },
		{ pos = Vector(-40, 800, -32) },
		{ pos = Vector(-40, 700, -24) },
		{ pos = Vector(40, 640, -24) },
		{ pos = Vector(40, 520, -24) },
	},
	bowls = { Vector(40, 368, -24), Vector(66, 372, -24) },
	zone = Vector(60, 320, -24),    
}

C.Places = {
	modern = GTA, moody = GTA, vibrant = GTA, sharp = GTA,
	monochrome = GTA, seductive = GTA, regal = GTA, aqua = GTA,
	studio = {
		route = {
			{ pos = Vector(90, 30, -16), act = "eat", t = 10 },
			{ pos = Vector(45, 15, -16) },
			{ pos = Vector(-30, 30, -16) },
			{ pos = Vector(-90, 90, -16) },
			{ pos = Vector(-150, 90, -16), act = "lay", t = 45 },    
			{ pos = Vector(60, 210, -16), act = "sit", t = 20 },     
			{ pos = Vector(-60, 240, -16), act = "idle", t = 8 },
			{ pos = Vector(75, 120, -16) },
		},
		bowls = { Vector(90, 4, -16), Vector(116, 30, -16) },
		zone = Vector(100, 160, -16),    
	},
	classic = {
		route = {
			{ pos = Vector(180, 100, -16), act = "eat", t = 10 },
			{ pos = Vector(180, 172, -16) },
			{ pos = Vector(60, 180, -16) },
			{ pos = Vector(0, 180, -16) },
			{ pos = Vector(-90, 180, -16) },
			{ pos = Vector(-180, 165, -16), act = "lay", t = 45 },   
			{ pos = Vector(-90, 180, -16) },
			{ pos = Vector(-30, 150, -16) },
			{ pos = Vector(-30, 40, -16) },
			{ pos = Vector(-60, 30, -16), act = "sit", t = 20 },     
			{ pos = Vector(0, 60, -16) },
			{ pos = Vector(0, 180, -16), act = "idle", t = 8 },
			{ pos = Vector(60, 180, -16) },
			{ pos = Vector(180, 172, -16) },
		},
		bowls = { Vector(180, 79, -16), Vector(206, 105, -16) },
		zone = Vector(180, 20, -16),     
	},
}













 
C.Places.modern.nodes = {
		{ pos = Vector(40, 400, -24), act = "eat", t = 10, link = { 2, 15, 51, 53, 57, 58, 62, 64, 66, 70 } },
		{ pos = Vector(40, 520, -24), link = { 1, 3, 14, 15, 61, 62, 64 } },
		{ pos = Vector(40, 640, -24), link = { 2, 4, 13, 14, 15, 56, 60, 61, 63, 65, 67 } },
		{ pos = Vector(-40, 700, -24), link = { 3, 5, 12, 13, 14, 19, 50, 56, 60, 63 } },
		{ pos = Vector(-80, 780, -32), link = { 4, 12, 13, 19, 20, 22 } },
		{ pos = Vector(-80, 960, -32), link = { 7, 8, 12, 17, 18, 19, 20, 21 } },
		{ pos = Vector(-120, 1040, -32), act = "lay", t = 45, link = { 6, 8, 16, 17, 18, 20, 21, 23, 24 } },
		{ pos = Vector(-40, 1080, -31), link = { 6, 7, 17, 18, 21, 23, 24, 26, 27 } },
		{ pos = Vector(160, 1080, -32), act = "sit", t = 20, link = { 10, 23, 24, 26, 27, 30 } },
		{ pos = Vector(200, 960, -32), link = { 9, 11, 30, 31 } },
		{ pos = Vector(160, 860, -32), act = "idle", t = 8, link = { 10, 22, 25, 28, 29, 31 } },
		{ pos = Vector(-40, 800, -32), link = { 4, 5, 6, 13, 19, 20, 22, 50 } },
		{ pos = Vector(-40, 700, -24), link = { 3, 4, 5, 12, 14, 19, 50, 56, 60, 63 } },
		{ pos = Vector(40, 640, -24), link = { 2, 3, 4, 13, 15, 56, 60, 61, 63, 65, 67 } },
		{ pos = Vector(40, 520, -24), link = { 1, 2, 3, 14, 61, 62, 64 } },
		{ pos = Vector(-251, 1010, -32), link = { 7, 17, 18 } },
		{ pos = Vector(-203, 1058, -32), link = { 6, 7, 8, 16, 18 } },
		{ pos = Vector(-155, 1106, -32), link = { 6, 7, 8, 16, 17, 21 } },
		{ pos = Vector(-107, 834, -32), link = { 4, 5, 6, 12, 13, 20, 22 } },
		{ pos = Vector(-91, 898, -32), link = { 5, 6, 7, 12, 19, 21 } },
		{ pos = Vector(-43, 1010, -32), link = { 6, 7, 8, 18, 20 } },
		{ pos = Vector(21, 818, -32), link = { 5, 11, 12, 19, 25, 29 } },
		{ pos = Vector(21, 1042, -32), link = { 7, 8, 9, 24, 26, 27 } },
		{ pos = Vector(21, 1106, -32), link = { 7, 8, 9, 23, 26, 27 } },
		{ pos = Vector(85, 802, -32), link = { 11, 22, 29, 31 } },
		{ pos = Vector(85, 1042, -32), link = { 8, 9, 23, 24, 27 } },
		{ pos = Vector(85, 1106, -32), link = { 8, 9, 23, 24, 26, 30 } },
		{ pos = Vector(101, 866, -32), link = { 11, 29 } },
		{ pos = Vector(149, 802, -32), link = { 11, 22, 25, 28, 31 } },
		{ pos = Vector(197, 1026, -32), link = { 9, 10, 27, 31 } },
		{ pos = Vector(213, 898, -32), link = { 10, 11, 25, 29, 30 } },
		{ pos = Vector(-507, 370, -24), link = { 33, 34, 36, 37, 38, 40, 41, 42 } },
		{ pos = Vector(-507, 434, -24), link = { 32, 34, 36, 37, 38, 40, 41, 42 } },
		{ pos = Vector(-507, 498, -24), link = { 32, 33, 37, 38, 42 } },
		{ pos = Vector(-475, 258, -24), link = { 36, 37, 40, 41 } },
		{ pos = Vector(-459, 322, -24), link = { 32, 33, 35, 37, 38, 40, 41, 42, 44 } },
		{ pos = Vector(-443, 386, -24), link = { 32, 33, 34, 35, 36, 38, 40, 41, 42, 44 } },
		{ pos = Vector(-443, 450, -24), link = { 32, 33, 34, 36, 37, 40, 41, 42 } },
		{ pos = Vector(-395, 258, -24), link = { 40, 41, 44 } },
		{ pos = Vector(-395, 322, -24), link = { 32, 33, 35, 36, 37, 38, 39, 41, 42, 43, 44, 45 } },
		{ pos = Vector(-379, 386, -24), link = { 32, 33, 35, 36, 37, 38, 39, 40, 42, 43 } },
		{ pos = Vector(-379, 450, -24), link = { 32, 33, 34, 36, 37, 38, 40, 41 } },
		{ pos = Vector(-331, 258, -24), link = { 40, 41, 44 } },
		{ pos = Vector(-331, 322, -24), link = { 36, 37, 39, 40, 43, 45 } },
		{ pos = Vector(-267, 322, -24), link = { 40, 44, 46, 47 } },
		{ pos = Vector(-203, 306, -24), link = { 45, 47, 51 } },
		{ pos = Vector(-139, 306, -24), link = { 45, 46, 51, 53, 57 } },
		{ pos = Vector(-139, 418, -24), link = { 49, 53 } },
		{ pos = Vector(-139, 482, -24), link = { 48, 51 } },
		{ pos = Vector(-139, 674, -24), link = { 4, 12, 13, 60 } },
		{ pos = Vector(-91, 354, -24), link = { 1, 46, 47, 49, 52, 53, 55, 57, 58 } },
		{ pos = Vector(-75, 274, -24), link = { 51, 53, 57, 58, 59 } },
		{ pos = Vector(-75, 418, -24), link = { 1, 47, 48, 51, 52, 57 } },
		{ pos = Vector(-59, 146, -24), link = { 55, 58, 59 } },
		{ pos = Vector(-59, 210, -24), link = { 51, 54, 57, 58, 59 } },
		{ pos = Vector(-59, 642, -24), link = { 3, 4, 13, 14, 60, 63 } },
		{ pos = Vector(-27, 322, -24), link = { 1, 47, 51, 52, 53, 55, 58 } },
		{ pos = Vector(-11, 258, -24), link = { 1, 51, 52, 54, 55, 57, 59 } },
		{ pos = Vector(5, 146, -24), link = { 52, 54, 55, 58 } },
		{ pos = Vector(21, 706, -24), link = { 3, 4, 13, 14, 50, 56, 61, 63, 65, 67 } },
		{ pos = Vector(37, 578, -24), link = { 2, 3, 14, 15, 60, 62, 63 } },
		{ pos = Vector(69, 466, -24), link = { 1, 2, 15, 61, 64 } },
		{ pos = Vector(85, 690, -24), link = { 3, 4, 13, 14, 56, 60, 61, 65, 67, 71, 72 } },
		{ pos = Vector(101, 386, -24), link = { 1, 2, 15, 62, 66, 70 } },
		{ pos = Vector(133, 642, -24), link = { 3, 14, 60, 63, 67, 71 } },
		{ pos = Vector(149, 434, -24), link = { 1, 64, 70 } },
		{ pos = Vector(149, 706, -24), link = { 3, 14, 60, 63, 65, 71, 72 } },
		{ pos = Vector(181, 498, -24), link = { 69, 70, 71 } },
		{ pos = Vector(181, 562, -24), link = { 68, 71 } },
		{ pos = Vector(197, 386, -24), link = { 1, 64, 66, 68 } },
		{ pos = Vector(197, 626, -24), link = { 63, 65, 67, 68, 69 } },
		{ pos = Vector(213, 690, -24), link = { 63, 67 } },
}

 
C.Places.studio.nodes = {
		{ pos = Vector(90, 30, -16), act = "eat", t = 10, link = { 8, 17 } },
		{ pos = Vector(45, 15, -16), link = { 12 } },
		{ pos = Vector(-30, 30, -16), link = { 4, 11, 12, 13, 14 } },
		{ pos = Vector(-90, 90, -16), link = { 3, 5, 7, 11, 13, 14, 15 } },
		{ pos = Vector(-150, 90, -16), act = "lay", t = 45, link = { 4, 13, 14 } },
		{ pos = Vector(60, 210, -16), act = "sit", t = 20, link = { 7, 8, 11, 13, 14, 15, 16 } },
		{ pos = Vector(-60, 240, -16), act = "idle", t = 8, link = { 4, 6, 11, 13, 14, 15 } },
		{ pos = Vector(75, 120, -16), link = { 1, 6, 15, 16, 17 } },
		{ pos = Vector(-158, 190, -16), link = { 15 } },
		{ pos = Vector(-126, 30, -16), link = { 12 } },
		{ pos = Vector(-94, 158, -16), link = { 3, 4, 6, 7, 13, 14, 15 } },
		{ pos = Vector(-78, -18, -16), link = { 2, 3, 10, 13 } },
		{ pos = Vector(-30, 94, -16), link = { 3, 4, 5, 6, 7, 11, 12, 14, 15 } },
		{ pos = Vector(-30, 158, -16), link = { 3, 4, 5, 6, 7, 11, 13, 15, 17 } },
		{ pos = Vector(2, 222, -16), link = { 4, 6, 7, 8, 9, 11, 13, 14 } },
		{ pos = Vector(82, 270, -16), link = { 6, 8 } },
		{ pos = Vector(114, 174, -16), link = { 1, 8, 14 } },
}

 
C.Places.classic.nodes = {
		{ pos = Vector(180, 100, -16), act = "eat", t = 10, link = { 2, 14, 44 } },
		{ pos = Vector(180, 172, -16), link = { 1, 3, 13, 14 } },
		{ pos = Vector(60, 180, -16), link = { 2, 4, 5, 7, 8, 11, 12, 13, 14, 36 } },
		{ pos = Vector(0, 180, -16), link = { 3, 5, 7, 8, 9, 10, 11, 12, 13, 28, 31, 32, 35, 36 } },
		{ pos = Vector(-90, 180, -16), link = { 3, 4, 6, 7, 8, 12, 13, 28, 29, 31, 32, 35, 36 } },
		{ pos = Vector(-180, 165, -16), act = "lay", t = 45, link = { 5, 7, 8, 17, 19, 31 } },
		{ pos = Vector(-90, 180, -16), link = { 3, 4, 5, 6, 8, 12, 13, 28, 29, 31, 32, 35, 36 } },
		{ pos = Vector(-30, 150, -16), link = { 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 28, 31, 32, 35, 36 } },
		{ pos = Vector(-30, 40, -16), link = { 4, 8, 10, 11, 12, 25, 34, 36, 37, 40 } },
		{ pos = Vector(-60, 30, -16), act = "sit", t = 20, link = { 4, 8, 9, 11, 12, 25, 34, 36, 37 } },
		{ pos = Vector(0, 60, -16), link = { 3, 4, 8, 9, 10, 12, 13, 25, 34, 36, 37, 40 } },
		{ pos = Vector(0, 180, -16), act = "idle", t = 8, link = { 3, 4, 5, 7, 8, 9, 10, 11, 13, 28, 31, 32, 35, 36 } },
		{ pos = Vector(60, 180, -16), link = { 2, 3, 4, 5, 7, 8, 11, 12, 14, 36 } },
		{ pos = Vector(180, 172, -16), link = { 1, 2, 3, 13 } },
		{ pos = Vector(-289, -2, -16), link = { 16 } },
		{ pos = Vector(-289, 62, -16), link = { 15, 21, 25 } },
		{ pos = Vector(-289, 158, -16), link = { 6, 19 } },
		{ pos = Vector(-289, 350, -16), link = { 22, 26 } },
		{ pos = Vector(-257, 222, -16), link = { 6, 17 } },
		{ pos = Vector(-257, 286, -16), link = { 22, 23, 26 } },
		{ pos = Vector(-225, 46, -16), link = { 16, 25 } },
		{ pos = Vector(-225, 350, -16), link = { 18, 20, 23, 26, 29 } },
		{ pos = Vector(-193, 270, -16), link = { 20, 22, 24, 26 } },
		{ pos = Vector(-193, 414, -16), link = { 23, 26 } },
		{ pos = Vector(-161, 46, -16), link = { 9, 10, 11, 16, 21 } },
		{ pos = Vector(-161, 334, -16), link = { 18, 20, 22, 23, 24 } },
		{ pos = Vector(-145, 222, -16), link = { 31, 35 } },
		{ pos = Vector(-97, 270, -16), link = { 4, 5, 7, 8, 12, 29, 30, 31, 32, 35 } },
		{ pos = Vector(-97, 334, -16), link = { 5, 7, 22, 28, 30, 31, 32, 35 } },
		{ pos = Vector(-97, 398, -16), link = { 28, 29, 32, 33 } },
		{ pos = Vector(-49, 222, -16), link = { 4, 5, 6, 7, 8, 12, 27, 28, 29, 32, 35, 36 } },
		{ pos = Vector(-33, 286, -16), link = { 4, 5, 7, 8, 12, 28, 29, 30, 31, 35 } },
		{ pos = Vector(-33, 398, -16), link = { 30 } },
		{ pos = Vector(-17, -18, -16), link = { 9, 10, 11, 36, 37, 40 } },
		{ pos = Vector(14, 238, -16), link = { 4, 5, 7, 8, 12, 27, 28, 29, 31, 32, 36, 41 } },
		{ pos = Vector(30, 110, -16), link = { 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 31, 34, 35, 37 } },
		{ pos = Vector(46, -18, -16), link = { 9, 10, 11, 34, 36, 40, 44 } },
		{ pos = Vector(62, 286, -16), link = { 39, 41, 43 } },
		{ pos = Vector(62, 350, -16), link = { 38, 41 } },
		{ pos = Vector(110, -18, -16), link = { 9, 11, 34, 37, 42, 44 } },
		{ pos = Vector(126, 270, -16), link = { 35, 38, 39, 43 } },
		{ pos = Vector(158, 30, -16), link = { 40, 44 } },
		{ pos = Vector(174, 318, -16), link = { 38, 41 } },
		{ pos = Vector(206, -18, -16), link = { 1, 37, 40, 42 } },
}

C.Wander = {
	stopChance = 0.35,           
	favoriteChance = 0.7,        
	stops = { idle = { 5, 12 }, sit = { 10, 25 }, lay = { 25, 50 } },
	hunger = { 150, 300 },       
}

C.PetTime = 2.6          
C.PetCooldown = 3
C.GreetDelay = 3         

