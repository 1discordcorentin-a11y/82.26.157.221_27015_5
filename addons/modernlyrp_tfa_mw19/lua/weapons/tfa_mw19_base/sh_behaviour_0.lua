-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/sh_behaviour.lua
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local CV = MW2TFA.CV
local STATUS_IDLE = TFA.Enum.STATUS_IDLE

 
 
 

function SWEP:MW_GetViewModel()
	local owner = self:GetOwner()

	if IsValid(owner) and owner:IsPlayer() then
		return owner:GetViewModel()
	end

	return NULL
end

function SWEP:MW_GetAimDelta()
	return self:GetMWAimDelta()
end

 
 
 
 
 
 
 
function SWEP:MW_GetRenderAimDelta()
	local net = self:GetMWAimDelta()
	if SERVER or not self.MW then return net end

	local frame = FrameNumber()
	if self.MW_RenderAimFrame == frame then return self.MW_RenderAimDelta end

	local r = self.MW_RenderAimDelta
	local fresh = self.MW_RenderAimFrame ~= nil and frame - self.MW_RenderAimFrame <= 2
	self.MW_RenderAimFrame = frame

	if r == nil or not fresh then
		r = net
	else
		 
		 
		 
		 
		 
		local want = self:GetIronSights()
		local lastNet = self.MW_RenderAimLastNet or net
		local netStep = net - lastNet
		self.MW_RenderAimLastNet = net
		if self.MW_RenderAimWant == nil then self.MW_RenderAimWant = want end
		if want ~= self.MW_RenderAimWant then
			self.MW_RenderAimFlip = self.MW_RenderAimFlip or RealTime()
			 
			 
			local netAgrees = (want and netStep > 0.001 and lastNet <= 0.001) or (not want and netStep < -0.001 and lastNet >= 0.999)
			if netAgrees or RealTime() - self.MW_RenderAimFlip >= 0.05 then
				self.MW_RenderAimWant = want
				self.MW_RenderAimFlip = nil
			end
		else
			self.MW_RenderAimFlip = nil
		end

		local aiming = self.MW_RenderAimWant
		local speed = 1 / math.max(self:MW_GetAnimLength(aiming and "Ads_In" or "Ads_Out"), 0.01)
		r = math.Approach(r, aiming and 1 or 0, speed * RealFrameTime())

		 
		if math.abs(r - net) > 0.5 then
			self.MW_RenderAimOff = self.MW_RenderAimOff or RealTime()
			if RealTime() - self.MW_RenderAimOff > 0.3 then
				r = net
				self.MW_RenderAimOff = nil
			end
		else
			self.MW_RenderAimOff = nil
		end
	end

	self.MW_RenderAimDelta = r
	return r
end

function SWEP:MW_GetAimModeDelta()
	return self:GetMWAimModeDelta()
end

function SWEP:MW_GetAimMode()
	return self:GetMWAimMode()
end

function SWEP:MW_GetTacStanceDelta()
	return self:GetMWTacStanceDelta()
end

function SWEP:MW_GetSprayRounds()
	return self:GetMWSprayRounds()
end

function SWEP:MW_GetSight()
	return self.MW and self.MW.reticle
end

function SWEP:MW_GetHybrid()
	local sight = self:MW_GetSight()
	return sight and sight.ReticleHybrid or nil
end

local reloadStatus = TFA.Enum.ReloadStatus
local holsterStatus = TFA.Enum.HolsterStatus

function SWEP:MW_HasFlag(flag)
	local status = self:GetStatus()

	if flag == "Aiming" then return self:GetIronSights() end
	if flag == "Reloading" then return reloadStatus[status] == true end
	if flag == "Customizing" then return self:GetCustomizing() end
	if flag == "BipodDeployed" then return self:GetMWBipodDeployed() end
	if flag == "FlashlightOn" then return self:GetFlashlightEnabled() end
	if flag == "Holstering" then return holsterStatus[status] == true end
	if flag == "Sprinting" then return self:GetSprinting() end
	if flag == "TacStance" then return self:GetMWTacStance() end
	if flag == "Drawing" then return status == TFA.Enum.STATUS_DRAW end
	if flag == "Inspecting" then return status == TFA.Enum.STATUS_FIDGET end
	if flag == "Lowered" then return self:IsSafety() end
	if flag == "Rechambered" then return self:GetMWRechambered() end
	if flag == "Meleeing" then return self.GetBashingStrict and self:GetBashingStrict() or false end
	if flag == "HoldingTrigger" then return self:GetMWTriggerDown() end

	return false
