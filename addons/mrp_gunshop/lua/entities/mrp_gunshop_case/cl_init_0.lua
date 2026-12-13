-- oink.industries
-- lua source: addons/mrp_gunshop/lua/entities/mrp_gunshop_case/cl_init.lua
include("shared.lua")










function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "weapon",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

 
 
function ENT:UpdatePlate(plate)
	if (self.m_nextPlate or 0) > RealTime() then return end

	self.m_nextPlate = RealTime() + 0.25

	local stock = self:GetStock()
	local dealer = self:GetDealerName()

	plate.icon = "weapon"
	plate.title = "Caisse d'accessoires"
	plate.tone = stock > 0 and "default" or "warning"

	local ply = LocalPlayer()
	local offers, name = MRP_GunShop.CaseOffers(IsValid(ply) and ply:GetActiveWeapon())
	local reste = ("%d pièce%s"):format(stock, stock > 1 and "s" or "")

	if not offers then
		plate.subtitle = (dealer ~= "" and ("De " .. dealer .. " - ") or "") .. reste
			.. " - Sortez une arme de l'armurerie"

		return
	end

	local low, high = math.huge, 0

	for _, offer in ipairs(offers) do
		low = math.min(low, offer.price)
		high = math.max(high, offer.price)
	end

	local prix = low == high and MRP.Money(low) or (MRP.Money(low) .. " à " .. MRP.Money(high))

	plate.subtitle = ("%s : %d accessoire%s, %s - %s"):format(name, #offers,
		#offers > 1 and "s" or "", prix, reste)
end

function ENT:Draw()
	self:DrawModel()
end

