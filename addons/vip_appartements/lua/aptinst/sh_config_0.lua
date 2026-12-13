-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/sh_config.lua









AptInst.Config = AptInst.Config or {}
local C = AptInst.Config

 
C.Styles = {
	{ id = "modern",     name = "Moderne",    kind = "Duplex" },
	{ id = "moody",      name = "Tamisé",     kind = "Duplex" },
	{ id = "vibrant",    name = "Éclatant",   kind = "Duplex" },
	{ id = "sharp",      name = "Épuré",      kind = "Duplex" },
	{ id = "monochrome", name = "Monochrome", kind = "Duplex" },
	{ id = "seductive",  name = "Séduisant",  kind = "Duplex" },
	{ id = "regal",      name = "Royal",      kind = "Duplex" },
	{ id = "aqua",       name = "Aqua",       kind = "Duplex" },
	 
	{ id = "studio",     name = "Studio",     kind = "Studio" },
	 
	 
	{ id = "classic",    name = "Classique",  kind = "Deux pièces" },
}
 
 
C.KindDesc = {
	Duplex = "Deux niveaux, baie vitrée sur toute la ville, chambre à l'étage.",
	Studio = "Une pièce à vivre et son coin cuisine : l'essentiel pour commencer.",
	["Deux pièces"] = "Séjour lumineux, chambre et salle de bain, au cœur de la ville.",
}

 
C.DefaultStyle = "modern"

 
 
 
 
local GTA_VIEW = { pos = Vector(4, -4, 4), yaw = 0 }
C.SpawnViews = {
	modern = GTA_VIEW, moody = GTA_VIEW, vibrant = GTA_VIEW, sharp = GTA_VIEW,
	monochrome = GTA_VIEW, seductive = GTA_VIEW, regal = GTA_VIEW, aqua = GTA_VIEW,
	 
	studio = { pos = Vector(-40, -12, -12), yaw = 60 },    
	classic = { pos = Vector(-10, -12, -12), yaw = 125 },  
}

 
 
 
 
 
 
 
C.ArmoryModel = "models/mark2580/gtav/armory/armory_cabinet_01.mdl"
local GTA_ARMORY = { zone = Vector(-470, 410, -24) }  
C.ArmorySpots = {
	modern = GTA_ARMORY, moody = GTA_ARMORY, vibrant = GTA_ARMORY, sharp = GTA_ARMORY,
	monochrome = GTA_ARMORY, seductive = GTA_ARMORY, regal = GTA_ARMORY, aqua = GTA_ARMORY,
	 
	studio = { zone = Vector(-5, 214, -16), cabinet = { pos = Vector(-5, 263, 40.9), yaw = -90, scale = 0.9 } },
	 
	classic = { zone = Vector(114, 330, -16), cabinet = { pos = Vector(66.5, 330, 47.3), yaw = 0 } },
}

 
 
 
local GTA_HIFI = { zone = Vector(185, 910, -32) }
C.HifiSpots = {
	modern = GTA_HIFI, moody = GTA_HIFI, vibrant = GTA_HIFI, sharp = GTA_HIFI,
	monochrome = GTA_HIFI, seductive = GTA_HIFI, regal = GTA_HIFI, aqua = GTA_HIFI,
	studio = { zone = Vector(-168, 95, -16) },
	classic = { zone = Vector(-188, 180, -16) },
}

 
 
 
 
 
local GTA_WARDROBE = { zone = Vector(-433, 519, 114) }
C.WardrobeSpots = {
	modern = GTA_WARDROBE, moody = GTA_WARDROBE, vibrant = GTA_WARDROBE, sharp = GTA_WARDROBE,
	monochrome = GTA_WARDROBE, seductive = GTA_WARDROBE, regal = GTA_WARDROBE, aqua = GTA_WARDROBE,
}

 
 
 
 
 
local GTA_TATTOO = { zone = Vector(-446, 918, 114) }
C.TattooSpots = {
	modern = GTA_TATTOO, moody = GTA_TATTOO, vibrant = GTA_TATTOO, sharp = GTA_TATTOO,
	monochrome = GTA_TATTOO, seductive = GTA_TATTOO, regal = GTA_TATTOO, aqua = GTA_TATTOO,
}

 
C.PrepSpots = {
	modern = { zone = Vector(-460, 270, -24) }, moody = { zone = Vector(-460, 270, -24) },
	vibrant = { zone = Vector(-460, 270, -24) }, sharp = { zone = Vector(-460, 270, -24) },
	monochrome = { zone = Vector(-460, 270, -24) }, seductive = { zone = Vector(-460, 270, -24) },
	regal = { zone = Vector(-460, 270, -24) }, aqua = { zone = Vector(-460, 270, -24) },
	studio = { zone = Vector(95, 74, -16) },     
	classic = { zone = Vector(178, 302, -16) },  
}

 
 
 
local GTA_SAFE = { zone = Vector(-243, 1061, -32) }  
C.SafeSpots = {
	modern = GTA_SAFE, moody = GTA_SAFE, vibrant = GTA_SAFE, sharp = GTA_SAFE,
	monochrome = GTA_SAFE, seductive = GTA_SAFE, regal = GTA_SAFE, aqua = GTA_SAFE,
	studio = { zone = Vector(-103, -4, -16) },   
	classic = { zone = Vector(-275, 26, -16) },  
}













