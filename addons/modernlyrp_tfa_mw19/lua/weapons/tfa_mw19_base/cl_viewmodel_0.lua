-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/cl_viewmodel.lua
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local M = MW2TFA.Math
local U = MW2TFA.Utils
local CV = MW2TFA.CV

local lerp = Lerp
local clamp = math.Clamp
local safeLerp = M.SafeLerp

 
 
 

SWEP.MW_AimDeltaLerp = 0
SWEP.MW_ReloadDeltaLerp = 1
SWEP.MW_LocomotionDeltaLerp = 0
SWEP.MW_TurningDelta = 0
SWEP.MW_JogDelta = 0
SWEP.MW_SprintDelta = 0
SWEP.MW_LeftGripTarget = 1
SWEP.MW_LeftGripLerp = 1
SWEP.MW_RightGripTarget = 1
SWEP.MW_RightGripLerp = 1
SWEP.MW_MiscGripTarget = 1
SWEP.MW_MiscGripLerp = 1

local function locomotion(self, vm)
	local p = self:GetOwner()
	local mw = self.MW
	local rft = RealFrameTime()

	local fovAimMult = clamp(mw.Zoom.FovMultiplier or 1, 0.5, 1)
	local aimDelta = lerp(self.MW_AimDeltaLerp, 1, 0.03 * fovAimMult * (mw.Zoom.MovementMultiplier or 1))

	local reloading = TFA.Enum.ReloadStatus[self:GetStatus()] and -1 or 1
	self.MW_ReloadDeltaLerp = clamp(self.MW_ReloadDeltaLerp + reloading * FrameTime(), 0, 1)

	local vel = p:GetVelocity()
	vel.z = 0
	local len = math.max(vel:Length(), 0.01)

	if not p:IsOnGround() or (p.GetSliding and p:GetSliding()) then
		self.MW_LocomotionDeltaLerp = safeLerp(6 * rft, self.MW_LocomotionDeltaLerp, 0)
	else
		self.MW_LocomotionDeltaLerp = safeLerp(4 * rft, self.MW_LocomotionDeltaLerp, len / math.max(p:GetWalkSpeed(), 1))
	end

	local slowWalkPoint = p:GetSlowWalkSpeed() / math.max(p:GetWalkSpeed(), 1)
	local slowWalkDelta = math.max(1 - math.abs(slowWalkPoint - self.MW_LocomotionDeltaLerp) / math.max(slowWalkPoint, 0.001), self.MW_TurningDelta)
	local jogDelta = self.MW_LocomotionDeltaLerp - slowWalkDelta

	vm:SetPoseParameter("jog_loop", math.min(jogDelta * aimDelta, aimDelta))
	vm:SetPoseParameter("walk_loop", math.min(slowWalkDelta * aimDelta, aimDelta))

	local z = math.min(p:GetVelocity().z, 0)
	local fall = math.min(math.min(z + 500, 0) / -1100, 1)
	vm:SetPoseParameter("freefall_loop", fall * lerp(self.MW_AimDeltaLerp, 1, 0.1))

	local sprintPoint = p:GetRunSpeed() / math.max(p:GetWalkSpeed(), 1)
	local sprintDelta = (self.MW_LocomotionDeltaLerp - 1) / math.max(sprintPoint - 1, 0.001)
	self.MW_SprintDelta = clamp(sprintDelta * self.MW_ReloadDeltaLerp * (1 - self.MW_AimDeltaLerp), 0, 1)
	vm:SetPoseParameter("sprint_loop", self.MW_SprintDelta)
	vm:SetPoseParameter("super_sprint_loop", self.MW_SprintDelta)

	local jog = M.CosineInterp(self.MW_LocomotionDeltaLerp * clamp(1 - sprintDelta, 0, 1), 0, 1)
	self.MW_JogDelta = jog * self.MW_ReloadDeltaLerp * (1 - self.MW_AimDeltaLerp)
	vm:SetPoseParameter("jog_offset", self.MW_JogDelta)
end

 
 
 
function SWEP:MW_CheckGripSequence(vm)
	local seq, cycle = vm:GetSequence(), vm:GetCycle()

	if seq ~= self.MW_GripLastSeq or cycle < (self.MW_GripLastCycle or 0) - 0.5 then
		self.MW_LeftGripTarget = 1
		self.MW_RightGripTarget = 1
		self.MW_MiscGripTarget = 1
	end

	self.MW_GripLastSeq = seq
	self.MW_GripLastCycle = cycle
end

local function grips(self, vm)
	local mw = self.MW
	local rft = RealFrameTime()

	self:MW_CheckGripSequence(vm)

	if mw.GripPoseParameters then
		for _, pp in ipairs(mw.GripPoseParameters) do
			vm:SetPoseParameter(pp, 0)
		end

		self.MW_LeftGripLerp = math.Approach(self.MW_LeftGripLerp, self.MW_LeftGripTarget, 10 * rft)

		if mw.m_GripPoseParameter then
			vm:SetPoseParameter(mw.m_GripPoseParameter, self.MW_LeftGripLerp)
		end
	end

	if mw.GripPoseParameters2 then
		for _, pp in ipairs(mw.GripPoseParameters2) do
			vm:SetPoseParameter(pp, 0)
		end

		self.MW_RightGripLerp = math.Approach(self.MW_RightGripLerp, self.MW_RightGripTarget, 10 * rft)

		if mw.m_GripPoseParameter2 then
			vm:SetPoseParameter(mw.m_GripPoseParameter2, self.MW_RightGripLerp)
		end
	end

	if mw.GripPoseParameters3 then
		for _, pp in ipairs(mw.GripPoseParameters3) do
			vm:SetPoseParameter(pp, 0)
		end

		self.MW_MiscGripLerp = math.Approach(self.MW_MiscGripLerp, self.MW_MiscGripTarget, 10 * rft)

		if mw.m_GripPoseParameter3 then
			vm:SetPoseParameter(mw.m_GripPoseParameter3, self.MW_MiscGripLerp)
		end
	end
