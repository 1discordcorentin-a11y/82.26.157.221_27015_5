-- oink.industries
-- lua source: addons/mrp_printer/lua/entities/mrp_printer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Imprimante"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
ENT.IsMoneyPrinter = true







function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "TypeID")
	self:NetworkVar("String", 1, "TypeName")

	 
	 
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Actor")         

	self:NetworkVar("Bool", 0, "On")

	self:NetworkVar("Int", 0, "Money")            
	self:NetworkVar("Int", 1, "Capacity")
	self:NetworkVar("Int", 2, "HP")
	self:NetworkVar("Int", 3, "MaxHP")
	self:NetworkVar("Int", 4, "Rate")             
	self:NetworkVar("Int", 5, "Printed")          
	self:NetworkVar("Int", 6, "ActionKind")       
	self:NetworkVar("Int", 7, "Upgrades")         

	self:NetworkVar("Float", 0, "Battery")        
	self:NetworkVar("Float", 1, "ActionStart")
	self:NetworkVar("Float", 2, "ActionEnd")
	self:NetworkVar("Float", 3, "CycleTime")          

	self:NetworkVar("Vector", 0, "Tint")          
end






function ENT:GetUpgrade(key)
	local def = MRP_Printer.UpgradeByKey[key]
	if not def then return 0 end

	return bit.band(bit.rshift(self:GetUpgrades(), (def.index - 1) * 3), 7)
end

function ENT:IsFull()
	return self:GetMoney() >= self:GetCapacity()
end

 
function ENT:Status()
	local kind = self:GetActionKind()

	if kind == MRP_Printer.ACT_STEAL then return "steal" end
	if kind == MRP_Printer.ACT_SEIZE then return "seize" end
	if not self:GetOn() then return "off" end
	if self:GetBattery() <= 0 then return "empty" end
	if self:IsFull() then return "full" end
	if self:GetHP() < self:GetMaxHP() * 0.35 then return "damaged" end

	return "running"
end









function ENT:EntityDamage()
	return true
end

