-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_delivery/cl_init.lua
include("shared.lua")

local C = MRP_Cooking

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "bag", title = "Livraison de produits", maxDist = 110,
		update = function(plate, ent)
			plate.subtitle = ent:GetUnits() .. " produits, à porter jusqu'au frigo : il y entre au contact"
		end,
	})
end

 
function ENT:Draw()
	local fridge = self:GetStoredIn()
	local t = CurTime() - self:GetStoredAt()

	if self:GetStoredAt() > 0 and IsValid(fridge) and t < 0.7 then
		local k = math.Clamp(t / 0.6, 0, 1)
		local target = fridge:LocalToWorld(Vector(0, 0, 40))
		local pos = LerpVector(k * k, self:GetPos(), target)
		C.DrawPart(self, "store", self:GetModel(), pos, self:GetAngles())
		return
	end

	self:DrawModel()
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	C.FreeParts(self)
end

