-- oink.industries
-- lua source: addons/mrp_vendor/lua/entities/mrp_vendor_npc/shared.lua
















ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Vendeur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

 
 
ENT.AutomaticFrameAdvance = true

 
 
ENT.STATE_OPEN   = 0    
ENT.STATE_ROBBED = 1    
ENT.STATE_CLOSED = 2    

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "VendorState")
	self:NetworkVar("Float", 0, "StateStart")
	self:NetworkVar("Float", 1, "StateEnd")
	self:NetworkVar("String", 0, "VendorTitle")
	self:NetworkVar("String", 1, "VendorType")

	








	self:NetworkVar("String", 2, "BlockReason")
	self:NetworkVar("Entity", 0, "Robber")

	 
	 
	 
	self:NetworkVar("Float", 2, "OpenFrom")
	self:NetworkVar("Float", 3, "OpenTo")
end

 
function ENT:HoursAccess()
	local from, to = self:GetOpenFrom(), self:GetOpenTo()

	if from < 0 or to < 0 then return nil end

	return { openFrom = from, openTo = to }
end

 
function ENT:StateFraction()
	local start, finish = self:GetStateStart(), self:GetStateEnd()

	if finish <= start then return 1 end

	return math.Clamp((CurTime() - start) / (finish - start), 0, 1)
end

 
function ENT:StateRemaining()
	return math.max(0, self:GetStateEnd() - CurTime())
end

 
function ENT:IsOpen()
	return self:GetVendorState() == self.STATE_OPEN and not self:IsBlocked()
end

 
function ENT:IsBlocked()
	local reason = self:GetBlockReason()

	return isstring(reason) and reason ~= ""
end

 
function ENT:VendorDef()
	return MRP.Vendor and MRP.Vendor.Get(self:GetVendorType()) or nil
end

