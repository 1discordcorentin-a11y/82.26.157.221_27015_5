-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_npc/cl_init.lua
include("shared.lua")

local F = MRP_Fentanyl

function ENT:Initialize()
	if F and F.AttachNpcPlate then F.AttachNpcPlate(self) end
end

function ENT:Draw()
	self:DrawModel()
end

 
 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	MRP.World.Detach(self)
end

