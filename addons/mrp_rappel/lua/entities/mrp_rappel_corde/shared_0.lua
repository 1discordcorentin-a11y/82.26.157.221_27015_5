-- oink.industries
-- lua source: addons/mrp_rappel/lua/entities/mrp_rappel_corde/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Corde de rappel"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
ENT.MODE_TOP = 1        
ENT.MODE_GRAPPLE = 2    

 
ENT.ThrowTime = 1.4

 
ENT.HookSpeed = 1250

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "WallNormal")
	self:NetworkVar("Vector", 1, "LaunchFrom")
	self:NetworkVar("Float", 0, "RopeLength")
	self:NetworkVar("Float", 1, "GroundZ")
	self:NetworkVar("Float", 2, "DeployAt")
	self:NetworkVar("Int", 0, "Mode")
	self:NetworkVar("Entity", 0, "Poser")
end

 
function ENT:DeployTime()
	if self:GetMode() == self.MODE_GRAPPLE then
		return self:GetLaunchFrom():Distance(self:GetPos()) / self.HookSpeed + 0.15
	end
	return self.ThrowTime
end

 
function ENT:DeployProgress()
	local d = self:DeployTime()
	if d <= 0 then return 1 end
	return math.Clamp((CurTime() - self:GetDeployAt()) / d, 0, 1)
end

 
function ENT:Ready()
	return self:DeployProgress() >= 1
end

function ENT:Initialize()
	MRP_Rappel.Ropes[self] = true
	if SERVER then self:ServerInit() else self:ClientInit() end
end

function ENT:OnRemove()
	if MRP_Rappel then MRP_Rappel.Ropes[self] = nil end
	if CLIENT and self.ClientRemove then self:ClientRemove() end
end

