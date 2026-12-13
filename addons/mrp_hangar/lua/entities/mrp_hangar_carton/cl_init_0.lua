-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_carton/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "box", center = true, maxDist = 120,
		update = function(plate, ent)
			local me = LocalPlayer()
			local cop = IsValid(me) and me.isCP and me:isCP()
			plate.title = "Carton de cigarettes"
			plate.subtitle = ("%d paquet(s) · {touche:+use} : %s"):format(ent:GetCount(), cop and "saisir" or "ramasser")
			plate.tone = cop and "warning" or "default"
		end,
	})
end

function ENT:OnRemove() MRP.World.Detach(self) end

function ENT:Draw() self:DrawModel() end

