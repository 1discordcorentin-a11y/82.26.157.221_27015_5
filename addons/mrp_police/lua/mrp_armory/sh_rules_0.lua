-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/sh_rules.lua











local A = MRP_Armory

 
 
 

local EMPTY = { stock = {}, cool = {}, alertUntil = 0, alertNext = 0, alertBy = "", alerts = {} }

function A.State()
	if SERVER then return A.Live or EMPTY end

	local data = MRP.Sync.Get(A.SyncState)

	return istable(data) and data or EMPTY
end

 
function A.StockOf(id)
	return tonumber(A.State().stock[id]) or 0
end

 
function A.CooldownOf(id)
	local untilT = tonumber((A.State().cool or {})[id]) or 0

	return math.max(0, untilT - CurTime())
end

function A.AlertActive()
	return (tonumber(A.State().alertUntil) or 0) > CurTime()
end

 
 
 












A.Alias = {
	motard         = { as = "police", sansArmeLongue = true },
	commandantswat = { as = "swat", grade = 99, rankTable = 6 },
}

local function rawCommand(ply)
	local team = RPExtraTeams and RPExtraTeams[ply:Team()]

	return team and team.command and string.lower(team.command) or nil
end

local function command(ply)
	local cmd = rawCommand(ply)
	local alias = cmd and A.Alias[cmd]

	return alias and alias.as or cmd
end

 
function A.AliasOf(ply)
	local cmd = rawCommand(ply)

	return cmd and A.Alias[cmd] or nil
end

 
function A.IsLongGun(item)
	return not item.gear and not item.issue and (item.weight or 1) >= 2
end

