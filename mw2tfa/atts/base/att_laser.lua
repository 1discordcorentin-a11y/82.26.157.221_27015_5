-- oink.industries
-- lua source: mw2tfa/atts/base/att_laser.lua
 
 
ATTACHMENT.Base = "att_base"
ATTACHMENT.Name = "Default"
ATTACHMENT.Category = "Lasers"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:RemoveFlashlightStuffFromModel(flashModel)
	if not IsValid(flashModel) then return end

	if IsValid(flashModel.mw_flashlightProjTexture) then
		flashModel.mw_flashlightProjTexture:Remove()
	end

	if flashModel.mw_flashlightParticle and flashModel.mw_flashlightParticle:IsValid() then
		flashModel.mw_flashlightParticle:StopEmissionAndDestroyImmediately()
	end

	flashModel.mw_flashlightProjTexture = nil
	flashModel.mw_flashlightParticle = nil
end

local function empActive()
	return CurTime() < LocalPlayer():GetNWFloat("MW19_EMPEffect", CurTime())
end

 
 
 
local function getAttachment(self, model, attName)
	if model == self.m_TpModel then
		local id = MW2TFA.Utils.LookupAttachmentCached(model, attName)
		local a = id and model:GetAttachment(id)
		if a then return a end
	end

	return MW2TFA.Utils.GetFastAttachment(model, attName)
end

function ATTACHMENT:DoLaserRender(weapon, laserModel)
	if self.Laser == nil or not IsValid(laserModel) then return end
	if empActive() then return end

	local att = getAttachment(self, laserModel, self.Laser.Attachment or "laser")

	local tr = util.TraceLine({
		start = att.Pos + att.Ang:Forward() * -10,
		endpos = att.Pos + att.Ang:Forward() * 1000,
		filter = {weapon:GetOwner(), weapon._ent},
		mask = MASK_SHOT
	})

	if laserModel.mw_laserTrailPos == nil then
		laserModel.mw_laserTrailPos = tr.HitPos
	end

	local color = self.Laser.Color or Color(255, 0, 0)

	if MW2TFA.CV.LaserWeaponColor and MW2TFA.CV.LaserWeaponColor:GetBool() then
		local owner = weapon:GetOwner()

		if IsValid(owner) and owner:IsPlayer() then
			local c = owner:GetWeaponColor()
			color = Color(c.x * 255, c.y * 255, c.z * 255, 255)
		end
	end

	local pos = tr.HitPos * 1

	if weapon:GetSight() == nil or weapon:GetSight().ReticleHybrid == nil then
		MW2TFA.Math.SafeLerpVector(weapon:GetRenderAimDelta() * 0.8 * weapon:GetAimModeDelta(), pos, EyePos() + EyeAngles():Forward() * 300)
	end

	render.SetMaterial(self.Laser.BeamMaterial)
	render.DrawBeam(att.Pos, pos, (self.Laser.BeamWidth or 1) * math.Rand(0.5, 1), 0, 1, color)

	local normal = tr.HitNormal * 1
	MW2TFA.Math.SafeLerpVector(weapon:GetRenderAimDelta(), normal, (EyePos() - pos):GetNormalized())

	local sens = Lerp(weapon:GetRenderAimDelta(), 50, 150)
	MW2TFA.Math.SafeLerpVector(math.min(sens * FrameTime(), 1), laserModel.mw_laserTrailPos, pos)

	if tr.HitPos:DistToSqr(att.Pos) <= 100 then return end

	render.SetMaterial(self.Laser.DotMaterial)
	render.DrawQuadEasy(pos, normal, self.Laser.DotSize or 1, self.Laser.DotSize or 1, color, math.random(179, 180))
	render.DrawBeam(laserModel.mw_laserTrailPos, pos, (self.Laser.DotSize or 1) * 0.8, 0, 0.5, color)
end

function ATTACHMENT:DrawFlashlight(weapon, model)
	if self.Flashlight == nil or not IsValid(model) then return end
	if empActive() then return end

	local owner = weapon:GetOwner()

	if not weapon:HasFlag("FlashlightOn") or (IsValid(owner) and owner:FlashlightIsOn()) or weapon:HasFlag("Holstering") then
		self:RemoveFlashlightStuffFromModel(model)
		return
	end

	local attName = self.Flashlight.Attachment or "flashlight"
	local attId = MW2TFA.Utils.LookupAttachmentCached(model, attName)
	if not attId then return end

	local att = getAttachment(self, model, attName)

	if not model.mw_flashlightParticle or not model.mw_flashlightParticle:IsValid() then
		model.mw_flashlightParticle = CreateParticleSystem(model, "flashlight_mw19", PATTACH_POINT_FOLLOW, attId)

		if model.mw_flashlightParticle then
			model.mw_flashlightParticle:StartEmission()
			model.mw_flashlightParticle:SetShouldDraw(false)
			model.mw_flashlightParticle:SetIsViewModelEffect(model == self.m_Model)
		end
	end

	local particle = model.mw_flashlightParticle

	if particle then
		particle:SetControlPoint(1, att.Pos)
		particle:SetControlPointOrientation(1, att.Ang:Forward(), att.Ang:Right(), att.Ang:Up())
		particle:Render()
	end

	if not IsValid(model.mw_flashlightProjTexture) then
		model.mw_flashlightProjTexture = ProjectedTexture()
		model.mw_flashlightProjTexture:SetFOV(50)

		local mat = self.Flashlight.FlashlightMaterial
		model.mw_flashlightProjTexture:SetTexture(mat and mat:GetTexture("$basetexture") or "effects/flashlight001")
	end

	local proj = model.mw_flashlightProjTexture
	proj:SetPos(att.Pos + att.Ang:Forward() * -3)
	proj:SetAngles(att.Ang)
	proj:Update()
end

local drewViewModel = false

function ATTACHMENT:Render(weapon, model, flags)
	flags = flags or STUDIO_RENDER
	BaseClass.Render(self, weapon, flags)

	if bit.band(flags, STUDIO_SSAODEPTHTEXTURE) ~= 0 or bit.band(flags, STUDIO_SHADOWDEPTHTEXTURE) ~= 0 then return end

	self:DoLaserRender(weapon, model)

	if model == self.m_Model then
		self:DrawFlashlight(weapon, model)
		drewViewModel = true
	end

	if model == self.m_TpModel then
		if not drewViewModel then
			self:RemoveFlashlightStuffFromModel(self.m_Model)
			self:DrawFlashlight(weapon, model)
		end

		drewViewModel = false
	end
end

function ATTACHMENT:OnRemove(weapon)
	if CLIENT then
		self:RemoveFlashlightStuffFromModel(self.m_Model)
		self:RemoveFlashlightStuffFromModel(self.m_TpModel)
	end

	BaseClass.OnRemove(self, weapon)
end

