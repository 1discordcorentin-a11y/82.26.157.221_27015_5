-- oink.industries
-- lua source: addons/mrp_gunshop/lua/entities/mrp_gunshop_ammo/cl_init.lua
include("shared.lua")









function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "ammo",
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

	plate.icon = "ammo"
	plate.title = "Caisse de munitions"
	plate.tone = stock > 0 and "default" or "warning"

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	local line, ammoType = MRP_GunShop.AmmoFor(wep)
	local reste = ("%d recharge%s"):format(stock, stock > 1 and "s" or "")

	if not line then
		plate.subtitle = (dealer ~= "" and ("De " .. dealer .. " - ") or "") .. reste
			.. " - Sortez une arme de l'armurerie"

		return
	end

	local rounds, price = MRP_GunShop.AmmoServe(line, ply:GetAmmoCount(ammoType))

	if rounds <= 0 then
		plate.subtitle = line.name .. " : réserve pleine - " .. reste
	else
		plate.subtitle = ("%s : %d cartouches, %s - %s"):format(line.name, rounds, MRP.Money(price), reste)
	end
end

function ENT:Draw()
	self:DrawModel()
end

