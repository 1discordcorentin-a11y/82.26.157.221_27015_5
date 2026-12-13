-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_crackbox/shared.lua












ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cracker de digicode"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Solved")       
	self:NetworkVar("Int", 1, "Total")        
	self:NetworkVar("String", 0, "Code")      
	self:NetworkVar("Float", 0, "Start")      
	self:NetworkVar("Float", 1, "Speed")      
	self:NetworkVar("Float", 2, "MissAt")     
	self:NetworkVar("Float", 3, "DoneAt")     
end

 
function ENT:Reel(t)
	return ((math.max(t, self:GetStart()) - self:GetStart()) * self:GetSpeed() * 10) % 10
end









ENT.MountOffset = Vector(4.3, 0, 4.6)
ENT.MountAngle = Angle(90, 0, 0)

 
 
ENT.ScreenCorner = Vector(-3.1, -3.2, 0.21)
ENT.ScreenW, ENT.ScreenH = 6.4, 2.8

