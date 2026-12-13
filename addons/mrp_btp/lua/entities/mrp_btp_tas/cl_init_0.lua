-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_tas/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "tas") end
end

function ENT:Draw()
	if B and B.DrawTas then B.DrawTas(self) else self:DrawModel() end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

