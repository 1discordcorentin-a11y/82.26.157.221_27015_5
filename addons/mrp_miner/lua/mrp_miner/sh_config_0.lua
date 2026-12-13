-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_config.lua









local M = MRP_Miner

M.Privilege = "mrp_miner_manage"
M.JobCommand = "mineur"
 
 
M.PickaxeClass = "tfa_nmrih_pickaxe"
M.OldPickaxeClass = "mrp_miner_pickaxe"    
M.ToolClass = "mrp_miner_tool"    
M.KitClass = "mrp_miner_kit"      
M.UseRange = 120
M.HitRange = 85

M.Classes = {
	rock     = "mrp_miner_gisement",
	smelter  = "mrp_miner_four",
	press    = "mrp_miner_presse",
	packer   = "mrp_miner_emballeur",    
	crate    = "mrp_miner_caisse",       
	crusher  = "mrp_miner_broyeur",
	splitter = "mrp_miner_repartiteur",
	crucible = "mrp_miner_creuset",
	ingot    = "mrp_miner_lingot",
	hub      = "mrp_miner_centrale",
	filon    = "mrp_miner_filon",
	buyer    = "mrp_miner_negociant",
	sack     = "mrp_miner_sac",
	 
	 
	plant    = "mrp_miner_generatrice",
	pole     = "mrp_miner_poteau",
}

 
 
 
 
 
 

M.Ores = {
	 
	{ id = "iron",   name = "Fer",    price = 80,  level = 1, hits = 4,  smelt = 18, color = Color(150, 150, 160) },  
	{ id = "copper", name = "Cuivre", price = 100, level = 1, hits = 5,  smelt = 20, color = Color(196, 120, 80) },  
	{ id = "tin",    name = "Étain",  price = 130, level = 3, hits = 7,  smelt = 22, color = Color(120, 130, 140) },  
	 
	{ id = "silver", name = "Argent", price = 190, level = 8, hits = 10,  smelt = 26, color = Color(205, 210, 220) },
	{ id = "gold",   name = "Or",     price = 260, level = 14, hits = 14,  smelt = 30, color = Color(230, 185, 70) },  
	{ id = "cobalt", name = "Cobalt", price = 340, level = 20, hits = 20, smelt = 36, color = Color(70, 110, 190) },  
}

 
 
M.STONE = 0
M.StoneMaterial = "models/industrial_mining/v2/stone"
 
 
 
 
M.COAL = -1
M.CoalMaterial = "models/industrial_mining/v5/coal_seam"    
 
 
M.StoneChance = { iron = 55, copper = 28, tin = 11, silver = 4, gold = 1.5, cobalt = 0.5 }

M.OreById = {}
for i, o in ipairs(M.Ores) do
	o.index = i
	M.OreById[o.id] = o
end

M.ORES = #M.Ores










M.OreLook = {
	iron   = { boost = 2.5, exp = 14, env = Vector(0.30, 0.20, 0.15) },
	copper = { boost = 5, exp = 16, env = Vector(0.90, 0.50, 0.25) },
	tin    = { boost = 6, exp = 18, env = Vector(0.70, 0.75, 0.82) },
	silver = { boost = 12, exp = 20, env = Vector(1.30, 1.32, 1.38) },
	gold   = { boost = 12, exp = 18, env = Vector(1.50, 1.10, 0.40) },
	cobalt = { boost = 7, exp = 18, env = Vector(0.50, 0.75, 1.40) },
}

function M.Ore(index) return M.Ores[index] end







M.COAL_SLOT = #M.Ores + 1
M.SLOTS = #M.Ores + 1
local COAL_LOOK = { id = "coal", name = "Charbon", color = Color(58, 58, 64) }
function M.Slot(i) return M.Ores[i] or (i == M.COAL_SLOT and COAL_LOOK) or nil end

 
 
 
 

local DIR = "models/industrial_mining/"

 
 
 
 
 
 