local GTA_DECO = {
	bar = { top = Vector(128, 532, 15.4), axis = Vector(0, -1, 0), at = 42, span = 66, depth = 56 },    
	trophy = { top = Vector(94, 919, -13.4), axis = Vector(1, 0, 0), at = 0, span = 88, depth = 46 },  
}
C.Deco = {
	modern = GTA_DECO, moody = GTA_DECO, vibrant = GTA_DECO, sharp = GTA_DECO,
	monochrome = GTA_DECO, seductive = GTA_DECO, regal = GTA_DECO, aqua = GTA_DECO,
	studio = {
		bar = { top = Vector(41, 74, 21.3), axis = Vector(1, 0, 0), at = 0, span = 44, depth = 44 },         
		trophy = { top = Vector(-238, 88, 66.1), axis = Vector(0, -1, 0), at = 0, span = 54, depth = 32 },   
	},
	classic = {
		bar = { top = Vector(113, 84, 16.8), axis = Vector(0, -1, 0), at = 0, span = 86, depth = 42 },       
		trophy = { top = Vector(-188, 114, 7.8), axis = Vector(1, 0, 0), at = 0, span = 82, depth = 36 },    
	},
}






local BAR = "models/mark2580/gtav/barstuff/"
C.BarSet = {
	{ model = BAR .. "Champ_bucket.mdl", t = -0.02, s = 0.18 },
	{ model = BAR .. "champ_flute.mdl", t = 0.12, s = -0.12, yaw = 30 },
	{ model = BAR .. "champ_flute.mdl", t = 0.18, s = 0.06, yaw = 200 },
	{ model = BAR .. "Cocktail.mdl", t = 0.32, s = -0.06 },
	{ model = BAR .. "TequSunrise.mdl", t = 0.41, s = 0.14 },
	{ model = BAR .. "martinishaker_closed.mdl", t = -0.2, s = -0.14 },
	{ model = BAR .. "Whiskey_Bottle.mdl", t = -0.31, s = 0.12, yaw = 40 },
	{ model = BAR .. "Bottle_Cognac.mdl", t = -0.42, s = -0.06, yaw = 110 },
	{ model = BAR .. "Bar_Limes.mdl", t = 0.06, s = -0.3 },
}










