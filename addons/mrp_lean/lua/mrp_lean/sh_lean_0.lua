-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/sh_lean.lua






















MRP_Lean = MRP_Lean or {}

local C = MRP_Lean.Config

local NW_TO, NW_AT, NW_FROM = "mrp_lean.to", "mrp_lean.at", "mrp_lean.from"

 
 
 

 
 
 
 
 
 
 
function MRP_Lean.WeaponAllowed(wep)
	if not IsValid(wep) then return false end

	local class = string.lower(wep:GetClass())

	if MRP_Lean.DenyList()[class] then return false end
	if MRP_Lean.AllowList()[class] then return true end

	if not wep.IsTFAWeapon then return false end
	if wep.IsMelee and not MRP_Lean.AllowMelee() then return false end

	return true
end

 
 
 

 
local function inEmote(ply)
	local E = MRP_Emotes
	if not E then return false end

	local t = SERVER and E.Active or E.Playing

	return t ~= nil and t[ply] ~= nil
end

 
 
 
 
 
 
 
function MRP_Lean.CanLean(ply, mv)
	if not MRP_Lean.Enabled() then return false end
	if not ply:Alive() or ply:InVehicle() then return false end

	 
	 
	if MRP_Prone.IsProne(ply) then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK then return false end    
	if not ply:OnGround() then return false end
	if ply:Crouching() and not MRP_Lean.AllowCrouch() then return false end

	 
	if mv and mv:KeyDown(IN_SPEED)
		and (mv:GetForwardSpeed() ~= 0 or mv:GetSideSpeed() ~= 0) then
		return false
	end

	if not MRP_Lean.WeaponAllowed(ply:GetActiveWeapon()) then return false end
	if inEmote(ply) then return false end

	if hook.Run("MRP_Lean.CanLean", ply) == false then return false end

	return true
end

 
 
 

 
 
 
function MRP_Lean.Fraction(ply, t)
	local to = ply:GetNW2Int(NW_TO, 0)
	local from = ply:GetNW2Float(NW_FROM, 0)

	if to == from then return to end

	local span = C.Duration * math.abs(to - from)
	local at = ply:GetNW2Int(NW_AT, 0) * engine.TickInterval()
	local k = math.Clamp(((t or CurTime()) - at) / span, 0, 1)

	k = k * k * (3 - 2 * k)

	return from + (to - from) * k
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Lean.BonePose(ply, bone, deg, shift, frac)
	if frac == 0 then return angle_zero, vector_origin end

	local m = ply:GetBoneMatrix(bone)
	if not m then return angle_zero, vector_origin end

	local scale = frac * MRP_Lean.Amount() / 16
	local yaw = Angle(0, ply:EyeAngles().y, 0)

	local undo = Matrix()
	undo:SetAngles(ply:GetManipulateBoneAngles(bone))

	local base = m * undo:GetInverseTR()
	local axis = WorldToLocal(yaw:Forward(), angle_zero, vector_origin, base:GetAngles())

	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(axis, deg * scale)
	ang = Angle(math.Round(ang.p, 1), math.Round(ang.y, 1), math.Round(ang.r, 1))

	local pos = vector_origin

	if shift and shift ~= 0 then
		local parent = ply:GetBoneParent(bone)
		local pm = parent and parent >= 0 and ply:GetBoneMatrix(parent)

		if pm then
			pos = WorldToLocal(yaw:Right() * (shift * scale), angle_zero, vector_origin, pm:GetAngles())
			pos = Vector(math.Round(pos.x, 1), math.Round(pos.y, 1), math.Round(pos.z, 1))
		end
	end

	return ang, pos
end

 
 
 
 
