-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/sh_config.lua








local B = MRP_BTP

B.Privilege = "mrp_btp_manage"
B.JobCommand = "ouvrier"

B.Classes = {
	dalle    = "mrp_btp_dalle",
	tas      = "mrp_btp_tas",
	decharge = "mrp_btp_decharge",
	mur      = "mrp_btp_mur",
	palette  = "mrp_btp_palette",
	stock    = "mrp_btp_stock",
	ferraille = "mrp_btp_ferraille",
	tranchee = "mrp_btp_tranchee",
	prefa    = "mrp_btp_prefa",
	tableau  = "mrp_btp_tableau",
}

 
B.PostClasses = { "mrp_btp_dalle", "mrp_btp_tas", "mrp_btp_mur", "mrp_btp_ferraille", "mrp_btp_tranchee", "mrp_btp_prefa" }

 
 
 
 
 
 

B.Tools = {
	sledge  = "mrp_btp_masse",       
	spade   = "mrp_btp_pelle",       
	hammer  = "mrp_btp_marteau",     
	saw     = "mrp_btp_disqueuse",   
}

 
B.ToolByClass = {}
for key, class in pairs(B.Tools) do B.ToolByClass[class] = key end

 
B.LegacyTools = { "tfa_nmrih_sledge", "tfa_nmrih_spade", "tfa_nmrih_bcd", "tfa_nmrih_asaw" }

 
B.JobTools = { B.Tools.sledge, B.Tools.hammer, B.Tools.saw, B.Tools.spade }

 
 
 

 
B.S_IDLE    = 0    
B.S_ORDERED = 1    
B.S_DONE    = 2    





B.Kinds = {
	dalle = { order = "Casser la dalle", object = "Dalle", icon = "tool", tool = "sledge", verb = "Masse sur le carreau qui brille" },
	tas   = { order = "Évacuer les débris", object = "Tas", icon = "box", verb = "Chargeuse, camion-benne, décharge" },
	mur   = { order = "Monter un mur", object = "Mur", icon = "layers", tool = "hammer", verb = "Parpaings de la palette, puis marteau" },
	ferraille = { order = "Recéper les fers", object = "Semelle", icon = "tool", tool = "saw", verb = "Disqueuse sur le trait qui brille" },
	tranchee = { order = "Creuser la tranchée", object = "Tranchée", icon = "tool", tool = "spade", verb = "Pelle dans le tronçon qui brille" },
	prefa    = { order = "Préfabriquer des parpaings", object = "Atelier", icon = "box", tool = "hammer", verb = "Bétonnière, moule, marteau" },
}

B.KindOrder = { "dalle", "tas", "mur", "ferraille", "tranchee", "prefa" }

 
 
 

B.Models = {
	dalle    = "models/hunter/blocks/cube2x2x025.mdl",
	tableau  = "models/hunter/plates/plate1x2.mdl",
	pole     = "models/props_c17/signpole001.mdl",
	tas      = "models/props_debris/concrete_debris128pile001a.mdl",
	scoop    = "models/props_debris/concrete_debris128pile001b.mdl",    
	load     = "models/props_debris/concrete_floorpile01a.mdl",         
	decharge = "models/props_junk/trafficcone001a.mdl",       
	palette  = "models/props_junk/wood_pallet001a.mdl",
	stock    = "models/props_junk/wood_pallet001a.mdl",
	block    = "models/hunter/blocks/cube025x05x025.mdl",
	semelle  = "models/hunter/blocks/cube05x3x05.mdl",
	rebar    = "models/props_debris/rebar001c_64.mdl",
	rebarCut = "models/props_debris/rebar001a_32.mdl",
	 
	mixer    = "models/modernlyrp/btp/v1/betonniere_chassis.mdl",
	mixerDrum = "models/modernlyrp/btp/v1/betonniere_cuve.mdl",
	mixerWhole = "models/gta4/props/roadside/works/bm_cementmixer.mdl",   
	stand    = "models/hunter/blocks/cube05x05x05.mdl",
	 
	debris   = {
		"models/props_debris/concrete_chunk03a.mdl",
		"models/props_debris/concrete_chunk05g.mdl",
		"models/props_debris/concrete_chunk09a.mdl",
	},
}

B.Materials = {
	dalle   = "phoenix_storms/concrete1",
	tableau = "phoenix_storms/metalset_1-2",
}

