-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/sh_driveby.lua



















MRP_DriveBy = MRP_DriveBy or {}

local C = MRP_DriveBy.Config

local IsValid = IsValid
local Clamp = math.Clamp
local NormalizeAngle = math.NormalizeAngle
local rad, cos, sin = math.rad, math.cos, math.sin

 
 
 

 
 
 
 
 
 
 
MRP_DriveBy.NW_VehicleOff = "mrp_driveby.off"

function MRP_DriveBy.Mode(ply)
	if not ply.GlideGetVehicle then return end

	local veh = ply:GlideGetVehicle()
	if not IsValid(veh) then return end

	local seat = ply:GetVehicle()
	local index = ply:GlideGetSeatIndex()
	if index < 1 then return end

	 
	 
	if veh:GetNW2Bool(MRP_DriveBy.NW_VehicleOff, false) then return end

	local vtype = veh.VehicleType

	if vtype == C.TypeCar then
		if index > 1 and MRP_DriveBy.CarEnabled() then return "car", veh, seat, index end
	elseif vtype == C.TypeMotorcycle then
		if MRP_DriveBy.BikeEnabled() then return "bike", veh, seat, index end
	end
end

 
 
 

 
 
 
 
 
 
 
 
 
MRP_DriveBy.ShieldBase = "tfa_mw19_shield_base"

function MRP_DriveBy.WeaponAllowed(wep, mode)
	if not IsValid(wep) or not mode then return false end

	 
	 
	if MRP_DriveBy.IsSmokeItem(wep) then return false end

	local class = string.lower(wep:GetClass())

	 
	 
	 
	if weapons.IsBasedOn(class, MRP_DriveBy.ShieldBase) then return false end

	if MRP_DriveBy.DenyList()[class] then return false end
	if MRP_DriveBy.AllowList()[class] then return true end

	if not wep.IsTFAWeapon then return false end

	if wep.IsMelee then
		return mode == "car" and MRP_DriveBy.AllowMelee()
	end

	if mode == "bike" then
		local hold = string.lower(tostring(wep.DefaultHoldType or wep.HoldType or ""))

		return MRP_DriveBy.BikeHoldTypes()[hold] == true
	end

	return true
end

 
 
 











function MRP_DriveBy.IsSmokeItem(wep)
	return IsValid(wep) and (wep.MRPCigarette == true or wep.MRPVape == true)
end

 
 
 
 
function MRP_DriveBy.SmokeMode(ply)
	if not ply.GlideGetVehicle or not MRP_DriveBy.Enabled() or not MRP_DriveBy.SmokeEnabled() then return end

	local veh = ply:GlideGetVehicle()
	if not IsValid(veh) then return end

	local index = ply:GlideGetSeatIndex()
	if index < 1 then return end

	local vtype = veh.VehicleType

	if vtype == C.TypeCar then return "car", veh, ply:GetVehicle(), index end
	if vtype == C.TypeMotorcycle then return "bike", veh, ply:GetVehicle(), index end
end

function MRP_DriveBy.IsSmoking(ply)
	return ply:GetNW2Bool(C.NW_Smoke, false)
end








hook.Add("CalcMainActivity", "MRP_DriveBy.SmokeSeq", function(ply)
	if not MRP_DriveBy.IsSmoking(ply) or MRP_DriveBy.IsOut(ply) then return end

	local veh = ply.GlideGetVehicle and ply:GlideGetVehicle()
	if not IsValid(veh) or not veh.GetPlayerSitSequence then return end
	if veh:GetPlayerSitSequence(ply:GlideGetSeatIndex()) ~= "sit" then return end

	local seq = ply:LookupSequence("sit")
	if not seq or seq < 0 then return end

	ply.CalcIdeal = ACT_STAND
	ply.CalcSeqOverride = seq

	return ply.CalcIdeal, ply.CalcSeqOverride
end, HOOK_HIGH)

 
 
 

function MRP_DriveBy.IsOut(ply)
	return ply:GetNW2Bool(C.NW_On, false)
end

 
function MRP_DriveBy.ChangedAt(ply)
	return ply:GetNW2Int(C.NW_At, 0) * engine.TickInterval()