function MRP_Lean.ApplyBones(ply, frac)
	for _, b in ipairs(C.Bones) do
		local bone = ply:LookupBone(b[1])

		if bone then
			local ang, pos = MRP_Lean.BonePose(ply, bone, b[2], b[3], frac)

			if ang ~= ply:GetManipulateBoneAngles(bone) then
				ply:ManipulateBoneAngles(bone, ang, false)
			end

			if pos ~= ply:GetManipulateBonePosition(bone) then
				ply:ManipulateBonePosition(bone, pos, false)
			end
		end
	end
end

 
function MRP_Lean.Target(ply)
	return ply:GetNW2Int(NW_TO, 0)
end

 
 
 
 
 
 
 
 
 
 
 
 
local function retarget(ply, want, now, forced)
	local to = ply:GetNW2Int(NW_TO, 0)
	if want == to then return end

	local interval = engine.TickInterval()
	local tick = math.floor(now / interval + 0.5)
	local at = ply:GetNW2Int(NW_AT, 0)

	if not forced and tick >= at then
		local since = (tick - at) * interval

		if since < C.MinInterval then return end
		if want ~= 0 and since < MRP_Lean.Cooldown() then return end
	end

	local cur = MRP_Lean.Fraction(ply, tick * interval)

	ply:SetNW2Float(NW_FROM, cur)
	ply:SetNW2Int(NW_AT, tick)
	ply:SetNW2Int(NW_TO, want)
end

 
 
 

local hullMins, hullMaxs = Vector(-C.Hull, -C.Hull, -C.Hull), Vector(C.Hull, C.Hull, C.Hull)
local traceOut = {}
local trace = { mask = MASK_SOLID, mins = hullMins, maxs = hullMaxs, output = traceOut }

 
 
 
 
 
local function setViewXY(ply, x, y)
	local vo, vd, cur = ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetCurrentViewOffset()

	ply:SetViewOffset(Vector(x, y, vo.z))
	ply:SetViewOffsetDucked(Vector(x, y, vd.z))
	ply:SetCurrentViewOffset(Vector(x, y, cur.z))
end

hook.Add("SetupMove", "MRP_Lean.Move", function(ply, mv)
	








	if ply.mrpLeanRest and not mv:KeyDown(C.InLeft) and not mv:KeyDown(C.InRight)
		and ply:GetNW2Int(NW_TO, 0) == 0 then
		return
	end

	local now = CurTime()

	 
	local want = 0
	local allowed = MRP_Lean.CanLean(ply, mv)

	if allowed then
		local l, r = mv:KeyDown(C.InLeft), mv:KeyDown(C.InRight)

		if l ~= r then want = l and -1 or 1 end
	end

	





	if SERVER or IsFirstTimePredicted() then
		retarget(ply, want, now, not allowed)
	end

	local frac = MRP_Lean.Fraction(ply, now)

	if frac == 0 then
		 
		local vo = ply:GetViewOffset()

		if vo.x ~= 0 or vo.y ~= 0 then setViewXY(ply, 0, 0) end

		 
		if want == 0 then ply.mrpLeanRest = true end

		return
	end

	ply.mrpLeanRest = nil

	 
	local slow = Lerp(math.abs(frac), 1, MRP_Lean.SpeedFactor())

	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * slow)
	mv:SetMaxSpeed(mv:GetMaxSpeed() * slow)

	




	local right = Angle(0, mv:GetAngles().y, 0):Right()
	local base = mv:GetOrigin()

	base.z = base.z + ply:GetCurrentViewOffset().z

	trace.start = base
	trace.endpos = base + right * (frac * MRP_Lean.Amount())
	trace.filter = ply

	util.TraceHull(trace)

	if traceOut.StartSolid then
		setViewXY(ply, 0, 0)
	else
		local off = traceOut.HitPos - base

		setViewXY(ply, off.x, off.y)
	end
end)





hook.Add("PlayerSpawn", "MRP_Lean.Reset", function(ply)
	ply:SetNW2Int(NW_TO, 0)
	ply:SetNW2Float(NW_FROM, 0)
	ply:SetNW2Int(NW_AT, 0)
end)


