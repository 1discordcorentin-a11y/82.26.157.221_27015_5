-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_agent/sh_config.lua







local M = MRP_Agent
local ID = "mrp_agent"

M.Privilege = "mrp_agent_admin"
M.Badge = "mrp_police_badge"
M.MatMin, M.MatMax = 1, 9999    
M.BadgeRange = 150           

M.NW_PLAQUE = "mrp_plaque"   
M.NW_MATRICULE = "mrp_matricule"  

 
 
 

 
 
 
 
 
M.UnitesDepart = {
	{ key = "police", unite = "Patrouille" },
	{ key = "motard", unite = "Unité motocycliste" },
	{ key = "acu", unite = "A.C.U.", civil = true },
	{ key = "chief", unite = "Commandement" },
	{ key = "swat", unite = "S.W.A.T.", ecusson = "SWAT" },
	{ key = "commandantswat", unite = "S.W.A.T.", ecusson = "SWAT" },
}
M.EcussonDefaut = "modernlyrp/services/rpd.png"

 
function M.Commande(ply)
	local job = IsValid(ply) and ply.getJobTable and ply:getJobTable()
	return job and job.command or nil
end

 
local parCommande, source = {}, nil

local function unites()
	local rows = M.Get("unites", nil)

	if rows ~= source then
		source, parCommande = rows, {}

		for _, r in ipairs(istable(rows) and rows or {}) do
			if istable(r) and isstring(r.key) then parCommande[string.lower(r.key)] = r end
		end
	end

	return parCommande
