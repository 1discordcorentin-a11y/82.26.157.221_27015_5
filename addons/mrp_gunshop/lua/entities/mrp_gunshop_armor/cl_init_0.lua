-- oink.industries
-- lua source: addons/mrp_gunshop/lua/entities/mrp_gunshop_armor/cl_init.lua
include("shared.lua")





function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "shield",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

function ENT:UpdatePlate(plate)
	if (self.m_nextPlate or 0) > RealTime() then return end

	self.m_nextPlate = RealTime() + 0.25

	local name = self:GetArmorName()

	plate.icon = "shield"
	plate.title = name ~= "" and name or MRP_GunShop.ArmorName

	local ply = LocalPlayer()
	local gain = MRP_GunShop.ArmorGain(ply, { armor = self:GetPoints() })

	if gain <= 0 then
		plate.tone = "warning"
		plate.subtitle = "Votre armure est déjà pleine"
	else
		plate.tone = "default"
		plate.subtitle = MRP.Keys.Fill(("+%d d'armure - {touche:+use} pour l'enfiler"):format(gain))
	end
end

function ENT:Draw()
	self:DrawModel()
end

