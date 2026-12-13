-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/entities/mrp_deratiseur_nuisible/shared.lua
ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Nuisible"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Species")
	self:NetworkVar("Int", 0, "Mission")
	self:NetworkVar("Float", 0, "Dose")    
end