M.Models = {
	smelter   = DIR .. "v5/smelter.mdl",     
	press     = DIR .. "v5/press.mdl",       
	crusher   = DIR .. "v5/crusher.mdl",     
	splitter  = DIR .. "v5/splitter.mdl",    
	hub       = DIR .. "v5/hub.mdl",
	raw       = DIR .. "v5/ore_chunks.mdl",  
	rubble    = DIR .. "v5/rubble.mdl",      
	packer    = DIR .. "v5/packer.mdl",      
	crate     = DIR .. "v5/crate.mdl",       
	buyer     = "models/player/group03/male_04.mdl",
	plant     = DIR .. "v5/plant.mdl",       
	pole      = DIR .. "v5/pole.mdl",
}

function M.Model(stage, index)
	 
	local o = M.Ores[index] or M.Ores[1]
	return DIR .. stage .. "_" .. o.id .. ".mdl"    
end

 
 
 

M.R_READY, M.R_DEPLETED = 0, 1

 
M.S_OFF, M.S_WORKING, M.S_READY = 0, 1, 2
 
 
M.S_NOPOWER = 3

 
M.Placeable = {
	rock    = { class = M.Classes.rock,    name = "Gisement" },
	crusher = { class = M.Classes.crusher, name = "Concasseur" },
	smelter = { class = M.Classes.smelter, name = "Fonderie" },
	press   = { class = M.Classes.press,   name = "Presse à lingots" },
	splitter = { class = M.Classes.splitter, name = "Répartiteur" },
	hub     = { class = M.Classes.hub,     name = "Centrale de tri" },
	packer  = { class = M.Classes.packer,  name = "Emballeur" },
	buyer   = { class = M.Classes.buyer,   name = "Négociant en métaux" },
	part    = { class = "prop_dynamic",    name = "Pièce de raccord" },
	coal    = { class = M.Classes.rock,    name = "Gisement de charbon" },
	plant   = { class = M.Classes.plant,   name = "Centrale à charbon" },
	pole    = { class = M.Classes.pole,    name = "Poteau électrique" },
}

M.PlaceOrder = { "rock", "crusher", "smelter", "press", "buyer" }























local function E(x, y, z) return Vector(-y, x, z or 0) end

 
local MARK = { pipe = 10, belt = 18.5, hopper = 78, pour = 20, presstop = 92, crusher_in = 92, ingot = 30 }

local function P(x, y, dir, type) return { pos = E(x, y, 0), dir = dir + 90, type = type, z = MARK[type] or 10 } end

