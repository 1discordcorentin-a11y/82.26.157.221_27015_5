-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_jobranks/sh_moteur.lua



































































local J = MRP_JobRanks

J.SYNC = "mrp_jobranks.config"
J.UID_NEUF = 100001
J.RANGS_MAX = 40
J.ECHELLES_MAX = 60

J.Config = J.Config or { v = 1, uid = J.UID_NEUF, echelles = {}, metiers = {} }

 
JobRanks = JobRanks or {}
JobRanksConfig = JobRanksConfig or {}
JobRanksConfig.JobsRankTables = JobRanksConfig.JobsRankTables or {}
JobRanksConfig.JobPermissionList = JobRanksConfig.JobPermissionList or {}
JobRanksConfig.JobJoinRestrictments = JobRanksConfig.JobJoinRestrictments or {}
JobRanksConfig.JobNoPrefix = JobRanksConfig.JobNoPrefix or {}
JobRanksConfig.UpdateTimer = 30
JobRanksConfig.BonusSalaryPercent = false
JobRanksConfig.ShowJobType = 3
JobRanksConfig.HUD = true
JobRanksConfig.PromotionChatCommands = { "rpromote", "promouvoir" }
JobRanksConfig.DemotionChatCommands = { "rdemote", "retrograder" }
JobRanksConfig.AdminAccessCustomCheck = function(ply)
	return IsValid(ply) and (MRP.HasAccess(ply, "mrp_jobranks_admin") or ply:IsSuperAdmin())
end

if CLIENT then JBR_OwnData = JBR_OwnData or {} end

 
 
 

 
 
 
function J.Normaliser(cfg)
	if not istable(cfg) then return nil end

	local echelles = {}
	for _, e in pairs(cfg.echelles or {}) do
		if istable(e) and tonumber(e.id) then
			e.id = math.floor(tonumber(e.id))
			e.rangs = istable(e.rangs) and e.rangs or {}

			local retires = {}
			for k, v in pairs(e.retires or {}) do retires[tostring(k)] = tonumber(v) end
			e.retires = retires

			echelles[tostring(e.id)] = e
		end
	end

	local metiers = {}
	for k, v in pairs(cfg.metiers or {}) do
		if isstring(k) and tonumber(v) then metiers[string.lower(k)] = math.floor(tonumber(v)) end
	end

	cfg.echelles, cfg.metiers = echelles, metiers
	cfg.uid = tonumber(cfg.uid) or J.UID_NEUF

	return cfg
end

 
function J.Echelle(id)
	id = tonumber(id)
	return id and J.Config.echelles[tostring(id)] or nil
