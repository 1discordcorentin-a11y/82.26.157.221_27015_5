-- oink.industries
-- lua source: addons/mrp_legiste/lua/entities/mrp_legiste_labo/cl_init.lua
include("shared.lua")

 
 
function ENT:Draw()
	self:DrawModel()

	if MRP_Legiste and MRP_Legiste.DrawLabo and MRP and MRP.Screen then MRP_Legiste.DrawLabo(self) end
end

