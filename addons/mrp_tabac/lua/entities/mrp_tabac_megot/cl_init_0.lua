-- oink.industries
-- lua source: addons/mrp_tabac/lua/entities/mrp_tabac_megot/cl_init.lua
include("shared.lua")

local IC = MRP_Tabac.Cig

function ENT:Initialize()
	self.ICReceivedAt = CurTime()
	self:SetModel("models/interactive_cigarette/cigarette_fbx_v2.mdl")
	self:SetModelScale(1.25, 0)
end

function ENT:Draw()
	 
	 
	 
	if not IsValid(self:GetThrower()) and CurTime() - (self.ICReceivedAt or 0) < 0.3 then return end
	if IC.PhysicalButtHasVisual and IC.PhysicalButtHasVisual(self) then return end

	self:SetBodygroup(0, math.Clamp(self:GetBurnBody(), 0, 65))
	self:DrawModel()
end

function ENT:Think()
	if not self.ICVisualBound and IC.RegisterPhysicalButt then
		self.ICVisualBound = IC.RegisterPhysicalButt(self)
	end

	self:SetNextClientThink(CurTime() + 0.1)
	return true
end

