-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_herse_posee/cl_init.lua
include("shared.lua")

local H = MRP_Herse
local M = H.Model

function ENT:Initialize()
	 
	self:SetRenderBounds(Vector(-M.REACH - 4, -12, -1), Vector(M.REACH + 4, 12, 8))
end

function ENT:Draw()
	local fold = self:GetFoldStart()
	local theta = fold > 0 and H.ThetaAt(fold, true) or H.ThetaAt(self:GetDeployStart(), false)

	H.ApplyFold(self, theta)

	 
	if self:GetThrown() and theta ~= M.THETA0 then
		local shift = H.HalfAt(theta) - M.HALF
		self:SetRenderOrigin(self:GetPos() + self:GetForward() * shift)
		self:SetupBones()
		self:DrawModel()
		self:SetRenderOrigin()
		return
	end

	self:DrawModel()
end

