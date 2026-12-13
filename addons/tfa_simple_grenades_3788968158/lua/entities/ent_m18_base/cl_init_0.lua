-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_m18_base/cl_init.lua
include("shared.lua")

local SPRITES = {}
for i = 1, 9 do SPRITES[i] = "particle/smokesprites_000" .. i end

 
SimpleGrenades = SimpleGrenades or {}
SimpleGrenades.ActiveClouds = SimpleGrenades.ActiveClouds or {}

function ENT:Initialize()
	SimpleGrenades.ActiveClouds[self] = true
	self.NextParticle = 0
end

 
 
 
local HISS = "ambient/gas/cannister_loop.wav"
 
local BURST_SND, BURST = "ambient/gas/steam2.wav", 1.2
SimpleGrenades.Hisses = SimpleGrenades.Hisses or {}

local function dropHiss(patch, fade)
	if fade then patch:FadeOut(fade) else patch:Stop() end
	 
	SimpleGrenades.Hisses[patch] = { stopAt = CurTime() + (fade or 0) }
end

function ENT:UpdateHiss()
	local on = self:IsEmitting()
	if on and not self.Hiss then
		 
		 
		if CurTime() - self:GetEmitStart() < 0.5 then
			local burst = CreateSound(self, BURST_SND)
			burst:SetSoundLevel(70)
			burst:PlayEx(0.6, 110)
			burst:FadeOut(BURST)
			SimpleGrenades.Hisses[burst] = { stopAt = CurTime() + BURST }
		end

		local patch = CreateSound(self, HISS)
		patch:SetSoundLevel(68)
		patch:PlayEx(0.55, 115)
		self.Hiss = patch
		SimpleGrenades.Hisses[patch] = { ent = self }
	elseif not on and self.Hiss then
		dropHiss(self.Hiss, 1.5)
		self.Hiss = nil
	end
end

function ENT:OnRemove()
	SimpleGrenades.ActiveClouds[self] = nil
	if self.Emitter then self.Emitter:Finish() end
	if self.Hiss then dropHiss(self.Hiss) self.Hiss = nil end
end

 
 
timer.Create("SimpleGrenades.Hiss", 1, 0, function()
	local now = CurTime()
	for patch, h in pairs(SimpleGrenades.Hisses) do
		if h.stopAt then
			if now >= h.stopAt then patch:Stop() SimpleGrenades.Hisses[patch] = nil end
		elseif not IsValid(h.ent) or h.ent.Hiss ~= patch or not h.ent:IsEmitting() then
			patch:Stop()
			SimpleGrenades.Hisses[patch] = nil
		end
	end
end)

function ENT:Draw()
	self:DrawModel()
end

local HULL = { mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_SOLID_BRUSHONLY }

 
 
 
function ENT:SpawnParticle(c, now)
	local puffs = self.Puffs
	if not puffs or #puffs == 0 then return end

	 
	local p = puffs[math.max(1, #puffs - math.floor(math.random() ^ 2 * #puffs))]
	local r = self:PuffRadius(p)

	local dir = VectorRand():GetNormalized()
	dir.z = dir.z * 0.45
	HULL.start = p.pos
	HULL.endpos = p.pos + dir * r * math.random() ^ 0.5
	HULL.filter = self
	local tr = util.TraceHull(HULL)

	local em = self.Emitter
	if not em then
		em = ParticleEmitter(self:GetPos(), false)
		self.Emitter = em
	end

	local part = em:Add(SPRITES[math.random(#SPRITES)], tr.HitPos)
	if not part then return end

	local life = math.Rand(8, 12)
	part:SetVelocity(VectorRand() * 6 + Vector(0, 0, math.Rand(1, 5)))
	part:SetDieTime(life)
	part:SetStartAlpha(0)
	part:SetEndAlpha(0)
	part:SetStartSize(r * 0.35)
	part:SetEndSize(r * 0.6)
	part:SetRoll(math.Rand(0, 360))
	part:SetRollDelta(math.Rand(-0.15, 0.15))
	part:SetColor(c.color[1], c.color[2], c.color[3])
	part:SetAirResistance(40)
	part:SetCollide(true)
	part:SetBounce(0.1)
	part:SetLighting(true)

	 
	local alpha = c.alpha
	part:SetNextThink(now)
	part:SetThinkFunction(function(pa)
		local f = pa:GetLifeTime() / pa:GetDieTime()
		local a = f < 0.15 and f / 0.15 or (f > 0.7 and (1 - f) / 0.3 or 1)
		pa:SetStartAlpha(alpha * a)
		pa:SetEndAlpha(alpha * a)
		pa:SetNextThink(CurTime() + 0.05)
	end)
end

function ENT:Think()
	self:SamplePuffs()
	self:UpdateHiss()

	local now = CurTime()
	if not self:IsEmitting() then return end

	 
	local c = self:Cloud()
	if now >= self.NextParticle then
		self.NextParticle = now + 1 / 14
		self:SpawnParticle(c, now)
	end

	 
	if not self.NextJet or now >= self.NextJet then
		self.NextJet = now + 0.12
		local em = self.Emitter
		if em then
			local jet = em:Add(SPRITES[math.random(#SPRITES)], self:WorldSpaceCenter())
			if jet then
				jet:SetVelocity(VectorRand() * 30 + Vector(0, 0, 50))
				jet:SetDieTime(1.5)
				jet:SetStartAlpha(c.alpha * 0.8)
				jet:SetEndAlpha(0)
				jet:SetStartSize(6)
				jet:SetEndSize(40)
				jet:SetColor(c.color[1], c.color[2], c.color[3])
				jet:SetCollide(true)
			end
		end
	end

	self:SetNextClientThink(now)
	return true
end

 
function SimpleGrenades.SmokeBetween(a, b)
	local ab = b - a
	local len2 = ab:LengthSqr()
	if len2 <= 0 then return false end

	for ent in pairs(SimpleGrenades.ActiveClouds) do
		if IsValid(ent) and ent:Cloud().opaque and ent.Puffs then
			local k = ent:CloudStrength()
			if k > 0.35 then
				for _, p in ipairs(ent.Puffs) do
					local r = ent:PuffRadius(p) * 0.7 * k
					local t = math.Clamp((p.pos - a):Dot(ab) / len2, 0, 1)
					if (a + ab * t):DistToSqr(p.pos) < r * r then return true end
				end
			end
		end
	end

	return false
end

hook.Add("MRP.SightBlocked", "SimpleGrenades.Smoke", function(eye, target)
	if next(SimpleGrenades.ActiveClouds) == nil then return end
	if SimpleGrenades.SmokeBetween(eye, target) then return true end
end)

