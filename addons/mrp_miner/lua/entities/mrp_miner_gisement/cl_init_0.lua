-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_gisement/cl_init.lua
include("shared.lua")

local M = MRP_Miner

function ENT:Initialize()
	if M and M.AttachPlate then M.AttachPlate(self, "rock") end
end

 
 
function ENT:ImpactTrace()
	return true
end

function ENT:Draw()
	self:DrawModel()
	if M and M.FXDraw then M.FXDraw(self, "rock") end
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

