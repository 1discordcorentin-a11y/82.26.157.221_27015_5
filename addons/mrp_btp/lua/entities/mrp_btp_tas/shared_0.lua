-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_tas/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Tas de débris"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPBTPKind = "tas"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Total")       
	self:NetworkVar("Int", 3, "Remaining")   
	self:NetworkVar("Int", 4, "Delivered")   
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")  
	self:NetworkVar("String", 0, "Letter")
end

