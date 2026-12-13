-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_prefa/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPrefaPlate then B.AttachPrefaPlate(self) end
	self:SetRenderBounds(self.BoxMins - Vector(10, 10, 0), self.BoxMaxs + Vector(10, 10, 20))
end

function ENT:Draw()
	if B and B.DrawPrefa then B.DrawPrefa(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if B and B.PrefaCleanup then B.PrefaCleanup(self) end
end

