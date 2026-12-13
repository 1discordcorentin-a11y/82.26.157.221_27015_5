-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_fumee.lua















local PROFILS = {
	fumee = {
		cull = 48, jitter = 0.12, couleur = { 205, 205, 200 },
		vitesse = function(s) return 18 + s * 24 end, toux = function(s) return 60 + s * 30 end,
		ecart = nil, aleatoire = 1.5, aleaToux = 5, entrainement = 0.55,
		gravite = 18, freinage = 40, vie = function(s) return 2.8 + s * 0.7 end,
		alpha = function() return 95 end, alphaToux = 120,
		debut = 0.7, fin = function(s) return 12 + s * 14 end, finToux = function(s) return 20 + s * 14 end,
		filet = { gravite = 14, vie = 2.1, alpha = 92, fin = 4.5 },
		duree = function(s) return 0.25 + s * 0.65 end, nombre = function(s) return math.floor(18 + s * 60) end,
		quintes = { 34, 28, 22 }, rattrapage = 8,
		ronds = { alpha = 235, couleur = { 235, 235, 230 } },
	},
	vapeur = {
		cull = 128, jitter = 0.15, couleur = { 255, 255, 255 },
		vitesse = function(s) return 32 + s * 18 end, toux = function(s) return 48 + s * 22 end,
		ecart = function(s, toux, filet) return toux and 9 or (filet and 2.5 or 8 + s * 5) end,
		aleatoire = 2.5, aleaToux = 2.5, entrainement = 0.4,
		gravite = 11, freinage = 25, vie = function(s) return 1.7 + s * 0.4 end,
		alpha = function(s) return 100 + s * 30 end, alphaToux = 140,
		debut = 0.65, fin = function(s) return 20 + s * 13 end, finToux = function(s) return 24 + s * 12 end,
		filet = { gravite = 10, vie = 1.5, alpha = 70, fin = 4 },
		duree = function(s) return 0.25 + s * 0.30 end, nombre = function(s) return math.floor(60 + s * 115) end,
		quintes = { 44, 36, 28 }, rattrapage = 24,
		ronds = { alpha = 155, couleur = { 255, 255, 255 } },
	},
}

local MATERIAU = "particle/particle_smokegrenade"

local FX = {}
FX.__index = FX

function FX.New(pos, profil)
	 
	 
	local emitter = MRP_Tabac.Bool("fumee") and ParticleEmitter(pos, false) or nil
	local p = PROFILS[profil] or PROFILS.fumee

	if emitter then
		 
		 
		emitter:SetNearClip(0, 1)
		emitter:SetParticleCullRadius(p.cull)
	end

	return setmetatable({ emitter = emitter, p = p }, FX)
end

local function wisp(fx, pos, velocity, forward, strength, trail, phase, coughPower)
	local P, f = fx.p, fx.p.filet
	local part = fx.emitter:Add(MATERIAU, pos + VectorRand() * P.jitter)
	if not part then return end

	local born = CurTime()
	local cough = coughPower ~= nil

	 
	 
	local speed = cough and P.toux(strength) * coughPower or (trail and 2 or P.vitesse(strength))
	local vel = velocity * P.entrainement + forward * speed + VectorRand() * (cough and P.aleaToux or P.aleatoire)

	if P.ecart then
		local aim = forward:Angle()
		vel = vel + (aim:Right() * math.cos(phase) + aim:Up() * math.sin(phase)) * P.ecart(strength, cough, trail)
	end

	local gravity = trail and f.gravite or P.gravite

	part:SetVelocity(vel)
	part:SetGravity(Vector(0, 0, gravity))
	part:SetAirResistance(trail and 28 or P.freinage)
	part:SetDieTime(trail and f.vie or P.vie(strength))
	part:SetStartAlpha(cough and P.alphaToux or (trail and f.alpha or P.alpha(strength)))
	part:SetEndAlpha(0)
	part:SetStartSize(cough and 1.1 or (trail and 0.4 or P.debut))
	part:SetEndSize(cough and P.finToux(strength) or (trail and f.fin or P.fin(strength)))
	part:SetRoll(phase)
	part:SetRollDelta(math.sin(phase) * 0.35)
	part:SetColor(P.couleur[1], P.couleur[2], P.couleur[3])
	part:SetLighting(false)
	part:SetCollide(false)
	part:SetNextThink(born + 0.05)
	part:SetThinkFunction(function(particle)
		 
		 
		local age = math.max(0, CurTime() - born)
		local curl = (trail and 3 or 5) * math.min(age, 1)

		particle:SetGravity(Vector(math.sin(phase + age * 2.1) * curl, math.cos(phase + age * 1.7) * curl, gravity))
		particle:SetNextThink(CurTime() + 0.05)
	end)
