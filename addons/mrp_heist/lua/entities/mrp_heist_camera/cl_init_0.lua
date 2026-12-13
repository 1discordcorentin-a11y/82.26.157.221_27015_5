-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_camera/cl_init.lua
include("shared.lua")

 

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	local H = MRP_Heist

	if H and H.Camera and H.Camera.DrawLed then H.Camera.DrawLed(self) end
end

