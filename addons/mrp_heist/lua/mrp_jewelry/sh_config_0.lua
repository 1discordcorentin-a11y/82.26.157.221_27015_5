-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_jewelry/sh_config.lua












MRP_Jewelry = MRP_Jewelry or {}

local J = MRP_Jewelry

 
 
J.AdminNet = "mrp_jewelry.Admin"
local H = MRP_Heist

 
J.SYNC = "mrp_jewelry.state"

 
 
 

J.PHASE_IDLE     = 0    
J.PHASE_ACTIVE   = 1    
J.PHASE_COOLDOWN = 2    

 
 
 










J.Kinds = {
	case     = { label = "Vitrine",              wall = false, max = 12, class = "mrp_jewelry_case", tier = "case" },
	corner   = { label = "Vitrine d'angle",      wall = false, max = 6,  class = "mrp_jewelry_case", tier = "case" },
	fine     = { label = "Vitrine fine",         wall = false, max = 6,  class = "mrp_jewelry_case", tier = "fine" },
	wall     = { label = "Vitrine murale",       wall = true,  max = 6,  class = "mrp_jewelry_case", tier = "fine" },
	prestige = { label = "Vitrine de prestige",  wall = false, max = 1,  class = "mrp_jewelry_case", tier = "prestige" },
	clerk    = { label = "Bijoutier ou bijoutière", wall = false, max = 1, class = "mrp_jewelry_clerk", npc = true,
		 
		look = { policy = "player", suggest = { "models/player/mossman.mdl" } } },
	 
	 
	safe     = { label = "Coffre-fort",          wall = false, max = 1 },
	backdoor = { label = "Serrure de service (ancienne)", wall = true, max = 2 },    
	alarm    = { label = "Boîtier d'alarme",     wall = true,  max = 1 },
	camera   = { label = "Caméra",               wall = true,  max = 6, ceiling = true },
	panic    = { label = "Bouton d'alarme",      wall = true,  max = 1 },
}

 
 
J.KindOrder = { "case", "corner", "fine", "wall", "prestige", "clerk", "safe", "alarm", "camera", "panic" }

 
J.RequiredKinds = { "case", "clerk", "alarm" }








function J.Clerk(ent)
	if not IsValid(ent) then ent = ents.FindByClass("mrp_jewelry_clerk")[1] end

	local f = not IsValid(ent) or (MRP.PNJ and MRP.PNJ.GenreDe and MRP.PNJ.GenreDe(ent) == "f")

	if f then
		return { le = "la bijoutière", Le = "La bijoutière", il = "elle", Il = "Elle", lo = "la", e = "e", Nom = "Bijoutière" }
	end

	return { le = "le bijoutier", Le = "Le bijoutier", il = "il", Il = "Il", lo = "le", e = "", Nom = "Bijoutier" }
end

 
 
J.CaseKinds = { case = true, corner = true, fine = true, wall = true, prestige = true }

 
function J.TierOfKind(kind)
	local def = J.Kinds[kind]

	return def and def.tier or "case"
end

 
 
 









J.Pieces = {
	watch    = { label = "montre",          plural = "montres",          weight = 1, tier = "case" },
	ring     = { label = "bague",           plural = "bagues",           weight = 1, tier = "case" },
	bracelet = { label = "bracelet",        plural = "bracelets",        weight = 1, tier = "case" },
	necklace = { label = "collier",         plural = "colliers",         weight = 2, tier = "fine" },
	earrings = { label = "paire de boucles", plural = "paires de boucles", weight = 1, tier = "fine" },
	solitaire = { label = "bague solitaire", plural = "bagues solitaires", weight = 1, tier = "fine" },
	heart    = { label = "Cœur de Rockford", plural = "Cœur de Rockford", weight = 4, tier = "prestige", unique = true },
}

 
J.PieceOrder = { "heart", "necklace", "solitaire", "earrings", "watch", "ring", "bracelet" }

J.TierPieces = {
	case     = { "watch", "ring", "bracelet" },
	fine     = { "necklace", "earrings", "solitaire" },
	prestige = { "heart" },
}

