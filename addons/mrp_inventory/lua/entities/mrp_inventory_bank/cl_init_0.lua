-- oink.industries
-- lua source: addons/mrp_inventory/lua/entities/mrp_inventory_bank/cl_init.lua
include("shared.lua")













function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "bank",
		tone = "info",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

function ENT:UpdatePlate(plate)
	local title = self:GetBankTitle()

	plate.title = title ~= "" and title or "Banque"

	local ply = LocalPlayer()

	if IsValid(ply) and ply:GetPos():DistToSqr(self:GetPos())
		<= MRP_Inventory.BankDistance() ^ 2 then
		 
		plate.subtitle = "Appuyez sur " .. (MRP.World.UseKey and MRP.World.UseKey() or "E")
		plate.tone = "info"
	else
		plate.subtitle = "Coffre personnel"
		plate.tone = "default"
	end
end

function ENT:Draw()
	self:DrawModel()
end

