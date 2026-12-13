-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/effects/mw2tfa_shelleject.lua
 
 
 
AddCSLuaFile()

EFFECT.Model = EFFECT.Model or Model("models/viper/mw/shells/vfx_shell_ar_lod0.mdl")
EFFECT.Scale = EFFECT.Scale or 1
EFFECT.Force = EFFECT.Force or 100
EFFECT.Offset = EFFECT.Offset or Vector()
EFFECT.Sounds = EFFECT.Sounds or {Default = "MW_Casings.556.cement"}

function EFFECT:Init(data)
	local wep = data:GetEntity()

	self:SetOwner(wep)
	self:SetModel(self.Model)
	self:SetAngles(data:GetAngles())

	local pos = data:GetOrigin()
	pos:Add(self:GetAngles():Forward() * (self.Offset.y + self:GetModelRadius()))
	pos:Add(self:GetAngles():Right() * self.Offset.x)
	pos:Add(self:GetAngles():Up() * self.Offset.z)
	self:SetPos(pos)

	self:SetModelScale(self.Scale)

	self.m_Velocity = self:GetAngles():Forward()
	self.m_Velocity:Mul(self.Force * math.Rand(0.9, 1.3))
	self.m_Velocity:Add(data:GetNormal() * data:GetMagnitude())

	self.m_NextDeath = CurTime() + 1
	self.m_LastPos = self:GetPos()
	self.m_NextPos = self:GetPos()
	self.m_AnglePolarity = math.random(0, 1) == 1 and 1 or -1

	if data:GetFlags() == 1 and IsValid(wep) then
		self:SetNoDraw(true)
		wep.MW_Shells = wep.MW_Shells or {}
		wep.MW_Shells[self] = true
	end

	self.m_Timestep = self:GetDeltaTime()
end

function EFFECT:EmitSurfaceSound(tr)
	self:EmitSound(self.Sounds[tr.MatType] or self.Sounds.Default)
end

function EFFECT:OnImpact(tr)
	self:EmitSurfaceSound(tr)
	self.m_Velocity:Add(tr.HitNormal * (self.m_Velocity:Length() * 1.15))

	if tr.MatType == "Water" then
		local data = EffectData()
		data:SetOrigin(self:GetPos())
		data:SetScale(1)
		util.Effect("waterripple", data)
	end
end

function EFFECT:GetDeltaTime()
	return 0.1
end

function EFFECT:Think()
	while self.m_Timestep >= self:GetDeltaTime() do
		self.m_Velocity:SetUnpacked(self.m_Velocity.x, self.m_Velocity.y, self.m_Velocity.z - 400 * self:GetDeltaTime())

		local tr = util.TraceLine({
			start = self.m_LastPos,
			endpos = self.m_NextPos + self.m_Velocity * self:GetDeltaTime(),
			mask = MASK_BLOCKLOS
		})

		if bit.band(util.PointContents(tr.HitPos), CONTENTS_WATER) == CONTENTS_WATER then
			tr.MatType = "Water"
			self:OnImpact(tr)
			return false
		end

		if tr.Hit then
			self:OnImpact(tr)
		end

		self.m_LastPos = self.m_NextPos * 1
		self.m_NextPos = tr.HitPos
		self.m_Timestep = self.m_Timestep - self:GetDeltaTime()
	end

	self.m_Timestep = self.m_Timestep + FrameTime()

	local delta = self.m_Timestep / self:GetDeltaTime()
	self:SetPos(LerpVector(delta, self.m_LastPos, self.m_NextPos))
	self:SetAngles(self:GetAngles() + Angle(180, 180, 180) * (20 * self.m_AnglePolarity) * FrameTime())

	return CurTime() < self.m_NextDeath
end

function EFFECT:Render()
	self:DrawModel()
end

