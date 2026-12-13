-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_palette/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "palette") end
end

function ENT:Draw()
	self:DrawModel()
	if B and B.DrawPalette then B.DrawPalette(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

