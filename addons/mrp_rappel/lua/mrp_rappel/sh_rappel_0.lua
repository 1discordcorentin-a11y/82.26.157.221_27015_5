-- oink.industries
-- lua source: addons/mrp_rappel/lua/mrp_rappel/sh_rappel.lua



























local R = MRP_Rappel

R.NW = {
	Rope     = "MRPRap.Corde",
	Pose     = "MRPRap.Pose",
	PoseFrom = "MRPRap.PoseFrom",
	PoseAt   = "MRPRap.PoseAt",
	TrKind   = "MRPRap.TrKind",
	TrAt     = "MRPRap.TrAt",
	TrA      = "MRPRap.TrA",
	TrB      = "MRPRap.TrB",
}

local NW = R.NW

R.RopeClass = "mrp_rappel_corde"
R.KitClass  = "mrp_rappel_kit"

 
 
R.HookModel     = "models/modernlyrp/lanceurs/crochet.mdl"
R.LauncherModel = "models/modernlyrp/lanceurs/grappin.mdl"

R.POSE_DROIT    = 1
R.POSE_TETE     = 2
R.POSE_SUSPENDU = 3
R.POSE_DOS      = 4

R.TR_NONE  = 0
R.TR_ENTER = 1    
R.TR_HOIST = 2    
















R.Poses = {
	 
	 
	 
	[R.POSE_DROIT]    = { name = "Droit",       p = -55, walkP = -88, r = 0, twist = 80, walk = true },
	[R.POSE_TETE]     = { name = "Tête en bas", p = 55,  r = 180, twist = 60, noBond = true, walk = true, slideDown = true },
	[R.POSE_DOS]      = { name = "Dos au mur",  p = 0,   r = 0,   face = 80 },
	[R.POSE_SUSPENDU] = { name = "Suspendu",    p = 0,   r = 0,   face = 180 },
}

 
R.PoseTime = 0.6

 
R.Pelvis = 37.6    
R.Rest   = 34      
R.Eye    = 27      
R.Leg    = 43      

 
R.WalkMin  = 12
R.WalkFull = 60

 
R.TopDepth = 44

 
R.EnterTime = 0.8
R.HoistTime = 0.75

 
local GRAVITY   = 600
local BOND      = 230    
local DAMP      = 0.35   
local LEFF_MIN  = 70
local LEFF_MAX  = 150    

 
local LAT_MAX   = 160
local LAT_SLOPE = 0.7
local LAT_DAMP  = 1.6

 
local ACCEL     = 420
local DECEL     = 380
local BRAKE     = 1600

local IsValid = IsValid
local Clamp, abs = math.Clamp, math.abs
local UP = Vector(0, 0, 1)

 
 
 

 
function R.RopeOf(ply)
	if not IsValid(ply) then return nil end
	local rope = ply:GetNW2Entity(NW.Rope)
	return IsValid(rope) and rope or nil
end

function R.On(ply)
	return R.RopeOf(ply) ~= nil
end

 
R.Ropes = R.Ropes or {}










function R.MayRide(ply)
	if SERVER then
		local set = R.Accroches
		return set == nil or set[ply] == true
	end

	return GetGlobal2Int("MRPRap.Actif", -1) ~= 0
end

local MayRide = R.MayRide







R.NW_APPAREIL = "MRPRap.Appareil"

 
 
R.NW_ECART = "MRPRap.Ecart"

function R.Ecart(rope)
	return IsValid(rope) and rope:GetNW2Float(R.NW_ECART, 0) or 0
end

function R.Appareil(rope)
	if not IsValid(rope) or not rope:GetNW2Bool(R.NW_APPAREIL, false) then return nil end
	local parent = rope:GetParent()
	return IsValid(parent) and parent or nil
end