end

 
 
 

function SWEP:MW_Think(is_working_out_prediction_errors)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local mw = self.MW
	local ft = FrameTime()

	 
	local fm = self:MW_GetFiremode()
	if fm ~= self.MW_AppliedFiremode then
		self:MW_BuildCustomizedGun()
		mw = self.MW
	end

	 
	self:MW_MechanicsThink()

	 
	local aiming = self:GetIronSights()

	if aiming then
		local speed = 1 / math.max(self:MW_GetAnimLength("Ads_In"), 0.01)
		self:SetMWAimDelta(math.min(self:GetMWAimDelta() + speed * ft, 1))
	else
		local speed = 1 / math.max(self:MW_GetAnimLength("Ads_Out"), 0.01)
		self:SetMWAimDelta(math.max(self:GetMWAimDelta() - speed * ft, 0))
	end

	 
	self:MW_AimModeLogic(aiming)

	 
	self:SetMWCone(math.max(self:GetMWCone() - ft * 5, self:MW_GetConeMin()))

	if self.GetBashingStrict and self:GetBashingStrict() then
		self:SetMWCone(self:MW_GetConeMax())
	end

	 
	if self:GetMWSprayRounds() > 0 and CurTime() > self:GetNextPrimaryFire() + engine.TickInterval() * 2 and not owner:KeyDown(IN_ATTACK) then
		self:SetMWSprayRounds(0)
	elseif self:GetMWSprayRounds() > 0 and self.MW_LastShotTime and CurTime() > self.MW_LastShotTime + 60 / math.max(mw.Primary.RPM or 600, 1) + 0.1 then
		self:SetMWSprayRounds(0)
	end

	self:MW_BreathingModule(aiming)
	self:MW_BipodLogic()
	self:MW_TriggerLogic()

	self:MW_SafetyTransition()

	if not is_working_out_prediction_errors then
		self:MW_UpdateReverb()
		self:MW_FreezeInspectPose()
		self:MW_HoldSprintPose()
		self:MW_LocomotionAnims()
	end

	if SERVER then
		self:MW_ProcessSoundRelay()
	end
end

function SWEP:MW_AimModeLogic(aiming)
	local mw = self.MW
	local owner = self:GetOwner()
	local speed = 1 / math.max(self:MW_GetAnimLength("Ads_Out"), 0.01)
	local ft = FrameTime()

	if aiming and self:KeyPressed(IN_USE) and not owner:KeyDown(IN_RELOAD) and not owner:KeyDown(IN_ATTACK) then
		local hybrid = self:MW_GetHybrid()

		if hybrid then
			local newMode = self:GetMWAimMode() == 1 and 0 or 1
			self:SetMWAimMode(newMode)

			local key = newMode == 0 and hybrid.OnAnimation or hybrid.OffAnimation
			local anim = key and mw.Animations[key]

			if anim and anim.Sequences and self:GetStatus() == STATUS_IDLE then
				self:SendViewModelSeq(anim.Sequences[1])
			end

			if IsFirstTimePredicted() then
				self:MW_EmitFoleyNet(newMode == 1 and "Flipsight.Up" or "Flipsight.Down")
			end
		elseif mw.Cone.TacStance and CV.TacStance:GetBool() then
			self:SetMWTacStance(not self:GetMWTacStance())

			if IsFirstTimePredicted() then
				self:MW_EmitFoleyNet(self:GetMWTacStance() and "Canted.Off" or "Canted.On")
			end
		end
	end

	if not aiming and self:GetMWTacStance() then
		self:SetMWTacStance(false)
	end

	if not self:MW_GetHybrid() and self:GetMWAimMode() ~= 0 then
		self:SetMWAimMode(0)
	end

	if self:GetMWTacStance() then
		self:SetMWTacStanceDelta(math.min(self:GetMWTacStanceDelta() + speed * ft, 1))
	else
		self:SetMWTacStanceDelta(math.max(self:GetMWTacStanceDelta() - speed * ft, 0))
	end

	local target = self:GetMWAimMode()
	self:SetMWAimModeDelta(math.Approach(self:GetMWAimModeDelta(), target, speed * ft))
