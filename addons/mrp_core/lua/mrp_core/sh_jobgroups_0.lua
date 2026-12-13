-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_jobgroups.lua




























local S = MRP.Settings
local ADDON = "mrp_core"
local KEY = "groupes_metiers"

S.Section(ADDON, "groupes_metiers", "Groupes de métiers",
	"Un groupe se coche dans n'importe quel réglage de métiers, à la place de ses métiers un par un : "
	.. "un métier ajouté au groupe vaut alors partout.")

 
 
local function depuisServices()
	local svc = MRP.Service
	if not (svc and svc.Tous and svc.De and RPExtraTeams) then return nil end

	local out, ids = {}, {}

	for _, def in ipairs(svc.Tous()) do
		local cmds = {}

		for i, job in pairs(RPExtraTeams) do
			if istable(job) and isstring(job.command) and svc.De(i) == def then cmds[#cmds + 1] = job.command end
		end

		if #cmds > 0 and isstring(def.id) and def.id ~= "" then
			table.sort(cmds)
			local id = string.lower(def.id)
			ids[id] = true
			out[#out + 1] = { key = id, nom = tostring(def.nom or def.id), metiers = table.concat(cmds, ", "), actif = true }
		end
	end

	if ids.rpd and ids.swat then
		table.insert(out, 1, { key = "forces_ordre", nom = "Forces de l'ordre", metiers = "@rpd, @swat", actif = true })
	end

	return #out > 0 and out or nil
end

S.Register(ADDON, {
	key = KEY, type = "rows", default = {}, depart = true,
	maxrows = 32, maxkey = 24, lowerkey = true, allowfree = true,
	label = "Groupes de métiers",
	help = "Un identifiant court (police, secours…), un nom, ses métiers. Un groupe peut en contenir un autre. "
		.. "Coupé ou retiré, il ne vaut plus pour aucun métier dans les réglages qui le citent.",
	addlabel = "Ajouter un groupe…",
	keylabel = "Identifiant du groupe (ex. secours), puis Entrée",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 48, default = "" },
		{ key = "metiers", label = "Métiers", type = "jobs", emptylabel = "Aucun métier" },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
	migrer = function() return depuisServices() end,
})

 

local vu, index, version = false, {}, 0
local ordre = {}

local function nomMetier(cmd)
	for _, job in pairs(RPExtraTeams or {}) do
		if istable(job) and isstring(job.command) and string.lower(job.command) == cmd then return job.name or job.command end
	end
	return cmd
end

 
 
local function indexer()
	local rows = S.GetRaw(ADDON, KEY)
	if rows == vu then return index end

	vu, index, ordre = rows, {}, {}
	version = version + 1

	local brut = {}

	for _, r in ipairs(istable(rows) and rows or {}) do
		if istable(r) and isstring(r.key) and r.actif ~= false then
			local id = string.lower(string.Trim(r.key))
			if id ~= "" and not brut[id] then
				brut[id] = r
				ordre[#ordre + 1] = id
			end
		end
	end

	local function deplier(id, prof, liste, vus)
		local r = brut[id]
		if not r or prof > 4 then return end

		for part in string.gmatch(tostring(r.metiers or ""), "[^,;]+") do
			part = string.Trim(part)
			local bas = string.lower(part)

			if string.sub(bas, 1, 1) == "@" then
				deplier(string.sub(bas, 2), prof + 1, liste, vus)
			elseif bas ~= "" and not vus[bas] then
				vus[bas] = true
				liste[#liste + 1] = part
			end
		end
	end

	for _, id in ipairs(ordre) do
		local liste, vus = {}, {}
		deplier(id, 0, liste, vus)

		local nom = isstring(brut[id].nom) and string.Trim(brut[id].nom) or ""
		index[id] = { id = id, nom = nom ~= "" and nom or id, list = liste, set = vus }
	end

	return index
end

 

 
function MRP.JobGroup(id)
	if not isstring(id) then return nil end
	local g = indexer()[string.lower(string.Trim(id))]
	return g and g.set or nil
end

 
function MRP.JobGroupName(id)
	local g = isstring(id) and indexer()[string.lower(string.Trim(id))]
	return g and g.nom or tostring(id)
end

 
 
function MRP.JobGroupList()
	local idx = indexer()
	local out = {}

	for _, id in ipairs(ordre) do
		local g = idx[id]
		local noms = {}
		for i, cmd in ipairs(g.list) do noms[i] = nomMetier(string.lower(cmd)) end
		out[#out + 1] = { id = id, nom = g.nom, list = g.list, noms = noms }
	end

	return out
end

 
function MRP.InJobGroup(cible, id)
	local set = MRP.JobGroup(id)
	if not set then return false end

	local cmd = cible

	if not isstring(cible) then
		local equipe = isnumber(cible) and cible or (IsValid(cible) and cible.Team and cible:Team())
		local job = isnumber(equipe) and RPExtraTeams and RPExtraTeams[equipe]
		cmd = job and job.command
	end

	return isstring(cmd) and set[string.lower(cmd)] == true
end

local cacheTexte = {}
local nTexte = 0

 
 
function MRP.ExpandJobs(v)
	if not isstring(v) or not string.find(v, "@", 1, true) then return v end

	local idx = indexer()
	local c = cacheTexte[v]
	if c and c.ver == version then return c.out end

	local out, vus = {}, {}

	local function ajouter(part)
		local bas = string.lower(part)
		if not vus[bas] then
			vus[bas] = true
			out[#out + 1] = part
		end
	end

	for part in string.gmatch(v, "[^,;]+") do
		part = string.Trim(part)

		if string.sub(part, 1, 1) == "@" then
			local g = idx[string.lower(string.sub(part, 2))]
			 
			if g then for _, cmd in ipairs(g.list) do ajouter(cmd) end else ajouter(part) end
		elseif part ~= "" then
			ajouter(part)
		end
	end

	local res = table.concat(out, ", ")

	 
	if nTexte > 512 then cacheTexte, nTexte = {}, 0 end
	if not cacheTexte[v] then nTexte = nTexte + 1 end
	cacheTexte[v] = { ver = version, out = res }

	return res
end

local cacheLignes = setmetatable({}, { __mode = "k" })

 
 
 
function MRP.ExpandJobRows(rows, cols)
	if not istable(rows) or not istable(cols) then return rows end

	indexer()
	local c = cacheLignes[rows]
	if c and c.ver == version then return c.out end

	local cite = false

	for _, r in ipairs(rows) do
		if istable(r) then
			for _, k in ipairs(cols) do
				if isstring(r[k]) and string.find(r[k], "@", 1, true) then cite = true break end
			end
		end
		if cite then break end
	end

	local out = rows

	if cite then
		out = {}
		for i, r in ipairs(rows) do
			if istable(r) then
				local copie = table.Copy(r)
				for _, k in ipairs(cols) do copie[k] = MRP.ExpandJobs(copie[k]) end
				out[i] = copie
			else
				out[i] = r
			end
		end
	end

	cacheLignes[rows] = { ver = version, out = out }

	return out
end

 




















local cacheSet, nSet = {}, 0
local VIDE = {}

 
 
function MRP.JobSet(v)
	if istable(v) then
		local parts = {}
		for _, x in ipairs(v) do if isstring(x) then parts[#parts + 1] = x end end
		v = table.concat(parts, ", ")
	end

	if not isstring(v) or v == "" then return VIDE end

	indexer()  
	local c = cacheSet[v]
	if c and c.ver == version then return c.set end

	local set = {}

	for part in string.gmatch(MRP.ExpandJobs(v) or v, "[^,;]+") do
		part = string.lower(string.Trim(part))
		if part ~= "" then set[part] = true end
	end

	if nSet > 512 then cacheSet, nSet = {}, 0 end
	if not cacheSet[v] then nSet = nSet + 1 end
	cacheSet[v] = { ver = version, set = set }

	return set
end

 
 
function MRP.JobCommand(cible)
	if isstring(cible) then return string.lower(string.Trim(cible)) end

	local equipe = isnumber(cible) and cible or (IsValid(cible) and cible.Team and cible:Team())
	local job = isnumber(equipe) and RPExtraTeams and RPExtraTeams[equipe]

	return istable(job) and isstring(job.command) and string.lower(job.command) or ""
end

local teamOf = {}

 
 
function MRP.TeamOf(cmd)
	if not isstring(cmd) or not RPExtraTeams then return nil end

	cmd = string.lower(string.Trim(cmd))

	local i = teamOf[cmd]
	local job = i and RPExtraTeams[i]
	if istable(job) and isstring(job.command) and string.lower(job.command) == cmd then return i end

	teamOf = {}
	for idx, j in pairs(RPExtraTeams) do
		if istable(j) and isstring(j.command) then teamOf[string.lower(j.command)] = idx end
	end

	return teamOf[cmd]
end

 
 
function MRP.JobIn(set, cible, vide)
	if not istable(set) or next(set) == nil then return vide == "all" end

	local cmd = MRP.JobCommand(cible)

	return cmd ~= "" and set[cmd] == true
end

 
function MRP.JobsEmptyText(vide)
	if vide == "none" then return "Aucune case cochée : aucun métier." end
	if vide == "all" then return "Aucune case cochée : tous les métiers." end
	return nil
end

