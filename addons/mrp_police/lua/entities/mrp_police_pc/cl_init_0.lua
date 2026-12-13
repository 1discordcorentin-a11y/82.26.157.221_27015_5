-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_police_pc/cl_init.lua
include("shared.lua")

 
function ENT:Draw()
	self:DrawModel()

	if MRP_Police and MRP_Police.DrawPoste and MRP and MRP.Screen then MRP_Police.DrawPoste(self) end
end

