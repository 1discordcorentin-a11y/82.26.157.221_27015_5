-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_config.lua








local B = MRP_Bucheron

B.Privilege = "mrp_bucheron_manage"
B.JobCommand = "bucheron"
B.ChainsawClass = "mrp_bucheron_tronconneuse"    
 
 
B.HatchetClass = "mrp_bucheron_hachette"
B.AxeClass = "mrp_bucheron_hache"
B.ToolClasses = { B.HatchetClass, B.AxeClass, B.ChainsawClass }
B.LegacySaw = "tfa_nmrih_chainsaw"                
B.FuelAmmo = "gasoline"          

B.Classes = {
	tree    = "mrp_bucheron_arbre",
	log     = "mrp_bucheron_grume",
	trunk   = "mrp_bucheron_fut",
	mill    = "mrp_bucheron_scie",
	pallet  = "mrp_bucheron_palette",
	jerrican = "mrp_bucheron_jerrican",
	buyer   = "mrp_bucheron_acheteur",
	depot   = "mrp_bucheron_depot",
}

 
 
 

B.Models = {
	 
	 
	log      = "models/modernlyrp/bucheron/v2/grume.mdl",
	trunk    = "models/modernlyrp/bucheron/v2/fut.mdl",
	 
	 
	 
	mill     = "models/modernlyrp/bucheron/v5/scie.mdl",
	blade    = "models/props_junk/sawblade001a.mdl",
	motor    = "models/props_c17/trappropeller_engine.mdl",
	pallet   = "models/props_junk/wood_pallet001a.mdl",
	jerrican = "models/props_junk/gascan001a.mdl",
	plank    = "models/props_debris/wood_board06a.mdl",
	firewood = "models/modernlyrp/bucheron/v2/grume.mdl",
	buyer    = "models/player/group03/male_07.mdl",
	depot    = "models/player/group01/male_03.mdl",
}









B.MillSpecs = {
	["models/modernlyrp/bucheron/v5/scie.mdl"] = {
		axis = Vector(0, 1, 0), half = 80, table = 53, lateral = 0.4, side = 30, bone = "blade",
	},
}

 
 
 
 

B.Sounds = {
	crack  = "modernlyrp/bucheron/tree_crack_01.ogg",
	 
	 
	fall   = {
		{ path = "modernlyrp/bucheron/tree_fall_01.ogg", peak = 1.60 },
		{ path = "modernlyrp/bucheron/tree_fall_02.ogg", peak = 1.15 },
	},
	grapple = "modernlyrp/bucheron/grapple_01.ogg",    
	strap   = "modernlyrp/bucheron/strap_01.ogg",
	pour    = "modernlyrp/bucheron/fuel_pour_01.ogg",
	 
	 
	millIdle  = "modernlyrp/bucheron/scie_ralenti_02.wav",
	millCut   = "modernlyrp/bucheron/scie_coupe_02.wav",    
	millStart = "modernlyrp/bucheron/scie_demarrage_01.ogg",
	millStop  = "modernlyrp/bucheron/scie_arret_01.ogg",
}

 
function B.BiteSound()
	return "physics/wood/wood_solid_impact_bullet" .. math.random(1, 5) .. ".wav"
end

 
 
 

B.T_STANDING = 0
B.T_FALLING  = 1
B.T_STUMP    = 2
B.T_GROWING  = 3














B.TreeTypes = {
	{ id = "hetre",    name = "Hêtre",    model = "models/props_foliage/tree_deciduous_01a.mdl", scale = 1,    cx = -1, cy = -1,  radius = 10, trunk = 170, logs = 3, cut = 1 },
	{ id = "charme",   name = "Charme",   model = "models/props_foliage/tree_deciduous_03a.mdl", scale = 1.4,  cx = 3,  cy = 3,   radius = 16, trunk = 160, logs = 2, cut = 0.8 },
	{ id = "chene",    name = "Chêne",    model = "models/props_foliage/oak_tree01.mdl",         scale = 0.4,  cx = 2,  cy = -18, radius = 38, trunk = 150, logs = 4, cut = 1.5 },
	{ id = "peuplier", name = "Peuplier", model = "models/props_foliage/tree_poplar_01.mdl",     scale = 0.45, cx = -7, cy = -3,  radius = 7,  trunk = 200, logs = 3, cut = 0.9 },
}

B.TreeTypeById = {}
for i, t in ipairs(B.TreeTypes) do
	t.index = i
	B.TreeTypeById[t.id] = t
end

function B.TreeType(ent)
	return B.TreeTypes[IsValid(ent) and ent.GetKind and ent:GetKind() or 1] or B.TreeTypes[1]
end

 
function B.TrunkPos(tree)
	local t = B.TreeType(tree)
	return tree:LocalToWorld(Vector(t.cx, t.cy, 0))
end

B.CutHeight = 42       
B.ZoneAmp   = 15       
B.CutBand   = 34       
B.SawReach  = 90       







function B.ZoneZ(tree, t)
	local seed = tree:GetSeed()
	local s = B.Num("zone_speed")
	return B.CutHeight + B.ZoneAmp * (0.65 * math.sin(t * 1.15 * s + seed) + 0.35 * math.sin(t * 2.6 * s + seed * 1.7))
end

 
 
 

B.P_NONE     = 0
B.P_PLANKS   = 1
B.P_FIREWOOD = 2

B.Products = {
	[B.P_PLANKS]   = { key = "planks",   name = "Planches", unit = "paquet de planches", units = "paquets de planches" },
	[B.P_FIREWOOD] = { key = "firewood", name = "Bûches",   unit = "stère de bûches",    units = "stères de bûches" },
}

 
 
 

B.UseRange = 110

B.NW_TASK      = "mrpBucheronTask"
B.NW_TASKSTART = "mrpBucheronTaskA"
B.NW_TASKEND   = "mrpBucheronTaskB"
B.NW_TASKENT   = "mrpBucheronTaskE"

B.Gestures = {
	place = ACT_GMOD_GESTURE_ITEM_PLACE,
	give  = ACT_GMOD_GESTURE_ITEM_GIVE,
	drop  = ACT_GMOD_GESTURE_ITEM_DROP,
	use   = ACT_GMOD_GESTURE_BECON,
}

 
 
 

function B.IsLumberjack(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == B.JobCommand
end

 
function B.OwnerOf(ent)
	if not IsValid(ent) then return nil end
	if ent.CPPIGetOwner then
		local o = ent:CPPIGetOwner()
		if IsValid(o) then return o end
	end
	if ent.Getowning_ent then
		local o = ent:Getowning_ent()
		if IsValid(o) then return o end
	end
	return nil
end

 
function B.IsSawing(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= B.ChainsawClass or not wep.GetSawing then return false end
	return wep:GetSawing()
end

function B.Ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

