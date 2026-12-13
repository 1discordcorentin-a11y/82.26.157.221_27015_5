-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_ultra.lua
















MRP_GROWOP = MRP_GROWOP or {}

MRP_GROWOP.RANG_ULTRA = "ultra"

 
function MRP_GROWOP.EstUltra(ply)
	if not IsValid(ply) then return false end

	return MRP ~= nil and isfunction(MRP.HasUltraAccess) and MRP.HasUltraAccess(ply) == true
end

 
function MRP_GROWOP.ReserveUltra(data)
	return istable(data) and istable(data.ranks) and data.ranks[MRP_GROWOP.RANG_ULTRA] == true
end

 
 
 
function MRP_GROWOP.DebitArrosage(potData)
	local d = istable(potData) and tonumber(potData.mrp_arrosage) or 0
	return math.max(0, d or 0)
end

function MRP_GROWOP.PoserUltra()
	if not zclib or not zclib.Player or not isfunction(zclib.Player.RankCheck) then return false end
	if zclib.Player.MRPRankCheckOrigine then return true end

	local origine = zclib.Player.RankCheck
	zclib.Player.MRPRankCheckOrigine = origine

	zclib.Player.RankCheck = function(ply, ranks)
		if istable(ranks) and ranks[MRP_GROWOP.RANG_ULTRA] and MRP_GROWOP.EstUltra(ply) then
			return true
		end
		return origine(ply, ranks)
	end

	return true
end