end

 
 
 
 
function MRP_DriveBy.Fraction(ply, t)
	local out = MRP_DriveBy.IsOut(ply)
	local k = Clamp(((t or CurTime()) - MRP_DriveBy.ChangedAt(ply)) / MRP_DriveBy.Duration(), 0, 1)

	k = k * k * (3 - 2 * k)

	return out and k or 1 - k
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local aimSmooth = setmetatable({}, { __mode = "k" })

function MRP_DriveBy.AimAngles(ply)
	if SERVER then
		 
		return ply:EyeAngles()
	end

	 
	 
	 
	 
	if ply == LocalPlayer() and MRP_DriveBy.LocalAim
		and (MRP_DriveBy.LocalAimFrame or 0) >= FrameNumber() - 1 then
		return MRP_DriveBy.LocalAim
	end

	local veh = ply.GlideGetVehicle and ply:GlideGetVehicle()
	local target = ply:GetNW2Angle(C.NW_Aim, nil)

	if not IsValid(veh) or not target then return ply:EyeAngles() end

	local s = aimSmooth[ply]
	local frame = FrameNumber()

	if not s or s.veh ~= veh then
		s = { veh = veh, ang = Angle(target), frame = frame }
		aimSmooth[ply] = s
	elseif s.frame ~= frame then
		s.frame = frame
		s.ang = LerpAngle(math.min(1, FrameTime() * 20), s.ang, target)
	end

	return veh:LocalToWorldAngles(s.ang)
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_DriveBy.Sill(veh, seat)
	local lp = veh:WorldToLocal(seat:GetPos())
	local side = lp.y >= 0 and 1 or -1

	local sill = seat:GetNW2Vector("mrp_driveby.sill", vector_origin)

	if sill == vector_origin then
		sill = Vector(lp.x + 2, side * (math.abs(lp.y) + C.SillFallbackOut),
			lp.z + C.EyeAboveSeat + C.SillAboveEye)
	end

	return sill, side, lp
end

 
 
 
 
 
 
function MRP_DriveBy.SeatOpen(seat)
	return IsValid(seat) and seat:GetNW2Bool("mrp_driveby.open", false)
end

 
 
 
 
 
 
 
function MRP_DriveBy.Arc(veh, seat)
	local _, side = MRP_DriveBy.Sill(veh, seat)

	if MRP_DriveBy.SeatOpen(seat) then
		 
		local facing = NormalizeAngle(veh:WorldToLocalAngles(seat:GetAngles()).y + 90)
		return facing, 180, true, side
	end

	return side * 90, C.AimYawMax, false, side
end

 
 
 

local function smooth(k) return k * k * (3 - 2 * k) end

 
 
 
 
 
 
 
 
 
 
 
 
local out = {}

