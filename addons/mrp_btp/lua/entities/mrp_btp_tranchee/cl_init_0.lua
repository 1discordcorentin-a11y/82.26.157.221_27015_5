-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_tranchee/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "tranchee") end
	self:SetRenderBounds(Vector(-70, -100, -60), Vector(90, 100, 50))
end

 
function ENT:Draw()
	if B and B.DrawTranchee then B.DrawTranchee(self) end
end

function ENT:DrawTranslucent()
	if B and B.DrawTrancheeMarks then B.DrawTrancheeMarks(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

