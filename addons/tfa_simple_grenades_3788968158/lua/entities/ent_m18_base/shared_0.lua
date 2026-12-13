-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_m18_base/shared.lua
 
 
 
 
 
 
 

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "M18"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = false

ENT.Model = "models/modernlyrp/grenades/m18.mdl"
ENT.CloudKey = "smoke"
ENT.ModelSkin = 0

local PUFF_EVERY = 1

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "EmitStart")
	self:NetworkVar("Float", 1, "EmitEnd")
end

function ENT:Cloud()
	return SimpleGrenades.Clouds[self.CloudKey]
end

function ENT:IsEmitting()
	local s = self:GetEmitStart()
	return s > 0 and CurTime() >= s and CurTime() < self:GetEmitEnd()
end

 
function ENT:CloudStrength()
	local s = self:GetEmitStart()
	if s <= 0 or CurTime() < s then return 0 end
	local over = CurTime() - self:GetEmitEnd()
	if over <= 0 then return 1 end
	return math.max(0, 1 - over / self:Cloud().linger)
end

function ENT:SamplePuffs()
	self.Puffs = self.Puffs or {}
	if not self:IsEmitting() then return end

	local now = CurTime()
	local last = self.Puffs[#self.Puffs]
	if last and now - last.t < PUFF_EVERY then return end

	 
	local t = (#self.Puffs == 0) and self:GetEmitStart() or now
	self.Puffs[#self.Puffs + 1] = { pos = self:WorldSpaceCenter() + Vector(0, 0, 12), t = t }
end

function ENT:PuffRadius(p)
	local c = self:Cloud()
	return c.radius * math.Clamp(0.25 + (CurTime() - p.t) / c.grow, 0.25, 1)
end

