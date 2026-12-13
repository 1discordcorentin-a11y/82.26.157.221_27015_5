-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_digicode/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "key",
		offset = 6,
		maxDist = 220,
		update = function(plate)
			plate.title = "Hangar d'organisation"
			plate.subtitle = "Entrez dans le cercle"
		end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:Think()
	if not self.GetZoneCenter then return end  
	 
	 
	local center = self:GetZoneCenter()
	if center ~= self.BoundsCenter then
		self.BoundsCenter = center
		local r = 50
		local a, b = self:GetPos(), center
		self:SetRenderBoundsWS(
			Vector(math.min(a.x, b.x) - r, math.min(a.y, b.y) - r, math.min(a.z, b.z) - 4),
			Vector(math.max(a.x, b.x) + r, math.max(a.y, b.y) + r, math.max(a.z, b.z) + 16))
	end
end

 
function ENT:DrawTranslucent()
	if not self.GetZoneCenter or LocalPlayer():GetNW2Int("AptInstID", 0) ~= 0 or not (AptInst and AptInst.Zone) then return end
	AptInst.Zone.Draw(self:GetZoneCenter(), self:ZoneRadius())
end

