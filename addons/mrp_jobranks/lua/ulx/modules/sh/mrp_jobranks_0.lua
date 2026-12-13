-- oink.industries
-- lua source: addons/mrp_jobranks/lua/ulx/modules/sh/mrp_jobranks.lua









local function cran(calling_ply, target, sens)
	local id = target:GetJobRankTableID()
	local t = id and JobRanks[id]
	if not t then
		ULib.tsayError(calling_ply, target:Nick() .. " n'a pas de grades dans son métier.", true)
		return
	end

	local rang = target:GetJobRank() + sens
	if rang < 1 or rang > t.MaxJobRank then
		ULib.tsayError(calling_ply, target:Nick() .. " est déjà au grade " .. (sens > 0 and "le plus haut." or "le plus bas."), true)
		return
	end

	target:JBR_SetRank(id, rang, sens > 0 and "Promu par l'administration" or "Rétrogradé par l'administration", calling_ply)
	ulx.fancyLogAdmin(calling_ply, sens > 0 and "#A a promu #T (grade)" or "#A a rétrogradé #T (grade)", target)
end

function ulx.jobPromote(calling_ply, target) cran(calling_ply, target, 1) end
function ulx.jobDemote(calling_ply, target) cran(calling_ply, target, -1) end

local promote = ulx.command("Grades", "ulx promoterank", ulx.jobPromote, "!promoterank")
promote:addParam({ type = ULib.cmds.PlayerArg })
promote:defaultAccess(ULib.ACCESS_ADMIN)
promote:help("Monte le joueur d'un grade dans son métier.")

local demote = ulx.command("Grades", "ulx demoterank", ulx.jobDemote, "!demoterank")
demote:addParam({ type = ULib.cmds.PlayerArg })
demote:defaultAccess(ULib.ACCESS_ADMIN)
demote:help("Descend le joueur d'un grade dans son métier.")

