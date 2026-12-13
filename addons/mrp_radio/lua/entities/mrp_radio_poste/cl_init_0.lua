-- oink.industries
-- lua source: addons/mrp_radio/lua/entities/mrp_radio_poste/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if not (MRP and MRP.World and MRP.World.Attach) then return end
	MRP.World.Attach(self, {
		icon = "music",
		update = function(plate, ent)
			local st = MRP_Radio and MRP_Radio.ByID(ent:Station())
			plate.title = "Radio"
			plate.subtitle = st and st.name or "Éteinte - {touche:+use} pour choisir"
		end,
	})
end

function ENT:OnRemove()
	if MRP and MRP.World and MRP.World.Detach then MRP.World.Detach(self) end
end

function ENT:Draw()
	self:DrawModel()
end

