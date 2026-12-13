-- oink.industries
-- lua source: addons/mrp_npcstore/lua/entities/mrp_npcstore_caisse/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Caisse"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

ENT.SALE_IDLE = 0    
ENT.SALE_SCAN = 1    
ENT.SALE_PAY  = 2    
ENT.SALE_PAID = 3    

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "CaisseID")
	self:NetworkVar("Int", 1, "StoreID")
	self:NetworkVar("Int", 2, "Total")
	self:NetworkVar("Int", 3, "Scanned")
	self:NetworkVar("Int", 4, "Remaining")
	self:NetworkVar("Int", 5, "SaleState")
	self:NetworkVar("Int", 6, "ZoneW")
	self:NetworkVar("Int", 7, "ZoneD")
	self:NetworkVar("Float", 0, "SaleEnd")
	self:NetworkVar("String", 0, "LastItem")
	self:NetworkVar("Entity", 0, "Clerk")
	self:NetworkVar("Entity", 1, "Customer")
	self:NetworkVar("Entity", 2, "StoreNPC")
	self:NetworkVar("Bool", 0, "Armed")        
end

 
function ENT:DisplayState()
	local state = self:GetSaleState()

	if state == self.SALE_PAID and CurTime() > self:GetSaleEnd() then return self.SALE_IDLE end

	return state
end

