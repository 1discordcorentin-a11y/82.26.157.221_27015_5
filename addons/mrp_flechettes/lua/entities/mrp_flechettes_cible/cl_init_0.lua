-- oink.industries
-- lua source: addons/mrp_flechettes/lua/entities/mrp_flechettes_cible/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Flechettes and MRP_Flechettes.ClInit then MRP_Flechettes.ClInit(self) end
end

function ENT:Draw()
	if MRP_Flechettes and MRP_Flechettes.Draw then return MRP_Flechettes.Draw(self) end
	self:DrawModel()
end

function ENT:OnRemove(fullUpdate)
	if MRP_Flechettes and MRP_Flechettes.ClRemove then MRP_Flechettes.ClRemove(self, fullUpdate) end
end

