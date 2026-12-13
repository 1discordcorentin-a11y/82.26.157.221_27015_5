-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_repartiteur/cl_init.lua
include("shared.lua")

local M = MRP_Miner

function ENT:Initialize()
	if M and M.AttachPlate then M.AttachPlate(self, "splitter") end
end

 
function ENT:Think()
	if M and M.FXThink then M.FXThink(self, "splitter") end
end

function ENT:Draw()
	self:DrawModel()
	if M and M.FXDraw then M.FXDraw(self, "splitter") end
end

function ENT:OnRemove()
	if M and M.FXRemove then M.FXRemove(self) end
	if MRP and MRP.World then MRP.World.Detach(self) end
end

