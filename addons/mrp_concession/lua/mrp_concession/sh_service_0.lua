-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/sh_service.lua


























MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

C.ServiceType = "concession_service"

 
C.SvcMaxLines = 48

 
 
 
function C.SvcJobSet(text)
	local set = {}

	text = tostring(text or "")
	if MRP.ExpandJobs then text = MRP.ExpandJobs(text) end

	for name in string.gmatch(string.lower(text), "[^,;]+") do
		name = string.Trim(name)
		if name ~= "" then set[name] = true end
	end

	return set
end

 
 
function C.SvcHasJob(ply, set)
	if next(set) == nil then return true end
	if not IsValid(ply) then return false end

	local job = ply.getJobTable and ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""
	local name = string.lower(team.GetName(ply:Team()) or "")

	return (command ~= "" and set[command] == true) or (name ~= "" and set[name] == true)
end

 
 
 
 
 
 
 

 
function C.SvcModel(class)
	local model = isstring(class) and scripted_ents.GetMember(class, "ChassisModel")

	return isstring(model) and model ~= "" and model or nil
end

 
 
 
function C.SvcSirenGroups(class)
	local out = {}
	local list = isstring(class) and scripted_ents.GetMember(class, "SirenLights")

	for _, l in ipairs(istable(list) and list or {}) do
		local id = istable(l) and tonumber(l.bodygroup)
		if id then out[math.floor(id)] = true end
	end

	return out
end

 
 
 
function C.SvcGroupsOf(model, lights)
	local out = {}

	for _, g in ipairs(MRP.ModelBodygroups and MRP.ModelBodygroups(model) or {}) do
		if g.count >= 2 and not (lights and lights[g.index]) then out[#out + 1] = g end
	end

	return out
end

 
 
 

 
function C.SvcLadder(teamIndex)
	if not (JobRanksConfig and JobRanksConfig.JobsRankTables and JobRanks) then return nil end

	local id = JobRanksConfig.JobsRankTables[teamIndex]
	local ladder = id and JobRanks[id]

	return ladder and istable(ladder.NameRanks) and ladder.NameRanks or nil
end

 
 
function C.SvcLadderOf(set)
	for i, job in SortedPairs(RPExtraTeams or {}) do
		local command = string.lower(job.command or "")
		local name = string.lower(job.name or "")

		if set[command] or set[name] then
			local ladder = C.SvcLadder(i)
			if ladder and #ladder > 1 then return ladder end
		end
	end
end

 
 
 
 
 
 
function C.SvcRankOK(ply, grade)
	grade = math.floor(tonumber(grade) or 0)
	if grade <= 1 or not IsValid(ply) then return true end

	 
	 
	 
	local J = MRP_JobRanks
	if J and J.Atteint and J.EchelleDe(ply) then
		return J.Atteint(ply, grade), J.NomRef(ply, grade)
	end

	local ladder = C.SvcLadder(ply:Team())
	if not ladder or #ladder < grade then return true end

	local rank = ply.GetJobRank and ply:GetJobRank() or 1

	return rank >= grade, ladder[grade]
end

 
 
 

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(C.ServiceType, {
		label = "Concession de service",
		icon = "key",
		defaultTitle = "Concession de service",
		model = "models/player/group01/male_02.mdl",
		robbable = false,
		tab = "mrp_concession",

		 
		ownPose = true,

		canOpen = SERVER and function(ply, npc, entry)
			if not C.SvcHasJob(ply, C.SvcJobSet(C.SvcJobsOf(entry))) then
				 
				if MRP.HasAccess and MRP.HasAccess(ply, C.PRIV_MANAGE) then return end

				return false, "Ce garage est réservé à son service."
			end
		end or nil,

		onOpen = SERVER and function(ply, npc, entry)
			if C.SvcOpenFor then C.SvcOpenFor(ply, entry) end
		end or nil,

		 
		 
		serves = SERVER and function(ply, npc, entry)
			local set = C.SvcJobSet(C.SvcJobsOf(entry))

			if next(set) == nil then return nil end    

			return C.SvcHasJob(ply, set)
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_concession.Service", register)

