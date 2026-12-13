-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_election.lua











local M = MRP_Mairie

M.MaxCandidats = 6

 
function M.EquipeMaire(t)
	local job = RPExtraTeams and RPExtraTeams[t]
	return job ~= nil and job.mayor == true
end

function M.SansVoteDarkRP()
	for _, job in pairs(RPExtraTeams or {}) do
		if job.mayor then job.vote = false end
	end
end

 
 
M.SansVoteDarkRP()
hook.Add("Initialize", "MRP_Mairie.VoteMaire", function() M.SansVoteDarkRP() end)