B.Sounds = {
	hit     = { "physics/concrete/concrete_impact_hard1.wav", "physics/concrete/concrete_impact_hard2.wav", "physics/concrete/concrete_impact_hard3.wav" },
	crack   = { "physics/concrete/concrete_break2.wav", "physics/concrete/concrete_break3.wav" },
	shatter = "physics/concrete/concrete_break2.wav",
	rumble  = "ambient/materials/rock3.wav",
	order   = "buttons/bell1.wav",
	 
	 
	scoop   = { "physics/concrete/rock_impact_hard1.wav", "physics/concrete/rock_impact_hard4.wav" },
	scrape  = "physics/concrete/rock_scrape_rough_loop1.wav",
	pour    = { "physics/concrete/boulder_impact_hard1.wav", "physics/concrete/boulder_impact_hard2.wav", "physics/concrete/boulder_impact_hard3.wav" },
	rockfall = { "ambient/materials/rock1.wav", "ambient/materials/rock2.wav", "ambient/materials/rock3.wav", "ambient/materials/rock4.wav" },
	deliver = "ambient/materials/rock5.wav",
	take    = "physics/concrete/concrete_block_impact_hard1.wav",
	lay     = { "physics/concrete/concrete_block_impact_hard2.wav", "physics/concrete/concrete_block_impact_hard3.wav" },
	align   = { "physics/concrete/concrete_impact_soft1.wav", "physics/concrete/concrete_impact_soft2.wav", "physics/concrete/concrete_impact_soft3.wav" },
	collapse = "physics/concrete/concrete_break3.wav",
	pallet  = "physics/wood/wood_box_impact_hard3.wav",
	dig     = { "physics/surfaces/sand_impact_bullet1.wav", "physics/surfaces/sand_impact_bullet2.wav", "physics/surfaces/sand_impact_bullet3.wav", "physics/surfaces/sand_impact_bullet4.wav" },
	digDeep = { "player/footsteps/dirt1.wav", "player/footsteps/dirt2.wav", "player/footsteps/dirt3.wav", "player/footsteps/dirt4.wav" },
	pourIn  = { "physics/surfaces/sand_impact_bullet1.wav", "physics/surfaces/sand_impact_bullet3.wav" },
	water   = "ambient/water/water_splash1.wav",
	soup    = "ambient/water/water_splash3.wav",
	mixLoop = "ambient/machines/spin_loop.wav",
	mixOk   = "buttons/button14.wav",
	cast    = "physics/surfaces/sand_impact_bullet4.wav",
	demould = "physics/wood/wood_crate_break3.wav",
	rebarFall = { "physics/metal/metal_solid_impact_hard1.wav", "physics/metal/metal_solid_impact_hard4.wav", "physics/metal/metal_solid_impact_hard5.wav" },
}

 
 
 
 
 
 
 
 
 
 

B.Engins = {
	td_loader_glide = {
		role = "loader", name = "Chargeuse",
		 
		 
		mins = Vector(-153, -62, -57), maxs = Vector(198, 62, 92),
		boom = { 36.8, 23.7 },     
		bucket = { 160, -25 },     
		pivot = { 129.8, -39.2 },  
		heap = { 26, 14 },         
	},
	td_truck7_tipper_glide = {
		role = "tipper", name = "Camion-benne",
		mins = Vector(-196, -62, -49), maxs = Vector(192, 62, 92),
		hinge = { -171.24, -6.17 },                        
		bed = { xmin = -185, xmax = 30, y = 45, floor = 2, rim = 66 },   
	},
	td2_truck01_tipper_glide = {
		role = "tipper", name = "Camion-benne bâché",
		mins = Vector(-165, -56, -25), maxs = Vector(161, 56, 97),
		hinge = { -158.2, 6.74 },                          
		bed = { xmin = -160, xmax = 30, y = 45, floor = 21, rim = 83 },
	},
}

B.Engins.td_forklift_glide = {
	role = "forklift", name = "Chariot élévateur",
	mins = Vector(-53, -31, -42), maxs = Vector(97, 31, 64),
	 
	 
	fork = { x = 77, z = -29, reachX = 40, reachY = 40 },
}

B.ParcKinds = { chargeuse = "td_loader_glide", camion = "td_truck7_tipper_glide", camion2 = "td2_truck01_tipper_glide", chariot = "td_forklift_glide" }