function MRP_DriveBy.CarPose(veh, seat, frac, aim, rest)
	local sill, side, lp = MRP_DriveBy.Sill(veh, seat)
	local outYaw, yawMax, open = MRP_DriveBy.Arc(veh, seat)

	 
	local la = veh:WorldToLocalAngles(aim)
	local relYaw = Clamp(NormalizeAngle(la.y - outYaw), -yawMax, yawMax)
	local pitch = Clamp(NormalizeAngle(la.p), C.AimPitchUp, C.AimPitchDown)

	local restLocal = rest and veh:WorldToLocal(rest)
		or Vector(lp.x - 1, lp.y, lp.z + C.EyeAboveSeat - 22)

	local pelvis, restYaw, tilt, leanYaw, chestRel

	if open then
		 
		 
		pelvis = Vector(restLocal)
		restYaw = outYaw
		chestRel = Clamp(relYaw * C.OpenChestFollow, -C.OpenChestMax, C.OpenChestMax)
		tilt = rad(math.max(pitch, 0) * C.TorsoTiltPerPitch * frac)
		leanYaw = rad(outYaw + relYaw)
	else
		 
		local e = smooth(Clamp(frac * 1.15, 0, 1))
		local lift = sin(math.pi * Clamp(frac, 0, 1)) * 5
		pelvis = LerpVector(e, restLocal, sill)
		pelvis.z = pelvis.z + lift

		restYaw = 0
		chestRel = Clamp(relYaw * C.ChestFollow, -C.ChestMax, C.ChestMax)

		 
		tilt = rad((C.TorsoTiltOut + math.max(pitch, 0) * C.TorsoTiltPerPitch) * frac)
		leanYaw = rad(outYaw + relYaw * C.TorsoLeanToAim)
	end

	local up = Vector(cos(leanYaw) * sin(tilt), sin(leanYaw) * sin(tilt), cos(tilt))

	 
	local chestYaw = rad(Lerp(frac, restYaw, outYaw + chestRel))
	local fwd = Vector(cos(chestYaw), sin(chestYaw), 0)
	fwd = fwd - up * fwd:Dot(up)
	fwd:Normalize()

	local neck = pelvis + up * C.TorsoLength
	local eyes = neck + up * C.HeadAboveNeck + fwd * C.EyesForward

	





	if not open then
		local minX = math.min(pelvis.x, neck.x, eyes.x)
		local maxX = math.max(pelvis.x, neck.x, eyes.x)
		local dx = math.max(0, pelvis.x - math.min(neck.x, eyes.x)) * C.LeanBackComp

		local win = seat:GetNW2Vector("mrp_driveby.win", vector_origin)

		if win.z > 0 then
			local hi = win.y - C.WindowMargin - maxX
			local lo = win.x + C.WindowMargin - minX

			dx = math.min(dx, hi)
			dx = math.max(dx, lo)    
		end

		dx = dx * smooth(Clamp(frac * 1.15, 0, 1))

		pelvis.x = pelvis.x + dx
		neck.x = neck.x + dx
		eyes.x = eyes.x + dx
	end

	out.ang = fwd:AngleEx(up)
	out.pelvis = veh:LocalToWorld(pelvis)
	out.neck = veh:LocalToWorld(neck)
	out.eyes = veh:LocalToWorld(eyes)
	out.side = side
	out.relYaw = relYaw
	out.pitch = pitch
	out.open = open
	out.restYaw = restYaw
	out.chestTurn = (outYaw + chestRel - restYaw) * frac

	return out
end

 
 
 










local trOut = {}
local tr = { mask = MASK_SOLID, output = trOut,
	mins = Vector(-C.WallHull, -C.WallHull, -C.WallHull),
	maxs = Vector(C.WallHull, C.WallHull, C.WallHull) }

local cache = setmetatable({}, { __mode = "k" })

local function stamp()
	return SERVER and engine.TickCount() or FrameNumber()
end

function MRP_DriveBy.ShootPos(ply)
	local c = cache[ply]
	local now = stamp()

	if c and c.at == now then return c.pos end

	local mode, veh, seat = MRP_DriveBy.Mode(ply)
	local pos

	if mode == "car" and IsValid(seat) then
		local frac = MRP_DriveBy.Fraction(ply)
		local pose = MRP_DriveBy.CarPose(veh, seat, frac, MRP_DriveBy.AimAngles(ply))
		local _, _, lp = MRP_DriveBy.Sill(veh, seat)

		tr.start = veh:LocalToWorld(Vector(lp.x, lp.y * 0.5, lp.z + C.EyeAboveSeat))
		tr.endpos = pose.eyes
		tr.filter = { ply, veh, seat }
		util.TraceHull(tr)

		pos = trOut.HitPos
	end

	cache[ply] = { at = now, pos = pos }

	return pos
end









local PLAYER = FindMetaTable("Player")

MRP_DriveBy._GetShootPos = MRP_DriveBy._GetShootPos or PLAYER.GetShootPos

local originalShootPos = MRP_DriveBy._GetShootPos
local GetNW2Bool = FindMetaTable("Entity").GetNW2Bool
local NW_On = C.NW_On

function PLAYER:GetShootPos()
	if GetNW2Bool(self, NW_On, false) then
		local pos = MRP_DriveBy.ShootPos(self)
		if pos then return pos end
	end

	return originalShootPos(self)
end









local ENTITY = FindMetaTable("Entity")

