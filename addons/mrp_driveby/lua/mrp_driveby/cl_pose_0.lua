-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/cl_pose.lua

























MRP_DriveBy = MRP_DriveBy or {}

local C = MRP_DriveBy.Config

local IsValid = IsValid
local Clamp = math.Clamp
local deg, acos = math.deg, math.acos

local BONE = {
	pelvis = "ValveBiped.Bip01_Pelvis",
	lthigh = "ValveBiped.Bip01_L_Thigh",
	rthigh = "ValveBiped.Bip01_R_Thigh",
	spine1 = "ValveBiped.Bip01_Spine1",
	spine2 = "ValveBiped.Bip01_Spine2",
	neck   = "ValveBiped.Bip01_Neck1",
	head   = "ValveBiped.Bip01_Head1",
	rup    = "ValveBiped.Bip01_R_UpperArm",
	rfore  = "ValveBiped.Bip01_R_Forearm",
	rhand  = "ValveBiped.Bip01_R_Hand",
}

 
local state = setmetatable({}, { __mode = "k" })
MRP_DriveBy.PoseState = state

 

local function rot(a)
	local m = Matrix()
	m:SetAngles(a)
	return m
end

local function rotOf(m)
	return rot(m:GetAngles())
end

 
local function toLocal(v, m)
	return WorldToLocal(v, angle_zero, vector_origin, m:GetAngles())
end

 
 
 
 
local function between(a, b, w)
	local axis = a:Cross(b)
	local len = axis:Length()
	local ang = Angle(0, 0, 0)

	if len < 1e-5 then return ang end

	axis:Div(len)

	local d = deg(acos(Clamp(a:Dot(b), -1, 1))) * (w or 1)
	ang:RotateAroundAxis(axis, d)

	return ang
end

local function bone(ply, key)
	local cache = ply.mrpDriveByBones

	if not cache or cache.model ~= ply:GetModel() then
		cache = { model = ply:GetModel() }
		ply.mrpDriveByBones = cache
	end

	local id = cache[key]

	if id == nil then
		id = ply:LookupBone(BONE[key]) or false
		cache[key] = id
	end

	return id or nil
end

local function setAng(ply, st, b, a)
	ply:ManipulateBoneAngles(b, a, false)
	st.touched[b] = true
	st.applied[b] = a
end

local function setPos(ply, st, b, p)
	ply:ManipulateBonePosition(b, p, false)
	st.touched[b] = true
end

local function reset(ply, st)
	for b in pairs(st.touched) do
		ply:ManipulateBoneAngles(b, angle_zero, false)
		ply:ManipulateBonePosition(b, vector_origin, false)
	end

	table.Empty(st.touched)
	table.Empty(st.applied)
end

local function rebuild(ply)
	ply:InvalidateBoneCache()
	ply:SetupBones()
end








hook.Remove("PostDrawOpaqueRenderables", "MRP_DriveBy.GunAxis")   

local function gunDir(ply)
	local id = ply:LookupAttachment("anim_attachment_RH")
	local att = id and id > 0 and ply:GetAttachment(id)

	return att and att.Ang:Forward()
end

 
 
 









local function calibrate(ply, st, pelvis, seat, p0)
	setPos(ply, st, pelvis, Vector(10, 0, 0))
	rebuild(ply)
	local mx = ply:GetBoneMatrix(pelvis)

	setPos(ply, st, pelvis, Vector(0, 10, 0))
	rebuild(ply)
	local my = ply:GetBoneMatrix(pelvis)

	setPos(ply, st, pelvis, vector_origin)

	if not mx or not my then return false end

	local ex = (mx:GetTranslation() - p0) / 10
	local ey = (my:GetTranslation() - p0) / 10

	if ex:LengthSqr() < 0.25 or ey:LengthSqr() < 0.25 then return false end

	local sa = seat:GetAngles()

	st.seat = seat
	st.ex = WorldToLocal(ex, angle_zero, vector_origin, sa)
	st.ey = WorldToLocal(ey, angle_zero, vector_origin, sa)
	st.ez = st.ex:Cross(st.ey)
	st.ez:Normalize()

	return true
