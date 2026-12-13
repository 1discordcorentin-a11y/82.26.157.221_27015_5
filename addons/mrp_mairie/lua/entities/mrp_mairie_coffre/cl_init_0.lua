-- oink.industries
-- lua source: addons/mrp_mairie/lua/entities/mrp_mairie_coffre/cl_init.lua
include("shared.lua")






function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "lock",
		title = "Coffre de la ville",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:UpdatePlate(plate)
	if self:GetOuvert() then
		local n = self:GetStock()

		plate.tone = "danger"
		plate.subtitle = ("Ouvert - %d liasse%s"):format(n, n > 1 and "s" or "")
	elseif self:GetPretA() > CurTime() then
		plate.tone = nil
		plate.subtitle = "Fermé - vidé récemment"
	else
		plate.tone = nil
		plate.subtitle = "Fermé - code du maire"
	end

	 
	hook.Run("MRP_Mairie.CoffrePlate", self, plate)
end

