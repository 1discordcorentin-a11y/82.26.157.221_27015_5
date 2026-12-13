-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_door/shared.lua











ENT.Type = "anim"
ENT.Base = "mrp_heist_station"
ENT.PrintName = "Braquage : porte"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

 
 
 
function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("Int", 0, "Status")
	self:NetworkVar("Int", 1, "Cash")
	self:NetworkVar("Int", 2, "Gold")
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("Float", 1, "Until")

	self:NetworkVar("Bool", 0, "Open")
	self:NetworkVar("Float", 2, "MoveStart")
	self:NetworkVar("Float", 3, "MoveEnd")
end

