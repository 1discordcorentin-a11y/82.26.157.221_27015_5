-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_warhead/cl_init.lua
include("shared.lua")

ENT.AutomaticFrameAdvance = true

local flair = Material("shadowdark/flairs/grenade_flair.vmt")
ENT.OuterFlairColor = Color(236, 153, 17, 255)
ENT.InnerFlairColor = Color(255, 255, 255, 255)

ENT.OuterFlairScale = 1
ENT.InnerFlairScale = 0.3

 
ENT.FlameSound = "^viper/shared/move_rpapa7_proj_flame_cls.wav"
ENT.FlameLevel = SNDLVL_95dB

function ENT:Initialize()
	self.m_SpawnPos = self:GetPos()
	self:EmitSound(self.FlameSound, self.FlameLevel, 100, 1, CHAN_WEAPON)
end

function ENT:Draw(flags)
	if self:GetExploded() then return end

	self:DrawModel(flags)

	 
	if self.m_SpawnPos ~= nil and self:GetPos():DistToSqr(self.m_SpawnPos) > 64 * 64 then
		ParticleEffectAttach("rockettrail", PATTACH_ABSORIGIN_FOLLOW, self, 0)
		self.m_SpawnPos = nil
	end

	if self.m_InWater then return end

	local eye = EyeAngles()
	local angle = Angle(eye.p, eye.y, 0)
	angle:RotateAroundAxis(angle:Up(), -90)
	angle:RotateAroundAxis(angle:Forward(), 90)

	cam.Start3D2D(self:GetPos() + self:GetForward() * 5, angle, 0.2)
		local outer = 512 * self.OuterFlairScale
		local inner = 512 * self.InnerFlairScale

		surface.SetMaterial(flair)
		surface.SetDrawColor(self.OuterFlairColor)
		surface.DrawTexturedRect(-outer / 2, -outer / 2, outer, outer)

		surface.SetDrawColor(self.InnerFlairColor)
		surface.DrawTexturedRect(-inner / 2, -inner / 2, inner, inner)
	cam.End3D2D()
end

function ENT:DrawTranslucent(flags)
	self:Draw(flags)
end

 
function ENT:Think()
	if not self.m_InWater and self:WaterLevel() > 0 then
		self.m_InWater = true
		self:StopSound(self.FlameSound)
		self:StopParticles()
	end
end

function ENT:OnRemove()
	self:StopSound(self.FlameSound)
	self:StopParticles()

	if self:GetExploded() and self:WaterLevel() <= 0 then
		sound.Play("^viper/shared/rocket_expl_env_0" .. math.random(1, 3) .. ".ogg", self:GetPos(), 150, 100, 1)
	end
end

