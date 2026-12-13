-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_mur/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "mur") end
	self:SetRenderBounds(self.BoxMins - Vector(10, 10, 10), self.BoxMaxs + Vector(10, 10, 10))
end

function ENT:Draw()
	if B and B.DrawMur then B.DrawMur(self) end
end

function ENT:DrawTranslucent()
	if B and B.DrawMurGhost then B.DrawMurGhost(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if B and B.MurCleanup then B.MurCleanup(self) end
end

