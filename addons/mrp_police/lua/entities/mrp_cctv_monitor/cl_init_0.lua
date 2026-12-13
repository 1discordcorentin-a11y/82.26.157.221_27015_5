-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_cctv_monitor/cl_init.lua
include("shared.lua")

local C = MRP_CCTV

function ENT:Draw()
	self:DrawModel()

	if C.DrawMonitor then C.DrawMonitor(self) end
end

