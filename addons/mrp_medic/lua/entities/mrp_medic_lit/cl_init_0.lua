-- oink.industries
-- lua source: addons/mrp_medic/lua/entities/mrp_medic_lit/cl_init.lua







include("shared.lua")

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

function ENT:Draw()
	self:DrawModel()
end

