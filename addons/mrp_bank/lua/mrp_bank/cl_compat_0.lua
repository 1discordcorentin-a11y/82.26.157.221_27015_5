-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_compat.lua








local function provide()
	if not MRP_HUD or not MRP_HUD.SetProvider then return end

	MRP_HUD.SetProvider("bank", function(ply)
		if ply ~= LocalPlayer() then return nil end

		return MRP_Bank.MyBalance
	end)
end

provide()

 
 
hook.Add("InitPostEntity", "MRP_Bank.HUD", provide)

