-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_drill/cl_init.lua
include("shared.lua")

local H = MRP_Heist

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "tool",
		offset = 8,
		update = function(plate, ent)
			plate.title = "Perceuse thermique"
			plate.progress = nil
			plate.progressLabel = nil

			if ent:GetProgress() >= 1 then
				plate.subtitle, plate.tone = "Porte percée", "success"
				return
			end

			if not ent:GetMounted() then
				 
				local pos, _, ready = H.DrillGhost and H.DrillGhost()

				if pos and not ready then
					plate.subtitle = "Se pose une fois la sécurité de la banque tombée"
					plate.tone = "danger"
				elseif pos then
					plate.subtitle = "Lâchez-la sur sa silhouette : elle se met en place"
					plate.tone = "warning"
				else
					plate.subtitle = "{touche:+use} pour la porter jusqu'au coffre"
					plate.tone = "default"
				end

				return
			end

			plate.progress = ent:GetProgress()
			plate.progressLabel = ("%d %%"):format(math.floor(ent:GetProgress() * 100))

			local lp = LocalPlayer()
			local cop = lp.isCP ~= nil and lp:isCP()

			if ent:GetProgress() >= 1 then
				plate.subtitle, plate.tone = "Porte percée", "success"
			elseif cop then
				plate.subtitle, plate.tone = "Tenir {touche:+use} pour saboter", "danger"
			elseif ent:GetJammed() then
				plate.subtitle, plate.tone = "Enrayée ! {touche:+use} pour relancer", "danger"
			else
				plate.subtitle, plate.tone = "Perçage en cours", "warning"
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








local FX_RANGE = 1600

function ENT:DrillFX()
	if not self:GetMounted() or not self:IsSpinning() or self:GetProgress() >= 1 then return end

	local now = CurTime()
	local tip = self:LocalToWorld(H.DrillTip)

	if EyePos():DistToSqr(tip) > FX_RANGE * FX_RANGE then return end

	 
	 
	local back = -self:GetRight()

	if now >= (self.mrpNextSpark or 0) then
		self.mrpNextSpark = now + math.Rand(0.04, 0.09)

		local ed = EffectData()
		ed:SetOrigin(tip)
		ed:SetNormal((back + VectorRand() * 0.45):GetNormalized())
		util.Effect("MetalSpark", ed)

		if math.random() < 0.18 then
			ed:SetMagnitude(1)
			ed:SetScale(1)
			ed:SetRadius(2)
			util.Effect("Sparks", ed)
		end
	end

	if now >= (self.mrpNextGrind or 0) then
		self.mrpNextGrind = now + math.Rand(0.6, 1.6)

		self:EmitSound("npc/manhack/grind" .. math.random(1, 5) .. ".wav", 68, math.random(90, 115), 0.45)
	end

	local light = DynamicLight(self:EntIndex())

	if light then
		light.pos = tip + back * 4
		light.r, light.g, light.b = 255, 150, 60
		light.brightness = 1.2 + math.random() * 1.3
		light.decay = 1000
		light.size = 90 + math.random() * 40
		light.dietime = now + 0.1
	end
end