J.TierLabel = {
	case = "Vitrine",
	fine = "Vitrine fine",
	prestige = "Vitrine de prestige",
}

 
function J.PiecesSummary(items)
	local parts = {}

	for _, key in ipairs(J.PieceOrder) do
		local n = items and items[key] or 0
		local def = J.Pieces[key]

		if n > 0 and def then
			if def.unique then
				parts[#parts + 1] = "le " .. def.label
			else
				parts[#parts + 1] = ("%d %s"):format(n, n > 1 and def.plural or def.label)
			end
		end
	end

	return #parts > 0 and table.concat(parts, ", ") or "vide"
end

 
 
 

J.GLASS_INTACT = 0    
J.GLASS_CUT    = 1    
J.GLASS_BROKEN = 2    

 
 
 

J.CLERK_IDLE  = 0    
J.CLERK_HELD  = 1    
J.CLERK_HIDE  = 2    
J.CLERK_AWAY  = 3    

 
 
 

J.GAME_LOCK  = 8     
J.GAME_ALARM = 9     
J.GAME_GLASS = 10    
J.GAME_LASER = 11    

 
 
 

J.CutterClass = "mrp_jewelry_cutter"    
J.CrowbarClass = "mrp_jewelry_crowbar"  

 
 
 









J.Models = {
	case     = "models/bijouterie/vitrine_comptoir.mdl",
	corner   = "models/bijouterie/vitrine_comptoir.mdl",    
	fine     = "models/bijouterie/vitrine_comptoir.mdl",    
	wall     = "models/bijouterie/vitrine_murale.mdl",
	prestige = "models/bijouterie/vitrine_colonne.mdl",     
	safe     = "models/bijouterie/coffre_fort.mdl",
	clerk    = "models/player/mossman.mdl",    
	backdoor = "models/keypad/wall_keypad.mdl",      
	alarm    = "models/security_alarm/wall_siren.mdl",         
	camera   = "models/modernlyrp/gtav/electrical/cctv_cam_06a.mdl",    
	panic    = "models/security_alarm/panic_button.mdl",       
}







J.LegacyModels = {
	case     = "models/jewelry_furniture/counter_straight.mdl",
	corner   = "models/jewelry_furniture/counter_corner.mdl",
	fine     = "models/jewelry_furniture/display_island.mdl",
	wall     = "models/jewelry_furniture/display_island.mdl",
	prestige = "models/jewelry_furniture/display_pedestal.mdl",
}

 
 
J.Skins = { case = 0, corner = 1, fine = 2, wall = 2, prestige = 0, safe = 0 }

 
J.BodyGlass   = "vitre"      
J.BodyStock   = "bijoux"     
J.BodyDoor    = "porte"      
J.BodyContent = "contenu"    

 
function J.IsPackModel(model)
	return isstring(model) and string.find(string.lower(model), "^models/bijouterie/") ~= nil
end

local validModel = {}

 
function J.ModelOf(kind)
	local model = J.Models[kind]
	if not model then return J.Models.alarm end

	if validModel[model] == nil then validModel[model] = util.IsValidModel(model) end
	if validModel[model] or not J.LegacyModels[kind] then return model end

	return J.LegacyModels[kind]
end







J.SurfaceAttachment = "display_surface"






 
J.GlassHeight = { case = 16, corner = 16, fine = 28, wall = 28, prestige = 22 }









J.GlassFrame = {
	prestige = { -12.6, 12.6, -12.6, 12.6, z = 43.43 },
}






J.GlassOutline = {
	corner = {
		{ -23.8, -23.3 }, { 23.3, -23.3 }, { 23.3, 23.3 }, { 0.6, 23.3 }, { 0.6, 0.6 }, { -23.8, 0.6 },
	},
}







J.Layout = {
	case     = { { -9, 9, -26, 26 } },
	corner   = { { -20, 20, -20, -3 }, { 4, 20, 4, 20 } },
	fine     = { { -14, 14, -28, 28 } },
	wall     = { { -14, 14, -28, 28 } },
	prestige = { { 0, 0, 0, 0 } },
}

J.FaceYaw = 180    

 
 
function J.GlassHeightOf(kind)
	if J.IsPackModel(J.ModelOf(kind)) then return 0 end

	return J.GlassHeight[kind] or J.GlassHeight.case
end






J.Look = {
	gold      = Color(255, 200, 90),
	silver    = Color(215, 222, 235),
	pearl     = Color(245, 240, 230),
	sapphire  = Color(60, 110, 255),
	emerald   = Color(40, 200, 130),
	ruby      = Color(230, 30, 70),
	glass     = Color(170, 215, 255, 34),
	glassEdge = Color(215, 235, 255, 110),
	frame     = Color(30, 28, 36, 255),
	laser     = Color(255, 40, 40, 220),
	glint     = Color(255, 250, 235),
	led       = Color(255, 30, 30),
	ink       = Color(40, 90, 255),
	cushion   = Color(70, 20, 40),
}












J.Stands = {
	ringbox  = { model = "models/jewelry_shop/display_ring_box.mdl",      jewel = Vector(0.15, 0, 2.4),  ang = Angle(0, 0, 0) },
	bust     = { model = "models/jewelry_shop/display_necklace_bust.mdl", jewel = Vector(1.2, 0, 17.5),  ang = Angle(-72, 0, 0) },
	earrings = { model = "models/jewelry_shop/display_earrings.mdl",      jewel = Vector(0.6, 0, 13),    ang = Angle(-90, 0, 0) },
}

J.PieceLooks = {
	watch     = { { model = "models/jewelry_shop/watch_luxury.mdl", yaw = 90 } },
	ring      = { { model = "models/jewelry_shop/ring_ruby.mdl", stand = "ringbox" },
	              { model = "models/jewelry_shop/wedding_bands.mdl" } },
	bracelet  = { { model = "models/jewelry_shop/bracelet_diamond.mdl" } },
	necklace  = { { model = "models/jewelry_shop/necklace_pendant.mdl", stand = "bust" } },
	earrings  = { { model = "models/jewelry_shop/earrings_pearl.mdl", stand = "earrings" } },
	solitaire = { { model = "models/jewelry_shop/ring_solitaire.mdl", stand = "ringbox" } },
}

 
 
J.JewelModels = {
	heart  = "models/crown_diamond/crown_diamond.mdl",
}

J.JewelMaterials = {
	gold    = "models/jewelry_furniture/gold",
	silver  = "models/jewelry_furniture/silver",
	ruby    = "models/jewelry_furniture/ruby",
	pearl   = "models/jewelry_furniture/pearl",
	diamond = "models/jewelry_furniture/diamond",
	dial    = "models/jewelry_furniture/dial",
	velvet  = "models/jewelry_furniture/velvet",
}

J.ShinyMaterial = "models/shiny"
J.LaserMaterial = "cable/redlaser"
J.GlintMaterial = "sprites/light_glow02_add"
J.InkParticle = "particle/particle_smokegrenade"

 
J.InkTint = Vector(0.4, 0.6, 1.35)
J.ShutterMaterial = "phoenix_storms/metalset_1-2"

 
 
 

J.MaxRobbers    = 6
J.MaxPerCase    = 12    
J.GlassHealth   = 3     

 
function J.UseRange()
	return H and H.UseRange or 96
end

