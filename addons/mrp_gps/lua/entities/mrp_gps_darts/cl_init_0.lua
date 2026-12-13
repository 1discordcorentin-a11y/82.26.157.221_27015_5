-- oink.industries
-- lua source: addons/mrp_gps/lua/entities/mrp_gps_darts/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, { icon = "target", title = "Capsules GPS", subtitle = "Utiliser : prendre (4)" })
end

 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	MRP.World.Detach(self)
end

