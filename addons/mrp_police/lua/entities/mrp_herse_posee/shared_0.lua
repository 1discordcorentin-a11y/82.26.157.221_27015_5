-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_herse_posee/shared.lua












ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Herse"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "DeployStart")      
	self:NetworkVar("Float", 1, "FoldStart")        
	self:NetworkVar("Bool", 0, "Thrown")            
	self:NetworkVar("Entity", 0, "Agent")           
end

 
function ENT:IsArmed()
	local start = self:GetDeployStart()
	return self:GetFoldStart() <= 0 and start > 0 and CurTime() >= start + MRP_Herse.DeployTime
end

