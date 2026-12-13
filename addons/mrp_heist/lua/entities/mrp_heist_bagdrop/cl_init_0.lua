-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_bagdrop/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "bag",
		offset = 8,
		maxDist = 260,
		update = function(plate, ent)
			local weight = ent:GetNW2Int("MRPHeistWeight", 0)
			local summary = ent:GetNW2String("MRPHeistSummary", "")

			plate.title = "Sac de braquage"

			 
			local precious = ent:GetNW2Int("MRPHeistGold", 0) > 0 or ent:GetNW2Bool("MRPHeistPrecious", false)
			plate.tone = precious and "warning" or "default"

			if weight <= 0 then
				plate.subtitle = "Vide. Tenir {touche:+use} pour ramasser"
			else
				plate.subtitle = (summary ~= "" and summary or "Plein") .. ". Tenir {touche:+use}"
			end
		end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	self:DrawModel()
end

