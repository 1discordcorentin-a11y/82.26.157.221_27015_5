-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_food/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ingrédient"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true















function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Holder")

	self:NetworkVar("String", 0, "FoodID")
	self:NetworkVar("String", 1, "Form")
	self:NetworkVar("String", 2, "Cuts")

	self:NetworkVar("Bool", 0, "Portion")
	self:NetworkVar("Bool", 1, "Cooked")

	self:NetworkVar("Int", 0, "Slot")

	self:NetworkVar("Float", 0, "Quality")
	self:NetworkVar("Float", 1, "CookA")
	self:NetworkVar("Float", 2, "CookB")
	self:NetworkVar("Float", 3, "SnapTime")
	self:NetworkVar("Float", 4, "FlipTime")

	self:NetworkVar("Vector", 0, "SnapFrom")
end

 
function ENT:ModelFor()
	return MRP_Cooking.FoodModel(self:GetFoodID(), self:GetForm(), self:GetPortion())
end

