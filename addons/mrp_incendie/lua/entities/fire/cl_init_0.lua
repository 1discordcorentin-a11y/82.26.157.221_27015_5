-- oink.industries
-- lua source: addons/mrp_incendie/lua/entities/fire/cl_init.lua
include("shared.lua")








local SOUNDS = {
	{ path = "ambient/fire/fire_med_loop1.wav", len = 6.5 },
	{ path = "ambient/fire/firebig.wav", len = 5 },
}

local MAX_DIST = 5000 * 5000

function ENT:Draw() end

function ENT:Initialize()
	local s = SOUNDS[math.random(#SOUNDS)]

	self.Loop = CreateSound(self, s.path)
	self.LoopLen = s.len
	self.NextLoop = 0
	self.NextFlame = 0
	self.NextSight = 0
end

local function visible(self, ply)
	local now = CurTime()
	if self.NextSight > now then return self.Seen end
	self.NextSight = now + 1

	local pos = self:GetPos()
	local eye = ply:EyePos()

	if eye:DistToSqr(pos) > MAX_DIST then
		self.Seen = false
	elseif ply:InVehicle() then
		self.Seen = true
	else
		local dir = (pos - eye):GetNormalized()
		local cone = math.cos(math.rad(math.min(ply:GetFOV() + 20, 170) * 0.5))
		self.Seen = dir:Dot(ply:EyeAngles():Forward()) > cone - 0.25 and ply:IsLineOfSightClear(pos)
	end

	return self.Seen
end

 
local function smoke(pos)
	local emitter = ParticleEmitter(pos)
	if not emitter then return end

	local p = emitter:Add("particle/smokesprites_000" .. math.random(1, 9), pos + Vector(math.Rand(-10, 10), math.Rand(-10, 10), 0))

	if p then
		p:SetVelocity(Vector(math.Rand(-8, 8), math.Rand(-8, 8), math.Rand(25, 45)))
		p:SetDieTime(math.Rand(3, 4.5))
		p:SetStartAlpha(70)
		p:SetEndAlpha(0)
		p:SetStartSize(math.random(14, 22))
		p:SetEndSize(math.random(55, 75))
		p:SetRoll(math.Rand(0, 360))
		p:SetRollDelta(math.Rand(-0.3, 0.3))
		local g = math.random(70, 95)
		p:SetColor(g, g, g)
	end

	emitter:Finish()
end

function ENT:Think()
	local ply = LocalPlayer()
	if not IsValid(ply) or not visible(self, ply) then return end

	local now = CurTime()

	if self:GetNW2Bool("mrpBraise", false) then
		if self.Loop and self.Loop:IsPlaying() then self.Loop:Stop() end
		self.NextLoop = 0

		if self.NextFlame < now then
			self.NextFlame = now + 0.4
			smoke(self:GetPos())
		end
		return
	end

	if self.NextFlame < now then
		self.NextFlame = now + 0.25

		local fx = EffectData()
		fx:SetOrigin(self:GetPos())
		util.Effect("fire_effect", fx)
	end

	if self.Loop and self.NextLoop < now then
		self.NextLoop = now + self.LoopLen
		self.Loop:Stop()
		self.Loop:Play()
	end
end

function ENT:OnRemove()
	if self.Loop then self.Loop:Stop() end
end

