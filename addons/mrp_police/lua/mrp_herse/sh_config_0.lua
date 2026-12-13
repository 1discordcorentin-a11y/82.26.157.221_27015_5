-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_herse/sh_config.lua








local H = MRP_Herse
local ID = "mrp_herse"

H.Class = "mrp_herse_posee"
H.Weapon = "mrp_herse"
H.Privilege = "mrp_herse_admin"
H.ModelPath = "models/modernlyrp/police/herse.mdl"

 
 
 

H.Model = {
	N = 18,              
	L = 12,              
	THETA0 = 15,         
	THETA_PLIE = 80,     
	CAP = 2.6,           
	HALF_W = 2.35,       
}

local M = H.Model
local cos, rad = math.cos, math.rad

 
function H.HalfAt(theta) return M.N / 2 * M.L * cos(rad(theta)) end

M.HALF = H.HalfAt(M.THETA0)                  
M.REACH = M.HALF + M.CAP                     

H.DeployTime = 0.7       
H.FoldTime = 0.6         
H.HoldTime = 1.2         
H.UseRange = 110         

H.Sounds = {
	deploy = { "physics/metal/chain_impact_soft1.wav", "physics/metal/chain_impact_soft2.wav", "physics/metal/chain_impact_soft3.wav" },
	land = "physics/metal/metal_box_impact_hard2.wav",
	fold = "physics/metal/chain_impact_hard1.wav",
	hit = { "physics/metal/metal_solid_impact_bullet1.wav", "physics/metal/metal_solid_impact_bullet2.wav", "physics/metal/metal_solid_impact_bullet3.wav" },
	broken = "physics/metal/metal_box_break1.wav",
}

 
 
 

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(H.Privilege, "admin", "Herse de police : retirer les herses posées")
end

MRP.Settings.Addon(ID, "Herse de police",
	"La herse que la police pose en travers de la route : ce qu'elle crève, sa solidité, les retraits du staff.", "warning")

local function reg(def) MRP.Settings.Register(ID, def) end

local function staff(action)
	net.Start("mrp_herse.Staff")
		MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

MRP.Settings.Section(ID, "staff", "Herses posées",
	"La herse est rangée dans le coffre des véhicules de service : Inventaire > Dotations des véhicules (métiers et grades réglés là-bas).")

reg({ key = "staff_aimed", type = "action",
	label = "Retirer la herse visée",
	help = "Visez une herse posée : elle disparaît, sans délai pour son agent.",
	button = "Retirer", icon = "close",
	onClick = CLIENT and function() staff("aimed") end or nil })

reg({ key = "staff_all", type = "action",
	label = "Retirer toutes les herses",
	help = "Toutes les herses posées sur la carte disparaissent.",
	button = "Tout retirer", icon = "close", variant = "danger",
	onClick = CLIENT and function() staff("all") end or nil })

MRP.Settings.Section(ID, "general", "Herse")

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer la herse",
	help = "Décoché, plus aucune herse ne se pose et celles qui sont au sol ne crèvent plus rien." })

reg({ key = "spare_service", type = "bool", default = true,
	label = "Épargner les véhicules de service",
	help = "Les véhicules sortis d'une concession de service (police, secours…) passent sans dégât, quel que soit le conducteur." })

reg({ key = "spare_bulletproof", type = "bool", default = true,
	label = "Épargner les pneus pare-balles",
	help = "Une roue réglée « pare-balles » (outil Glide) passe sur les pointes sans éclater." })

reg({ key = "health", type = "number", default = 200, min = 20, max = 2000, decimals = 0,
	label = "Résistance aux tirs",
	help = "Dégâts avant que la herse casse. 200 : à peu près un chargeur de pistolet." })

reg({ key = "destroyed_cooldown", type = "number", default = 120, min = 0, max = 1800, decimals = 0,
	label = "Délai après destruction",
	help = "Secondes pendant lesquelles l'agent dont la herse a été détruite ne peut pas en reposer une." })

reg({ key = "alert_owner", type = "bool", default = true,
	label = "Prévenir l'agent",
	help = "L'agent qui a posé la herse reçoit une notification quand elle crève un véhicule ou qu'elle est détruite." })

reg({ key = "marker_range", type = "number", default = 1500, min = 0, max = 6000, decimals = 0,
	label = "Repère pour la police",
	help = "Distance, en unités, à laquelle les agents voient l'icône d'une herse à travers les murs. 0 : jamais." })

 
