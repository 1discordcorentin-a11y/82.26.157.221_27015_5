-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/swep_fusil.lua



























return function(SWEP, base, def)
	local BaseClass = baseclass.Get(base)

	SWEP.Base = base
	SWEP.PrintName = def.nom or "Fusil de chasse"
	SWEP.Author = "ModernlyRP"
	SWEP.Category = "ModernlyRP"
	SWEP.SubCategory = nil
	SWEP.Instructions = "Clic droit : viser. Sprint en visant : retenir son souffle. R : recharger."
	SWEP.Spawnable = false
	SWEP.AdminSpawnable = false
	SWEP.AdminOnly = true
	SWEP.Slot = 2
	SWEP.SlotPos = 4
	SWEP.MRPChasse = true

	 
	 
	local MUNITION = "mrp_chasse_cartouche"
	SWEP.Primary = { Ammo = MUNITION, DefaultClip = def.chargeur or 2 }

	





	function SWEP:MRPMunition()
		if self.Primary_TFA then self.Primary_TFA.Ammo = MUNITION end
		if self.Primary then self.Primary.Ammo = MUNITION end
		if self.ClearStatCache then pcall(self.ClearStatCache, self, "Primary.Ammo") end
	end

	function SWEP:MW_ApplyToTFA(...)
		local r = BaseClass.MW_ApplyToTFA and BaseClass.MW_ApplyToTFA(self, ...)
		self:MRPMunition()
		return r
	end

	local function M() return MRP_Chasse and MRP_Chasse.Booted and MRP_Chasse or nil end

	 
	 
	 

	function SWEP:CanPrimaryAttack()
		local C = M()
		local owner = self:GetOwner()

		if C and IsValid(owner) and owner:IsPlayer() then
			local ok, why
			if SERVER then ok, why = C.PeutTirer(owner) else ok, why = C.ClientPeutTirer(owner) end

			if not ok then
				self:SetNextPrimaryFire(CurTime() + 0.4)
				if IsFirstTimePredicted() then
					self:EmitSound("weapons/clipempty_rifle.wav", 60, 100, 0.6)
					if SERVER then C.Hint(owner, "tir", why, "warning", 3) end
				end
				return false
			end
		end

		return BaseClass.CanPrimaryAttack(self)
	end

	 
	function SWEP:MW_Bullets()
		if CLIENT then return end

		local C = M()
		local owner = self:GetOwner()
		if not (C and IsValid(owner) and owner:IsPlayer()) then return end

		local ang = owner:EyeAngles() + owner:GetViewPunchAngles() + self:MW_GetBreathingAngle()
		C.Tirer(owner, self, { dir = ang:Forward(), cone = C.ConeDe(owner, self) })
	end

	 
	 
	function SWEP:MW_Projectiles() return self:MW_Bullets() end

	 
	function SWEP:MW_FireTracer() end

	 
	 
	 
	 
	 

	 
	 
	 
	 

	 
	 
	 

	function SWEP:MW_BreathingModule(aiming)
		local C = M()
		if not C then return BaseClass.MW_BreathingModule(self, aiming) end

		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		local ft = FrameTime()
		local fiche = C.FicheFusil(owner, C.FusilDeArme(self))
		local amp = fiche.balancement

		amp = amp * (C.PostureMult[C.Posture(owner)] or 1)

		if not owner:IsOnGround() then
			amp = amp * 3
		elseif owner:GetVelocity():Length2DSqr() > 400 then
			amp = amp * 2.2
		end

		 
		local delta = self:GetMWBreathingDelta()
		local retenu = false

		if aiming and owner:KeyDown(IN_SPEED) and not self:GetMWOutOfBreath() then
			retenu = true
			delta = math.max(delta - ft / math.max(fiche.souffle, 0.1), 0)
			if delta <= 0 then self:SetMWOutOfBreath(true) end
		else
			delta = math.min(delta + ft * 0.25, 1)
		end

		if self:GetMWOutOfBreath() then
			amp = amp * (1 + 2 * (1 - delta))
			if delta >= 1 then self:SetMWOutOfBreath(false) end
		elseif retenu then
			amp = amp * 0.12
		end

		self:SetMWBreathingDelta(delta)
		self.mrpRetenu = retenu

		 
		local aim = self:GetMWAimDelta()
		amp = amp * Lerp(aim, 0.25, 1)

		local t = CurTime()
		local ang = Angle(
			math.sin(t * 0.9) * math.cos(t * 0.47) * amp,
			math.cos(t * 0.63) * math.sin(t * 0.31) * amp * 1.3,
			0)

		self:SetMWBreathingAngle(ang)
	end

	






	function SWEP:MW_AimModeLogic(aiming)
		 
		 
		 
		local kp = self.KeyPressed
		if not isfunction(kp) then kp = BaseClass.KeyPressed end
		if not isfunction(kp) then return BaseClass.MW_AimModeLogic(self, aiming) end
		self.KeyPressed = function(s, k) if k == IN_USE then return false end return kp(s, k) end
		local ok, err = pcall(BaseClass.MW_AimModeLogic, self, aiming)
		self.KeyPressed = kp
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
	end

	








	if CLIENT then
		function SWEP:MW_CalibrateAim()
			local sight = self.MW_GetSight and self:MW_GetSight()
			if sight then
				sight.AimCorr = nil
				sight.AimCorrN = 0
				sight.AimCorrDone = true
			end
		end
	end

	 
	function SWEP:ChasseRetenu() return self.mrpRetenu == true end

	




	function SWEP:ChasseTension()
		if not (self.mrpRetenu or self:GetMWOutOfBreath()) then return 0 end
		local delta = self:GetMWBreathingDelta()
		if self:GetMWOutOfBreath() then return math.Clamp(1 - delta, 0, 1) * 0.6 end
		return math.Clamp((0.65 - delta) / 0.65, 0, 1)
	end

	





	function SWEP:MW_GetZoomMultiplier()
		local z = BaseClass.MW_GetZoomMultiplier(self)
		local k = self:ChasseTension()
		if k <= 0 then return z end
		return z * (1 - 0.12 * k * k)
	end

	 
	 
	 

	if SERVER then
		function SWEP:ShouldDropOnDie() return false end

		function SWEP:Equip(owner)
			if BaseClass.Equip then BaseClass.Equip(self, owner) end
			if MRP_Chasse and MRP_Chasse.EquiperFusil and IsValid(owner) and owner:IsPlayer() then
				MRP_Chasse.EquiperFusil(owner, self)
			end
		end
	end
end

