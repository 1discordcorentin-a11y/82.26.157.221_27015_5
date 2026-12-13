-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_tableau/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	if B and B.DrawTableau then B.DrawTableau(self) end
end

