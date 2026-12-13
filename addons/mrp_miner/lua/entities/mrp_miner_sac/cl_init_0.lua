-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_sac/cl_init.lua
include("shared.lua")

local M = MRP_Miner

function ENT:Initialize()
	if M and M.AttachPlate then M.AttachPlate(self, "sack") end
end

 
function ENT:Draw()
	local model = self:GetModel()
	if self.mrpLook ~= model and M and M.PureMaterial then
		self.mrpLook = model
		local id = string.match(model or "", "raw_(%a+)%.mdl$")
		for i, o in ipairs(M.Ores) do
			if o.id == id then self:SetMaterial(M.PureMaterial(i) or "") end
		end
	end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

