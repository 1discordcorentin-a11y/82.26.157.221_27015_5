-- oink.industries
-- lua source: addons/mrp_gps/lua/entities/mrp_gps_tracker_box/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, { icon = "target", title = "Traceur GPS", subtitle = "Utiliser : prendre" })
end

 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	MRP.World.Detach(self)
end

