-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_creuset/cl_init.lua
include("shared.lua")

local M = MRP_Miner

function ENT:Initialize()
	if M and M.AttachPlate then M.AttachPlate(self, "crucible") end
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

