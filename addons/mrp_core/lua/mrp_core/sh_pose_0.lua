-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_pose.lua


















MRP.Pose = MRP.Pose or {}

local P = MRP.Pose

P.NET = "mrp_core.Pose"

 
 
P.Privilege = "mrp_pose"

MRP.RegisterPrivilege(P.Privilege, "superadmin",
	"Ouvrir l'éditeur de pose (F7 par défaut) : poser, déplacer et retirer PNJ et entités")

 
P.DefaultRange = 1500

 
P.NearRange = 2100

 
P.MaxText = 96

 
P.MaxModel = 128
P.MaxBodygroups = 32

 
 
 

 
 
local function facingYaw(facing, eyePos, hitPos, eyeYaw)
	if facing == "eye" then return eyeYaw end
	if facing == "away" then return (hitPos - eyePos):Angle().y end

	 
	return (eyePos - hitPos):Angle().y
end

 
 
 
 
 
 
 
 
 
 
 
function P.Fit(rules, tr, eyePos, eyeYaw, mins, maxs, turn)
	rules = rules or {}

	if not tr or not tr.Hit or tr.HitSky then return nil, "Visez une surface." end

	local n = tr.HitNormal
	local surface = rules.surface or "floor"

	if surface == "any" then
		surface = n.z >= 0.7 and "floor" or (n.z <= -0.7 and "ceiling" or "wall")
	end

	mins = mins or Vector()
	maxs = maxs or Vector()
	turn = turn or 0

	local lift = rules.lift or 0
	local yaw = facingYaw(rules.facing, eyePos, tr.HitPos, eyeYaw or 0) + (rules.yaw or 0) + turn

	if surface == "floor" then
		if n.z < 0.7 then return nil, "Visez le sol." end

		return tr.HitPos + Vector(0, 0, -mins.z + lift), Angle(0, math.NormalizeAngle(yaw), 0)
	end

	if surface == "ceiling" then
		if n.z > -0.7 then return nil, "Visez le plafond." end

		return tr.HitPos - Vector(0, 0, maxs.z + lift), Angle(0, math.NormalizeAngle(yaw), 0)
	end

	 
	 
	if math.abs(n.z) > 0.7 then return nil, "Visez un mur." end

	local ang = n:Angle()

	return tr.HitPos + n * (-mins.x + lift), Angle(0, math.NormalizeAngle(ang.y + (rules.yaw or 0)), 0)
end

 
 
 
 
 
 

function P.PackVec(v) return v and { x = v.x, y = v.y, z = v.z } or nil end
function P.PackAng(a) return a and { p = a.p, y = a.y, r = a.r } or nil end

local function finite(n) return isnumber(n) and n == n and n > -1e7 and n < 1e7 end

 
function P.ReadVec(t)
	if not istable(t) then return nil end

	local x, y, z = tonumber(t.x), tonumber(t.y), tonumber(t.z)

	if not (finite(x) and finite(y) and finite(z)) then return nil end

	return Vector(x, y, z)
end

 
function P.ReadAng(t)
	if not istable(t) then return nil end

	local p, y, r = tonumber(t.p), tonumber(t.y), tonumber(t.r)

	if not (finite(p) and finite(y) and finite(r)) then return nil end

	return Angle(math.NormalizeAngle(p), math.NormalizeAngle(y), math.NormalizeAngle(r))
end

 
function P.CleanModelPath(raw)
	if not isstring(raw) then return nil end

	local model = string.lower(string.Trim(raw))

	if model == "" or #model > P.MaxModel then return nil end
	if not string.match(model, "^models/[%w_%-/%.]+%.mdl$") then return nil end
	if string.find(model, "..", 1, true) then return nil end

	return model
end