end

 
function FX:Trail(pos, velocity, forward)
	if not self.emitter then return end

	self.emitter:SetPos(pos)
	wisp(self, pos, velocity, forward, 0, true, CurTime() * 2.4)
end

 
function FX:Smoke(pos, velocity, forward, strength)
	if not self.emitter then return end

	strength = math.Clamp(strength, 0, 1)
	self.pending = {
		born = CurTime(), duration = self.p.duree(strength),
		count = self.p.nombre(strength), emitted = 0, strength = strength,
	}
	self:Update(pos, velocity, forward)
end

 
function FX:Cough(pos, velocity, forward, strength)
	if not self.emitter then return end

	local q = self.p.quintes
	self.pending = {
		born = CurTime(), count = q[1] + q[2] + q[3], emitted = 0,
		first = q[1], second = q[2], third = q[3],
		strength = math.Clamp(strength, 0, 1), cough = true,
	}
	self:Update(pos, velocity, forward)
end

function FX:Update(pos, velocity, forward)
	local stream = self.pending
	if not self.emitter or not stream then return end

	self.emitter:SetPos(pos)

	local elapsed = math.max(0, CurTime() - stream.born)
	local wanted

	if stream.cough then
		wanted = math.max(1, math.ceil(math.Clamp(elapsed / 0.10, 0, 1) * stream.first))
			+ math.ceil(math.Clamp((elapsed - 0.22) / 0.10, 0, 1) * stream.second)
			+ math.ceil(math.Clamp((elapsed - 0.45) / 0.12, 0, 1) * stream.third)
	else
		wanted = math.max(1, math.ceil(math.Clamp(elapsed / stream.duration, 0, 1) * stream.count))
	end

	 
	local last = math.min(wanted, stream.emitted + self.p.rattrapage)

	for i = stream.emitted + 1, last do
		local power

		if stream.cough then
			power = i <= stream.first and 1 or (i <= stream.first + stream.second and 0.85 or 0.65)
		end

		wisp(self, pos, velocity, forward, stream.strength, false, i * 2.399963, power)
	end

	stream.emitted = last
	if last >= stream.count then self.pending = nil end
end

 
function FX:Rings(pos, velocity, forward, strength)
	if not self.emitter then return end

	strength = math.Clamp(strength, 0, 1)

	local aim = forward:Angle()
	local right, up = aim:Right(), aim:Up()
	local born = CurTime()
	local R = self.p.ronds

	self.emitter:SetPos(pos)

	for ring = 1, 2 do
		local origin = pos + forward * (5 + (ring - 1) * 7)

		for sample = 0, 47 do
			local theta = sample * math.pi * 2 / 48
			local radial = right * math.cos(theta) + up * math.sin(theta)
			local part = self.emitter:Add(MATERIAU, origin + radial * 2.6)

			if part then
				part:SetDieTime(3.2 + strength * 0.8)
				part:SetStartAlpha(R.alpha) part:SetEndAlpha(0)
				part:SetStartSize(0.85) part:SetEndSize(2)
				part:SetColor(R.couleur[1], R.couleur[2], R.couleur[3])
				part:SetLighting(false) part:SetCollide(false)
				part:SetVelocity(Vector(0, 0, 0)) part:SetAirResistance(0)
				part:SetRoll(theta) part:SetRollDelta(0.15)
				part:SetNextThink(born)
				part:SetThinkFunction(function(particle)
					 
					 
					local age = math.max(0, CurTime() - born)
					local travel = (20 + strength * 10) * (1 - math.exp(-age * 0.7)) / 0.7

					particle:SetPos(origin + forward * travel + velocity * (0.25 * (1 - math.exp(-age)))
						+ Vector(0, 0, age * age * 1.2) + radial * (2.6 + age * 1.5))
					particle:SetNextThink(CurTime() + 0.03)
				end)
			end
		end
	end
end

function FX:Finish()
	self.pending = nil
	if self.emitter then self.emitter:Finish() self.emitter = nil end
end

MRP_Tabac.Fumee = FX