local PIPE_Z, BELT_Z = 10, 18.5

 
local function arc(c, r, a0, a1, z)
	local out = {}
	for k = 0, 8 do
		local a = math.rad(a0 + (a1 - a0) * k / 8)
		out[#out + 1] = E(c + r * math.cos(a), c + r * math.sin(a), z)
	end
	return out
end

local function line(x, z0, z1) return { E(-x, 0, z0), E(x, 0, z1 or z0) } end

 
local function turn(z)
	local out = { E(32, 0, z) }
	for _, p in ipairs(arc(27, 27, 270, 180, z)) do out[#out + 1] = p end
	out[#out + 1] = E(0, 32, z)
	return out
end









M.Parts = {
	{ id = "pipe_24",        name = "Tuyau 24",   sub = "Tuyau droit",  ports = { P(-12, 0, 180, "pipe"), P(12, 0, 0, "pipe") }, track = line(12, PIPE_Z) },
	{ id = "pipe_48",        name = "Tuyau 48",   sub = "Tuyau droit",  ports = { P(-24, 0, 180, "pipe"), P(24, 0, 0, "pipe") }, track = line(24, PIPE_Z) },
	{ id = "pipe_96",        name = "Tuyau 96",   sub = "Tuyau droit",  ports = { P(-48, 0, 180, "pipe"), P(48, 0, 0, "pipe") }, track = line(48, PIPE_Z) },
	{ id = "pipe_elbow",     name = "Coude 90°",  sub = "Tuyau",        ports = { P(16, 0, 0, "pipe"), P(0, 16, 90, "pipe") }, track = arc(16, 16, 270, 180, PIPE_Z) },
	 
	 
	 
	{ id = "pipe_collector", hidden = true, name = "Collecteur", sub = "Sous la fonderie", ports = { P(0, 0, 90, "pour"), P(0, -12, -90, "pipe") },
	  track = { E(0, 0, 17), E(0, 0, PIPE_Z), E(0, -12, PIPE_Z) } },
	{ id = "conveyor_64",    name = "Tapis 64",   sub = "Convoyeur",    ports = { P(-32, 0, 180, "belt"), P(32, 0, 0, "belt") }, track = line(32, BELT_Z) },
	{ id = "conveyor_128",   name = "Tapis 128",  sub = "Convoyeur",    ports = { P(-64, 0, 180, "belt"), P(64, 0, 0, "belt") }, track = line(64, BELT_Z) },
	{ id = "conveyor_rise",  name = "Rampe de fonderie", sub = "Tapis montant, vers la fonderie ou la centrale", ports = { P(-56, 0, 180, "belt"), P(56, 0, 0, "hopper") }, track = line(56, BELT_Z, 76.5) },
	 
	 
	 
	{ id = "conveyor_turn",  name = "Tapis d'angle", sub = "Convoyeur 90°", flowIn = 2, ports = { P(32, 0, 0, "belt"), P(0, 32, 90, "belt") }, track = turn(BELT_Z) },
	 
	 
	 
	{ id = "pipe_press",     name = "Colonne de presse", sub = "Col de cygne, derrière la presse", ports = { P(0, 0, -90, "presstop"), P(0, 38, 90, "pipe") },
	  track = { E(0, 21, 50), E(0, 21, 60), E(0, 22.3, 63.2), E(0, 25.5, 64.5), E(0, 28.7, 63.2), E(0, 30, 60), E(0, 30, 15), E(0, 31.5, 11.5), E(0, 35, PIPE_Z), E(0, 38, PIPE_Z) } },
	 
	 
	{ id = "conveyor_rise_c", name = "Rampe de concasseur", sub = "Vers la trémie du concasseur", ports = { P(-68, 0, 180, "belt"), P(68, 0, 0, "crusher_in") }, track = line(68, BELT_Z, 90.5) },
}

M.BeltZ = BELT_Z

 
M.Ports = {
	 
	 
	 
	crusher = { P(0, -37.5, -90, "belt"), P(0, 10, 90, "crusher_in") },
	 
	hub     = { P(36, 0, 0, "belt"), P(0, 36, 90, "belt"), P(0, -36, -90, "belt") },
	 
	splitter = { P(-24, 0, 180, "belt"), P(24, 0, 0, "belt"), P(0, 24, 90, "belt"), P(0, -24, -90, "belt") },
	smelter = { P(-36, 0, 180, "hopper"), P(0, -45, -90, "pipe") },  
	 
	press   = { P(0, 0, 90, "presstop"), P(0, -36, -90, "ingot") },
	 
	packer  = { P(0, 14, 90, "ingot") },
	 
	plant   = { P(-90, -5, 180, "hopper") },
}

 
 
M.MachinePoints = {
	 
	crusher = { { E(0, -24, BELT_Z), E(0, -37.5, BELT_Z) }, { E(0, 10, 90.5), E(0, 3, 80), E(0, 0, 62) } },
	 
	hub     = { { E(28.5, 0, BELT_Z), E(36, 0, BELT_Z) }, { E(0, 28.5, BELT_Z), E(0, 36, BELT_Z) }, { E(0, -28.5, BELT_Z), E(0, -36, BELT_Z) } },
	 
	smelter = { { E(-36, 0, 76.5), E(-30, 0, 66), E(-28, 0, 60) }, { E(0, -31, 20.5), E(0, -33, 16.5), E(0, -33, PIPE_Z), E(0, -45, PIPE_Z) } },
	 
	press   = { { E(0, 21, 50), E(0, 21, 45) } },
	 
	plant   = { { E(-90, -5, 76.5), E(-86, -5, 70), E(-83.3, -5, 62) } },
}






 
 
M.BoulderScale, M.BoulderMin = 2.2, 0.9
M.FilonScale = 0.24

M.MOULDS = 3
 
 
M.IngotScale = 1

function M.IngotModel(index)
	local o = M.Ores[index] or M.Ores[1]
	return "models/industrial_mining/v2/ingot_" .. o.id .. "_b.mdl"
end
M.PourTime = 2.5    
M.MouldPos = { E(-10, -1, 32.3), E(0, -1, 32.3), E(10, -1, 32.3) }

M.E = E      








 
M.Anchors = M.Anchors or {}
M.Anchors.pole = M.Anchors.pole or { wires = { E(0, -18, 150), E(0, 0, 150), E(0, 18, 150) }, drop = E(0, 0, 138) }
M.Anchors.plant = M.Anchors.plant or { line = { E(60, 30, 150), E(60, 38, 150), E(60, 46, 150) }, drop = E(60, 38, 140),
	fx = { smoke = E(-20, 30, 225), fire = E(-20, -32, 30) } }

function M.Rot2(v, yaw)
	local r = math.rad(yaw)
	local c, s = math.cos(r), math.sin(r)
	return Vector(v.x * c - v.y * s, v.x * s + v.y * c, 0)
end

 
 
function M.SnapPose(tpos, tyaw, theirs, mine)
	local at = tpos + M.Rot2(theirs.pos, tyaw)
	local yaw = tyaw + theirs.dir + 180 - mine.dir
	local pos = at - M.Rot2(mine.pos, yaw)
	return Vector(pos.x, pos.y, tpos.z), math.NormalizeAngle(yaw)
end

 
M.SplitOrder = { 2, 3, 4, 0 }
M.SplitName = { [0] = "bloqué", [2] = "tout droit", [3] = "à gauche", [4] = "à droite" }

 
 
 
 
M.Attach = {}

 
function M.IsBelt(variant)
	local part = M.Parts[variant]
	return part ~= nil and string.StartWith(part.id, "conveyor")
end

 
function M.BeltInPort(variant, dir)
	local base = (M.Parts[variant] and M.Parts[variant].flowIn) or 1
	if dir == -1 then return base == 1 and 2 or 1 end
	return base
end

function M.PartModel(id) return "models/industrial_mining/v5/" .. id .. ".mdl" end

function M.PortsOf(kind, variant)
	if kind == "part" then return M.Parts[variant] and M.Parts[variant].ports end
	return M.Ports[kind]
end

 
function M.ClampVariant(kind, variant)
	variant = math.floor(tonumber(variant) or 1)
	if kind == "rock" then return math.Clamp(variant, 0, M.ORES) end
	if kind == "part" then return math.Clamp(variant, 1, #M.Parts) end
	return 1
end

function M.OreName(index)
	if index == M.STONE then return "Pierre" end
	if index == M.COAL then return "Charbon" end
	local o = M.Ores[index]
	return o and o.name or "?"
end

function M.PlaceModel(kind, variant)
	if kind == "rock" then return M.Model("rock", variant) end
	if kind == "coal" then return M.Model("rock", 1) end       
	if kind == "part" then return M.PartModel((M.Parts[variant] or M.Parts[1]).id) end
	return M.Models[kind]
end

 
 
 

function M.IsMiner(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == M.JobCommand
end

 
 
function M.IsPickaxe(class)
	return class == "mrp_miner_pioche" or class == M.PickaxeClass
end

function M.HoldingPickaxe(ply)
	if not IsValid(ply) then return false end
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and M.IsPickaxe(wep:GetClass())
end

