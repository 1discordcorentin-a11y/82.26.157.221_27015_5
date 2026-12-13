-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_matraque.lua











local P = MRP_Police

P.NW_ETOURDI = "MRPPol.Etourdi"

 
function P.Etourdi(ply)
	if not IsValid(ply) then return 0 end

	return math.max(0, ply:GetNW2Float(P.NW_ETOURDI, 0) - CurTime())
end

hook.Add("SetupMove", "MRP_Police.Etourdi", function(ply, mv)
	if P.Etourdi(ply) <= 0 then return end

	local f = P.EtourdiRalenti()

	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * f)
	mv:SetMaxSpeed(mv:GetMaxSpeed() * f)
end)

