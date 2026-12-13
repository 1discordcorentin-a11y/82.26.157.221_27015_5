-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_shield_base/cl_shield.lua
 
 
 
 
 
 
 
 

DEFINE_BASECLASS("tfa_mw19_base")

local S = MW2TFA.Shield

 
SWEP.Shield_LowReady = {pos = Vector(-1, 3.5, -1), ang = Angle(0, -4, -8)}

 
SWEP.Shield_DrawOffset = {pos = Vector(-4, 6, -16), ang = Angle(25, 10, 15)}  
 
 
SWEP.Shield_ReloadDip = {pos = Vector(-3, 1, -14), ang = Angle(20, 0, 6)}
 
 
SWEP.Shield_ShoulderShift = Vector(15, 6, -5)

 
 
SWEP.Shield_DepthShare = 0.75
SWEP.Shield_KickOffset = {pos = Vector(-1.4, 0, 0.6), ang = Angle(-5, 1.5, 2.5)}  

local MW_RIG_ARM = {"j_shoulder_le", "j_elbow_le", "j_wrist_le"}

local function approach(cur, target, speed)
	return math.Approach(cur or target, target, FrameTime() * speed)
end

local function smoothstep(x)
	return x * x * (3 - 2 * x)
end

function SWEP:Shield_RemoveModels()
	if IsValid(self.Shield_VModel) then self.Shield_VModel:Remove() end
	if IsValid(self.Shield_WModel) then self.Shield_WModel:Remove() end
	self.Shield_VModel, self.Shield_WModel = nil, nil
end

