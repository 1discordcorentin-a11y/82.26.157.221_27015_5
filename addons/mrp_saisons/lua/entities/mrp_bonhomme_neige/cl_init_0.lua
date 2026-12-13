-- oink.industries
-- lua source: addons/mrp_saisons/lua/entities/mrp_bonhomme_neige/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if not MRP.World then return end

	MRP.World.Attach(self, {
		icon = "star",
		offset = 10,
		maxDist = 180,
		select = true,
		update = function(plate, ent)
			local shown, frac, n = ent:Avancement()
			local S = MRP_Saisons

			plate.title = ent:GetEcrase() and "Tas de neige" or "Bonhomme de neige"

			if ent:GetEcrase() then
				plate.subtitle, plate.tone, plate.progress = ent:GetFonte() > 0 and "Il fond…" or "Écrasé", "default", nil
			elseif ent:GetFonte() > 0 then
				plate.subtitle, plate.tone, plate.progress = "Il fond…", "default", nil
			elseif ent:GetFini() then
				plate.subtitle, plate.tone, plate.progress = "Terminé", "success", nil
			else
				local next = S and S.SnowmanParts and S.SnowmanParts[shown + 1]
				plate.subtitle = next and ("Prochain : " .. next.label) or ""
				plate.tone = "default"
				plate.progress = frac
				plate.progressLabel = ("%d / %d"):format(shown, n)
			end
		end,
		actions = {
			{ label = "Ajouter de la neige", icon = "plus",
			  visible = function(ent) return not ent:GetFini() and not ent:GetEcrase() and ent:GetFonte() <= 0 end,
			  keepOpen = true,
			  onUse = function(ent)
				net.Start(MRP_Saisons.NetBuild)
				net.WriteEntity(ent)
				net.SendToServer()
			  end },
		},
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

function ENT:Draw(flags)
	self:AppliquerMorceaux()
	self:DrawModel(flags)
end

