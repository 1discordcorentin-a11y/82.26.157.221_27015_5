-- oink.industries
-- lua source: addons/mrp_mairie/lua/entities/mrp_mairie_pc/cl_init.lua
include("shared.lua")







function ENT:Draw()
	self:DrawModel()

	if MRP and MRP.Screen and MRP_Mairie and MRP_Mairie.DrawPoste then
		MRP_Mairie.DrawPoste(self)
	end
end