local function rotAbout(c, a, p)
	local r = math.rad(a)
	local s, k = math.sin(r), math.cos(r)
	local x, z = p[1] - c[1], p[2] - c[2]
	return c[1] + x * k - z * s, c[2] + x * s + z * k
end

 
function B.BucketLocal(veh, arm)
	local def = B.Engins[veh:GetClass()]
	local x, z = rotAbout(def.boom, arm or veh:GetArmAngle(), def.bucket)
	return Vector(x, 0, z)
end






function B.HeapLocal(veh, arm, tool)
	local def = B.Engins[veh:GetClass()]
	local px, pz = rotAbout(def.boom, arm, def.pivot)
	local hx, hz = rotAbout({ 0, 0 }, arm + tool, def.heap)
	return Vector(px + hx, 0, pz + hz), arm + tool
end

 
 
 
 
B.BedReach = 95

 
function B.OverBed(truck, pos)
	local bed = B.Engins[truck:GetClass()].bed
	local l = truck:WorldToLocal(pos)
	return l.x >= bed.xmin - 30 and l.x <= bed.xmax + 30 and math.abs(l.y) <= bed.y + B.BedReach
		and l.z >= bed.floor - 10 and l.z <= bed.rim + 160
end

 
 
function B.BedLocal(veh, bx, bz, by, bed)
	local def = B.Engins[veh:GetClass()]
	local x, z = rotAbout(def.hinge, bed or veh:GetArmAngle(), { bx, bz })
	return Vector(x, by or 0, z)
end

function B.EnginRole(veh)
	local def = IsValid(veh) and B.Engins[veh:GetClass()]
	return def and def.role
end

B.NW_ENGIN = "mrpBTPEngin"     
B.NW_BLOCK = "mrpBTPBlock"     
B.NW_OUT   = "mrpBTPOut"       
B.NW_LOAD  = "mrpBTPLoad"      

 
 
 
 
 
 
 
 
 

B.GRID = 4
B.TILES = B.GRID * B.GRID

B.T_INTACT  = 0
B.T_CRACKED = 1
B.T_BROKEN  = 2

B.TileModel = "models/hunter/blocks/cube05x05x025.mdl"
B.TileJoint = 0.6      

function B.TileState(tiles, i)
	return bit.band(bit.rshift(tiles, 2 * i), 3)
end

function B.SetTileState(tiles, i, v)
	local mask = bit.lshift(3, 2 * i)
	return bit.bor(bit.band(tiles, bit.bnot(mask)), bit.lshift(v, 2 * i))
end

function B.TileLit(lit, i)
	return bit.band(bit.rshift(lit, i), 1) == 1
end

 
function B.TileGeometry(ent, i)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local size = (maxs.x - mins.x) / B.GRID
	local col, row = i % B.GRID, math.floor(i / B.GRID)
	return size, mins.x + size * (col + 0.5), mins.y + size * (row + 0.5)
end

 
function B.TileAt(ent, lx, ly)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local size = (maxs.x - mins.x) / B.GRID
	local col, row = math.floor((lx - mins.x) / size), math.floor((ly - mins.y) / size)
	if col < 0 or row < 0 or col >= B.GRID or row >= B.GRID then return nil end
	return row * B.GRID + col
end

 
function B.TilesProgress(tiles)
	local done = 0
	for i = 0, B.TILES - 1 do
		local s = B.TileState(tiles, i)
		if s == B.T_BROKEN then done = done + 1 elseif s == B.T_CRACKED then done = done + 0.5 end
	end
	return done / B.TILES
end

 
 
 
 
 
 

B.WALL_COLS = 4
B.WALL_ROWS = 4
B.WALL_SLOTS = B.WALL_COLS * B.WALL_ROWS

B.S_EMPTY   = 0
B.S_CROOKED = 1
B.S_ALIGNED = 2

 
B.BlockScale = 1.4
B.Block = { D = 12.36 * 1.4, L = 24.22 * 1.4, H = 12.36 * 1.4 }
B.BlockCenter = Vector(-5.93, 0, 5.93) * 1.4    

 
function B.SlotLocal(i)
	local row, col = math.floor(i / B.WALL_COLS), i % B.WALL_COLS
	local L, H = B.Block.L, B.Block.H
	local shift = (row % 2 == 0) and -L / 4 or L / 4
	return Vector(0, -B.WALL_COLS * L / 2 + L * (col + 0.5) + shift, H * (row + 0.5))
