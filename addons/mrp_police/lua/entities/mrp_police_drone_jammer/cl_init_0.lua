-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_police_drone_jammer/cl_init.lua
include("shared.lua")










local HUM = "ambient/energy/electric_loop.wav"
local LED_MAT = Material("sprites/light_glow02_add")
local LED_LOCAL = Vector(4, 0, 4.2)
local LED_DIST = 900 * 900

function ENT:Initialize()
	self.Hum = CreateSound(self, HUM)
	if self.Hum then self.Hum:SetSoundLevel(62) end
end

function ENT:Think()
	local active = self:GetActive()

	if self.Hum then
		if active and not self.Hum:IsPlaying() then
			self.Hum:PlayEx(0.35, 92)
		elseif not active and self.Hum:IsPlaying() then
			self.Hum:FadeOut(0.3)
		end
	end

	 
	 
	if not self.Plated and self:Getowning_ent() == LocalPlayer() and MRP.World then
		self.Plated = true

		MRP.World.Attach(self, {
			icon = "mic",
			offset = 12,
			maxDist = 150,
			update = function(plate, ent)
				local charge = ent:GetCharge()
				local full = math.max(1, MRP_Drone.JammerSeconds())

				plate.title = "Brouilleur"
				plate.progress = math.Clamp(charge / full, 0, 1)
				plate.progressLabel = MRP.FormatDuration(math.ceil(charge))

				if charge <= 0 then
					plate.subtitle, plate.tone = "Pile vide", "danger"
				elseif ent:GetActive() then
					plate.subtitle, plate.tone = "Émet : E pour couper", "warning"
				else
					plate.subtitle, plate.tone = "À l'arrêt : E pour allumer", "default"
				end
			end,
		})
	end
end

function ENT:OnRemove()
	if self.Hum then self.Hum:Stop() end
	if self.Plated and MRP.World then MRP.World.Detach(self) end
end

function ENT:Draw(flags)
	self:DrawModel(flags)

	if not self:GetActive() then return end
	if EyePos():DistToSqr(self:GetPos()) > LED_DIST then return end
	if CurTime() % 0.5 > 0.2 then return end

	render.SetMaterial(LED_MAT)
	render.DrawSprite(self:LocalToWorld(LED_LOCAL), 4, 4, MRP.Color.Danger)
end

