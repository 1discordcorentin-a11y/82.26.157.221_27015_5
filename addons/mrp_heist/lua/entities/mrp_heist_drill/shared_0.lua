-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_drill/shared.lua














ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Perceuse thermique"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = false    

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Bool", 0, "Mounted")
	self:NetworkVar("Bool", 1, "Jammed")
	self:NetworkVar("Float", 0, "Progress")

	 
	 
	self:NetworkVar("Vector", 0, "SpinState")
end

 
function ENT:SpinCycle()
	local state = self:GetSpinState()

	return (state.x + math.max(0, CurTime() - state.y) * state.z / 60) % 1
end

function ENT:IsSpinning()
	return self:GetSpinState().z > 0
end

function ENT:Think()
	 
	if not self.mrpSpinSeq then
		local seq = self:LookupSequence("spin")

		if seq and seq >= 0 then
			self.mrpSpinSeq = seq
			self:ResetSequence(seq)
		end
	end

	if self.mrpSpinSeq then
		self:SetPlaybackRate(0)
		self:SetCycle(self:SpinCycle())
	end

	if SERVER then
		 
		 
		self:NextThink(CurTime() + (self:IsSpinning() and 0 or 0.5))
	else
		if self.DrillFX then self:DrillFX() end
		self:SetNextClientThink(CurTime())
	end

	return true
end

