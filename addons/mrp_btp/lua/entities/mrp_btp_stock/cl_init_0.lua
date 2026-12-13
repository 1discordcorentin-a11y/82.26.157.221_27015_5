-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_stock/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "stock") end
end

 
function ENT:Draw()
	for k = 0, 2 do
		self:SetRenderOrigin(self:LocalToWorld(Vector(0, 0, k * 8.6)))
		self:SetupBones()
		self:DrawModel()
	end
	self:SetRenderOrigin(nil)
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