function R.AllRopes()
	local list = {}
	for rope in pairs(R.Ropes) do
		if IsValid(rope) then list[#list + 1] = rope else R.Ropes[rope] = nil end
	end
	return list
end

 
function R.Riders(rope)
	local list = {}

	for _, ply in player.Iterator() do
		if ply:GetNW2Entity(NW.Rope) == rope and ply:Alive() then list[#list + 1] = ply end
	end

	table.sort(list, function(a, b) return a:GetPos().z > b:GetPos().z end)

	return list
end

function R.Scale(ply)
	local s = IsValid(ply) and ply:GetModelScale() or 1
	return (s and s > 0.1) and s or 1
end

 
function R.JobOK(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local cmd = job and job.command
	return cmd ~= nil and R.Jobs()[string.lower(cmd)] == true
end

function R.Cuffed(ply)
	return MRP_Police ~= nil and MRP_Police.EstMenotte ~= nil and MRP_Police.EstMenotte(ply) == true
end

 
function R.Unable(ply)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return "mort" end
	if ply:InVehicle() then return "véhicule" end
	if ply:GetMoveType() == MOVETYPE_NOCLIP then return "noclip" end
	if R.Cuffed(ply) then return "menotté" end
	if ply:GetNW2Int("mrp_prone.at", 0) ~= 0 then return "allongé" end
	if not R.JobOK(ply) then return "métier" end
	return nil
end

 
 
 

local function flat(v)
	v = Vector(v.x, v.y, 0)
	if v:LengthSqr() < 1e-4 then return nil end
	v:Normalize()
	return v
end

R.Flat = flat

 
function R.HangPoint(rope)
	return rope:GetPos() + rope:GetWallNormal() * 3
end

 
function R.BottomZ(rope)
	local a = rope:GetPos()
	return math.max(a.z - rope:GetRopeLength(), rope:GetGroundZ())
end

 
 
 
function R.NearestOnRope(rope, p)
	local top = R.HangPoint(rope)
	local z = Clamp(p.z, R.BottomZ(rope), top.z)
	local q = Vector(top.x, top.y, z)
	return p:Distance(q), q
end

 
function R.AimedRope(ply)
	local eye = ply:EyePos()
	local dir = ply:GetAimVector()
	local body = ply:GetPos() + Vector(0, 0, R.Pelvis * R.Scale(ply))
	local feet = ply:GetPos()
	local best, bestD

	for _, rope in ipairs(R.AllRopes()) do
		if rope:Ready() and eye:DistToSqr(rope:GetPos()) < 6000 * 6000 then
			 
			local score = math.huge

			for t = 0, 128, 8 do
				local d = R.NearestOnRope(rope, eye + dir * t)
				if d < 14 and d < score then score = d end
			end

			 
			local dBody = R.NearestOnRope(rope, body)
			if dBody < 34 and dBody < score then score = dBody end

			 
			local a = rope:GetPos()
			if abs(feet.z - a.z) < 40 and feet:Distance2D(a) < 80 and 20 < score then score = 20 end

			if score < (bestD or math.huge) then best, bestD = rope, score end
		end
	end

	return best
end
















local BRUSH = MASK_PLAYERSOLID_BRUSHONLY

local function groundBelow(anchor, normal, maxLen)
	local start = anchor + normal * 20 - UP * 4
	local tr = util.TraceLine({ start = start, endpos = start - UP * (maxLen + 64), mask = BRUSH })
	return tr.Hit and tr.HitPos.z or -1e6, tr.Hit
end

local function standRoom(pos)
	local tr = util.TraceHull({ start = pos + UP * 2, endpos = pos + UP * 4,
		mins = Vector(-16, -16, 0), maxs = Vector(16, 16, 72), mask = MASK_PLAYERSOLID })
	return not tr.Hit and not tr.StartSolid
end

R.StandRoom = standRoom

local function finish(mode, anchor, normal)
	local maxLen = R.RopeLength()
	local gz, hit = groundBelow(anchor, normal, maxLen)
	local drop = anchor.z - gz

	if hit and drop < 3 * R.M then return nil, "Pas assez haut" end

	return {
		mode = mode,
		anchor = anchor,
		normal = normal,
		groundZ = gz,
		length = math.min(maxLen, drop),
		reaches = hit and drop <= maxLen,
	}
end

function R.FindTopEdge(ply)
	local eye = ply:EyePos()
	local fwd = ply:GetAimVector()
	 
	if fwd.z > -0.2 then return nil end

	local dir = flat(fwd)
	if not dir then return nil end

	local tr = util.TraceLine({ start = eye, endpos = eye + fwd * 180, mask = BRUSH, filter = ply })
	local feet = ply:GetPos()

	 
	 
	local start
	if tr.Hit and tr.HitNormal.z >= 0.7 and abs(tr.HitPos.z - feet.z) <= 56 then
		start = tr.HitPos
	elseif not tr.Hit or tr.HitPos.z < feet.z - 56 then
		start = feet
	else
		return nil
	end

	local last = Vector(start.x, start.y, start.z)
	local edge

	for i = 1, 28 do
		local q = start + dir * (i * 4)
		local d = util.TraceLine({ start = Vector(q.x, q.y, last.z + 52), endpos = Vector(q.x, q.y, last.z - 14), mask = BRUSH })

		if d.StartSolid then return nil end

		if not d.Hit then
			edge = Vector(q.x, q.y, last.z) - dir * 2
			break
		end

		 
		if d.HitPos.z - last.z > 50 then return nil end
		last = d.HitPos
	end

	if not edge then return nil end

	 
	local below = edge - UP * 24
	local wf = util.TraceLine({ start = below + dir * 40, endpos = below - dir * 40, mask = BRUSH })

	local normal, wallAt = dir, edge

	if wf.Hit and not wf.StartSolid and abs(wf.HitNormal.z) < 0.35 then
		normal = flat(wf.HitNormal) or dir
		wallAt = wf.HitPos
	end

	local anchor = Vector(wallAt.x, wallAt.y, last.z) + normal * 1

	if feet:Distance(anchor) > 150 then return nil, "Approchez du bord" end

	 
	local hang = anchor + normal * R.Rest - UP * (R.TopDepth + R.Pelvis)
	if not standRoom(hang) then return nil, "Pas la place sous le rebord" end

	return finish(1, anchor, normal)
end

function R.FindLedgeFromBelow(ply)
	local eye = ply:EyePos()
	local range = R.GrappleRange()
	local tr = util.TraceLine({ start = eye, endpos = eye + ply:GetAimVector() * range, mask = BRUSH, filter = ply })

	if not tr.Hit then return nil, "Hors de portée" end
	if abs(tr.HitNormal.z) > 0.35 or tr.HitSky then return nil end

	local normal = flat(tr.HitNormal)
	if not normal then return nil end

	local p = tr.HitPos
	if p.z < eye.z + 1.5 * R.M then return nil, "Visez plus haut" end

	 
	local top

	for h = 8, 192, 8 do
		local q = p + normal * 8 + UP * h
		local w = util.TraceLine({ start = q, endpos = q - normal * 24, mask = BRUSH })
		if not w.Hit then top = h break end
	end

	if not top then return nil, "Visez le rebord" end

	 
	local inside = p - normal * 12
	local s = util.TraceLine({ start = inside + UP * (top + 28), endpos = inside + UP * (top - 30), mask = BRUSH })

	if not s.Hit or s.StartSolid or s.HitNormal.z < 0.7 then return nil, "Visez le rebord" end

	local anchor = Vector(p.x, p.y, s.HitPos.z) + normal * 1

	if eye:Distance(anchor) > range then return nil, "Hors de portée" end

	 
	local los = util.TraceLine({ start = eye, endpos = anchor + normal * 6 + UP * 6, mask = BRUSH, filter = ply })
	if los.Hit and los.HitPos:Distance(anchor) > 24 then return nil, "Trajectoire bloquée" end

	return finish(2, anchor, normal)
end






function R.OwnRope(ply)
	for _, rope in ipairs(R.AllRopes()) do
		if rope:GetPoser() == ply then return rope end
	end
	return nil
end

 
function R.RetrievableRope(ply, staff)
	local eye, aim = ply:EyePos(), ply:GetAimVector()

	 
	for _, rope in ipairs(R.AllRopes()) do
		if staff or rope:GetPoser() == ply then
			local to = rope:GetPos() - eye
			if to:Length() < 140 and to:GetNormalized():Dot(aim) > 0.8 then return rope end
		end
	end

	 
	local rope = R.AimedRope(ply)
	if rope and (staff or rope:GetPoser() == ply) then return rope end

	return nil
end

 
function R.KitTarget(ply)
	if not R.Enabled() then return nil, "Rappel désactivé" end
	if R.On(ply) then return nil end
	if R.OwnRope(ply) then return nil, "Récupérez d'abord votre corde" end

	local t, why = R.FindTopEdge(ply)
	if t then return t end
	if why then return nil, why end

	return R.FindLedgeFromBelow(ply)
end

 
 
 

local function smooth(k) return k * k * (3 - 2 * k) end

R.Smooth = smooth






local function toQuat(ang)
	local m = Matrix()
	m:SetAngles(ang)

	local m11, m12, m13 = m:GetField(1, 1), m:GetField(1, 2), m:GetField(1, 3)
	local m21, m22, m23 = m:GetField(2, 1), m:GetField(2, 2), m:GetField(2, 3)
	local m31, m32, m33 = m:GetField(3, 1), m:GetField(3, 2), m:GetField(3, 3)

	local tr = m11 + m22 + m33
	local w, x, y, z

	if tr > 0 then
		local q = math.sqrt(tr + 1) * 2
		w, x, y, z = 0.25 * q, (m32 - m23) / q, (m13 - m31) / q, (m21 - m12) / q
	elseif m11 > m22 and m11 > m33 then
		local q = math.sqrt(1 + m11 - m22 - m33) * 2
		w, x, y, z = (m32 - m23) / q, 0.25 * q, (m12 + m21) / q, (m13 + m31) / q
	elseif m22 > m33 then
		local q = math.sqrt(1 + m22 - m11 - m33) * 2
		w, x, y, z = (m13 - m31) / q, (m12 + m21) / q, 0.25 * q, (m23 + m32) / q
	else
		local q = math.sqrt(1 + m33 - m11 - m22) * 2
		w, x, y, z = (m21 - m12) / q, (m13 + m31) / q, (m23 + m32) / q, 0.25 * q
	end

	return w, x, y, z
end

local function fromQuat(w, x, y, z)
	local m = Matrix()
	m:SetField(1, 1, 1 - 2 * (y * y + z * z)) m:SetField(1, 2, 2 * (x * y - z * w)) m:SetField(1, 3, 2 * (x * z + y * w))
	m:SetField(2, 1, 2 * (x * y + z * w)) m:SetField(2, 2, 1 - 2 * (x * x + z * z)) m:SetField(2, 3, 2 * (y * z - x * w))
	m:SetField(3, 1, 2 * (x * z - y * w)) m:SetField(3, 2, 2 * (y * z + x * w)) m:SetField(3, 3, 1 - 2 * (x * x + y * y))
	return m:GetAngles()
end

 
function R.SlerpAngle(a, b, t)
	local aw, ax, ay, az = toQuat(a)
	local bw, bx, by, bz = toQuat(b)

	local d = aw * bw + ax * bx + ay * by + az * bz
	if d < 0 then d, bw, bx, by, bz = -d, -bw, -bx, -by, -bz end

	local k0, k1
	if d > 0.9995 then
		k0, k1 = 1 - t, t
	else
		local th = math.acos(Clamp(d, -1, 1))
		local sn = math.sin(th)
		k0, k1 = math.sin((1 - t) * th) / sn, math.sin(t * th) / sn
	end

	local w, x, y, z = aw * k0 + bw * k1, ax * k0 + bx * k1, ay * k0 + by * k1, az * k0 + bz * k1
	local len = math.sqrt(w * w + x * x + y * y + z * z)
	return fromQuat(w / len, x / len, y / len, z / len)
end

 
function R.ViewDelta(ply, rope)
	local wallYaw = (-rope:GetWallNormal()):Angle().y
	return math.NormalizeAngle(ply:EyeAngles().y - wallYaw), wallYaw
end

 
local function poseAngle(ply, rope, id)
	local def = R.Poses[id] or R.Poses[R.POSE_DROIT]
	local delta, wallYaw = R.ViewDelta(ply, rope)

	if def.face then
		 
		local base = id == R.POSE_DOS and wallYaw + 180 or wallYaw
		local d = math.NormalizeAngle(ply:EyeAngles().y - base)
		return Angle(def.p, base + Clamp(d, -def.face, def.face), def.r)
	end

	local p = def.p
	if def.walkP then p = Lerp(R.WalkBlend(ply), def.p, def.walkP) end

	local ang = Angle(p, wallYaw, def.r)

	 
	local up = ang:Up()
	local twist = Clamp(delta, -def.twist, def.twist)
	if up.z < 0 then twist = -twist end
	ang:RotateAroundAxis(up, twist)

	return ang
end

 
function R.WallVelocity(ply, rope, vel)
	local n = rope:GetWallNormal()
	local v = vel or ply:GetVelocity()
	v = v - n * v:Dot(n)
	local speed = v:Length()
	return speed, speed > 1e-3 and v / speed or nil
end

 
 
 
 
function R.WalkBlend(ply, vel)
	local rope = R.RopeOf(ply)
	if not rope or ply:GetNW2Int(NW.TrKind, 0) ~= R.TR_NONE then return 0 end

	 
	local def = R.Poses[R.PoseOf(ply)]
	if not def or not def.walkP then return 0 end

	local speed = R.WallVelocity(ply, rope, vel)
	return Clamp((speed - R.WalkMin) / (R.WalkFull - R.WalkMin), 0, 1)
end

 
function R.PoseProgress(ply, now)
	local at = ply:GetNW2Float(NW.PoseAt, 0)
	if R.PoseTime <= 0 then return 1 end
	return Clamp(((now or CurTime()) - at) / R.PoseTime, 0, 1)
end

 
function R.BodyWorldAngles(ply, now)
	local rope = R.RopeOf(ply)
	if not rope then return nil end

	now = now or CurTime()

	local id = ply:GetNW2Int(NW.Pose, R.POSE_DROIT)
	local from = ply:GetNW2Int(NW.PoseFrom, id)

	local ang = poseAngle(ply, rope, id)

	local k = R.PoseProgress(ply, now)
	if k < 1 and from ~= id then
		ang = R.SlerpAngle(poseAngle(ply, rope, from), ang, smooth(k))
	end

	 
	local kind = ply:GetNW2Int(NW.TrKind, 0)

	if kind ~= R.TR_NONE then
		local tk = R.TransitProgress(ply, now)
		local s = kind == R.TR_HOIST and smooth(tk) or 1 - smooth(tk)
		local up = Angle(0, ang.y, 0)
		ang = R.SlerpAngle(ang, up, s)
	end

	return ang
end

 
function R.PoseOf(ply)
	return ply:GetNW2Int(NW.Pose, R.POSE_DROIT)
end





function R.WantedVertical(ply, mv)
	local fwd, back = mv:KeyDown(IN_FORWARD), mv:KeyDown(IN_BACK)

	 
	 
	if R.Appareil(R.RopeOf(ply)) then
		if fwd and not back then return R.SpeedUp() end
		return -(mv:KeyDown(IN_SPEED) and R.SpeedFast() or R.SpeedDown())
	end

	local down, up
	if R.PoseOf(ply) == R.POSE_TETE then down, up = fwd, back else down, up = back, fwd end

	if up and not down then return R.SpeedUp() end
	if down and not up then return -(mv:KeyDown(IN_SPEED) and R.SpeedFast() or R.SpeedDown()) end
	return 0
end

 
function R.WantedLateral(ply, mv, side)
	local right, left = mv:KeyDown(IN_MOVERIGHT), mv:KeyDown(IN_MOVELEFT)
	if right == left then return 0 end

	local proj = mv:GetAngles():Right():Dot(side)
	if abs(proj) < 0.15 then return 0 end

	local dir = (right and 1 or -1) * (proj > 0 and 1 or -1)
	return dir * R.SpeedSide()
end

 
function R.ClimbKey(ply)
	return R.PoseOf(ply) == R.POSE_TETE and IN_BACK or IN_FORWARD
end

 
function R.Harness(ply, origin)
	return (origin or ply:GetPos()) + UP * (R.Pelvis * R.Scale(ply))
end













local R0 = Matrix()
R0:SetAngles(Angle(-3.274, 91.550, 100.567))
local R0inv = R0:GetInverseTR()

function R.PelvisManip(entYaw, body)
	local E = Matrix()
	E:SetAngles(Angle(0, entYaw, 0))

	local T = Matrix()
	T:SetAngles(body)

	local M = R0inv * E:GetInverseTR() * T * R0
	return M:GetAngles()
end

R.PelvisBone = "ValveBiped.Bip01_Pelvis"

 
function R.ViewOffsetFor(ply, body)
	local s = R.Scale(ply)
	return UP * (R.Pelvis * s) + body:Up() * (R.Eye * s) + body:Forward() * (3 * s)
end

 
 
 

function R.TransitProgress(ply, now)
	local kind = ply:GetNW2Int(NW.TrKind, 0)
	local dur = kind == R.TR_HOIST and R.HoistTime or R.EnterTime
	return Clamp(((now or CurTime()) - ply:GetNW2Float(NW.TrAt, 0)) / dur, 0, 1)
end

 
function R.TransitPoint(ply, k)
	local a = ply:GetNW2Vector(NW.TrA)
	local b = ply:GetNW2Vector(NW.TrB)
	local top = math.max(a.z, b.z)

	 
	local low = a.z < b.z and a or b
	local ctrl = Vector(low.x, low.y, top + 18)

	local s = smooth(k)
	local u = 1 - s

	return a * (u * u) + ctrl * (2 * u * s) + b * (s * s)
end

 
 
 
 
 
 
 

local band, bnot = bit.band, bit.bnot

 
function R.WallDistance(ply, harness, normal, len)
	local tr = util.TraceLine({ start = harness, endpos = harness - normal * (len or 64),
		mask = BRUSH, filter = ply })
	if tr.Hit and not tr.StartSolid then return tr.Fraction * (len or 64) end
	return nil
end

 
local function predictedSound(ply, snd, level, pitch)
	if CLIENT and not IsFirstTimePredicted() then return end
	ply:EmitSound(snd, level or 70, pitch or math.random(94, 106), 0.8)
end

R.PredictedSound = predictedSound

local function approach(cur, target, rate)
	if cur < target then return math.min(cur + rate, target) end
	return math.max(cur - rate, target)
end

 
 
hook.Add("SetupMove", "MRP_Rappel.Setup", function(ply, mv)
	if SERVER and not MayRide(ply) then return end
	local rope = R.RopeOf(ply)
	if not rope then return end

	 
	ply.mrpRapJump = mv:KeyPressed(IN_JUMP)
	ply.mrpRapDuck = mv:KeyDown(IN_DUCK)
	mv:SetButtons(band(mv:GetButtons(), bnot(bit.bor(IN_JUMP, IN_DUCK))))

	 
	local body = R.BodyWorldAngles(ply)
	if body then
		local off = R.ViewOffsetFor(ply, body)
		ply:SetViewOffset(off)
		ply:SetViewOffsetDucked(off)
	end
end)

hook.Add("Move", "MRP_Rappel.Move", function(ply, mv)
	if SERVER and not MayRide(ply) then return end
	local rope = R.RopeOf(ply)
	if not rope then return end

	local now = CurTime()
	local dt = FrameTime()
	if dt <= 0 then return true end

	 
	ply:AddFlags(FL_ONGROUND)

	 
	if ply:GetNW2Int(NW.TrKind, 0) ~= R.TR_NONE then
		local k = R.TransitProgress(ply, now)
		mv:SetOrigin(R.TransitPoint(ply, k))
		mv:SetVelocity(vector_origin)
		return true
	end

	local s = R.Scale(ply)
	local pelvis = R.Pelvis * s
	 
	local rest = Lerp(R.WalkBlend(ply, mv:GetVelocity()), R.Rest, R.Leg) * s

	local a = rope:GetPos()
	local n = rope:GetWallNormal()
	local side = n:Cross(UP)

	local origin = mv:GetOrigin()
	local vel = mv:GetVelocity()
	local h = origin + UP * pelvis

	local rel = h - a
	local x = rel:Dot(n)
	local lat = rel:Dot(side)
	local depth = -rel.z

	 
	local vz = vel.z
	local target = R.WantedVertical(ply, mv)

	local braking = ply.mrpRapDuck and target <= 0

	if braking then
		 
		if vz < -120 and not ply.mrpRapBrakeSnd then
			ply.mrpRapBrakeSnd = true
			predictedSound(ply, "mrp_rappel/frein_" .. math.random(1, 2) .. ".wav", 72)
		end
		vz = approach(vz, 0, BRAKE * dt)
	elseif abs(target) > abs(vz) and (target == 0 or (target > 0) == (vz >= 0)) then
		vz = approach(vz, target, ACCEL * dt)
	else
		vz = approach(vz, target, DECEL * dt)
	end

	if vz > -20 then ply.mrpRapBrakeSnd = nil end

	 
	if depth - vz * dt < R.TopDepth and vz > 0 then
		vz = math.max(0, (depth - R.TopDepth) / dt)
		ply.mrpRapAtTop = true
	else
		ply.mrpRapAtTop = depth <= R.TopDepth + 1
	end

	 
	local maxDepth = a.z - R.BottomZ(rope) - pelvis + 2
	if depth - vz * dt > maxDepth and vz < 0 then
		vz = math.min(0, (depth - maxDepth) / dt)
	end

	 
	local wall = R.WallDistance(ply, h, n, 64 * s)
	local contact = wall ~= nil and wall <= rest + 0.5

	local vx = vel:Dot(n)
	local leff = Clamp(depth, LEFF_MIN, LEFF_MAX)

	 
	vx = vx - (GRAVITY / leff) * (x - R.Ecart(rope)) * dt
	vx = vx * (1 - DAMP * dt)

	local def = R.Poses[R.PoseOf(ply)]
	if ply.mrpRapJump and contact and not (def and def.noBond) then
		vx = BOND
		predictedSound(ply, "mrp_rappel/bond_" .. math.random(1, 2) .. ".wav", 75)
		ply.mrpRapBondAt = now
	end

	local nx = x + vx * dt

	if wall then
		local minX = x - wall + rest
		if nx < minX then
			if vx < -70 then
				predictedSound(ply, "mrp_rappel/retour_" .. math.random(1, 2) .. ".wav", 75)
				predictedSound(ply, "mrp_rappel/claque_" .. math.random(1, 2) .. ".wav", 68)
			end
			nx = minX
			vx = 0
		end
	end

	 
	





	local vl = vel:Dot(side)
	local wantLat = R.WantedLateral(ply, mv, side)
	local maxLat = math.min(LAT_MAX * s, math.max(depth, 0) * LAT_SLOPE)

	if wantLat ~= 0 and contact then
		vl = approach(vl, wantLat, ACCEL * dt)
	else
		vl = vl - (GRAVITY / leff) * lat * dt
		vl = vl * (1 - LAT_DAMP * dt)
	end

	local nlat = lat + vl * dt
	if abs(nlat) > maxLat then
		nlat = Clamp(nlat, -maxLat, maxLat)
		vl = 0
	end

	 
	local nh = a + n * nx + side * nlat
	nh.z = h.z + vz * dt

	local dest = nh - UP * pelvis

	local mins, maxs = ply:GetHull()
	local tr = util.TraceHull({ start = origin, endpos = dest, mins = mins * s, maxs = maxs * s,
		mask = MASK_PLAYERSOLID, filter = ply })

	if tr.StartSolid then
		 
		mv:SetVelocity(vector_origin)
		return true
	end

	if tr.Hit then
		 
		local left = dest - tr.HitPos
		left = left - tr.HitNormal * left:Dot(tr.HitNormal)
		local tr2 = util.TraceHull({ start = tr.HitPos, endpos = tr.HitPos + left, mins = mins * s, maxs = maxs * s,
			mask = MASK_PLAYERSOLID, filter = ply })

		dest = tr2.StartSolid and tr.HitPos or tr2.HitPos

		if tr.HitNormal.z > 0.7 and vz < 0 then vz = 0 end
		if tr.HitNormal.z < -0.5 and vz > 0 then
			vz = 0
			 
			 
			if depth < R.TopDepth + 72 * s then ply.mrpRapAtTop = true end
		end
		if tr.HitNormal:Dot(n) > 0.7 and vx < 0 then vx = 0 end
		if abs(tr.HitNormal:Dot(side)) > 0.7 then vl = 0 end
	end

	mv:SetOrigin(dest)
	mv:SetVelocity(n * vx + side * vl + UP * vz)

	return true
end)

 
 
 
 
 
 

 
local RUN_MIN = 170

 
function R.Walking(ply)
	if ply:GetNW2Int(NW.TrKind, 0) ~= R.TR_NONE then return false, 0 end

	local def = R.Poses[R.PoseOf(ply)]
	if not def or not def.walk then return false, 0 end

	local rope = R.RopeOf(ply)
	if not rope then return false, 0 end

	 
	local speed, dir = R.WallVelocity(ply, rope)
	if speed <= R.WalkMin then return false, speed end

	 
	if def.slideDown then
		local vz = dir.z * speed
		local side = math.sqrt(math.max(speed * speed - vz * vz, 0))
		if vz < -R.WalkMin and side < R.WalkMin then return false, speed end
	end

	return true, speed, dir
end

local function seqFor(ply, act)
	local a = ply:TranslateWeaponActivity(act)
	local seq = ply:SelectWeightedSequence(a)
	if seq and seq >= 0 then return a, seq end

	seq = ply:SelectWeightedSequence(act)
	if seq and seq >= 0 then return act, seq end
end

hook.Add("CalcMainActivity", "MRP_Rappel.Anim", function(ply)
	if not MayRide(ply) or not R.On(ply) then return end

	local walking, vz = R.Walking(ply)
	local act, seq

	if walking then
		act, seq = seqFor(ply, abs(vz) >= RUN_MIN and ACT_MP_RUN or ACT_MP_WALK)
	end

	if not seq then act, seq = seqFor(ply, ACT_MP_STAND_IDLE) end

	 
	if not seq then return end

	return act, seq
end)








function R.ApplyLegs(ply)
	local walking, _, dir = R.Walking(ply)

	if not walking then
		ply:SetPoseParameter("move_x", 0)
		ply:SetPoseParameter("move_y", 0)
		return
	end

	local body = R.BodyWorldAngles(ply)
	if not body then return end

	local mx, my = dir:Dot(body:Forward()), dir:Dot(body:Right())
	local len = math.sqrt(mx * mx + my * my)
	if len < 1e-3 then mx, my, len = 1, 0, 1 end

	ply:SetPoseParameter("move_x", mx / len)
	ply:SetPoseParameter("move_y", my / len)

	






	local seq = ply:GetSequence()
	local stride = ply:GetSequenceGroundSpeed(seq) * ply:SequenceDuration(seq)
	if stride > 1 then
		ply:SetCycle((ply:GetPos():Dot(dir) / stride) % 1)
		ply:SetPlaybackRate(0)
	end
end

hook.Add("UpdateAnimation", "MRP_Rappel.Anim", function(ply, velocity, maxSeqGroundSpeed)
	if not MayRide(ply) or not R.On(ply) then return end

	if not R.Walking(ply) then ply:SetPlaybackRate(1) end
	R.ApplyLegs(ply)

	 
	if CLIENT and GAMEMODE then
		if GAMEMODE.GrabEarAnimation then GAMEMODE:GrabEarAnimation(ply) end
		if GAMEMODE.MouthMoveAnimation then GAMEMODE:MouthMoveAnimation(ply) end
	end

	return true
end)

 
 
 

 
hook.Add("MRP_ID.Blocked", "MRP_Rappel", function(ply)
	if R.On(ply) then return true end
	if R.JobOK(ply) and R.AimedRope(ply) then return true end
end)

 
hook.Add("MRP_Prone.CanEnter", "MRP_Rappel", function(ply)
	if MayRide(ply) and R.On(ply) then return false end
end)

hook.Add("MRP_Lean.CanLean", "MRP_Rappel", function(ply)
	if MayRide(ply) and R.On(ply) then return false end
end)