function SWEP:Shield_GetModel(key)
	local m = self[key]

	if not IsValid(m) then
		m = ClientsideModel(S.Model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		self[key] = m
	end

	return m
end

 
function SWEP:Shield_OnBlocked(pos, normal)
	self.Shield_Kick = math.min((self.Shield_Kick or 0) + 1, 2.5)
end

 
 
 

function SWEP:Shield_ViewState(ply)
	local stand, duck = ply:GetViewOffset().z, ply:GetViewOffsetDucked().z
	local crouch = stand > duck and math.Clamp((stand - ply:GetCurrentViewOffset().z) / (stand - duck), 0, 1) or 0
	local now = CurTime()

	return {
		aim = self:MW_GetRenderAimDelta(),
		crouch = crouch,
		bash = S.Pulse(self:GetShieldBash(), S.BashTime, now),
		stagger = S.Pulse(self:GetShieldStagger(), S.StaggerTime, now),
	}
end

function SWEP:Shield_ViewTransform(ply)
	local frame = FrameNumber()
	if self.Shield_ViewFrame == frame then return self.Shield_ViewPos, self.Shield_ViewAng end

	local state = self:Shield_ViewState(ply)
	local eye = ply:EyeAngles()
	local pos, ang = S.HeldTransform(ply, state, eye, true)

	 
	 
	 
	local bodyEye = S.PlayerFrame(ply, state.crouch, eye)
	local lp, la = WorldToLocal(pos, ang, bodyEye, eye)
	pos, ang = LocalToWorld(lp, la, EyePos(), EyeAngles())

	 
	local status = self:GetStatus()
	local reloading = TFA.Enum.ReloadStatus[status] and 1 or 0
	local holstering = TFA.Enum.HolsterStatus[status]

	self.Shield_DeployFrac = approach(self.Shield_DeployFrac, holstering and 0 or 1, holstering and 3.5 or 2.4)
	 
	self.Shield_ReloadFrac = approach(self.Shield_ReloadFrac, reloading, reloading == 1 and 7 or 4)
	self.Shield_Kick = approach(self.Shield_Kick, 0, 6)

	local offPos, offAng = Vector(), Angle()

	local function add(o, k)
		if k <= 0 then return end
		offPos:Add(o.pos * k)
		offAng:Add(o.ang * k)
	end

	add(self.Shield_DrawOffset, 1 - smoothstep(self.Shield_DeployFrac))
	add(self.Shield_KickOffset, self.Shield_Kick)

	 
	 
	local speed = math.Clamp(ply:GetVelocity():Length2D() / 200, 0, 1.3)
	self.Shield_BobAmp = approach(self.Shield_BobAmp, (ply:OnGround() and speed > 0.05) and speed or 0, 3)
	self.Shield_BobPhase = ((self.Shield_BobPhase or 0) + FrameTime() * Lerp(math.min(speed, 1), 7, 10)) % (math.pi * 2)

	if self.Shield_BobAmp > 0.001 then
		local t, amp = self.Shield_BobPhase, self.Shield_BobAmp
		offPos:Add(Vector(0, math.sin(t) * 0.35, math.abs(math.cos(t)) * -0.45) * amp * (1 - state.aim * 0.6))
		offAng:Add(Angle(0, 0, math.sin(t) * 1.2) * amp)
	end

	local view = EyeAngles()
	pos = pos + view:Forward() * offPos.x + view:Right() * offPos.y + view:Up() * offPos.z
	ang:RotateAroundAxis(view:Right(), -offAng.p)
	ang:RotateAroundAxis(view:Up(), offAng.y)
	ang:RotateAroundAxis(view:Forward(), offAng.r)

	self.Shield_ViewFrame, self.Shield_ViewPos, self.Shield_ViewAng = frame, pos, ang
	return pos, ang
end

 
 
 

function SWEP:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
	local p, a = BaseClass.CalcViewModelView(self, vm, oldPos, oldAng, pos, ang)
	if not p or not self.MW or (game.SinglePlayer() and gui.IsGameUIVisible()) then return p, a end

	local low = 1 - self:MW_GetRenderAimDelta()
	local dip = smoothstep(self.Shield_ReloadFrac or 0)

	if low > 0.001 or dip > 0.001 then
		local view = self.MW_ViewBaseFrame == FrameNumber() and self.MW_ViewBaseAng or oldAng
		a = Angle(a)

		local function offset(o, k)
			if k <= 0.001 then return end
			p = p + view:Forward() * (o.pos.x * k) + view:Right() * (o.pos.y * k) + view:Up() * (o.pos.z * k)
			a:RotateAroundAxis(view:Right(), -o.ang.p * k)
			a:RotateAroundAxis(view:Up(), o.ang.y * k)
			a:RotateAroundAxis(view:Forward(), o.ang.r * k)
		end

		offset(self.Shield_LowReady, low)
		offset(self.Shield_ReloadDip, dip)

		 
		self.MW_LastVMPos, self.MW_LastVMAng = p, a
	end

	return p, a
end

local function viewSetup()
	local vs = render.GetViewSetup and render.GetViewSetup()
	return vs
end

 
 
local function vmIK(vm)
	local ply = vm:GetOwner()
	if not IsValid(ply) or not ply:IsPlayer() then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsMW2TFAShield or not wep.Shield_VMTarget then return end

	 
	 
	 
	if FrameNumber() - (wep.Shield_VMTargetFrame or -10) > 2 then return end

	local bones = {}
	for i, name in ipairs(MW_RIG_ARM) do
		bones[i] = S.BoneId(vm, name)
		if not bones[i] then return end
	end

	 
	local su, sh = S.ArmSignature(vm, bones)
	if S.ReuseArm(vm, su, sh) then return end

	local t = wep.Shield_VMTarget
	local wrist, handAng = S.ResolveHand(vm, bones[3], S.HandView, t.knuckle, t.fingers, t.index)
	if not wrist then return end
	S.SolveArmIK(vm, bones, wrist, handAng, t.pole, t.weight, t.shoulder, 30)
	if t.bar and t.weight > 0.5 then S.WrapHand(vm, S.HandView, t.bar) end

	S.StoreArm(vm, bones[1], su, sh)
end

 
S.ViewModelIK = vmIK

function SWEP:Shield_HookViewModel(vm)
	if vm.MW2TFA_ShieldIKv2 then return end
	vm.MW2TFA_ShieldIKv2 = true
	vm:AddCallback("BuildBonePositions", function(ent) if S.ViewModelIK then S.ViewModelIK(ent) end end)
end

function SWEP:PreDrawViewModel(vm, wep, ply, flags)
	local ret = BaseClass.PreDrawViewModel(self, vm, wep, ply, flags)
	if ret == true or not IsValid(vm) then return ret end

	ply = IsValid(ply) and ply or self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return ret end

	local m = self:Shield_GetModel("Shield_VModel")
	if not m then return ret end

	local pos, ang = self:Shield_ViewTransform(ply)
	local eyePos, eyeAng = EyePos(), EyeAngles()
	local vs = viewSetup()
	local fov = vs and vs.fov or ply:GetFOV()
	local vmFov = vs and vs.fovviewmodel or self.ViewModelFOV or 64
	local k = math.tan(math.rad(vmFov) * 0.5) / math.tan(math.rad(fov) * 0.5)

	 
	 
	 
	 
	 
	 
	 
	local eyeM = Matrix()
	eyeM:SetTranslation(eyePos)
	eyeM:SetAngles(eyeAng)
	local a = self.Shield_DepthShare or 0.75
	local kx, kl = 1 / k ^ a, k ^ (1 - a)
	local squeeze = Matrix()
	squeeze:Scale(Vector(kx, kl, kl))
	local view = eyeM * squeeze * eyeM:GetInverseTR()

	local world = Matrix()
	world:SetTranslation(pos)
	world:SetAngles(ang)
	local full = view * world

	 
	local back = Matrix()
	back:SetTranslation(-pos)

	render.ClearDepth()
	m:SetPos(pos)
	m:SetAngles(angle_zero)
	m:EnableMatrix("RenderMultiply", back * full)
	m:SetupBones()
	m:DrawModel()

	 
	self:Shield_HookViewModel(vm)

	local hp, fingers, index = S.HandGoal(S.HandView, pos, ang)

	 
	 
	local viewInv = view:GetInverse()
	local bar = {center = pos, dir = ang:Right() * -1, near = ang:Forward() * -1, up = ang:Up(),
		radius = S.HandView.barRadius or 0.75, toWorldMatrix = viewInv,
		toView = function(p) return view * p end, toWorld = function(p) return viewInv * p end}
	local sh = self.Shield_ShoulderShift

	local busy = self:GetCustomizing() and 1 or 0

	self.Shield_VMTarget = {
		knuckle = view * hp,
		fingers = fingers,
		index = index,
		bar = bar,
		pole = -eyeAng:Up() + eyeAng:Right() * -0.8,
		shoulder = eyeAng:Forward() * sh.x + eyeAng:Right() * -sh.y + eyeAng:Up() * sh.z,
		weight = 1 - busy,
	}
	self.Shield_VMTargetFrame = FrameNumber()

	return ret
end

 
 
 

function SWEP:DrawWorldModel(flags)
	BaseClass.DrawWorldModel(self, flags)

	 
	if IsValid(self:GetOwner()) or self.Shield_WFrame == FrameNumber() then return end
	self.Shield_WFrame = FrameNumber()

	local m = self:Shield_GetModel("Shield_WModel")
	if not m then return end

	 
	local origin = self:WorldSpaceCenter()
	local yaw = self:GetAngles().y
	local side = Angle(0, yaw, 0):Right()
	local tr = util.TraceLine({start = origin + side * 16 + Vector(0, 0, 8), endpos = origin + side * 16 - Vector(0, 0, 48), filter = self, mask = MASK_SOLID})
	local pos = tr.HitPos + Vector(0, 0, -S.Mins.x + 0.3)
	S.DrawModelAt(m, pos, Angle(-90, yaw, 0), flags)
end

