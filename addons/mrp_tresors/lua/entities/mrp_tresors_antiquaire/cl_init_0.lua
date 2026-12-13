-- oink.industries
-- lua source: addons/mrp_tresors/lua/entities/mrp_tresors_antiquaire/cl_init.lua
include("shared.lua")

local B = MRP_Tresors

function ENT:Initialize()
	if B and B.AttachDealerPlate then B.AttachDealerPlate(self) end
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

