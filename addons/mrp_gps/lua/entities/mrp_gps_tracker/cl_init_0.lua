-- oink.industries
-- lua source: addons/mrp_gps/lua/entities/mrp_gps_tracker/cl_init.lua
include("shared.lua")

local A = MRP_GPS.Anchors

 
 
 
local FLASH = 0.12
local LOW = 0.15
local GLOW = Material("sprites/light_glow02_add")

local function ledSkin(ent)
	if ent:GetFlat() then return nil end

	local born, dies = ent:GetBorn(), ent:GetDies()
	local low = dies > born and (dies - CurTime()) / (dies - born) < LOW
	local period = low and 1 or 2.5

	if (CurTime() + ent:EntIndex() * 0.37) % period >= FLASH then return nil end

	return low and "red" or "green"
end

function ENT:Draw(flags)
	local anchors = A[self:GetPolice() and "dart" or "tracker"]
	local led = ledSkin(self)

	self:SetSkin(led and anchors.skins[led] or anchors.skins.off)
	self:DrawModel(flags)

	if not led then return end

	 
	 
	 
	local at = self:LocalToWorld(anchors.attachments.light)
	local col = led == "red" and MRP.Color.Wanted or MRP.Color.Money

	render.SetMaterial(GLOW)
	render.DrawSprite(at, 3, 3, col)
end

 
function ENT:Think()
	local show = self:GetRevealed() or self:GetPolice()

	if show and not self.MRPPlate then
		self.MRPPlate = true

		MRP.World.Attach(self, {
			icon = "target",
			title = "Traceur GPS",
			maxDist = 140,
			update = function(plate, ent)
				plate.subtitle = ent:GetFlat() and "Éteint. Utiliser : arracher" or "Utiliser : arracher"
				plate.tone = ent:GetFlat() and "default" or "warning"
			end,
		})
	elseif not show and self.MRPPlate then
		self.MRPPlate = nil
		MRP.World.Detach(self)
	end
end

 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	if self.MRPPlate then MRP.World.Detach(self) end
end

