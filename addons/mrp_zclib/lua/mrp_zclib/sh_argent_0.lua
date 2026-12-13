-- oink.industries
-- lua source: addons/mrp_zclib/lua/mrp_zclib/sh_argent.lua














MRP_ZCLIB = MRP_ZCLIB or {}

 
function MRP_ZCLIB.Argent(n)
	n = tonumber(n) or 0
	if n ~= n then n = 0 end
	n = math.Round(n)

	if MRP and isfunction(MRP.Money) then return MRP.Money(n) end

	return tostring(n)
end

function MRP_ZCLIB.PoserArgent()
	if not zclib or not zclib.Money then return end

	if zclib.Money.Display ~= MRP_ZCLIB.Affichage then
		MRP_ZCLIB.AffichageOrigine = zclib.Money.Display
	end

	 
	 
	MRP_ZCLIB.Affichage = MRP_ZCLIB.Affichage or function(money)
		return MRP_ZCLIB.Argent(money)
	end

	zclib.Money.Display = MRP_ZCLIB.Affichage
end