end

 
 
 
 
 
 
 
local function resetPoseParameters(self, vm)
	local mdl = vm:GetModel()

	if self.MW_PoseNamesModel ~= mdl then
		local names = {}
		for i = 0, vm:GetNumPoseParameters() - 1 do
			names[#names + 1] = vm:GetPoseParameterName(i)
		end
		self.MW_PoseNames, self.MW_PoseNamesModel = names, mdl
	end

	for _, name in ipairs(self.MW_PoseNames) do
		vm:SetPoseParameter(name, 0)
	end
end

function SWEP:MW_SetPoseParameters(vm)
	resetPoseParameters(self, vm)

	self.MW_AimDeltaLerp = safeLerp(30 * RealFrameTime(), self.MW_AimDeltaLerp, self:MW_GetRenderAimDelta())

	vm:SetPoseParameter("aim_offset", self.MW_AimDeltaLerp)
	vm:SetPoseParameter("hybrid_offset", self:GetMWAimMode())
	vm:SetPoseParameter("firemode_offset", self:MW_GetFiremode() - 1)
	vm:SetPoseParameter("empty_offset", (self:Clip1() <= 0 or not self:GetMWRechambered()) and 1 or 0)
	vm:SetPoseParameter("bipod", self:GetMWBipodDeployed() and 1 or 0)

	locomotion(self, vm)
	grips(self, vm)

	if isfunction(self.MW.SetPoseParameters) then
		pcall(self.MW.SetPoseParameters, self.MWProxy, vm)
	end
end

function SWEP:PreDrawViewModel(vm, wep, ply, flags)
	local ret = BaseClass.PreDrawViewModel(self, vm, wep, ply, flags)

	if self.MW and IsValid(vm) then
		 
		self.MW_VMSkinActive = ret ~= true and self:MW_SkinBegin(vm) or false

		local held = self:MW_GetHeldCycle(vm)

		if held then
			vm:SetCycle(held)
		end

		self:MW_SetPoseParameters(vm)
		vm:InvalidateBoneCache()
	end

	return ret
end

 
 
 

local CL_EVENT_SOUND = 5004
local CL_EVENT_EJECTBRASS1 = 6001
local CL_EVENT_DISPATCHEFFECT0 = 9001
local CL_EVENT_DISPATCHEFFECT1 = 9011
local CL_EVENT_DISPATCHEFFECT2 = 9021
local CL_EVENT_DISPATCHEFFECT3 = 9031
local CL_EVENT_DISPATCHEFFECT4 = 9041

function SWEP:MW_HandleSound(name)
	local args = string.Explode(" ", name)
	local soundName = args[1]
	if not soundName or soundName == "" then return end

	local overrides = self.MW.SoundOverrides
	if overrides and overrides[soundName] then
		soundName = overrides[soundName]
	end

	local spatial

	if args[2] ~= nil then
		local comps = string.Explode(",", args[2])

		if #comps <= 1 then
			spatial = Vector(tonumber(args[2]) or 0, tonumber(args[3]) or 0, tonumber(args[4]) or 0)
		else
			spatial = Vector(tonumber(comps[1]) or 0, tonumber(comps[2]) or 0, tonumber(comps[3]) or 0)
		end
	end

	local vm = self.OwnerViewModel

	if spatial and not spatial:IsZero() and IsValid(vm) then
		local owner = self:GetOwner()
		if IsValid(owner) and not owner:IsOnGround() then return end

		local ang = vm:GetAngles()
		local pos = vm:GetPos()
		pos:Add(ang:Forward() * spatial.y)
		pos:Add(ang:Right() * spatial.x)
		pos:Add(ang:Up() * spatial.z)

		sound.Play(soundName, pos)
		return
	end

	local rate = IsValid(vm) and vm:GetPlaybackRate() or 1
	self:EmitSound(soundName, 0, clamp(rate, 1, 1.1) * 100, 0, 0, SND_SHOULDPAUSE)
end

function SWEP:MW_HandleEjection(attName)
	if isfunction(self.MW.HandleEjection) then
		local ok, ret = pcall(self.MW.HandleEjection, self.MWProxy, attName)
		if ok and ret then return end
	end

	local shell = self.MW.Shell
	if not shell then return end

	local ent, attId = self:MW_FindViewModelAttachment(attName)
	if not attId then return end

	local att = ent:GetAttachment(attId)
	if not att then return end

	local data = EffectData()
	data:SetEntity(self)
	data:SetOrigin(att.Pos)
	data:SetAngles(att.Ang)
	data:SetFlags(1)

	local owner = self:GetOwner()
	if IsValid(owner) then
		data:SetNormal(owner:GetVelocity():GetNormalized())
		data:SetMagnitude(owner:GetVelocity():Length())
	end

	if istable(shell) and shell[1] then
		for _, s in ipairs(shell) do
			util.Effect(MW2TFA.TranslateShellEffect(s), data)
		end
	elseif istable(shell) then
		util.Effect("mw2tfa_shelleject_comp", data)
	else
		util.Effect(MW2TFA.TranslateShellEffect(shell), data)
	end
end

function SWEP:MW_HandleParticle(partName, attName)
	local pe = self.MW.ParticleEffects
	if pe and pe[partName] ~= nil then
		partName = pe[partName]
	end

	if not partName or partName == "" then return end

	local ent, attId = self:MW_FindViewModelAttachment(attName)
	if not attId then return end

	self.MW_Particles = self.MW_Particles or {}

	local old = self.MW_Particles[partName]
	if old and old:IsValid() then
		old:StopEmissionAndDestroyImmediately()
	end

	local ps = CreateParticleSystem(ent, partName, PATTACH_POINT_FOLLOW, attId)
	if not ps then return end

	ps:SetIsViewModelEffect(true)
	ps:SetShouldDraw(false)
	self.MW_Particles[partName] = ps
end

 
 
 
 
local ONE_SHOT = {[CL_EVENT_SOUND] = true, [CL_EVENT_EJECTBRASS1] = true, [CL_EVENT_DISPATCHEFFECT0] = true, [CL_EVENT_DISPATCHEFFECT3] = true}

function SWEP:MW_IsReplayedEvent(event)
	if not ONE_SHOT[event] or game.SinglePlayer() then return false end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return false end

	local seq, cycle = vm:GetSequence(), vm:GetCycle()
	local g = self.MW_EventGuard

	if not g or g.seq ~= seq or g.serial ~= self.MW_SeqSerial then
		local info = vm:GetSequenceInfo(seq)
		g = {seq = seq, serial = self.MW_SeqSerial, cycle = -1, loops = info and bit.band(info.flags or 0, 1) ~= 0}
		self.MW_EventGuard = g
	end

	if cycle < g.cycle - 0.005 then
		if not (g.loops and cycle < g.cycle - 0.5) then return true end  
	end

	g.cycle = cycle
	return false
end

function SWEP:FireAnimationEvent(pos, ang, event, options)
	if not self.MW then return BaseClass.FireAnimationEvent(self, pos, ang, event, options) end

	if self:MW_IsReplayedEvent(event) then return true end

	options = options or ""

	if event == CL_EVENT_SOUND then
		self:MW_HandleSound(options)
		return true
	end

	if event == CL_EVENT_EJECTBRASS1 then
		self:MW_HandleEjection(options)
		return true
	end

	if event == CL_EVENT_DISPATCHEFFECT0 then
		local args = string.Explode(" ", options)
		if args[1] and args[2] then
			self:MW_HandleParticle(args[1], args[2])
		end
		return true
	end

	if event == CL_EVENT_DISPATCHEFFECT1 or event == CL_EVENT_DISPATCHEFFECT2 or event == CL_EVENT_DISPATCHEFFECT4 then
		local vm = self.OwnerViewModel
		if IsValid(vm) then self:MW_CheckGripSequence(vm) end

		local target = tonumber(options) or 0

		if event == CL_EVENT_DISPATCHEFFECT1 then
			self.MW_LeftGripTarget = target
		elseif event == CL_EVENT_DISPATCHEFFECT2 then
			self.MW_RightGripTarget = target
		else
			self.MW_MiscGripTarget = target
		end

		return true
	end

	if event == CL_EVENT_DISPATCHEFFECT3 then
		MW2TFA.API.AttachmentFunction(self.MWProxy, options)
		return true
	end

	 
	if event == 5001 or event == 5011 or event == 5021 or event == 5031 or event == 5003 or event == 21 or event == 6002 then
		return true
	end
end

function SWEP:MW_StopViewModelEffects()
	for name, ps in pairs(self.MW_Particles or {}) do
		if ps and ps:IsValid() then
			ps:StopEmissionAndDestroyImmediately()
		end

		self.MW_Particles[name] = nil
	end
end

 
 
 

function SWEP:MW_UpdateCameraMatrix(vm)
	local bone = U.LookupBoneCached(vm, "tag_camera")
	if not bone then
		self.MW_CameraMatrix = nil
		return
	end

	local matrix = vm:GetBoneMatrix(bone)
	if not matrix then return end

	 
	local world = Matrix()
	world:SetTranslation(self.MW_LastVMPos or vm:GetPos())
	world:SetAngles(self.MW_LastVMAng or vm:GetAngles())

	self.MW_CameraMatrix = matrix:GetInverse() * world
end

function SWEP:MW_ShakeCamera()
	if not self.Camera or not self.MW then return end
	self.Camera.Shake = self.MW.Recoil.Shake or 0
end

function SWEP:CalcView(ply, pos, ang, fov)
	if not self.MW or not self.Camera then return BaseClass.CalcView(self, ply, pos, ang, fov) end
	if ply ~= GetViewEntity() then return pos, ang, fov end

	local cam = self.Camera
	local mw = self.MW
	local ft = FrameTime()

	 
	 
	self.MW_ViewBasePos = Vector(pos)
	self.MW_ViewBaseAng = Angle(ang)
	self.MW_ViewBaseFrame = FrameNumber()

	 
	local camMat = self.MW_CameraMatrix

	if camMat and not ply:ShouldDrawLocalPlayer() then
		local cameraPos, cameraAng = camMat:GetTranslation(), camMat:GetAngles()
		 
		local k = hook.Run("MW2TFA_CameraAnimScale", self, ply)
		if isnumber(k) and k < 1 then k = math.max(k, 0) cameraPos:Mul(k) cameraAng:Normalize() cameraAng:Mul(k) end

		ang:RotateAroundAxis(ang:Forward(), cameraAng.r)
		ang:RotateAroundAxis(ang:Up(), -cameraAng.y)
		ang:RotateAroundAxis(ang:Right(), cameraAng.p)

		M.VectorAddAndMul(pos, ang:Forward(), -cameraPos.x)
		M.VectorAddAndMul(pos, ang:Up(), -cameraPos.z)
		M.VectorAddAndMul(pos, ang:Right(), cameraPos.y)
	end

	ang.p = clamp(ang.p, -89, 89)

	 
	local rpm = clamp((mw.Primary.RPM or 600) / 10, 55, 90)
	local rate = 20 - (60 / (rpm * 10)) * 100
	cam.Shake = safeLerp(rate * ft, cam.Shake, 0)

	local aim = self:MW_GetRenderAimDelta()
	local pitch = math.cos(CurTime() * rpm) * (cam.Shake * 0.5) * safeLerp(aim, 1, 0.4)
	local shake = Angle(pitch, 0, math.sin(CurTime() * rpm))
	shake:Mul(cam.Shake * lerp(aim, 1, mw.Recoil.AdsShakeMultiplier or 1))
	ang:Add(shake)

	local vp = ply:GetViewPunchAngles()
	vp:Mul(safeLerp(aim, mw.Recoil.Crosshair or 0.3, 0))
	ang:Sub(vp)

	 
	M.SafeLerpAngle(10 * ft, cam.LerpBreathing, self:MW_GetBreathingAngle())
	ang:Add(cam.LerpBreathing)

	M.VectorAddAndMul(pos, ang:Forward(), -cam.Shake)

	if mw.Cone.DecreaseEveryShot ~= nil and mw.Cone.MinDecreaseEveryShot ~= nil then
		cam.SprayEffect = safeLerp(10 * ft, cam.SprayEffect, (1 - self:MW_GetConeDecreaseMul()) * 10)
	end

	cam.AimDelta = safeLerp(20 * ft, cam.AimDelta, aim)
	cam.AimModeDelta = safeLerp(20 * ft, cam.AimModeDelta, self:GetMWAimModeDelta())

	 
	fov = fov + cam.Shake * 1.5
	fov = fov - lerp(cam.AimDelta, cam.SprayEffect, 0)
	cam.Fov = fov

	 
	cam.LerpCustomization = safeLerp(5 * ft, cam.LerpCustomization, self:GetCustomizing() and 1 or 0)
	local back = ang:Forward()
	back:Mul(cam.LerpCustomization * -3)
	pos:Add(back)

	return pos, ang, fov
end

 
 
 

local function sightCompensate(self)
	return self:MW_GetSight() and 0.5 * (self.MW.Zoom.FovMultiplier or 1) or 1
end

local function initMotion(self)
	if self.MW_Motion then return self.MW_Motion end

	local function spring(sc, wc)
		return {target = 0, lerp = 0, vel = 0, sc = sc, wc = wc}
	end

	self.MW_Motion = {
		aimDelta = 0,
		aimModeDelta = 0,
		lastZVel = 0,
		landTarget = 0,
		movement = {x = spring(100, 1), y = spring(100, 1), z = spring(100, 1)},
		swayAngle = nil,
		sway = {p = spring(150, 1), ya = spring(150, 1), r = spring(150, 1), x = spring(150, 1), y = spring(150, 1), z = spring(150, 1)},
		offsetPos = M.CreateVectorSpring(150, 1.5),
		offsetAng = {p = spring(150, 0.75), ya = spring(120, 1), r = spring(100, 1.5)},
		jogOffsetDelta = 0,
		sprintOffsetDelta = 0,
		recoilPos = M.CreateVectorSpring(40, 1),
		recoilAng = M.CreateAngleSpring(80, 1),
		recoilPosTarget = Vector(),
		recoilAngTarget = Angle(),
		recoilResetSpeed = 100,
		recoilShakeLerp = 0,
		recoilRollLerp = 0,
		recoilRoll = 0,
		jumpPos = M.CreateVectorSpring(200, 1),
		jumpAng = {p = spring(800, 0.5), ya = spring(200, 1), r = spring(200, 1)},
		jumpDelta = 0,
		onGround = true,
		breathing = {p = spring(100, 1), ya = spring(100, 1)}
	}

	return self.MW_Motion
end

local function decay(s)
	s.lerp, s.vel = M.NumberDecay(s.target, s.lerp, s.vel, s.sc, s.wc)
end

local function movementInertia(self, m, pos, ang)
	local p = self:GetOwner()
	local vel = p:GetVelocity()

	if not p:IsOnGround() then
		m.lastZVel = clamp(vel.z * 0.005, -1, 1) * 2
		m.landTarget = 0
	else
		if m.lastZVel ~= 0 then
			m.landTarget = -m.lastZVel * 5
			m.lastZVel = 0
		end

		m.landTarget = safeLerp(20 * FrameTime(), m.landTarget, 0)
	end

	m.movement.z.target = m.lastZVel + m.landTarget
	decay(m.movement.z)

	vel:Div(math.max(p:GetWalkSpeed(), 1))

	local dotX, dotY = 0, 0

	if not self:GetSprinting() then
		local moveAng = Angle(0, p:EyeAngles().y, 0)
		dotY = clamp(-moveAng:Forward():Dot(vel), -1, 1)
		dotX = clamp(-moveAng:Right():Dot(vel), -1, 1)
	end

	m.movement.x.target = dotX
	m.movement.y.target = dotY
	decay(m.movement.x)
	decay(m.movement.y)

	local mult = safeLerp(m.aimDelta, 0.5, 0)
	local x = m.movement.x.lerp * mult
	local y = m.movement.y.lerp * mult
	local z = m.movement.z.lerp * mult

	mult = safeLerp(m.aimDelta, -1, 0)
	local pi = m.movement.z.lerp * mult
	local ya = m.movement.x.lerp * mult

	pos:SetUnpacked(pos.x + x, pos.y + y, pos.z - z)
	ang:SetUnpacked(ang.p + pi, ang.y + ya, ang.r)
end

local function sway(self, m, pos, ang, originalAng)
	if not m.swayAngle then
		m.swayAngle = Angle(originalAng)
	end

	local rft = math.max(RealFrameTime(), 0.0001)
	local diffY = math.AngleDifference(m.swayAngle.y, originalAng.y) / rft * 0.01
	local diffP = math.AngleDifference(m.swayAngle.p, originalAng.p) / rft * 0.01

	local turning = clamp(math.abs(diffY * 0.5) - 0.5, 0, 1.5)
	self.MW_TurningDelta = safeLerp(5 * rft, self.MW_TurningDelta, turning)

	diffY = clamp(diffY, -1, 1)
	diffP = clamp(diffP, -1, 1)

	m.sway.z.target = diffP * 0.75
	m.sway.x.target = diffY
	m.sway.y.target = diffY
	decay(m.sway.x)
	decay(m.sway.y)
	decay(m.sway.z)

	m.sway.p.target = diffP * 0.75
	m.sway.ya.target = diffY
	m.sway.r.target = diffY * 2
	decay(m.sway.p)
	decay(m.sway.ya)
	decay(m.sway.r)

	m.swayAngle:Set(originalAng)

	local mult = safeLerp(m.aimDelta, -1.5, -0.1 * sightCompensate(self))
	local pi = m.sway.p.lerp * mult
	local ya = m.sway.ya.lerp * mult
	local r = m.sway.r.lerp * mult

	mult = safeLerp(m.aimDelta, -0.5, -0.1)
	local x = m.sway.x.lerp * mult * 0.5
	local y = m.sway.y.lerp * mult * 0.5
	local z = m.sway.z.lerp * mult * 0.5

	pos:SetUnpacked(pos.x + x, pos.y + y, pos.z + z)
	ang:SetUnpacked(ang.p - pi, ang.y + ya, ang.r - r)
end

local function vmRecoil(self, name)
	local vr = self.MW.Recoil.ViewModel
	return vr ~= nil and (vr[name] or 1) or 1
end

local function recoil(self, m, pos, ang)
	local rft = RealFrameTime()
	local aim = m.aimDelta

	m.recoilShakeLerp = safeLerp(10 * rft, m.recoilShakeLerp, self.Camera.Shake)
	m.recoilRoll = safeLerp(10 * rft, m.recoilRoll, 0)
	m.recoilRollLerp = safeLerp(10 * rft, m.recoilRollLerp, m.recoilRoll)

	m.recoilAng.sc = lerp(aim, 80, 240) * vmRecoil(self, "SnapMultiplier")
	m.recoilAng.wc = lerp(aim, 1.25, 0.85) / vmRecoil(self, "LoosenessMultiplier")
	m.recoilPos.sc = lerp(aim, 80, 120) * vmRecoil(self, "SnapMultiplier")
	m.recoilPos.wc = lerp(aim, 1, 1.2) / vmRecoil(self, "LoosenessMultiplier")

	m.recoilResetSpeed = safeLerp(10 * rft, m.recoilResetSpeed, 1)
	local resetSpeed = clamp(m.recoilResetSpeed, 0, 1) * 100 * rft

	local t = m.recoilPosTarget
	t.x = math.Approach(t.x, 0, resetSpeed)
	t.y = math.Approach(t.y, 0, resetSpeed)
	t.z = math.Approach(t.z, 0, resetSpeed)
	m.recoilPos:SetTarget(t)
	m.recoilPos:Decay()

	local a = m.recoilAngTarget
	a.p = math.ApproachAngle(a.p, 0, resetSpeed)
	a.y = math.ApproachAngle(a.y, 0, resetSpeed)
	a.r = math.ApproachAngle(a.r, 0, resetSpeed)
	m.recoilAng:SetTarget(a * 10)
	m.recoilAng:Decay()

	local rv = m.recoilAng:GetValue()
	ang.p = ang.p - rv.p * lerp(aim, 1, 0.065)
	ang.y = ang.y - rv.y * lerp(aim, 1, 0.08)
	ang.r = ang.r + rv.r * lerp(aim, 1, 0.1) + lerp(aim, 0, m.recoilRollLerp)

	local rp = m.recoilPos:GetValue()
	pos.x = pos.x - rp.x * lerp(aim, 1, 0.35)
	pos.y = pos.y - rp.y * lerp(aim, 1, 0.35) - lerp(aim, 0, m.recoilShakeLerp * 1.5)
	pos.z = pos.z + rp.z * lerp(aim, 1, 0.35)
end

function SWEP:MW_ShakeViewModel()
	if not self.MW then return end

	local m = initMotion(self)
	local mw = self.MW
	local aim = self:MW_GetRenderAimDelta()

	local recoilPos = Vector(0, 2, -0.5)
	local recoilAng = Angle(0, 0, -1)
	local offs = mw.ViewModelOffsets or {}

	if offs.Recoil ~= nil then
		recoilPos = Vector(offs.Recoil.Pos)
		recoilAng = Angle(offs.Recoil.Angles)
	end

	if offs.AimRecoil ~= nil then
		recoilPos = LerpVector(aim, recoilPos, Vector(offs.AimRecoil.Pos))
		recoilAng = LerpAngle(aim, recoilAng, Angle(offs.AimRecoil.Angles))
	end

	local delta = 1 - aim
	local cone = clamp(self:GetMWCone(), 0.85, 1.2) * 0.5
	cone = lerp(delta, 0.5, cone)
	delta = lerp(delta, 0.3, 1)

	local vp = self:GetOwner():GetViewPunchAngles()
	local aimingMult = lerp(aim, 1, vmRecoil(self, "AdsMultiplier"))
	vp.p = vp.p * lerp(aim, 0, 0.1) + math.Rand(-cone, cone)
	vp.y = vp.y * lerp(aim, 0.1, 0.5) + lerp(aim, math.Rand(-cone, cone), 0)

	local ang = Angle()
	ang.p = vp.p * vmRecoil(self, "VerticalMultiplier") * aimingMult + recoilAng.p * delta
	ang.y = -vp.y * vmRecoil(self, "HorizontalMultiplier") * aimingMult + recoilAng.y * delta
	ang.r = math.Rand(-1, 1) * vmRecoil(self, "HorizontalMultiplier") * aimingMult + lerp(delta, recoilAng.r, recoilAng.r * 0.5)

	local pos = Vector()
	pos.y = lerp(delta, recoilPos.y * 0.5, recoilPos.y)
	pos.x = (ang.y * 1.5 + ang.r * -0.5 + recoilPos.x) * delta
	pos.z = (ang.p * 1.5 + ang.r * 0.5 + recoilPos.z) * delta

	if self:GetMWBipodDeployed() then
		pos.x, pos.z = 0, 0
		ang:SetUnpacked(0, 0, 0)
	end

	m.recoilAngTarget:Set(ang)
	m.recoilPosTarget:Set(pos)
	m.recoilResetSpeed = -1
	m.recoilRoll = clamp(math.Rand(-1, 1) * 100000, -1, 1) * ((mw.Recoil.Shake or 0) * 3)
end

local jumpAng = Angle(-2, 3, -5)
local jumpPos = Vector(0.5, 2, -1)
local jumpAdsAng = Angle(-0.3, -0.3, -1)
local jumpAdsPos = Vector(-0.1, -0.5, 0)

local function jumping(self, m, pos, ang)
	local p = self:GetOwner()

	if m.onGround ~= p:IsOnGround() then
		m.onGround = p:IsOnGround()

		if not m.onGround then
			m.jumpDelta = 1
		end
	end

	m.jumpDelta = math.Approach(m.jumpDelta, 0, 5 * RealFrameTime())

	local aiming = self:GetIronSights()
	local tPos = (aiming and jumpAdsPos or jumpPos) * m.jumpDelta
	local tAng = (aiming and jumpAdsAng or jumpAng) * m.jumpDelta

	m.jumpPos:SetTarget(tPos)
	m.jumpAng.p.target = tAng.p
	m.jumpAng.ya.target = tAng.y
	m.jumpAng.r.target = tAng.r
	m.jumpPos:Decay()
	decay(m.jumpAng.p)
	decay(m.jumpAng.ya)
	decay(m.jumpAng.r)

	local jp = m.jumpPos:GetValue()
	pos.x = pos.x + jp.x
	pos.y = pos.y + jp.y
	pos.z = pos.z + jp.z

	local comp = sightCompensate(self)
	ang.p = ang.p + m.jumpAng.p.lerp * comp
	ang.y = ang.y + m.jumpAng.ya.lerp * comp
	ang.r = ang.r + m.jumpAng.r.lerp * comp
end

local function breathingSway(self, m, pos, ang)
	local s = self.Camera.LerpBreathing * 0.25

	m.breathing.p.target = s.p
	m.breathing.ya.target = s.y
	decay(m.breathing.p)
	decay(m.breathing.ya)

	local x = m.breathing.ya.lerp
	local y = m.breathing.p.lerp

	pos.x = pos.x + x * 0.5
	pos.z = pos.z + y * 0.5

	local comp = sightCompensate(self)
	ang.p = ang.p - y * comp
	ang.y = ang.y + x * comp
end

local defaultVManipAngle = Angle(0, 2, -10)
local defaultVManipPos = Vector(1.5, 3, -1.5)
local defaultCrouchAngle = Angle(0, 0, -5)
local defaultCrouchPos = Vector(-1, -0.5, -1)
local defaultBipodPos = Vector(-1.5, 0, -1.5)

local function offsets(self, m, pos, ang)
	local p = self:GetOwner()
	local mw = self.MW
	local offs = mw.ViewModelOffsets or {}
	local aiming = self:GetIronSights()
	local aimMode = self:GetMWAimMode()
	local sight = self:MW_GetSight()

	local oPos, oAng = Vector(), Angle()

	 
	local aimPos = Vector(offs.Aim and offs.Aim.Pos or vector_origin)
	local aimAng = Angle(offs.Aim and offs.Aim.Angles or angle_zero)

	if sight then
		aimPos:Add(sight.AimPos or vector_origin)
		aimPos:Add(sight.AimCorr or vector_origin)  
		aimAng:Add(sight.AimAng or angle_zero)
	end

	 
	 
	 
	 
	 
	 
	local pose = math.Clamp(self.MW_AimDeltaLerp or self:MW_GetRenderAimDelta(), 0, 1)  
	local adsFrac = aiming and (1 - (1 - pose) ^ 3) or pose
	local useAim = aimMode == 0 and adsFrac or 0
	aimPos:Mul(useAim)
	aimAng:Mul(useAim)
	oPos:Add(aimPos)
	oAng:Add(aimAng)

	 
	local altPos = Vector(offs.Aim and offs.Aim.Pos or vector_origin)
	local altAng = Angle(offs.Aim and offs.Aim.Angles or angle_zero)

	if self:MW_GetHybrid() then
		altPos:Add(sight.HybridAimPos or mw.HybridAimPos or vector_origin)
		altPos:Add(sight.AimCorr or vector_origin)
		altAng:Add(sight.HybridAimAng or mw.HybridAimAngles or angle_zero)
	else
		local tacPos, tacAng = Vector(-2, 0, 0), Angle(-0.3, 0.05, -45)

		if mw.laser and mw.LaserAimAngles and mw.LaserAimPos then
			tacPos, tacAng = mw.LaserAimPos, mw.LaserAimAngles
		elseif offs.TacStance then
			tacPos, tacAng = offs.TacStance.Pos, offs.TacStance.Angles
		end

		altPos:Set(tacPos)
		altAng:Set(tacAng)

		local reloadDelta = 1

		if TFA.Enum.ReloadStatus[self:GetStatus()] then
			reloadDelta = CurTime() >= lerp(0.5, self:GetStatusStart(), self:GetStatusEnd()) and 1 or 0.5
		end

		altPos:Mul(reloadDelta)
		altAng:Mul(reloadDelta)
	end

	local reloading = TFA.Enum.ReloadStatus[self:GetStatus()]
	local useAlt = (not (mw.DisableCantedReload and reloading) and aiming and (aimMode > 0 or self:GetMWTacStance())) and 1 or 0
	altPos:Mul(useAlt)
	altAng:Mul(useAlt)
	oPos:Add(altPos)
	oAng:Add(altAng)

	 
	local rft = RealFrameTime()

	if offs.Sprint then
		m.sprintOffsetDelta = lerp(10 * rft, m.sprintOffsetDelta, self.MW_SprintDelta * (self:GetSprinting() and 1 or 0)) * (1 - self.MW_AimDeltaLerp)
		local sa = offs.Sprint.Angles * m.sprintOffsetDelta
		ang:SetUnpacked(ang.p - sa.p, ang.y + sa.y, ang.r + sa.r)
		pos:Add(offs.Sprint.Pos * m.sprintOffsetDelta)
	end

	if offs.Jog then
		m.jogOffsetDelta = lerp(10 * rft, m.jogOffsetDelta, self.MW_JogDelta * (p:Crouching() and 0 or 1)) * (1 - self.MW_AimDeltaLerp)
		local ja = offs.Jog.Angles * m.jogOffsetDelta
		ang:SetUnpacked(ang.p - ja.p, ang.y + ja.y, ang.r + ja.r)
		pos:Add(offs.Jog.Pos * m.jogOffsetDelta)
	end

	 
	local hipFrac = 1 - adsFrac
	local eyePitch = p:EyeAngles().p / 90 * hipFrac
	local idle = offs.Idle or {}

	if hipFrac > 0 then
		oAng:Add((idle.Angles or angle_zero) * hipFrac)
		oPos:Add((idle.Pos or vector_origin) * hipFrac)
	end

	oAng.r = oAng.r + eyePitch * 5
	oPos.y = oPos.y + eyePitch

	local bipod = self:GetMWBipodDeployed()
	oPos.z = oPos.z + math.min(eyePitch, 0.5) * 5 * (bipod and 1 or 0)

	 
	if VManip ~= nil and not aiming and VManip.IsActive and VManip:IsActive() then
		local vmOffs = offs.VManip or {}
		oAng:Add(vmOffs.Angles or defaultVManipAngle)
		oPos:Add(vmOffs.Pos or defaultVManipPos)
	end

	 
	if bipod and not aiming then
		local b = offs.Bipod or {}
		oAng:Add(b.Angles or angle_zero)
		oPos:Add(b.Pos or defaultBipodPos)
	end

	 
	local crouching = p:Crouching()
	local c = offs.Crouch or {}
	local cAng = Angle(c.Angles or defaultCrouchAngle)
	local cPos = Vector(c.Pos or defaultCrouchPos)
	local cDelta = (crouching and not bipod) and hipFrac or 0

	cPos:Mul(cDelta)
	cAng.p = cAng.p * cDelta
	cAng.y = cAng.y * cDelta
	cAng.r = (crouching and not bipod) and (aiming and cAng.r * 0.5 or cAng.r) or 0

	oAng:Add(cAng)
	oPos:Add(cPos)

	m.offsetPos:SetTarget(oPos)
	m.offsetAng.p.target = oAng.p
	m.offsetAng.ya.target = oAng.y
	m.offsetAng.r.target = oAng.r
	decay(m.offsetAng.p)
	decay(m.offsetAng.ya)
	decay(m.offsetAng.r)
	m.offsetPos:Decay()

	local v = m.offsetPos:GetValue()
	pos:SetUnpacked(pos.x + v.x, pos.y + v.y, pos.z + v.z)
	ang:SetUnpacked(ang.p - m.offsetAng.p.lerp, ang.y + m.offsetAng.ya.lerp, ang.r + m.offsetAng.r.lerp)
end

function SWEP:MW_CalcViewModel(pos, ang)
	local m = initMotion(self)
	local rft = RealFrameTime()

	local aimModeDelta = self:GetMWTacStance() and self:GetMWTacStanceDelta() or self:GetMWAimModeDelta()
	m.aimDelta = safeLerp(18 * rft, m.aimDelta, self:MW_GetRenderAimDelta())
	m.aimModeDelta = safeLerp(18 * rft, m.aimModeDelta, aimModeDelta)

	ang:Add(self.Camera.LerpBreathing)

	local cPos, cAng = Vector(), Angle()
	movementInertia(self, m, cPos, cAng)
	sway(self, m, cPos, cAng, ang)
	recoil(self, m, cPos, cAng)
	breathingSway(self, m, cPos, cAng)
	jumping(self, m, cPos, cAng)

	if rft > 0 and 1 / rft < 14 then
		cPos:Zero()
		cAng:Zero()
	end

	 
	if cPos.x ~= cPos.x or cAng.p ~= cAng.p or cPos:LengthSqr() > 400 or math.abs(cAng.p) + math.abs(cAng.y) + math.abs(cAng.r) > 90 then
		self.MW_Motion = nil
		cPos:Zero()
		cAng:Zero()
	end


	pos:Add(ang:Right() * cPos.x)
	pos:Add(ang:Forward() * cPos.y)
	pos:Add(ang:Up() * cPos.z)

	ang:RotateAroundAxis(ang:Right(), cAng.p)
	ang:RotateAroundAxis(ang:Up(), cAng.y)
	ang:RotateAroundAxis(ang:Forward(), cAng.r)

	cPos:Zero()
	cAng:Zero()
	offsets(self, m, cPos, cAng)


	ang:RotateAroundAxis(ang:Right(), cAng.p)
	ang:RotateAroundAxis(ang:Up(), cAng.y)
	ang:RotateAroundAxis(ang:Forward(), cAng.r)

	pos:Add(ang:Right() * cPos.x)
	pos:Add(ang:Forward() * cPos.y)
	pos:Add(ang:Up() * cPos.z)

	return pos, ang
end

 
function SWEP:GetViewModelPosition(pos, ang)
	if not self.MW then return BaseClass.GetViewModelPosition(self, pos, ang) end
	return pos, ang
end

function SWEP:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
	if not self.MW or not self.Camera then return BaseClass.CalcViewModelView(self, vm, oldPos, oldAng, pos, ang) end

	self:CalculateViewModelFOV(vm)

	if game.SinglePlayer() and gui.IsGameUIVisible() then
		return self.MW_LastVMPos, self.MW_LastVMAng
	end

	local basePos, baseAng = oldPos, oldAng

	if self.MW_ViewBaseFrame == FrameNumber() and self.MW_ViewBasePos then
		basePos, baseAng = self.MW_ViewBasePos, self.MW_ViewBaseAng
	end

	local p, a = self:MW_CalcViewModel(Vector(basePos), Angle(baseAng))
	self.MW_LastVMPos, self.MW_LastVMAng = p, a

	return p, a
end

function SWEP:CalculateViewModelFOV(vm)
	if not self.MW or not self.Camera then return BaseClass.CalculateViewModelFOV(self, vm) end

	local m = initMotion(self)
	local originalFov = 64
	local hipMul = CV.VMFov:GetFloat()
	local adsMul = CV.VMFovADS:GetFloat()
	local sight = self:MW_GetSight()

	if sight and sight.Optic then
		adsMul = math.max(adsMul, lerp(m.aimModeDelta, 1, adsMul))
	end

	self.MW_AdsFovMult = adsMul

	local fov = safeLerp(m.aimDelta, originalFov, originalFov * lerp(m.aimModeDelta, self.MW.Zoom.ViewModelFovMultiplier or 1, 0.9))
	fov = fov * lerp(m.aimDelta, hipMul, adsMul)

	 
	 
	 
	local viewEntity = GetViewEntity()
	if IsValid(viewEntity) and viewEntity:IsPlayer() and self.Camera.Fov and self.Camera.Fov > 0 then
		local baseFov = viewEntity:GetFOV()

		if viewEntity == self:GetOwner() then
			baseFov = baseFov / math.max(self:MW_GetZoomMultiplier(), 0.01)
		end

		fov = fov - (self.Camera.Fov - baseFov)
	end

	self.ViewModelFOV = fov
end

 
function SWEP:DrawFlashlight() end
function SWEP:DrawLaser() end

 
 
concommand.Add("mw2tfa_debugaim", function()
	local ply = LocalPlayer()
	local w = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(w) or not w.IsMW2TFAWeapon then print("[MW2TFA debug] pas d'arme MW en main") return end

	local function v(x) return x and string.format("%.2f %.2f %.2f", x[1], x[2], x[3]) or "nil" end
	local vm = ply:GetViewModel()
	local m = w.MW_Motion
	local s = w:MW_GetSight()

	print("[MW2TFA debug] ---- " .. w:GetClass() .. " (" .. tostring(w.PrintName) .. ") t=" .. string.format("%.1f", CurTime()))
	print("  vm model=" .. tostring(IsValid(vm) and vm:GetModel()) .. " seq=" .. tostring(IsValid(vm) and vm:GetSequenceName(vm:GetSequence())) .. " cycle=" .. string.format("%.2f", IsValid(vm) and vm:GetCycle() or -1))
	if IsValid(vm) then
		local poses = {}
		for i = 0, vm:GetNumPoseParameters() - 1 do
			local n = vm:GetPoseParameterName(i)
			local val = vm:GetPoseParameter(n)
			if math.abs(val) > 0.001 then poses[#poses + 1] = n .. "=" .. string.format("%.3f", val) end
		end
		print("  poses (non-zero)=" .. (#poses > 0 and table.concat(poses, " ") or "none"))
	end
	print("  ironsights=" .. tostring(w:GetIronSights()) .. " netDelta=" .. string.format("%.2f", w:GetMWAimDelta()) .. " renderDelta=" .. string.format("%.2f", w:MW_GetRenderAimDelta()) .. " lerp=" .. string.format("%.2f", w.MW_AimDeltaLerp or -1) .. " aimMode=" .. tostring(w:GetMWAimMode()) .. " tac=" .. tostring(w:GetMWTacStance()))
	print("  status=" .. tostring(w:GetStatus()) .. " sprint=" .. tostring(w:GetSprinting()) .. " safety=" .. tostring(w:IsSafety()) .. " lowered=" .. tostring(w.MW_IsLowered and w:MW_IsLowered()))
	print("  sight=" .. tostring(s and s.ClassName) .. " AimPos=" .. v(s and s.AimPos) .. " AimCorr=" .. v(s and s.AimCorr) .. " tries=" .. tostring(w.MW_AimTries) .. " stable=" .. tostring(w.MW_AimStable))
	local offs = w.MW and w.MW.ViewModelOffsets or {}
	print("  offs.Aim.Pos=" .. v(offs.Aim and offs.Aim.Pos) .. " offs.Idle.Pos=" .. v(offs.Idle and offs.Idle.Pos))
	if m then
		print("  offsetPos=" .. v(m.offsetPos:GetValue()) .. " offsetAng=" .. string.format("%.2f %.2f %.2f", m.offsetAng.p.lerp, m.offsetAng.ya.lerp, m.offsetAng.r.lerp))
		print("  recoilPos=" .. v(m.recoilPos:GetValue()) .. " recoilAng=" .. tostring(m.recoilAng:GetValue()) .. " shake=" .. string.format("%.2f", m.recoilShakeLerp) .. " aimDelta=" .. string.format("%.2f", m.aimDelta))
		print("  sprintOffs=" .. string.format("%.2f", m.sprintOffsetDelta) .. " jogOffs=" .. string.format("%.2f", m.jogOffsetDelta) .. " jump=" .. v(m.jumpPos:GetValue()))
	else
		print("  motion=nil")
	end
	local cm = w.MW_CameraMatrix
	print("  camera pos=" .. v(cm and cm:GetTranslation()) .. " ang=" .. tostring(cm and cm:GetAngles()))
	print("  vmFOV=" .. string.format("%.2f", w.ViewModelFOV or -1) .. " camFov=" .. tostring(w.Camera and w.Camera.Fov) .. " plyFOV=" .. tostring(ply:GetFOV()) .. " zoom=" .. tostring(w:MW_GetZoomMultiplier()))
	if w.MW_LastVMPos and IsValid(vm) then
		local lp, la = WorldToLocal(w.MW_LastVMPos, w.MW_LastVMAng, EyePos(), EyeAngles())
		print("  vm vs eye: pos=" .. v(lp) .. " ang=" .. tostring(la))
	end
	 
	if s and w.MW_GenerateAimOffset and IsValid(vm) then
		local keep = s.AimPos and Vector(s.AimPos)
		w.MW_AimMeasured = nil
		local ok = w:MW_GenerateAimOffset(vm)
		print("  rig now: ok=" .. tostring(ok) .. " AimPos=" .. v(w.MW_AimMeasured) .. " (was " .. v(keep) .. ")")
		if keep then s.AimPos = keep end
	end
end)

