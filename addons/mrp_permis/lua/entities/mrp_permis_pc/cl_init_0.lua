-- oink.industries
-- lua source: addons/mrp_permis/lua/entities/mrp_permis_pc/cl_init.lua
include("shared.lua")









function ENT:Draw()
	self:DrawModel()

	if MRP_Permis and MRP_Permis.DrawScreen and MRP and MRP.Screen then MRP_Permis.DrawScreen(self) end
end

