-- oink.industries
-- lua source: addons/mrp_printer/lua/entities/mrp_printer/cl_init.lua
include("shared.lua")











local P = MRP_Printer

local HEAR = 700

function ENT:Draw()
	 
	if P.Animate then P.Animate(self) end

	self:DrawModel()

	if P.DrawScreen then P.DrawScreen(self) end
end

function ENT:Think()
	local near = EyePos():DistToSqr(self:GetPos()) < HEAR * HEAR
	local working = self:GetOn() and self:GetBattery() > 0 and not self:IsFull()
		and self:GetActionKind() ~= P.ACT_SEIZE

	if near and working then
		local silent = self:GetUpgrade("silent") > 0
		local def = P.LoopSound()
		local volume = def.volume * (silent and P.LoopSilencer or 1)

		 
		if self.Loop and self.LoopFile ~= def.file then
			self.Loop:Stop()
			self.Loop = nil
		end

		if not self.Loop then
			self.Loop = CreateSound(self, def.file)
			self.Loop:SetSoundLevel(silent and 50 or 65)
			self.Loop:PlayEx(volume, 100)
			self.LoopFile = def.file
			self.LoopVolume = volume
		elseif self.LoopVolume ~= volume then
			self.Loop:ChangeVolume(volume, 0.5)
			self.LoopVolume = volume
		end
	elseif self.Loop then
		self.Loop:Stop()
		self.Loop = nil
	end

	self:SetNextClientThink(CurTime() + 0.5)
	return true
end

function ENT:OnRemove()
	if self.Loop then
		self.Loop:Stop()
		self.Loop = nil
	end
end