MRP_DriveBy._EyePos = MRP_DriveBy._EyePos or rawget(PLAYER, "EyePos") or ENTITY.EyePos

local originalEyePos = MRP_DriveBy._EyePos

function PLAYER:EyePos()
	if GetNW2Bool(self, NW_On, false) then
		local pos = MRP_DriveBy.ShootPos(self)
		if pos then return pos end
	end

	return originalEyePos(self)
end










MRP_DriveBy._GetVelocity = MRP_DriveBy._GetVelocity or rawget(PLAYER, "GetVelocity") or ENTITY.GetVelocity

local originalVelocity = MRP_DriveBy._GetVelocity

function PLAYER:GetVelocity()
	if GetNW2Bool(self, NW_On, false) and self:InVehicle() then
		return Vector(0, 0, 0)
	end

	return originalVelocity(self)
end










MRP_DriveBy._GetAimVector = MRP_DriveBy._GetAimVector or PLAYER.GetAimVector

local originalAimVector = MRP_DriveBy._GetAimVector

function PLAYER:GetAimVector()
	if GetNW2Bool(self, NW_On, false) and self:InVehicle() then
		return (self:EyeAngles() + self:GetViewPunchAngles()):Forward()
	end

	return originalAimVector(self)
end









if CLIENT then
	MRP_DriveBy._EyeAngles = MRP_DriveBy._EyeAngles or rawget(PLAYER, "EyeAngles") or ENTITY.EyeAngles

	local originalEyeAngles = MRP_DriveBy._EyeAngles

	







	MRP_DriveBy._SetEyeAngles = MRP_DriveBy._SetEyeAngles or PLAYER.SetEyeAngles

	local originalSetEyeAngles = MRP_DriveBy._SetEyeAngles

	function PLAYER:SetEyeAngles(ang)
		local cur = MRP_DriveBy.LastCmdAng

		if cur and MRP_DriveBy.Kick and self == LocalPlayer() and GetNW2Bool(self, NW_On, false) then
			local dp = math.NormalizeAngle(ang.p - cur.p)
			local dy = math.NormalizeAngle(ang.y - cur.y)

			 
			 
			if math.abs(dp) < 15 and math.abs(dy) < 15 then return end
		end

		return originalSetEyeAngles(self, ang)
	end

	function PLAYER:EyeAngles()
		local ang = MRP_DriveBy.LastCmdAng

		if ang and GetNW2Bool(self, NW_On, false) and self == LocalPlayer() then
			return Angle(ang)
		end

		return originalEyeAngles(self)
	end
end

 
 
 

 
local function shooterOf(ent)
	if not IsValid(ent) then return end
	if ent:IsPlayer() then return ent end

	local owner = ent:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then return owner end
end

 
function MRP_DriveBy.ShooterVehicle(ent)
	local ply = shooterOf(ent)
	if not ply or not ply.GlideGetVehicle then return end

	local veh = ply:GlideGetVehicle()
	if IsValid(veh) then return veh end
end

 
function MRP_DriveBy.PartOf(e, veh)
	while IsValid(e) do
		if e == veh then return true end
		e = e:GetParent()
	end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_DriveBy.AdjustBullet(ent, data)
	local ext = hook.Run("MRP_DriveBy.AjusterBalle", ent, data)
	if ext ~= nil then return ext == true end

	local ply = shooterOf(ent)
	if not ply or not ply.GlideGetVehicle then return false end

	local veh = ply:GlideGetVehicle()
	if not IsValid(veh) then return false end

	local changed = false

	if not IsValid(data.IgnoreEntity) then
		data.IgnoreEntity = veh
		changed = true
	end

	if ent ~= ply or not GetNW2Bool(ply, NW_On, false) then return changed end

	local mode, _, seat = MRP_DriveBy.Mode(ply)

	if mode == "car" and IsValid(seat) and data.Dir then
		local outYaw, yawMax = MRP_DriveBy.Arc(veh, seat)
		local la = veh:WorldToLocalAngles(data.Dir:Angle())
		local rel = NormalizeAngle(la.y - outYaw)

		if math.abs(rel) > yawMax or la.p < C.AimPitchUp or la.p > C.AimPitchDown then
			la.y = outYaw + Clamp(rel, -yawMax, yawMax)
			la.p = Clamp(NormalizeAngle(la.p), C.AimPitchUp, C.AimPitchDown)
			data.Dir = veh:LocalToWorldAngles(la):Forward()
		end
	end

	local extra = MRP_DriveBy.Spread() + veh:GetVelocity():Length() / 1000 * MRP_DriveBy.SpreadSpeed()

	if extra > 0 then
		local sp = data.Spread or Vector(0, 0, 0)
		data.Spread = Vector(sp.x + extra, sp.y + extra, 0)
	end

	return true
