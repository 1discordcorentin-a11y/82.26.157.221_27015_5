-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_food/cl_init.lua
include("shared.lua")

local C = MRP_Cooking







function ENT:Draw()
	 
	 
	if C.HideDough and C.HideDough(self) then return end
	if C.HidePourCan and C.HidePourCan(self) then return end

	if not C.DrawFood(self) then self:DrawModel() end
end

function ENT:OnRemove()
	C.FreeParts(self)
end

