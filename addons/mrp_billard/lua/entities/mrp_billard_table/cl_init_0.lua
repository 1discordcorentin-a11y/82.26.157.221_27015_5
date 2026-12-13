-- oink.industries
-- lua source: addons/mrp_billard/lua/entities/mrp_billard_table/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Billard and MRP_Billard.ClInit then MRP_Billard.ClInit(self) end
end

function ENT:Draw()
	if MRP_Billard and MRP_Billard.Draw then return MRP_Billard.Draw(self) end
	self:DrawModel()
end

function ENT:OnRemove(fullUpdate)
	if MRP_Billard and MRP_Billard.ClRemove then MRP_Billard.ClRemove(self, fullUpdate) end
end

