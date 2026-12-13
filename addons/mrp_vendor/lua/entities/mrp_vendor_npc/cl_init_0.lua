-- oink.industries
-- lua source: addons/mrp_vendor/lua/entities/mrp_vendor_npc/cl_init.lua
include("shared.lua")













function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "home",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

 
function ENT:UpdatePlate(plate)
	local def = self:VendorDef()
	local title = self:GetVendorTitle()

	plate.icon = def and def.icon or "home"
	plate.title = title ~= "" and title or (def and def.defaultTitle) or "Boutique"

	local state = self:GetVendorState()

	if state == self.STATE_ROBBED then
		plate.tone = "danger"
		plate.subtitle = "Braquage en cours"
		plate.progress = self:StateFraction()
		plate.progressLabel = MRP.Clock(self:StateRemaining())

		return
	end

	if state == self.STATE_CLOSED then
		plate.tone = "warning"
		plate.subtitle = "Rouvre dans " .. MRP.Clock(self:StateRemaining())
		plate.progress = nil
		plate.progressLabel = nil

		return
	end

	plate.progress = nil
	plate.progressLabel = nil

	 
	 
	 
	if self:IsBlocked() then
		plate.tone = "warning"
		plate.subtitle = self:GetBlockReason()

		return
	end

	 
	 
	 
	local hours = self:GetHoursLabel()

	if hours then
		plate.tone = "warning"
		plate.subtitle = "Ouvert " .. hours
	else
		plate.tone = "default"
		plate.subtitle = nil

		 
		if def and def.describe then def.describe(plate, self) end
	end
end

 
 
 
 
 
 
function ENT:GetHoursLabel()
	if not MRP.Vendor then return nil end

	 
	 
	 
	 
	local access = self:HoursAccess()

	if MRP.Vendor.IsShopOpenNow(access) then return nil end

	return MRP.Vendor.ShopHoursLabel(access)
end

function ENT:Draw()
	self:DrawModel()
end

