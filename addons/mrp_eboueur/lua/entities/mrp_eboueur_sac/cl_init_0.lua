-- oink.industries
-- lua source: addons/mrp_eboueur/lua/entities/mrp_eboueur_sac/cl_init.lua
include("shared.lua")

local E = MRP_Eboueur

function ENT:Draw()
	self:DrawModel()
	if E and E.DrawShine and self:GetNW2Bool(E.NW.brille, false) then E.DrawShine(self) end
end

