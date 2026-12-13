-- oink.industries
-- lua source: addons/mrp_eboueur/lua/entities/mrp_eboueur_conteneur/cl_init.lua
include("shared.lua")

local E = MRP_Eboueur

function ENT:Initialize()
	if E and E.AttachPlate then E.AttachPlate(self, "conteneur") end
end

function ENT:Draw()
	 
	 
	if E and E.Cachette and E.Cachette.DrawContainer then
		if E.Cachette.DrawContainer(self) == false then return end
	else
		self:DrawModel()
	end
	if E and E.DrawShine and self:GetNW2Bool(E.NW.brille, false) then E.DrawShine(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

