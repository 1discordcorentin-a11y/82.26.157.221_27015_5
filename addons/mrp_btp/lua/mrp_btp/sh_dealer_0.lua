-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/sh_dealer.lua













local B = MRP_BTP

local function wrap()
	if not RCD or not RCD.GetAllVehicles or RCD.mrpBTPWrapped then return end

	local original = RCD.GetAllVehicles
	RCD.mrpBTPWrapped = true

	function RCD.GetAllVehicles(...)
		local list = original(...)
		if istable(list) then
			for class in pairs(B.Engins) do list[class] = nil end
		end
		return list
	end
end

wrap()
hook.Add("InitPostEntity", "MRP_BTP.Dealer", wrap)