end

 
function J.Echelles()
	local out = {}
	for _, e in pairs(J.Config.echelles) do out[#out + 1] = e end
	table.sort(out, function(a, b) return a.id < b.id end)
	return out
end

 
function J.EchelleDuMetier(commande)
	return J.Echelle(J.Config.metiers[string.lower(tostring(commande or ""))])
end

 
function J.MetiersDe(id)
	local out = {}
	for cmd, eid in pairs(J.Config.metiers) do
		if tonumber(eid) == tonumber(id) then out[#out + 1] = cmd end
	end
	table.sort(out)
	return out
end

 
function J.Pos(id, uid)
	local e = J.Echelle(id)
	uid = tonumber(uid)
	if not e or not uid then return nil end

	for _ = 1, 64 do
		for pos, r in ipairs(e.rangs) do
			if r.uid == uid then return pos end
		end

		local rempl = e.retires and e.retires[tostring(uid)]
		if not rempl then return nil end
		uid = tonumber(rempl)
	end
end

 
function J.RangA(id, pos)
	local e = J.Echelle(id)
	return e and e.rangs[tonumber(pos) or 0] or nil
end

 
function J.EchelleDeUid(uid)
	uid = tonumber(uid)
	if not uid then return nil end

	for _, e in pairs(J.Config.echelles) do
		for _, r in ipairs(e.rangs) do
			if r.uid == uid then return e end
		end
		if e.retires and e.retires[tostring(uid)] then return e end
	end
end

 
 
 
 
 
function J.Ref(id, ref)
	ref = tonumber(ref)
	if not ref or ref <= 0 then return nil end
	ref = math.floor(ref)

	if ref < 100 then
		local uid = (tonumber(id) or 0) * 100 + ref
		if J.Pos(id, uid) then return uid end

		 
		local e = J.Echelle(id)
		if e and #e.rangs > 0 and ref >= #e.rangs then return e.rangs[#e.rangs].uid end

		return nil
	end

	return ref
end

 
function J.PosRef(id, ref)
	local uid = J.Ref(id, ref)
	return uid and J.Pos(id, uid) or nil
end

 
 
 
 
 
function J.Origine(id, pos)
	local e = J.Echelle(id)
	pos = tonumber(pos)
	if not e or not pos then return pos end

	local base = e.id * 100

	for p = math.min(pos, #e.rangs), 1, -1 do
		local uid = e.rangs[p].uid

		for _ = 1, 16 do
			if uid > base and uid < base + 100 then return uid - base end

			local r
			for _, x in ipairs(e.rangs) do if x.uid == uid then r = x break end end
			uid = r and tonumber(r.herite) or 0
			if uid <= 0 then break end
		end
	end

	return 1
end

 
 
 

local PLAYER = FindMetaTable("Player")

 
function J.EchelleDe(ply)
	if not IsValid(ply) then return nil end
	return J.Echelle(JobRanksConfig.JobsRankTables[ply:Team()])
end

 
function J.Rang(ply)
	local e = J.EchelleDe(ply)
	if not e then return nil end
	return e.rangs[ply:GetNWInt("jobrank", 0)]
end

 
 
 
 
function J.Atteint(ply, ref, id)
	if not IsValid(ply) then return false end
	id = id or JobRanksConfig.JobsRankTables[ply:Team()]

	local requis = J.PosRef(id, ref)
	if not requis then return true end

	local actuel = id == JobRanksConfig.JobsRankTables[ply:Team()] and ply:GetNWInt("jobrank", 0)
		or (J.PosDansEchelle and J.PosDansEchelle(ply, id)) or 0

	return actuel >= requis
end

 
function J.NomRef(ply, ref, id)
	id = id or (IsValid(ply) and JobRanksConfig.JobsRankTables[ply:Team()])
	local pos = J.PosRef(id, ref)
	local e = J.Echelle(id)
	return (pos and e and e.rangs[pos] and e.rangs[pos].nom) or ("Grade " .. tostring(ref))
end

 
function J.OrigineDe(ply)
	local id = IsValid(ply) and JobRanksConfig.JobsRankTables[ply:Team()]
	if not id then return 0 end
	return J.Origine(id, ply:GetNWInt("jobrank", 1)) or 0
end

 
 
 
 
function J.PlafondProm(perms, id)
	local uid = perms and tonumber(perms.PromUid) or 0
	if uid <= 0 then return nil end
	return J.Pos(id, uid)
end

 
function J.PlafondRetro(perms, id)
	local uid = perms and tonumber(perms.RetroUid) or 0
	if uid <= 0 then return nil end
	return J.Pos(id, uid)
end

local METHODES = {}

METHODES.JBR_AdminAccess = function(self) return JobRanksConfig.AdminAccessCustomCheck(self) end
METHODES.GetJobRank = function(self) return self:GetNWInt("jobrank", 1) end
METHODES.GetJobRankTableID = function(self) return JobRanksConfig.JobsRankTables[self:Team()] end

METHODES.GetJobRankPT = function(self)
	local id = self:GetJobRankTableID()
	if SERVER then
		local d = JBR_Data[J.Sid and J.Sid(self) or self:SteamID()]
		return d and d[id]
	end
	return JBR_OwnData[id] or 0
end

METHODES.GetJobRankName = function(self)
	local t = JobRanks[self:GetJobRankTableID()]
	if not t then return "Sans grade" end
	return t.NameRanks[self:GetNWInt("jobrank")] or "Sans grade"
end

METHODES.GetJobRankPrefix = function(self)
	local t = JobRanks[self:GetJobRankTableID()]
	return t and t.Prefix[self:GetNWInt("jobrank")] or ""
end

METHODES.GetJobRankIcon = function() return false end

METHODES.TimeUntilPromo = function(self)
	local t = JobRanks[self:GetJobRankTableID()]
	if not t then return "" end

	local rang = self:GetNWInt("jobrank", 1)
	if rang >= t.MaxJobRank then return "Grade le plus haut" end
	if t.DisableProgression or t.RankDisableProgression[rang + 1] then return "Sur décision" end

	return MRP.FormatDuration(math.max(0, (t.ReqRanks[rang + 1] or 0) - (self:GetJobRankPT() or 0)))
end

 
 
function J.PoserMethodesPartagees()
	for nom, fn in pairs(METHODES) do PLAYER[nom] = fn end
end

J.PoserMethodesPartagees()

function JBR_EnoughPlayers() return true end

function JBR_FindRankByRankName(t, nom)
	nom = string.lower(tostring(nom or ""))
	for k, v in pairs(t and t.NameRanks or {}) do
		if string.lower(v) == nom then return k end
	end
end

 
 
 

local function vider(t)
	for k in pairs(t) do t[k] = nil end
	return t
end

local function ensemble(chaine)
	local out = {}
	for cmd in string.gmatch(tostring(chaine or ""), "[^,%s]+") do out[string.lower(cmd)] = true end
	return out
end

 
local function equipesParCommande()
	local out = {}
	for index, job in pairs(RPExtraTeams or {}) do
		if isstring(job.command) then out[string.lower(job.command)] = index end
	end
	return out
end

local function construireEchelle(e)
	local t = JobRanks[e.id]
	if not istable(t) then t = {} JobRanks[e.id] = t end

	vider(t)

	t.MaxJobRank = #e.rangs
	t.BonusSalary = tonumber(e.prime) or 0
	t.PrefixSeparator = e.sep or "."
	t.Warrant = J.PosRef(e.id, e.mandat)
	t.Wanted = J.PosRef(e.id, e.recherche)
	t.DisableProgression = not e.progression
	t.RankDisableProgression = {}
	t.ReqRanks, t.NameRanks, t.Prefix, t.BonusStats, t.Permissions = {}, {}, {}, {}, {}
	t.ExtraLoadoutSingleRank, t.Icons, t.ExtraLoadout = {}, {}, {}
	t.Entities, t.Shipments, t.Model, t.CustomSpawnFunc, t.ALCS = {}, {}, {}, {}, {}
	t.Uids = {}
	t.MRP = true

	for pos, r in ipairs(e.rangs) do
		t.Uids[pos] = r.uid
		t.ReqRanks[pos] = tonumber(r.temps) or 0
		t.NameRanks[pos] = r.nom
		if r.abrev and r.abrev ~= "" then t.Prefix[pos] = r.abrev end
		if r.decision then t.RankDisableProgression[pos] = true end

		t.BonusStats[pos] = { Armor = tonumber(r.armure) or 0, Health = tonumber(r.vie) or 0 }

		 
		 
		 
		t.Permissions[pos] = {
			Promote = r.prom == true,
			Demote = r.retro == true,
			MaxPromotion = (tonumber(r.promMax) or 0) > 0 and (J.Pos(e.id, r.promMax) or nil) or nil,
			MaxDemotion = (tonumber(r.retroMin) or 0) > 0 and (J.Pos(e.id, r.retroMin) or nil) or nil,
			PromUid = tonumber(r.promMax) or 0,
			RetroUid = tonumber(r.retroMin) or 0,
		}

		t.ExtraLoadoutSingleRank[pos] = {}
		for _, c in ipairs(r.armes or {}) do t.ExtraLoadout[c] = t.ExtraLoadout[c] and math.min(t.ExtraLoadout[c], pos) or pos end
		for _, c in ipairs(r.achats or {}) do
			t.Entities[c] = t.Entities[c] and math.min(t.Entities[c], pos) or pos
			t.Shipments[c] = t.Entities[c]
		end

		if istable(r.modeles) and #r.modeles > 0 then
			t.Model[pos] = {}
			for i, m in ipairs(r.modeles) do t.Model[pos][i] = { Model = m } end
		end
	end

	return t
end

 
 
 
 
function J.Batir()
	local vus = {}

	for _, e in pairs(J.Config.echelles) do
		construireEchelle(e)
		vus[e.id] = true
	end

	for id, t in pairs(JobRanks) do
		if not vus[id] then JobRanks[id] = nil end
	end

	local equipes = equipesParCommande()
	local rt = vider(JobRanksConfig.JobsRankTables)
	local perm = vider(JobRanksConfig.JobPermissionList)
	local sans = vider(JobRanksConfig.JobNoPrefix)

	for cmd, eid in pairs(J.Config.metiers) do
		local index = equipes[cmd]
		local e = J.Echelle(eid)

		if index and e then
			rt[index] = e.id
			if not e.prefixe then sans[index] = true end

			local liste = {}
			for c in pairs(ensemble(e.commande)) do
				if equipes[c] then liste[equipes[c]] = true end
			end
			if next(liste) then perm[index] = liste end
		end
	end

	hook.Run("MRP_JobRanks.Bati")
end

 
 
 

local function poserNom()
	PLAYER.SteamName = PLAYER.SteamName or PLAYER.Name

	function PLAYER:Name()
		if not self:IsValid() then
			DarkRP.error("Attempt to call Name/Nick/GetName on a non-existing player!", SERVER and 1 or 2)
		end

		local nick = GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname") or self:SteamName()
		local t = JobRanks[JobRanksConfig.JobsRankTables[self:Team()]]
		local rang = self:GetNWInt("jobrank", 1)

		if t and not JobRanksConfig.JobNoPrefix[self:Team()] and t.Prefix[rang] then
			return t.Prefix[rang] .. (t.PrefixSeparator or ".") .. nick
		end

		return nick
	end

	PLAYER.GetName = PLAYER.Name
	PLAYER.Nick = PLAYER.Name
end

 
 
 
local function declarerCommandes()
	if not (DarkRP and DarkRP.declareChatCommand) then return end

	for _, cmd in ipairs(JobRanksConfig.PromotionChatCommands) do
		DarkRP.declareChatCommand({ command = cmd, description = "Promouvoir un joueur : /" .. cmd .. " nom [grade] motif", delay = 1 })
	end

	for _, cmd in ipairs(JobRanksConfig.DemotionChatCommands) do
		DarkRP.declareChatCommand({ command = cmd, description = "Rétrograder un joueur : /" .. cmd .. " nom [grade] motif", delay = 1 })
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_JobRanks.Batir", function()
	poserNom()
	declarerCommandes()
	J.Batir()
	if SERVER and J.PoserGrades then J.PoserGrades() end
end)

 
if RPExtraTeams and #RPExtraTeams > 0 then
	poserNom()
	declarerCommandes()
	J.Batir()
end

if CLIENT then
	local function recevoir(cfg)
		cfg = J.Normaliser(istable(cfg) and table.Copy(cfg) or nil)
		if not cfg then return end
		J.Config = cfg
		J.Batir()
	end

	if MRP.Sync and MRP.Sync.OnChange then
		MRP.Sync.OnChange(J.SYNC, "mrp_jobranks", recevoir)
		recevoir(MRP.Sync.Get(J.SYNC))
	end

	net.Receive("mrp_jobranks.Temps", function()
		local n = net.ReadUInt(8)
		for _ = 1, n do
			local id = net.ReadUInt(16)
			JBR_OwnData[id] = net.ReadUInt(32)
		end
	end)
end

