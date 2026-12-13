-- oink.industries
-- lua source: addons/mrp_combat/lua/entities/mrp_octogone_porte/cl_init.lua
include("shared.lua")









function ENT:Initialize()
	if not (MRP and MRP.World) then return end

	MRP.World.Attach(self, {
		title = "Porte de l'octogone",
		icon = "fist",
		offset = 4,
		update = function(plate, ent)
			local key = MRP.Keys.Bind("+use")

			if ent:GetLocked() then
				plate.subtitle = "Verrouillée"
				plate.icon = "lock"
				plate.tone = "warning"
			else
				plate.subtitle = (ent:GetOpen() and "%s pour fermer" or "%s pour ouvrir"):format(key)
				plate.icon = "fist"
				plate.tone = "default"
			end
		end,
	})
end

 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	if MRP and MRP.World then MRP.World.Detach(self) end
end