end

 
function M.Ligne(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	local cmd = M.Commande(ply)
	return cmd and unites()[string.lower(cmd)] or nil
end

function M.Membre(ply) return M.Ligne(ply) ~= nil end

function M.Civil(ply)
	local r = M.Ligne(ply)
	return r ~= nil and r.civil == true
end

function M.Unite(ply)
	local r = M.Ligne(ply)
	return r and isstring(r.unite) and r.unite or ""
end

 
function M.EcussonDe(ply)
	local r = M.Ligne(ply)
	local def = r and MRP.Service and MRP.Service.Par(r.ecusson or "")
	return def and isstring(def.embleme) and def.embleme ~= "" and def.embleme or M.EcussonDefaut
end

 
 
 
 
 
 
 
 
 

M.FormationsDepart = {
	{ id = "assaut", nom = "Fusil d'assaut", articles = "m4a1", icone = "target" },
	{ id = "pompe", nom = "Fusil à pompe", articles = "m680", icone = "target" },
	{ id = "drone", nom = "Drone", articles = "drone", icone = "eye" },
}

 
 
M.Formations = M.Formations or {}
M.FormationParId = M.FormationParId or {}

 
 
 

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(M.Privilege, "admin", "Agents du R.P.D. : libérer un matricule, former un agent")
end

MRP.Settings.Addon(ID, "Agents du R.P.D.",
	"Matricules, plaque au-dessus des agents, badge et formations aux armes.", "shield")

local function reg(def) MRP.Settings.Register(ID, def) end

local function staff(action, n)
	net.Start("mrp_agent.Staff")
		MRP.Net.WriteString(action, 12)
		net.WriteUInt(n or 0, 14)
	net.SendToServer()
end

 
local function metiers()
	local out = {}
	for _, job in SortedPairs(RPExtraTeams or {}) do
		if isstring(job.command) then out[#out + 1] = { value = string.lower(job.command), label = job.name or job.command } end
	end
	return out
end

MRP.Settings.Section(ID, "unites", "Métiers du R.P.D.",
	"Les métiers dont les joueurs sont agents : badge, matricule, plaque au-dessus de la tête, formations.")

do
	local depart = {}
	for _, u in ipairs(M.UnitesDepart) do
		depart[#depart + 1] = { key = u.key, unite = u.unite, civil = u.civil == true, ecusson = u.ecusson or "RPD" }
	end

	reg({ key = "unites", type = "rows", default = depart, depart = true, maxrows = 32, maxkey = 32, lowerkey = true,
		label = "Métiers du R.P.D.",
		help = "Un métier de la liste a un badge et un matricule. L'unité s'écrit sur le badge. En civil : jamais de "
			.. "plaque au-dessus de la tête. L'écusson est celui du service choisi.",
		addlabel = "Choisir un métier…",
		options = metiers,
		columns = {
			{ key = "unite", label = "Unité (sur le badge)", type = "text", maxlen = 32, default = "Patrouille" },
			{ key = "civil", label = "En civil", type = "bool", default = false },
			{ key = "ecusson", label = "Écusson", type = "choice", default = "RPD", choices = function()
				local out = {}
				for _, def in ipairs(MRP.Service and MRP.Service.Tous() or {}) do
					if isstring(def.embleme) and def.embleme ~= "" then out[#out + 1] = { value = def.id, label = def.court or def.id } end
				end
				return out
			end },
		} })
end

MRP.Settings.Section(ID, "matricules", "Matricules",
	"Chaque agent choisit son numéro à sa première prise de poste et le garde pour toujours. Seul le staff en libère un.")

reg({ key = "mat_liste", type = "action",
	label = "Matricules attribués",
	help = "La liste des numéros pris, avec de quoi en libérer un.",
	button = "Ouvrir la liste", icon = "menu", variant = "primary",
	onClick = CLIENT and function() staff("liste") end or nil })

reg({ key = "mat_liberer", type = "action",
	label = "Libérer un matricule",
	help = "Le numéro redevient libre. Si son agent est connecté, il en choisit un autre aussitôt.",
	button = "Libérer", icon = "close", variant = "danger",
	onClick = CLIENT and function()
		MRP.Prompt("Libérer un matricule", "Le numéro à libérer (1 à 99).", function(v)
			v = math.floor(tonumber(v) or 0)
			if v >= M.MatMin and v <= M.MatMax then staff("liberer", v) end
		end, { numeric = true, min = M.MatMin, max = M.MatMax })
	end or nil })

MRP.Settings.Section(ID, "plaque", "Plaque au-dessus des agents")

reg({ key = "plaque", type = "bool", default = true,
	label = "Afficher la plaque",
	help = "Insigne du grade et matricule au-dessus des agents en uniforme, à la portée des noms des connaissances. Jamais pour l'A.C.U." })

reg({ key = "plaque_indicatif", type = "bool", default = true,
	label = "Indicatif sur la plaque",
	help = "L'indicatif donné par un gradé (F6, onglet Effectif) s'écrit après le matricule : « SGT 12  Adam-12 »." })

MRP.Settings.Section(ID, "formations", "Formations aux armes",
	"Un instructeur coche les formations d'un agent depuis l'armurerie (bouton « Formations »). Une arme qui en demande une n'est prêtée qu'aux agents formés, en plus du grade.")

 
local ICONES = { { value = "target", label = "Cible" }, { value = "eye", label = "Œil" }, { value = "shield", label = "Bouclier" },
	{ value = "star", label = "Étoile" }, { value = "license", label = "Badge" }, { value = "box", label = "Caisse" } }

do
	local depart = {}
	for _, f in ipairs(M.FormationsDepart) do depart[#depart + 1] = { key = f.id, nom = f.nom, icone = f.icone, actif = true } end

	reg({ key = "formations", type = "rows", default = depart, depart = true, maxrows = 15, maxkey = 24, lowerkey = true,
		allowfree = true, keylabel = "… ou un identifiant pour une formation neuve (ex. : tireur), puis Entrée",
		label = "Formations",
		help = "Les formations qu'un instructeur coche à ses agents. Coupée, une formation n'exige plus rien et disparaît "
			.. "de la fenêtre (ce que les agents avaient est gardé). Ses armes se rattachent dans la liste suivante.",
		addlabel = "Remettre une formation…",
		options = function()
			local out = {}
			for _, f in ipairs(M.FormationsDepart) do out[#out + 1] = { value = f.id, label = f.nom } end
			return out
		end,
		seed = function(id)
			for _, f in ipairs(M.FormationsDepart) do if f.id == id then return { nom = f.nom, icone = f.icone } end end
			return { nom = id }
		end,
		columns = {
			{ key = "nom", label = "Nom", type = "text", maxlen = 32, default = "Formation" },
			{ key = "icone", label = "Icône", type = "choice", choices = ICONES, default = "target" },
			{ key = "actif", label = "Active", type = "bool", default = true },
		} })
end

do
	local depart = {}
	for _, f in ipairs(M.FormationsDepart) do
		for item in string.gmatch(f.articles, "[^,;%s]+") do depart[#depart + 1] = { key = item, formation = f.id } end
	end

	reg({ key = "formation_articles", type = "rows", default = depart, depart = true, maxrows = 128, maxkey = 32,
		label = "Armes soumises à formation",
		help = "Un article de l'armurerie n'est prêté qu'aux agents qui ont sa formation (en plus du grade).",
		addlabel = "Choisir un article de l'armurerie…",
		options = function()
			local out = {}
			local A = MRP_Armory
			for _, item in ipairs(A and A.Catalog and A.Catalog() or {}) do
				if isstring(item.id) then out[#out + 1] = { value = item.id, label = item.name or item.id } end
			end
			return out
		end,
		columns = {
			{ key = "formation", label = "Formation", type = "choice", default = "assaut", choices = function()
				local out = {}
				for _, r in ipairs(M.Get("formations", {}) or {}) do
					if istable(r) and isstring(r.key) then out[#out + 1] = { value = r.key, label = r.nom or r.key } end
				end
				return out
			end },
		},
		 
		migrer = function(ancien)
			local out, vu = {}, {}
			for _, f in ipairs(M.FormationsDepart) do
				local txt = ancien("form_" .. f.id)
				for item in string.gmatch(isstring(txt) and txt or f.articles, "[^,;%s]+") do
					if not vu[item] then vu[item] = true out[#out + 1] = { key = item, formation = f.id } end
				end
			end
			return out
		end })
end

do
	local DEPART = "police=5, motard=5, acu=3, swat=605, chief=1, commandantswat=1"

	local function lire(txt)
		local out = {}
		for part in string.gmatch(tostring(txt or ""), "[^,;]+") do
			local cmd, ref = string.match(part, "^%s*([%w_]+)%s*=%s*(%d+)%s*$")
			if cmd then
				 
				 
				local J = MRP_JobRanks
				local eid = J and J.Config and J.Config.metiers and J.Config.metiers[string.lower(cmd)]
				local uid = eid and J.Ref and J.Ref(eid, ref)
				out[#out + 1] = { key = string.lower(cmd), grade = tostring(uid or ref) }
			end
		end
		return out
	end

	reg({ key = "instructeurs", type = "rows", default = lire(DEPART), depart = true, maxrows = 32, maxkey = 32, lowerkey = true,
		label = "Qui peut former",
		help = "Les métiers dont les agents forment les autres, et le grade minimum pour le faire (choisi dans les "
			.. "échelles de mrp_config > Grades). Sans grade : tous les agents du métier.",
		addlabel = "Choisir un métier…",
		options = function()
			local out = {}
			for _, job in SortedPairs(RPExtraTeams or {}) do
				if isstring(job.command) then out[#out + 1] = { value = string.lower(job.command), label = job.name or job.command } end
			end
			return out
		end,
		columns = {
			{ key = "grade", label = "Grade minimum", type = "classes", kind = "grade", single = true, default = "" },
		},
		 
		migrer = function(ancien)
			local txt = ancien("form_instructeurs")
			return isstring(txt) and lire(txt) or nil
		end })
end

reg({ key = "form_dispenses", type = "jobs", default = "swat, commandantswat, chief", maxlen = 200,
	label = "Métiers dispensés",
	help = "Ils prennent ces armes sans formation (le grade reste exigé)." })


reg({ key = "form_ouvrir", type = "action",
	label = "Formations des agents",
	help = "La même fenêtre que celle des instructeurs, pour le staff.",
	button = "Ouvrir", icon = "edit", variant = "secondary",
	onClick = CLIENT and function() net.Start("mrp_agent.FormListe") net.SendToServer() end or nil })

function M.Get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

local function liste(str)
	local out = {}
	for part in string.gmatch(tostring(str or ""), "[^,;]+") do
		part = string.Trim(part)
		if part ~= "" then out[part] = true end
	end
	return out
end

 
function M.Instructeurs()
	local out = {}
	for _, r in ipairs(M.Get("instructeurs", {}) or {}) do
		if istable(r) and isstring(r.key) then out[string.lower(r.key)] = tonumber(r.grade) or 0 end
	end
	return out
end

 
function M.ArticlesFormation()
	local out = {}
	for _, r in ipairs(M.Get("formation_articles", {}) or {}) do
		if istable(r) and isstring(r.key) and isstring(r.formation) then out[r.key] = r.formation end
	end
	return out
end

 
function M.ReconstruireFormations()
	table.Empty(M.Formations)
	table.Empty(M.FormationParId)

	for _, r in ipairs(M.Get("formations", {}) or {}) do
		if istable(r) and isstring(r.key) and r.actif ~= false and #M.Formations < 15 then
			local f = { id = r.key, nom = isstring(r.nom) and r.nom ~= "" and r.nom or r.key, icone = r.icone or "target" }
			f.index = #M.Formations + 1
			M.Formations[f.index] = f
			M.FormationParId[f.id] = f
		end
	end
end

M.ReconstruireFormations()

hook.Add("MRP.SettingChanged", "MRP_Agent.Formations", function(addon, key)
	if addon == ID and key == "formations" then M.ReconstruireFormations() end
end)

function M.Dispenses() return liste(M.Get("form_dispenses", "")) end

 
function M.FormationDe(itemId)
	if not itemId then return nil end

	local id = M.ArticlesFormation()[itemId]
	return id and M.FormationParId[id] or nil
end

 
local function atteint(ply, ref)
	ref = tonumber(ref) or 0
	if ref <= 0 then return true end

	local A = MRP_Armory
	if A and A.Reached then return A.Reached(ply, ref) end

	local J = MRP_JobRanks
	if J and J.Atteint then return J.Atteint(ply, ref, ply.GetJobRankTableID and ply:GetJobRankTableID() or nil) end

	return false
end

 
function M.EstInstructeur(ply)
	if not M.Membre(ply) then return false end

	local cmd = M.Commande(ply)
	local ref = cmd and M.Instructeurs()[cmd]

	return ref ~= nil and atteint(ply, ref)
end

 
M.Mes = M.Mes or {}

 
function M.AFormation(ply, id)
	if SERVER then return M.FormationsDe and M.FormationsDe(ply)[id] == true or false end
	if ply ~= LocalPlayer() then return true end
	return M.Mes[id] == true
end

 
 
 
function M.FormationManquante(ply, item)
	if not istable(item) then return nil end

	local f = M.FormationDe(item.id)
	if not f then return nil end

	local cmd = M.Commande(ply)
	if cmd and M.Dispenses()[cmd] then return nil end

	if M.AFormation(ply, f.id) then return nil end

	return f.nom
end

 
 
 
 
 
 
 

M.InsigneParUid = {
	[101] = "", [102] = "", [103] = "c1", [104] = "c2", [105] = "c3",
	[106] = "c3r1", [107] = "c3r2", [108] = "b1", [109] = "b2", [110] = "s1",
	[201] = "s4",
	[601] = "", [602] = "", [603] = "c1", [604] = "c2", [605] = "c3",
	[606] = "b1", [607] = "b2", [701] = "s1",
}

local ROMAINS = { ["2"] = "II", ["3"] = "III", ["II"] = "II", ["III"] = "III" }

 
function M.InsigneDuNom(nom)
	nom = string.lower(tostring(nom or ""))

	if nom:find("chief") or nom:find("chef") then return "s4" end
	if nom:find("command") then return "s1" end
	if nom:find("capt") or nom:find("capitaine") then return "b2" end
	if nom:find("lieut") then return "b1" end

	if nom:find("serg") then
		if nom:find("iii") or nom:find("3") then return "c3r2" end
		if nom:find("ii") or nom:find("2") then return "c3r1" end
		return "c3"
	end

	if nom:find("corpor") or nom:find("caporal") then return "c2" end
	if nom:find("senior") or nom:find("principal") then return "c1" end

	return ""
end

function M.Insigne(uid, nom)
	local code = uid and M.InsigneParUid[uid]
	if code then return code end
	return M.InsigneDuNom(nom)
end

 
function M.Abreviation(abrev)
	abrev = tostring(abrev or "")
	local base, num = string.match(abrev, "^(%a+)(%d)$")
	if base and ROMAINS[num] then return base .. " " .. ROMAINS[num] end
	return abrev
end

 
function M.LireInsigne(code)
	local out = { c = 0, r = 0, b = 0, s = 0 }
	for k, n in string.gmatch(tostring(code or ""), "(%a)(%d)") do
		if out[k] then out[k] = tonumber(n) end
	end
	return out
end