C.Drinks = {
	{ id = "sunrise", name = "Tequila Sunrise", desc = "Tequila, orange, un trait de grenadine. Le coucher de soleil dans un verre.", tint = Color(255, 150, 60), strength = 1, model = BAR .. "TequSunrise.mdl", hold = { scale = 0.7, grip = 3 } },
	{ id = "cosmo", name = "Cosmopolitan", desc = "Vodka, cranberry, citron vert. Pour faire bonne impression.", tint = Color(255, 90, 150), strength = 1, model = BAR .. "Cocktail.mdl", hold = { scale = 0.5, grip = 1.5 } },
	{ id = "champagne", name = "Champagne", desc = "Une coupe frappée, sortie du seau. On fête quoi, déjà ?", tint = Color(255, 225, 140), strength = 1, model = BAR .. "champ_flute.mdl", hold = { scale = 0.65, grip = -3 } },
	{ id = "whisky", name = "Whisky", desc = "Sec, sans glace. Celui qu'on garde pour les grandes occasions.", tint = Color(200, 120, 40), strength = 2, model = BAR .. "glass_11.mdl", hold = { scale = 0.9, grip = 0 } },
}
C.DrinkSips = 3           
C.DrinkCooldown = 5       
C.RoundCooldown = 120     
C.BarReach = 110          







local TRO = "models/aptinst/trophee/"
C.Trophies = {
	bank = {
		label = "banque", labels = "banques",
		{ at = 1, model = TRO .. "valuable_bar_small.mdl", yaw = 20 },
		{ at = 3, model = TRO .. "valuable_bar.mdl", scale = 0.8, yaw = -10 },
		{ at = 5, model = TRO .. "valuable_bar_small_stack.mdl", scale = 0.5 },
		{ at = 10, model = TRO .. "valuable_bar_small_stack_double.mdl", scale = 0.5 },
	},
	jewelry = {
		label = "bijouterie", labels = "bijouteries",
		{ at = 1, model = "models/jewelry_shop/display_ring_box.mdl" },
		{ at = 3, model = "models/jewelry_shop/watch_luxury.mdl", yaw = 15 },
		{ at = 5, model = "models/jewelry_shop/display_necklace_bust.mdl", scale = 0.7 },
		{ at = 10, model = "models/crown_diamond/crown_diamond.mdl", scale = 1.6 },
	},
}











C.HeistPreps = {
	{ id = "plans", name = "Plans des lieux", icon = "plan", currency = "money", value = 0.8,
		desc = "Les mini-jeux tournent 20 % moins vite : digicode et terminal de la banque, serrure, boîtier et lasers de la bijouterie." },
	{ id = "cameras", name = "Repérage des caméras", icon = "camera", currency = "money", value = true,
		desc = "Personne de l'équipe n'est reconnu par les caméras ni par les témoins, même à visage découvert." },
	{ id = "patrol", name = "Horaires de la patrouille", icon = "clock", currency = "money", value = 20,
		desc = "La police n'est prévenue que 20 secondes après l'alarme." },
	{ id = "electric", name = "Contact électricien", icon = "tool", currency = "money", value = 20,
		desc = "Banque : le courant reste coupé 20 secondes de plus. Bijouterie : le rideau blindé du Cœur tombe 20 secondes plus tard." },
}

 
 
 
 
 
 
 
C.SlotsByMap = {
	rp_rockford_v2b = { min = -6000, max = 6000, spacing = 2000, layers = { 5650, 6250 } },
}
 
C.SlotsDefault = { min = -6000, max = 6000, spacing = 2000, layers = { 5650, 6250 } }

 
C.SlotCheckMins = Vector(-880, -370, -70)
C.SlotCheckMaxs = Vector(430, 1285, 330)

 
C.ViewDistance = 2400

 
C.MeshChunk = 6000












C.ViewPoints = {
	 
	rp_rockford_mrp = { pos = Vector(-9713.7, -4206.6, 984.8), yaw = 0.7, rot = { duplex = -90.5 } },
}

 
 
 
 
C.WindowYaw = { studio = 31, classic = -123 }
C.WindowYawDefault = -52

 
function AptInst.ViewKey(style)
	return C.WindowYaw[style] and style or "duplex"
end

