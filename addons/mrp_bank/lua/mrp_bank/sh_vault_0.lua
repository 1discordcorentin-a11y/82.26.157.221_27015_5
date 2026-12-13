-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_vault.lua








hook.Add("SetupMove", "MRP_Bank.VaultHeavy", function(ply, mv)
	if not ply:GetNW2Bool("MRPBankHeavy", false) then return end

	local k = MRP_Bank.BagSlow and MRP_Bank.BagSlow() or 0.65

	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * k)
	mv:SetMaxSpeed(mv:GetMaxSpeed() * k)
end)

