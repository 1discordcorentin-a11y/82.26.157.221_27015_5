-- oink.industries
-- lua source: addons/mrp_gold/lua/entities/mrp_gold_pile/cl_init.lua
include("shared.lua")









function ENT:Initialize()
	self:SetRenderBounds(Vector(-16, -16, 0), Vector(16, 16, 24))

	MRP.World.Attach(self, {
		icon   = "gold",
		tone   = "warning",
		offset = 18,
		update = function(plate, ent)
			plate.title    = MRP_Gold.Format(ent:GetMontantUG())
			plate.subtitle = "{touche:+use} pour ramasser"
		end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	self:DrawModel()
end