end

 
local function rootOffset(st, seat, dw)
	local sa = seat:GetAngles()
	local ex = LocalToWorld(st.ex, angle_zero, vector_origin, sa)
	local ey = LocalToWorld(st.ey, angle_zero, vector_origin, sa)
	local ez = LocalToWorld(st.ez, angle_zero, vector_origin, sa)

	return Vector(dw:Dot(ex) / ex:LengthSqr(), dw:Dot(ey) / ey:LengthSqr(), dw:Dot(ez))
end

 
local function modelEyes(ply)
	local id = ply:LookupAttachment("eyes")
	local att = id and id > 0 and ply:GetAttachment(id)
	if att then return att.Pos end

	local head = ply:LookupBone("ValveBiped.Bip01_Head1")
	return head and ply:GetBonePosition(head)
end

 
 
 
local function applyCar(ply, st, veh, seat, frac, side, relYaw, pose, pelvis, thighs, b0, bt, rw, dw, aim, chestWorld)
	setAng(ply, st, pelvis, (b0:GetInverseTR() * rw * b0):GetAngles())
	setPos(ply, st, pelvis, rootOffset(st, seat, dw))

	 
	 
	 
	 
	 
	 
	 
	local legs

	if pose.open then
		 
		 
		legs = Angle(0, pose.chestTurn * C.OpenLegFollow, 0)
	else
		local rear = Clamp(side * relYaw / 90, 0, 1)
		rear = rear * rear * (3 - 2 * rear)

		local pitchW = 1 - (1 - rear) * (1 - rear)
		local pitch = Lerp(pitchW, C.ThighDown, C.ThighDownRear) * frac
		local turn = side * C.ThighTurnMax * rear * frac
		legs = Angle(pitch, turn, -side * C.ThighIn * (1 - rear) * frac)
	end

	local down = rot(veh:LocalToWorldAngles(legs)) * rot(veh:GetAngles()):GetInverseTR()
	local rwInv = rw:GetInverseTR()

	for i, t in ipairs(thighs) do
		setAng(ply, st, t, (bt[i]:GetInverseTR() * rwInv * down * bt[i]):GetAngles())
	end

	local _, rel = WorldToLocal(vector_origin, aim, vector_origin, chestWorld)
	local fix = st.aimFix

	ply:SetPoseParameter("aim_yaw", rel.y * C.AimYawSign + fix.y)
	ply:SetPoseParameter("aim_pitch", rel.p * C.AimPitchSign + fix.p)
end