end

 
function SWEP:MW_BreathingModule(aiming)
	local owner = self:GetOwner()
	local mul = 1
	local ft = FrameTime()
	local sight = self:MW_GetSight()

	if aiming and sight ~= nil and sight.Optic ~= nil and self:GetMWAimModeDelta() <= 0.4 then
		if owner:KeyDown(IN_SPEED) and not self:GetMWOutOfBreath() then
			mul = 0
			self:SetMWBreathingDelta(math.max(self:GetMWBreathingDelta() - ft * 0.3, 0))

			if self:GetMWBreathingDelta() <= 0 then
				self:SetMWOutOfBreath(true)
			end
		end
	else
		self:SetMWBreathingDelta(math.min(self:GetMWBreathingDelta() + ft * 0.2, 1))
	end

	if self:GetMWOutOfBreath() then
		mul = mul + 5 * (1 - self:GetMWBreathingDelta())
		self:SetMWBreathingDelta(math.min(self:GetMWBreathingDelta() + ft * 0.2, 1))

		if self:GetMWBreathingDelta() >= 1 then
			self:SetMWOutOfBreath(false)
		end
	end

	local ang

	if self:GetNextPrimaryFire() > CurTime() then
		ang = self:MW_GetBreathingAngle()
	else
		local t = CurTime()
		ang = Angle(math.sin(t * 3) * math.cos(t * 1.5) * mul, math.cos(t * 1.5) * math.sin(t * 0.75) * mul, 0)
	end

	local sway = (self.MW.Zoom and self.MW.Zoom.IdleSway or 0.1)

	if not CV.Breathing:GetBool() then
		sway = 0
	end

	ang:Mul(self:GetMWAimDelta() * sway)
	self:SetMWBreathingAngle(ang)
end

 
function SWEP:MW_BipodLogic()
	local owner = self:GetOwner()
	local deployed = false

	if self.MW.bipod ~= nil and owner:IsOnGround() and owner:GetVelocity():Length2DSqr() < 25 and TFA.Enum.ReadyStatus[self:GetStatus()] then
		if owner:Crouching() then
			deployed = true
		else
			local pos = owner:EyePos() + Angle(0, owner:EyeAngles().y, 0):Forward() * 16
			local tr = util.TraceHull({
				start = pos,
				endpos = pos - Vector(0, 0, 32),
				mins = Vector(-16, -16, 0),
				maxs = Vector(16, 16, 2),
				filter = player.GetAll(),
				mask = MASK_PLAYERSOLID
			})

			deployed = tr.Hit and not tr.StartSolid
		end
	end

	if self:GetMWBipodDeployed() ~= deployed then
		if IsFirstTimePredicted() then
			self:MW_EmitFoleyNet(deployed and "ViewModel.BipodDeploy" or "ViewModel.BipodExit")
		end

		if not self:GetIronSights() then
			local key = deployed and "Bipod_Deploy" or "Bipod_Leave"
			if not self.MW.Animations[key] then key = "Jog_Out" end
			self:MW_PlayIdleAnimation(key)
		end

		self:SetMWBipodDeployed(deployed)
	end
end

 
 
 

 
hook.Add("TFA_IronSightSounds", "MW2TFA_NoTFAIronSounds", function(wep)
	if wep.IsMW2TFAWeapon then return true end
end)

 
 
 
function SWEP:MW_GetZoomMultiplier()
	local zoom = Lerp(self:GetMWAimModeDelta(), self.MW.Zoom.FovMultiplier or 1, 0.9)
	local additive = 0

	if self:GetMWTacStance() then
		additive = additive + (1 - (self.MW.Zoom.FovMultiplier or 1)) - 0.05
	end

	if reloadStatus[self:GetStatus()] then
		additive = additive + 0.05
	end

	return Lerp(CLIENT and self:MW_GetRenderAimDelta() or self:GetMWAimDelta(), 1, zoom + additive)
end

function SWEP:TranslateFOV(fov)
	if not self.MW then return BaseClass.TranslateFOV(self, fov) end

	return fov * self:MW_GetZoomMultiplier()
end

function SWEP:AdjustMouseSensitivity()
	if not self.MW then return BaseClass.AdjustMouseSensitivity(self) end

	local mul = CLIENT and CV.SensitivityADS and CV.SensitivityADS:GetFloat() or 1

	if self:GetMWAimModeDelta() < 0.9 and self:GetMWTacStanceDelta() < 0.9 then
		mul = mul * (self.MW.Zoom.FovMultiplier or 1)
	end

	return Lerp(self:MW_GetRenderAimDelta(), 1, mul)
end

 
 
function SWEP:ToggleFlashlight(toState)
	if self.MW and self.MW.flashlight == nil then
		self:SetFlashlightEnabled(false)
		return
	end

	return BaseClass.ToggleFlashlight(self, toState)
end

 
function SWEP:MW_GetBreathingAngle()
	local a = self:GetMWBreathingAngle()
	a:Normalize()
	return a
end