function H.Get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

function H.Enabled() return H.Get("enabled", true) ~= false end

 
function H.IsAgent(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP_Police and MRP_Police.EstAgent then return MRP_Police.EstAgent(ply) end
	return ply.isCP ~= nil and ply:isCP() == true
end

 
 
 

local function smooth(f) return f * f * (3 - 2 * f) end

 
function H.ThetaAt(start, fold, now)
	if start <= 0 then return fold and M.THETA_PLIE or M.THETA0 end

	local f = math.Clamp(((now or CurTime()) - start) / (fold and H.FoldTime or H.DeployTime), 0, 1)
	f = smooth(f)

	if fold then return M.THETA0 + (M.THETA_PLIE - M.THETA0) * f end

	return M.THETA_PLIE + (M.THETA0 - M.THETA_PLIE) * f
end

if CLIENT then
	local boneCache = setmetatable({}, { __mode = "k" })

	local function bonesOf(ent)
		local mdl = ent:GetModel()
		local c = boneCache[ent]
		if c and c.mdl == mdl then return c end

		c = { mdl = mdl, a = {}, b = {} }

		for i = 0, M.N - 1 do
			c.a[i] = ent:LookupBone("a" .. i)
			c.b[i] = ent:LookupBone("b" .. i)
		end

		c.e0, c.e1 = ent:LookupBone("bout0"), ent:LookupBone("bout1")
		c.ok = c.a[0] ~= nil and c.e1 ~= nil
		boneCache[ent] = c

		return c
	end

	local ang, vec = Angle(), Vector()

	 
	 
	 
	function H.ApplyFold(ent, theta)
		if ent.mrpHerseTheta == theta then return end

		local c = bonesOf(ent)
		if not c.ok then return end

		ent.mrpHerseTheta = theta

		local d = theta - M.THETA0
		local k = M.L * (cos(rad(theta)) - cos(rad(M.THETA0)))

		for i = 0, M.N - 1 do
			vec:SetUnpacked((i - (M.N - 1) / 2) * k, 0, 0)
			ang:SetUnpacked(0, d, 0)
			ent:ManipulateBonePosition(c.a[i], vec)
			ent:ManipulateBoneAngles(c.a[i], ang)
			ent:ManipulateBonePosition(c.b[i], vec)
			ang:SetUnpacked(0, -d, 0)
			ent:ManipulateBoneAngles(c.b[i], ang)
		end

		local e = M.N / 2 * k
		vec:SetUnpacked(-e, 0, 0)
		ent:ManipulateBonePosition(c.e0, vec)
		vec:SetUnpacked(e, 0, 0)
		ent:ManipulateBonePosition(c.e1, vec)
	end
end

 
 
 

H.ThrowGap = 40          
local STEP = 18          

local function ground(p, filter)
	local tr = util.TraceLine({
		start = p + Vector(0, 0, STEP + 8), endpos = p - Vector(0, 0, STEP + 8),
		filter = filter, mask = MASK_PLAYERSOLID_BRUSHONLY,
	})

	if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.7 then return nil end

	return tr.HitPos
end

 
 
 
 
 
function H.Placement(ply)
	if not IsValid(ply) then return nil, "" end

	local yaw = ply:EyeAngles().y
	local center = ground(ply:GetPos() + Angle(0, yaw, 0):Forward() * (H.ThrowGap + M.REACH), ply)
	if not center then return nil, "Pas de sol plat devant vous." end

	local axis = Angle(0, yaw, 0):Forward()
	local a = ground(center - axis * M.REACH, ply)
	local b = ground(center + axis * M.REACH, ply)

	if not (a and b) then return nil, "Sol trop inégal : une herse se pose à plat." end
	if math.abs(a.z - center.z) > STEP or math.abs(b.z - center.z) > STEP then return nil, "Sol trop inégal : une herse se pose à plat." end

	 
	local up = Vector(0, 0, 5)
	local cut = util.TraceLine({ start = a + up, endpos = b + up, filter = ply, mask = MASK_PLAYERSOLID_BRUSHONLY })
	if cut.Hit then return nil, "Un obstacle coupe la herse." end

	local mid = (a + b) / 2
	local pitch = -math.deg(math.atan2(b.z - a.z, M.REACH * 2))

	 
	mid.z = math.max(mid.z, center.z)

	return mid, Angle(pitch, math.NormalizeAngle(yaw), 0)
end

