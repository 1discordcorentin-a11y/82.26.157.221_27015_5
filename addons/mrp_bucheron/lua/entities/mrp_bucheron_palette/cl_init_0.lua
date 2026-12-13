-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_palette/cl_init.lua
include("shared.lua")

local B = MRP_Bucheron

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "pallet") end
end

function ENT:Draw()
	self:DrawModel()
	if B and B.DrawPallet then B.DrawPallet(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if B and B.ClearVisuals then B.ClearVisuals(self) end
end

