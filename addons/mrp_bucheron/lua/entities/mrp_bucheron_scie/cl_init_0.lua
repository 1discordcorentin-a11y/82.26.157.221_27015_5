-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_scie/cl_init.lua
include("shared.lua")

local B = MRP_Bucheron

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "mill") end
end

function ENT:Draw()
	 
	if self.GetBusy and self:GetBusy() then
		self:SetRenderOrigin(self:GetPos() + VectorRand() * 0.3)
		self:DrawModel()
		self:SetRenderOrigin(nil)
	else
		self:DrawModel()
	end
	if B and B.DrawMill then B.DrawMill(self) end
end

function ENT:Think()
	if B and B.MillFX then B.MillFX(self) end
	self:SetNextClientThink(CurTime() + 0.05)
	return true
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if B and B.ClearVisuals then B.ClearVisuals(self) end
end

