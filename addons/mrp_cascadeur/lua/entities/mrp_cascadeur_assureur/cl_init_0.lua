-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/entities/mrp_cascadeur_assureur/cl_init.lua
include("shared.lua")

local B = MRP_Cascadeur

function ENT:Initialize()
	if B and B.AttachInsurerPlate then B.AttachInsurerPlate(self) end
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

