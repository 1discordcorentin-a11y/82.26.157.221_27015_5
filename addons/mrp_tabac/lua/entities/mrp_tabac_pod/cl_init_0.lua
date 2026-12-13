-- oink.industries
-- lua source: addons/mrp_tabac/lua/entities/mrp_tabac_pod/cl_init.lua
include("shared.lua")

local T = MRP_Tabac

function ENT:Draw()
	T.Vape.DrawModel(self, true, T.Num("vape_capacite"), true)
end