A.JobCommand = command

 
function A.IsPolice(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local jobs = A.PoliceJobs()

	if next(jobs) == nil then return ply.isCP ~= nil and ply:isCP() == true end

	local cmd = command(ply)

	return cmd ~= nil and jobs[cmd] == true
end

 
 
 
 
 
 
 
 
 
 
 

A.PROFILE_CONVOY = "convoy"
A.PROFILE_GARDE = "garde"






A.Profiles = {
	[A.PROFILE_CONVOY] = {
		jobs = function() return A.ConvoyJobs() end,
		service = false,
		fenetre = "Armurerie des convoyeurs",
		refus = "Accès réservé aux convoyeurs de fonds.",
		braquage = "L'armurier des convoyeurs ne se braque pas.",
		choix = "Convoyeurs de fonds : leurs armes seulement, non braquable",
	},
	[A.PROFILE_GARDE] = {
		jobs = function() return A.GuardJobs() end,
		service = true,
		fenetre = "Armurerie de la garde",
		refus = "Accès réservé à la garde du maire.",
		braquage = "L'armurier de la mairie ne se braque pas.",
		choix = "Garde du maire : prise de service et armes de la garde, non braquable",
	},
}
A.ProfileOrder = { A.PROFILE_CONVOY, A.PROFILE_GARDE }

 
function A.DedicatedJob(cmd)
	if not cmd then return nil end

	for _, key in ipairs(A.ProfileOrder) do
		if A.Profiles[key].jobs()[cmd] == true then return key end
	end

	return nil
end

 
function A.ProfileOfPlayer(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	return A.DedicatedJob(rawCommand(ply))
end

 
function A.IsConvoy(ply)
	return A.ProfileOfPlayer(ply) == A.PROFILE_CONVOY
end

 
function A.IsDedicated(ply)
	return A.ProfileOfPlayer(ply) ~= nil
end

 
function A.IsServed(ply)
	return A.IsPolice(ply) or A.IsDedicated(ply)
end

 
function A.ProfileOf(ent)
	local p = IsValid(ent) and ent:GetNW2String("MRPArmoryProfile", "") or ""

	return A.Profiles[p] and p or ""
end

 
function A.InProfile(item, profile)
	local mine, forOthers = false, #item.jobs == 0

	for _, cmd in ipairs(item.jobs) do
		local d = A.DedicatedJob(cmd)

		if d == nil then forOthers = true elseif d == profile then mine = true end
	end

	if A.Profiles[profile] then return mine end

	return forOthers
end

 
function A.CanUseArmory(ply, ent)
	local p = A.ProfileOf(ent)

	if p ~= "" then return A.ProfileOfPlayer(ply) == p end

	return A.IsPolice(ply)
end

 
function A.DenyText(ent)
	local d = A.Profiles[A.ProfileOf(ent)]

	return d and d.refus or "Accès réservé à la police."
end

 
 
 
 
 
function A.OnDuty(ply)
	return MRP.EnService(ply, true)
end

 
function A.NeedsService(ply)
	 
	local p = A.ProfileOfPlayer(ply)
	if p and not A.Profiles[p].service then return false end

	return A.ServiceRequired() and not A.OnDuty(ply)
end

 
 
 
function A.PoliceCount()
	if MRP.Jobs and MRP.Jobs.PoliciersEnService then return MRP.Jobs.PoliciersEnService() end

	local n = 0

	for _, ply in player.Iterator() do
		if A.IsPolice(ply) then n = n + 1 end
	end

	return n
end

 
function A.IsRobber(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if A.IsPolice(ply) then return false end

	 
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end

	return not (ply.isCP and ply:isCP())
end

 
function A.CanDeclareAlert(ply)
	if not IsValid(ply) then return false end

	local cmd = command(ply)

	if cmd and A.AlertJobs()[cmd] and A.IsPolice(ply) then return true end

	return MRP.HasAccess(ply, A.AlertPrivilege)
end

 
 
function A.GridOf(ply)
	local alias = A.AliasOf(ply)
	if alias and alias.rankTable then return alias.rankTable end

	return ply.GetJobRankTableID and ply:GetJobRankTableID() or nil
end

 
 
 
 
 
function A.Reached(ply, need)
	need = tonumber(need) or 0
	if need <= 0 then return true end

	 
	local alias = A.AliasOf(ply)
	if alias and alias.grade then return true end

	local J = MRP_JobRanks
	if not (J and J.Atteint) then return true end

	return J.Atteint(ply, need, A.GridOf(ply))
end

 
function A.RankOf(ply)
	local alias = A.AliasOf(ply)
	if alias and alias.grade then return alias.grade end

	if not ply.GetJobRank then return nil end

	local ok, rank = pcall(ply.GetJobRank, ply)

	return ok and tonumber(rank) or nil
end

 
 
 
 
 
 
 
 

A.ArmorMax = 255

 
function A.ArmorDefault(tableId, rank)
	local t = JobRanks and JobRanks[tableId]
	local stats = t and t.BonusStats and t.BonusStats[rank]

	return math.Clamp(math.floor(tonumber(stats and stats.Armor) or 0), 0, A.ArmorMax)
end

 
function A.ArmorAt(tableId, rank)
	return A.ArmorDefault(tableId, rank)
end

 
 
function A.GereArmure(ply)
	local index = IsValid(ply) and ply:Team()
	local job = index and RPExtraTeams and RPExtraTeams[index]
	if not job then return false end

	return (GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[index] == true)
		or (isstring(job.command) and A.DedicatedJob(string.lower(job.command)) ~= nil)
end

 
 
 
function A.ArmorTables()
	local byId, order = {}, {}
	local cfg = JobRanksConfig and JobRanksConfig.JobsRankTables or {}

	for index, job in pairs(RPExtraTeams or {}) do
		local cp = (GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[index] == true)
			or (isstring(job.command) and A.DedicatedJob(string.lower(job.command)) ~= nil)
		local id = cfg[index]
		local t = id and JobRanks and JobRanks[id]

		if cp and t then
			if not byId[id] then
				byId[id] = { id = id, names = {}, ranks = t.NameRanks or {}, sort = job.sortOrder or 100 }
				order[#order + 1] = byId[id]
			end

			table.insert(byId[id].names, job.name)
		end
	end

	for _, e in ipairs(order) do
		table.sort(e.names)
		e.label = table.concat(e.names, ", ")
	end

	table.sort(order, function(x, y) return x.id < y.id end)

	return order
end

 
function A.ArmorFor(ply)
	if not (IsValid(ply) and ply.GetJobRankTableID) then return nil end

	local ok, id = pcall(ply.GetJobRankTableID, ply)
	if not ok or not id or not (JobRanks and JobRanks[id]) then return nil end

	 
	local okr, rank = pcall(ply.GetJobRank, ply)

	return A.ArmorAt(id, okr and tonumber(rank) or 1)
end

 
function A.RankFor(ply, item)
	local cmd = command(ply)
	local own = cmd and item.ranks and item.ranks[cmd]

	return tonumber(own) or item.rank or 0
end

 
function A.RankName(ply, rank)
	local J = MRP_JobRanks
	if J and J.NomRef then return J.NomRef(ply, rank, A.GridOf(ply)) end

	return "grade " .. tostring(rank)
end

 
 
 

 
 
local slotCache = {}

local function slotOf(class, att)
	local map = slotCache[class]

	if not map then
		map = {}

		for _, slot in ipairs(MRP.Weapon and MRP.Weapon.Slots and MRP.Weapon.Slots(class) or {}) do
			for _, id in ipairs(slot.atts) do map[id] = slot.key end
		end

		 
		if next(map) ~= nil then slotCache[class] = map end
	end

	return map[att] or att
end

 
A.SlotOf = slotOf

 
local function posIn(grid, r)
	local J = MRP_JobRanks

	return (J and J.PosRef and J.PosRef(grid, r)) or tonumber(r) or 0
end

 
 
local function bestPerSlot(class, steps)
	local bySlot, order = {}, {}

	for _, st in ipairs(steps) do
		local key = slotOf(class, st.a)

		if not bySlot[key] then order[#order + 1] = key end
		bySlot[key] = st
	end

	local out = {}

	for _, key in ipairs(order) do out[#out + 1] = bySlot[key] end

	return out
end

 
local function stepsOf(item, cmd, grid)
	local steps = cmd and item.kits and item.kits[cmd]
	if not steps then return {} end

	local out = {}
	for i, st in ipairs(steps) do out[i] = st end

	local pos = {}
	for _, st in ipairs(out) do pos[st] = posIn(grid, st.r) end

	table.sort(out, function(x, y)
		if pos[x] ~= pos[y] then return pos[x] < pos[y] end
		return x.a < y.a
	end)

	return out
end

 
 
function A.StepsFor(ply, item)
	return stepsOf(item, command(ply), A.GridOf(ply))
end

 
function A.UnlockedFor(ply, item)
	local out = {}

	for _, st in ipairs(A.StepsFor(ply, item)) do
		if A.Reached(ply, st.r) then out[#out + 1] = st end
	end

	return out
end

 
function A.KitFor(ply, item)
	return bestPerSlot(item.class, A.UnlockedFor(ply, item))
end

 
 
 
 
 
 
function A.ChosenKit(ply, item, pref)
	local unlocked = A.UnlockedFor(ply, item)
	local best = bestPerSlot(item.class, unlocked)
	local out = {}

	if not istable(pref) then
		for _, st in ipairs(best) do out[#out + 1] = st.a end
		return out
	end

	local seen, on = {}, {}
	for _, a in ipairs(pref.seen or {}) do seen[a] = true end
	for _, a in ipairs(pref.on or {}) do on[a] = true end

	local fresh, done = {}, {}

	for _, st in ipairs(unlocked) do
		if not seen[st.a] then fresh[slotOf(item.class, st.a)] = true end
	end

	for _, st in ipairs(best) do
		local key = slotOf(item.class, st.a)

		if fresh[key] then
			out[#out + 1] = st.a
			done[key] = true
		end
	end

	for _, st in ipairs(unlocked) do
		local key = slotOf(item.class, st.a)

		if not done[key] and on[st.a] then
			out[#out + 1] = st.a
			done[key] = true
		end
	end

	return out
end

 
 
 
function A.NextKit(ply, item)
	for _, st in ipairs(A.StepsFor(ply, item)) do
		if not A.Reached(ply, st.r) then
			local names = {}

			for _, other in ipairs(A.StepsFor(ply, item)) do
				if posIn(A.GridOf(ply), other.r) == posIn(A.GridOf(ply), st.r) then names[#names + 1] = other.n end
			end

			return st.r, names
		end
	end
end

 
function A.WeaponLoanCount(ply)
	local n = 0

	for id in pairs(A.LoansOf(ply)) do
		local item = A.Item(id)

		if not (item and (item.gear or item.issue)) then n = n + 1 end
	end

	return n
end

 
 
 

 
function A.IsLoan(wep)
	return IsValid(wep) and wep:GetNW2String("MRPArmoryLoan", "") ~= ""
end

 
 
hook.Add("MRP.WeaponLocked", "mrp_armory", function(_ply, wep)
	if A.IsLoan(wep) then return true end
end)

 
function A.LoansOf(ply)
	local out = {}

	if not IsValid(ply) then return out end

	for _, wep in ipairs(ply:GetWeapons()) do
		local id = wep:GetNW2String("MRPArmoryLoan", "")

		if id ~= "" then out[id] = wep end
	end

	return out
end

 
 
 
function A.Allowed(ply, item)
	local dedicated = A.IsDedicated(ply)

	if not A.IsPolice(ply) and not dedicated then return false, "Réservé à la police." end

	 
	 
	if dedicated and #item.jobs == 0 then return false, "Réservé à la police." end

	if #item.jobs > 0 then
		local cmd = command(ply)

		if not cmd or not table.HasValue(item.jobs, cmd) then
			return false, "Pas pour votre métier."
		end
	end

	local alias = A.AliasOf(ply)

	if alias and alias.sansArmeLongue and A.IsLongGun(item) then
		return false, "Pas d'arme longue à moto."
	end

	local need = A.RankFor(ply, item)

	if need > 0 and not A.Reached(ply, need) then
		return false, ("À partir de %s."):format(A.RankName(ply, need))
	end

	 
	local manque = MRP_Agent and MRP_Agent.FormationManquante and MRP_Agent.FormationManquante(ply, item)

	if manque then
		return false, ("Formation requise : %s."):format(manque)
	end

	if item.heavy and not A.AlertActive() then
		local cmd = command(ply)

		if not (cmd and A.HeavyJobs()[cmd]) then
			return false, "Arme lourde : code rouge requis."
		end
	end

	return true
end

 
 
 
function A.CanLoan(ply, item, issuing)
	if not A.Enabled() then return false, "L'armurerie est fermée." end
	if item.issue and not issuing then return false, "Remise à la prise de service." end

	 
	 
	local restoring = SERVER and ply.MRP_AdminRestoring == true

	if not restoring then
		local ok, why = A.Allowed(ply, item)
		if not ok then return false, why end
	end

	if A.NeedsService(ply) then return false, "Prenez d'abord votre service." end

	local loans = A.LoansOf(ply)

	if loans[item.id] then return false, "Vous l'avez déjà." end
	if ply:HasWeapon(item.class) then return false, "Vous portez déjà cette arme." end
	if not item.gear and not item.issue and A.WeaponLoanCount(ply) >= A.MaxLoans() then
		return false, ("Déjà %d armes prêtées : rendez-en une."):format(A.MaxLoans())
	end

	local wait = restoring and 0 or A.CooldownOf(item.id)

	if wait > 0 then return false, ("De retour dans %s."):format(MRP.FormatDuration(math.ceil(wait))) end

	if A.StockOf(item.id) <= 0 then
		return false, item.stock == 1 and "Déjà sorti par un collègue." or "Plus en stock."
	end

	return true
end

 
 
 

 
 
 
 
function A.CanRob(ply, ent)
	if not A.RobEnabled() then return false, "L'armurier ne se braque pas." end
	local dedie = A.Profiles[A.ProfileOf(ent)]
	if dedie then return false, dedie.braquage end
	if not A.IsRobber(ply) then return false, "Votre métier ne braque pas l'armurerie." end
	if ent:GetState() ~= ent.STATE_CLOSED then return false, "L'armurier est déjà sous la menace." end

	local wait = ent:GetCooldownUntil() - CurTime()

	if wait > 0 then
		return false, ("La réserve vient d'être vidée : encore %s."):format(MRP.FormatDuration(math.ceil(wait)))
	end

	local need = A.MinPolice()

	if A.PoliceCount() < need then
		return false, ("Il faut %d policiers en ville."):format(need)
	end

	return true
end

 
 
 
 
 
 
 

hook.Add("MRP.Serves", "MRP_Armory", function(ply, ent)
	if ent:GetClass() == "mrp_armory" then return A.CanUseArmory(ply, ent) end
end)

 
 
 
 
 
 
 
 
 

A.TASER = "dsr_taser"

 
function A.IsServiceWeapon(ply, wep)
	if not IsValid(wep) then return false end
	if A.IsLoan(wep) then return true end

	local class = string.lower(wep:GetClass())

	if class == A.TASER then return true end

	local job = ply.getJobTable and ply:getJobTable()

	for _, c in ipairs(job and job.weapons or {}) do
		if isstring(c) and string.lower(c) == class then return true end
	end

	return false
end

 
 
 
 
 
 
function A.AmmoState(ply, wep)
	if not IsValid(wep) then return nil end

	local class = string.lower(wep:GetClass())

	if class == A.TASER then
		local P = MRP_Police
		local max = P and P.TaserMax and P.TaserMax() or 3
		local ammoType = wep:GetPrimaryAmmoType()
		local reserve = (ammoType and ammoType >= 0) and ply:GetAmmoCount(ammoType) or 0

		return math.max(0, wep:Clip1()) + reserve, max, ammoType
	end

	local ammoType = wep:GetPrimaryAmmoType()

	if not ammoType or ammoType < 0 then return nil end

	local item = A.Item(wep:GetNW2String("MRPArmoryLoan", "")) or A.ItemByClass(wep:GetClass())
	local max

	if item and (item.ammo or 0) > 0 then
		max = item.ammo
	else
		local clip = wep:GetMaxClip1()

		max = (clip and clip > 0 and clip or 1) * A.AmmoRefillMags()
	end

	return ply:GetAmmoCount(ammoType), math.min(max, A.Limits.ammo), ammoType
end

 
 
function A.RefillableWeapons(ply)
	local out = {}

	if not IsValid(ply) then return out end

	local all = A.AmmoRefillAll()

	for _, wep in ipairs(ply:GetWeapons()) do
		if all or A.IsServiceWeapon(ply, wep) then
			local have, max = A.AmmoState(ply, wep)

			if have and max and max > 0 then
				out[#out + 1] = { wep = wep, class = wep:GetClass(), name = A.WeaponName(wep:GetClass()), have = have, max = max }
			end
		end
	end

	table.sort(out, function(a, b) return string.lower(tostring(a.name)) < string.lower(tostring(b.name)) end)

	return out
end

