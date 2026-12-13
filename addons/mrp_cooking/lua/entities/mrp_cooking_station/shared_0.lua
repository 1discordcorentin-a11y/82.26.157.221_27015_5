-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_station/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Poste de cuisine"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH















function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Pan1")
	self:NetworkVar("Entity", 2, "Pan2")

	self:NetworkVar("String", 0, "Info")

	self:NetworkVar("Int", 0, "Heat1")
	self:NetworkVar("Int", 1, "Heat2")
	self:NetworkVar("Int", 2, "Units")             

	self:NetworkVar("Int", 3, "Tool1")
	self:NetworkVar("Int", 4, "Tool2")

	self:NetworkVar("Float", 0, "DoorOpen")        
	self:NetworkVar("Float", 1, "Door1")
	self:NetworkVar("Float", 2, "Door2")
	self:NetworkVar("Float", 3, "Water1")
	self:NetworkVar("Float", 4, "Water2")
end

function ENT:GetKindDef()
	return MRP_Cooking.Stations[self.Kind]
end