local function poseCar(ply, st, veh, seat, frac)
	local pelvis = bone(ply, "pelvis")
	if not pelvis then return end

	local thighs = {}

	for _, key in ipairs({ "lthigh", "rthigh" }) do
		local t = bone(ply, key)
		if t then thighs[#thighs + 1] = t setAng(ply, st, t, angle_zero) end
	end

	setAng(ply, st, pelvis, angle_zero)
	setPos(ply, st, pelvis, vector_origin)

	rebuild(ply)

	local m0 = ply:GetBoneMatrix(pelvis)
	if not m0 then return end

	local p0 = m0:GetTranslation()

	if st.seat ~= seat and not calibrate(ply, st, pelvis, seat, p0) then return end

	local b0 = rotOf(m0)
	local bt = {}

	for i, t in ipairs(thighs) do
		local mt = ply:GetBoneMatrix(t)
		bt[i] = mt and rotOf(mt) or Matrix()
	end

	local aim = MRP_DriveBy.AimAngles(ply)
	local pose = MRP_DriveBy.CarPose(veh, seat, frac, aim, p0)

	





	local wep = ply:GetActiveWeapon()
	local class = IsValid(wep) and wep:GetClass()

	if not st.aimFix or st.aimFixClass ~= class then
		st.aimFix, st.aimFixClass = Angle(0, 0, 0), class
	end

	local aimArms = frac >= 1 and IsValid(wep)
	local target, side, dw = Vector(pose.eyes), pose.side, pose.pelvis - p0

	 
	local chestWorld = veh:LocalToWorldAngles(pose.ang)
	 
	 
	local restWorld = veh:LocalToWorldAngles(Angle(0, pose.restYaw, 0))
	local rw = rot(chestWorld) * rot(restWorld):GetInverseTR()

	applyCar(ply, st, veh, seat, frac, side, pose.relYaw, pose, pelvis, thighs, b0, bt, rw, dw, aim, chestWorld)

	







	for _ = 1, C.PoseIterations do
		rebuild(ply)

		local m = ply:GetBoneMatrix(pelvis)
		local eyes = modelEyes(ply)
		if not m or not eyes then return end

		 
		local g = aimArms and gunDir(ply)

		if g then
			local _, ga = WorldToLocal(vector_origin, g:Angle(), vector_origin, chestWorld)
			local _, aa = WorldToLocal(vector_origin, aim, vector_origin, chestWorld)
			local fix = st.aimFix

			fix.y = Clamp(fix.y + math.NormalizeAngle(aa.y - ga.y) * C.AimFixGain, -C.AimFixMax, C.AimFixMax)
			fix.p = Clamp(fix.p + math.NormalizeAngle(aa.p - ga.p) * C.AimFixGain, -C.AimFixMax, C.AimFixMax)
		end

		 
		local pa = m:GetTranslation()
		dw = dw + (pose.pelvis - pa)

		 
		local a, b = eyes - pa, target - pose.pelvis
		a:Normalize() b:Normalize()

		local axis = a:Cross(b)
		local len = axis:Length()

		if len > 1e-4 then
			axis:Div(len)

			local corr = Angle(0, 0, 0)
			corr:RotateAroundAxis(axis, deg(acos(Clamp(a:Dot(b), -1, 1))))

			local cm = rot(corr)
			rw = cm * rw
			chestWorld = (cm * rot(chestWorld)):GetAngles()
		end

		applyCar(ply, st, veh, seat, frac, side, pose.relYaw, pose, pelvis, thighs, b0, bt, rw, dw, aim, chestWorld)
	end
end

 
 
 

local reloadStatus

local function isReloading(wep)
	if not IsValid(wep) or not wep.GetStatus then return false end

	reloadStatus = reloadStatus or (TFA and TFA.Enum and TFA.Enum.ReloadStatus)

	return reloadStatus ~= nil and reloadStatus[wep:GetStatus()] == true
end

 
local function worldToBone(m, rw)
	local b = rotOf(m)
	return (b:GetInverseTR() * rw * b):GetAngles()
end

 
local function worldTurn(a, b, frac, maxDeg)
	local axis = a:Cross(b)
	local len = axis:Length()
	if len < 1e-5 then return Matrix() end

	axis:Div(len)

	local d = math.min(deg(acos(Clamp(a:Dot(b), -1, 1))), maxDeg or 180) * (frac or 1)
	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(axis, d)

	return rot(ang)
end

 
local function aimFrame(dir, vup)
	local u = vup - dir * vup:Dot(dir)

	if u:LengthSqr() < 1e-4 then u = Vector(1, 0, 0) end
	u:Normalize()

	return dir:AngleEx(u)
end

 
 
 
 
 
local function swing(a, dir, vup, w)
	local cur = aimFrame(a, vup)
	local tgt = LerpAngle(w, cur, aimFrame(dir, vup))

	return rot(tgt) * rot(cur):GetInverseTR()
end








local function bikeArmYaw(st, yaw)
	local left, right = C.BikeAimYawLeft, C.BikeAimYawRight

	if yaw <= left and yaw >= -right then
		st.bikeSide = nil
		return yaw
	end

	local dL = math.abs(math.NormalizeAngle(yaw - left))
	local dR = math.abs(math.NormalizeAngle(yaw + right))
	local side = dL < dR and "L" or "R"

	if st.bikeSide and st.bikeSide ~= side and math.abs(dL - dR) < C.BikeSideHysteresis then
		side = st.bikeSide
	end

	st.bikeSide = side

	return side == "L" and left or -right
end

local function poseBike(ply, st, veh, frac)
	local up, fore, hand = bone(ply, "rup"), bone(ply, "rfore"), bone(ply, "rhand")
	if not (up and fore and hand) then return end

	local spines = {}
	for _, key in ipairs({ "spine1", "spine2" }) do
		local b = bone(ply, key)
		if b then spines[#spines + 1] = b end
	end

	local neck, head = bone(ply, "neck"), bone(ply, "head")
	local wep = ply:GetActiveWeapon()

	 
	st.reload = math.Approach(st.reload or 0, isReloading(wep) and 1 or 0, FrameTime() * 5)

	local w = frac * (1 - st.reload * 0.85)

	local aim = MRP_DriveBy.AimAngles(ply)
	local la = veh:WorldToLocalAngles(aim)
	local yaw = bikeArmYaw(st, math.NormalizeAngle(la.y))
	local pitch = Clamp(math.NormalizeAngle(la.p), C.BikeAimPitchUp, C.BikeAimPitchDown)
	local dir = veh:LocalToWorldAngles(Angle(pitch, yaw, 0)):Forward()

	 
	 
	for _, b in ipairs(spines) do setAng(ply, st, b, angle_zero) end
	for _, b in ipairs({ neck, head, up, fore, hand }) do
		if b then setAng(ply, st, b, angle_zero) end
	end

	 
	 
	ply:SetPoseParameter("head_pitch", 0)
	ply:SetPoseParameter("head_yaw", 0)

	rebuild(ply)

	 
	local twist = Clamp(yaw * C.BikeSpineFollow, -C.BikeSpineMax, C.BikeSpineMax) * w
	local vup = veh:GetUp()

	for _, b in ipairs(spines) do
		local m = ply:GetBoneMatrix(b)

		if m then
			local a = Angle(0, 0, 0)
			a:RotateAroundAxis(toLocal(vup, m), twist / #spines)
			setAng(ply, st, b, a)
		end
	end

	rebuild(ply)

	 
	 
	local id = ply:LookupAttachment("eyes")
	local eyes = id and id > 0 and ply:GetAttachment(id)

	if eyes and neck and head then
		local lookLocal = Angle(Clamp(math.NormalizeAngle(la.p), -C.BikeHeadUp, C.BikeHeadDown), la.y, 0)
		local look = veh:LocalToWorldAngles(lookLocal):Forward()
		local mn, mhd = ply:GetBoneMatrix(neck), ply:GetBoneMatrix(head)

		if mn and mhd then
			local f = eyes.Ang:Forward()
			setAng(ply, st, neck, worldToBone(mn, worldTurn(f, look, 0.4 * frac, C.BikeHeadMax)))
			setAng(ply, st, head, worldToBone(mhd, worldTurn(f, look, 0.6 * frac, C.BikeHeadMax)))
		end
	end

	 
	local mu, mf = ply:GetBoneMatrix(up), ply:GetBoneMatrix(fore)
	if not (mu and mf) then return end

	local armDir = mf:GetTranslation() - mu:GetTranslation()
	armDir:Normalize()

	setAng(ply, st, up, worldToBone(mu, swing(armDir, dir, vup, w)))
	rebuild(ply)

	 
	local mf2, mh = ply:GetBoneMatrix(fore), ply:GetBoneMatrix(hand)
	if not (mf2 and mh) then return end

	local foreDir = mh:GetTranslation() - mf2:GetTranslation()
	foreDir:Normalize()

	setAng(ply, st, fore, worldToBone(mf2, swing(foreDir, dir, vup, w)))

	 
	 
	rebuild(ply)

	local rh = ply:LookupAttachment("anim_attachment_RH")
	local att = rh and rh > 0 and ply:GetAttachment(rh)
	local mh2 = ply:GetBoneMatrix(hand)

	if att and mh2 then
		local upv = vup - dir * vup:Dot(dir)
		upv:Normalize()

		local target = dir:AngleEx(upv)
		target:RotateAroundAxis(dir, C.BikeGunCant)
		target = LerpAngle(w, att.Ang, target)

		setAng(ply, st, hand, worldToBone(mh2, rot(target) * rot(att.Ang):GetInverseTR()))
	end
end

 
 
 

local function pose(ply)
	local mode, veh, seat = MRP_DriveBy.Mode(ply)
	local frac = mode and MRP_DriveBy.Fraction(ply) or 0
	local st = state[ply]

	if frac <= 0 then
		if st then
			reset(ply, st)
			state[ply] = nil
		end

		return
	end

	if not st then
		st = { touched = {}, applied = {} }
		state[ply] = st
	end

	 
	local frame = FrameNumber()
	if st.frame == frame then return end
	st.frame = frame

	if mode == "car" then
		poseCar(ply, st, veh, seat, frac)
	else
		poseBike(ply, st, veh, frac)
	end

	ply:InvalidateBoneCache()
end

















local tireurs = MRP_DriveBy.PoseTireurs or setmetatable({}, { __mode = "k" })
MRP_DriveBy.PoseTireurs = tireurs

hook.Add("EntityNetworkedVarChanged", "MRP_DriveBy.Pose", function(ent, name, old, new)
	if name == C.NW_On and new then tireurs[ent] = true end
end)

local nextRonde = 0

hook.Add("PreDrawOpaqueRenderables", "MRP_DriveBy.Pose", function(depth, sky)
	if depth or sky then return end

	local now = RealTime()
	if now >= nextRonde then
		nextRonde = now + 1
		for _, ply in player.Iterator() do
			if state[ply] or MRP_DriveBy.IsOut(ply) then tireurs[ply] = true end
		end
	end

	for ply in pairs(tireurs) do
		if not IsValid(ply) or not ply:IsPlayer() then
			tireurs[ply] = nil
		elseif not ply:IsDormant() then
			if state[ply] or MRP_DriveBy.IsOut(ply) then pose(ply) end
			if not state[ply] and not MRP_DriveBy.IsOut(ply) then tireurs[ply] = nil end
		end
	end
end)












local SHADOW_DEPTH = STUDIO_SHADOWDEPTHTEXTURE or 0x40000000

hook.Add("PrePlayerDraw", "MRP_DriveBy.Pose", function(ply, flags)
	local st = state[ply]
	local shadow = flags ~= nil and bit.band(flags, SHADOW_DEPTH) ~= 0

	if st and (shadow or st.frame == FrameNumber()) then
		for b, a in pairs(st.applied) do ply:ManipulateBoneAngles(b, a, false) end
		return
	end

	if shadow then return end

	pose(ply)
end, HOOK_LOW)





timer.Create("MRP_DriveBy.PoseSweep", 0.5, 0, function()
	for ply, st in pairs(state) do
		if not IsValid(ply) then
			state[ply] = nil
		elseif not MRP_DriveBy.Mode(ply) or MRP_DriveBy.Fraction(ply) <= 0 then
			reset(ply, st)
			state[ply] = nil
		end
	end
end)













local SIT = {
	pistol = "sit_pistol", revolver = "sit_pistol", duel = "sit_duel",
	smg = "sit_smg1", ar2 = "sit_ar2", shotgun = "sit_shotgun",
	crossbow = "sit_crossbow", rpg = "sit_rpg", physgun = "sit_physgun",
	melee = "sit_melee", melee2 = "sit_melee2", knife = "sit_knife",
	grenade = "sit_grenade", slam = "sit_slam", fist = "sit_fist",
}

local function sitSequence(ply, wep)
	local hold = string.lower(tostring(wep:GetHoldType() or ""))

	 
	if hold == "passive" or hold == "normal" or hold == "" then
		hold = string.lower(tostring(wep.DefaultHoldType or wep.HoldType or ""))
	end

	local seq = ply:LookupSequence(SIT[hold] or "sit_pistol")
	if seq < 0 then seq = ply:LookupSequence("sit_pistol") end

	return seq
end

hook.Add("CalcMainActivity", "MRP_DriveBy.BikeSeq", function(ply)
	if not MRP_DriveBy.IsOut(ply) then return end

	local mode, _, _, index = MRP_DriveBy.Mode(ply)
	if not mode then return end

	local seq

	if mode == "bike" then
		if index < 2 then return end
		seq = ply:LookupSequence("sit")
	else
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) then return end
		seq = sitSequence(ply, wep)
	end

	if not seq or seq < 0 then return end

	ply.CalcIdeal = mode == "bike" and ACT_STAND or ACT_HL2MP_SIT
	ply.CalcSeqOverride = seq

	return ply.CalcIdeal, ply.CalcSeqOverride
end, HOOK_HIGH)

