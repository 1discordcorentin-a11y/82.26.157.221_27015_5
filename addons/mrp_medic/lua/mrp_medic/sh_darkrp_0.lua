-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_darkrp.lua












local M = MRP_Medic

M.DarkRPReady = M.DarkRPReady or false

function M.SyncF4()
	if not M.DarkRPReady or not DarkRP or not DarkRPEntities then return end

	if CustomShipments and DarkRP.removeShipment then
		for i, item in pairs(CustomShipments) do
			if istable(item) and item.mrpMedicBandage then DarkRP.removeShipment(i) end
		end
	end

	 
	for i, item in pairs(DarkRPEntities) do
		if istable(item) and item.mrpMedicBandages then DarkRP.removeEntity(i) end
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_Medic.F4", function()
	M.DarkRPReady = true
	timer.Simple(0, M.SyncF4)
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	M.DarkRPReady = true
	timer.Simple(0, M.SyncF4)
end


