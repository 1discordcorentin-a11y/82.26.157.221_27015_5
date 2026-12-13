-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_npc/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Acheteur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

ENT.ROLE_BUYER = 2






function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Role")
	self:NetworkVar("Float", 0, "Demand")
	self:NetworkVar("Float", 1, "DemandT")
end

function ENT:CurrentDemand()
	local F = MRP_Fentanyl
	local d = self:GetDemand() + (CurTime() - self:GetDemandT()) / F.Num("demand_regen")
	return math.min(F.Num("demand_max"), math.max(0, d))
end