end

 
function B.NextSlot(slots)
	for i = 0, B.WALL_SLOTS - 1 do
		if B.TileState(slots, i) == B.S_EMPTY then return i end
	end
end

 
function B.WallProgress(slots)
	local done = 0
	for i = 0, B.WALL_SLOTS - 1 do
		local s = B.TileState(slots, i)
		if s == B.S_ALIGNED then done = done + 1 elseif s == B.S_CROOKED then done = done + 0.5 end
	end
	return done / B.WALL_SLOTS
end

 
function B.PalletBlockLocal(k)
	local layer, inLayer = math.floor((k - 1) / 6), (k - 1) % 6
	local cx, cy = inLayer % 3, math.floor(inLayer / 3)
	return Vector((cx - 1) * B.Block.D, (cy - 0.5) * B.Block.L, 4.2 + B.Block.H * (layer + 0.5))
end

 
 
 
 
 
 
 

B.REBARS = 8
B.RebarSpacing = 17
B.RebarLength = 64.6           
B.SemelleTop = 12.1

 
function B.RebarBase(i)
	return Vector(0, (i - (B.REBARS - 1) / 2) * B.RebarSpacing, B.SemelleTop)
end

 
function B.RebarMarkHeight(seed, i)
	local x = (seed * 1103515245 + (i + 1) * 12345) % 2147483648
	return 22 + (x % 1000) / 1000 * 26
end

function B.RebarMark(ent, i)
	return B.RebarBase(i) + Vector(0, 0, B.RebarMarkHeight(ent:GetSeed(), i))
end

function B.BitSet(mask, i) return bit.band(bit.rshift(mask, i), 1) == 1 end

 
function B.IsGrinding(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= B.Tools.saw or not wep.GetSawing then return false end
	return wep:GetSawing()
end

 
 
 
 
 
 
 

B.TRENCH_SEGS = 4
B.TrenchSeg = 40         
B.TrenchWidth = 36       
B.TrenchDepth = 38       

 
function B.TrenchSegLocal(i)
	return Vector(0, (i - (B.TRENCH_SEGS - 1) / 2) * B.TrenchSeg, 0)
end

 
function B.TrenchSegAt(lx, ly)
	if math.abs(lx) > B.TrenchWidth / 2 + 4 then return nil end
	local i = math.floor(ly / B.TrenchSeg + B.TRENCH_SEGS / 2)
	if i < 0 or i >= B.TRENCH_SEGS then return nil end
	return i
end

function B.TrenchDepthOf(ent, i)
	return ent["GetD" .. i] and ent["GetD" .. i](ent) or 0
end

 
 
 

B.P_POUR   = 0    
B.P_MIX    = 1    
B.P_READY  = 2    
B.P_SET    = 3    
B.P_DEMOULD = 4   

B.PREFA_BATCH = 4                  
B.Ingredients = {
	{ id = "sable",  name = "le sable" },
	{ id = "ciment", name = "le ciment" },
	{ id = "eau",    name = "l'eau" },
}

 
B.Recipes = { { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }

 
function B.MixNeedle(start, t, speed)
	return 0.5 + 0.5 * math.sin((t - start) * speed - math.pi / 2)
end








function B.Bulle(wall, t, speed)
	local phase = (IsValid(wall) and wall:EntIndex() or 0) * 1.7
	local x = (t + phase) * speed
	return math.sin(x) * 0.75 + math.sin(x * 2.3 + phase) * 0.25
end

 
 
B.NIVEAU_RETARD = 0.23

 
 
B.PrefaMixer = Vector(0, -38, 0)                           
B.MixerPivot = Vector(-0.11, 8.93, 38.76)                   
B.PrefaDrum  = B.PrefaMixer + B.MixerPivot                  
B.PrefaMould = Vector(0, 35, 8)
B.PrefaOut   = Vector(70, 35, 4)

 
 
 

function B.IsWorker(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == B.JobCommand
end

 
function B.PostName(ent)
	local kind = B.Kinds[ent.MRPBTPKind or ""]
	local letter = ent.GetLetter and ent:GetLetter() or ""
	return (kind and kind.object or "Poste") .. (letter ~= "" and (" " .. letter) or "")
end

