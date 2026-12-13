-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_item/cl_init.lua
include("shared.lua")

local F = MRP_Fentanyl

function ENT:Initialize()
	if F and F.AttachPlate then F.AttachPlate(self) end
end

 
 
local function draw(self, flags)
	if F and F.DrawItem then F.DrawItem(self, flags) else self:DrawModel(flags) end
end

function ENT:Draw(flags)
	draw(self, flags)
end

function ENT:DrawTranslucent(flags)
	draw(self, flags)
end

 
 
 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	MRP.World.Detach(self)
	if F and F.RemoveFallback then F.RemoveFallback(self) end
	if F and F.StopAnim then F.StopAnim(self) end
end

