-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_balisage/sh_config.lua








local B = MRP_Balisage
local ID = "mrp_balisage"

B.Class = "mrp_balise"
B.Weapon = "mrp_balisage"
B.Privilege = "mrp_balisage_admin"

B.Reach = 160           
B.HoldTime = 0.8        
B.UseRange = 120        
B.RotStep = 45          

local WORKS = "models/gta4/props/roadside/works/"

 
 
B.Objets = {
	{ id = "cone", nom = "Cône", model = WORKS .. "bm_cone_1.mdl",
		mins = Vector(-8, -8, -2), maxs = Vector(7, 8, 26) },
	{ id = "barriere", nom = "Barrière de chantier", model = WORKS .. "cj_barrier_1.mdl",
		mins = Vector(-22, -37, -3), maxs = Vector(21, 37, 46) },
	{ id = "foule", nom = "Barrière anti-foule", model = WORKS .. "cj_fence_crowd.mdl",
		mins = Vector(-11, -48, 0), maxs = Vector(11, 49, 48) },
}

B.ModelOk = {}
for _, o in ipairs(B.Objets) do B.ModelOk[o.model] = o end

 
 
 

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(B.Privilege, "admin", "Balisage de police : retirer les cônes et barrières posés")
end

MRP.Settings.Addon(ID, "Balisage de police",
	"Cônes et barrières que la police pose pour barrer une route.", "warning")

local function reg(def) MRP.Settings.Register(ID, def) end

local function staff(action)
	net.Start("mrp_balisage.Staff")
		MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

MRP.Settings.Section(ID, "staff", "Objets posés",
	"L'outil « Balisage » est rangé dans le coffre des véhicules de service : Inventaire > Dotations des véhicules (métiers et grades réglés là-bas).")

reg({ key = "staff_aimed", type = "action",
	label = "Retirer l'objet visé",
	help = "Visez un cône ou une barrière posé : il disparaît.",
	button = "Retirer", icon = "close",
	onClick = CLIENT and function() staff("aimed") end or nil })

reg({ key = "staff_all", type = "action",
	label = "Retirer tout le balisage",
	help = "Tous les cônes et barrières posés sur la carte disparaissent.",
	button = "Tout retirer", icon = "close", variant = "danger",
	onClick = CLIENT and function() staff("all") end or nil })

MRP.Settings.Section(ID, "general", "Balisage")

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le balisage",
	help = "Décoché, plus rien ne se pose (ce qui est au sol reste)." })

reg({ key = "max", type = "number", default = 10, min = 1, max = 30, decimals = 0,
	label = "Objets par agent",
	help = "Au-delà, il faut en reprendre un ({touche:+use} maintenu) avant d'en poser un autre." })

function B.Get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

function B.Enabled() return B.Get("enabled", true) ~= false end
function B.Max() return math.floor(tonumber(B.Get("max", 10)) or 10) end

 
function B.IsAgent(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP_Police and MRP_Police.EstAgent then return MRP_Police.EstAgent(ply) end
	return ply.isCP ~= nil and ply:isCP() == true
end

 
function B.CountOf(ply)
	local n = 0
	for _, ent in MRP.EachOfClass(B.Class) do
		if ent.GetAgent and ent:GetAgent() == ply and not ent:IsMarkedForDeletion() then n = n + 1 end
	end
	return n
end

 
 
 

 
 
 
function B.Placement(ply, idx, rot)
	local o = B.Objets[idx]
	if not IsValid(ply) or not o then return nil, "" end

	local eye = ply:EyePos()
	local aim = ply:GetAimVector()

	local tr = util.TraceLine({ start = eye, endpos = eye + aim * B.Reach, filter = ply, mask = MASK_SOLID })
	local pos

	if tr.Hit and tr.HitNormal.z >= 0.7 then
		pos = tr.HitPos
	else
		 
		local from = tr.Hit and (tr.HitPos - aim * 16) or (eye + aim * B.Reach)
		local down = util.TraceLine({ start = from, endpos = from - Vector(0, 0, 120), filter = ply, mask = MASK_SOLID })

		if not down.Hit or down.HitNormal.z < 0.7 then return nil, "Visez le sol, devant vous." end

		pos = down.HitPos
	end

	if IsValid(tr.Entity) and tr.Entity:GetClass() == B.Class and tr.Hit and tr.HitNormal.z >= 0.7 then
		return nil, "Pas sur un autre objet."
	end

	 
	pos = pos - Vector(0, 0, o.mins.z)

	local yaw = math.NormalizeAngle(ply:EyeAngles().y + (rot or 0) * B.RotStep)
	local ang = Angle(0, yaw, 0)

	 
	 
	local r = math.max(-o.mins.x, o.maxs.x, -o.mins.y, o.maxs.y) * 0.6
	local hull = util.TraceHull({
		start = pos + Vector(0, 0, 4), endpos = pos + Vector(0, 0, 4),
		mins = Vector(-r, -r, 0), maxs = Vector(r, r, math.max(8, o.maxs.z - 8)),
		mask = MASK_SOLID,
	})

	if hull.Hit or hull.StartSolid then return nil, "Pas la place ici." end

	return pos, ang
end