end

if CLIENT then
	 
	hook.Add("EntityFireBullets", "MRP_DriveBy.Bullets", function(ent, data)
		if ent ~= LocalPlayer() and shooterOf(ent) ~= LocalPlayer() then return end
		if MRP_DriveBy.AdjustBullet(ent, data) then return true end
	end, HOOK_LOW)
end

 
 
 

 
 
 
 
local vols = {}

local function put(i, pos, r, group)
	local v = vols[i]
	if not v then v = {} vols[i] = v end

	v.pos, v.r, v.group = pos, r, group
end

function MRP_DriveBy.Volumes(ply)
	local mode, veh, seat = MRP_DriveBy.Mode(ply)
	if not mode then return nil, 0 end

	local frac = MRP_DriveBy.Fraction(ply)
	if frac <= 0 then return nil, 0 end

	if mode == "car" then
		local pose = MRP_DriveBy.CarPose(veh, seat, frac, MRP_DriveBy.AimAngles(ply))
		local axis = pose.neck - pose.pelvis

		put(1, pose.eyes - axis:GetNormalized() * 1.5, C.HeadRadius, HITGROUP_HEAD)
		put(2, pose.neck - axis * 0.1, C.TorsoRadius, HITGROUP_CHEST)
		put(3, pose.pelvis + axis * 0.6, C.TorsoRadius, HITGROUP_CHEST)
		put(4, pose.pelvis + axis * 0.3, C.TorsoRadius, HITGROUP_STOMACH)
		put(5, pose.pelvis, C.TorsoRadius, HITGROUP_STOMACH)

		return vols, 5
	end

	local eyes = originalShootPos(ply)
	local up = veh:GetUp()

	put(1, eyes - up * 2, C.HeadRadius, HITGROUP_HEAD)
	put(2, eyes - up * 12, C.TorsoRadius, HITGROUP_CHEST)
	put(3, eyes - up * 19, C.TorsoRadius, HITGROUP_CHEST)
	put(4, eyes - up * 26, C.TorsoRadius, HITGROUP_STOMACH)

	return vols, 4
end

 
 
 













 
function MRP_DriveBy.IsPhone(wep)
	return IsValid(wep) and MRP_Phone ~= nil and wep:GetClass() == MRP_Phone.Class
end







hook.Add("PlayerSwitchWeapon", "MRP_DriveBy.Switch", function(ply, _, new)
	if MRP_DriveBy.IsSmoking(ply) and not MRP_DriveBy.IsOut(ply) then
		if MRP_DriveBy.IsSmokeItem(new) then return end

		if MRP_DriveBy.IsPhone(new) then
			if SERVER and MRP_DriveBy.SmokeToPhone then MRP_DriveBy.SmokeToPhone(ply) end

			return true
		end

		if SERVER and MRP_DriveBy.SmokeToGun then MRP_DriveBy.SmokeToGun(ply, new) end

		return true
	end

	if not MRP_DriveBy.IsOut(ply) then return end

	local mode = MRP_DriveBy.Mode(ply)
	if not mode then return end

	if MRP_DriveBy.IsSmokeItem(new) then
		if SERVER and MRP_DriveBy.GunToSmoke then MRP_DriveBy.GunToSmoke(ply, new) end

		return true
	end

	if MRP_DriveBy.IsPhone(new) then
		if SERVER and MRP_DriveBy.GunToPhone then MRP_DriveBy.GunToPhone(ply) end

		return true
	end

	if not MRP_DriveBy.WeaponAllowed(new, mode) then return true end
end)

