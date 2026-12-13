-- oink.industries
-- lua source: addons/mrp_interrupteurs/lua/mrp_interrupteurs/sh_interrupteurs.lua






















local I = MRP_Interrupteurs
local S = MRP.Settings

I.ADDON = "mrp_interrupteurs"
I.MESSAGE = "Fermé pour le moment."    

 
I.Labels = I.Labels or {}        
I.Anciennes = I.Anciennes or {}  

local ADDON = I.ADDON

S.Addon(ADDON, "Interrupteurs",
	"Couper vite un métier ou un achat pendant la bêta ou l'ouverture. Décoché : fermé. "
	.. "Le métier ou l'article reste visible dans le F4, grisé, et le serveur refuse.", "lock")

 
 
 

local function slug(s)
	s = string.lower(tostring(s or ""))
	s = string.gsub(s, "[^%w]+", "_")
	s = string.gsub(s, "^_+", "")
	s = string.gsub(s, "_+$", "")

	return string.sub(s, 1, 48)
end

 
function I.CleMetier(job)
	if not istable(job) or not isstring(job.command) or job.command == "" then return nil end
	return "metier_" .. slug(job.command)
end

 
 
 
local IDENTIFIANT = {
	entite = function(e) return e.cmd or e.ent end,
	arme = function(s) return s.entity end,
	munition = function(a) return a.ammoType end,
}

 
local function genre(item)
	if item.ammoType then return "munition" end
	if item.cmd then return "entite" end
	if item.entity then return "arme" end
end

 
function I.CleArticle(item, g)
	if not istable(item) then return nil end
	g = g or genre(item)
	local id = g and IDENTIFIANT[g] and IDENTIFIANT[g](item)
	if not isstring(id) or id == "" then return nil end
	return g .. "_" .. slug(id)
end

 
 
 
 
 
 
 

local function register(def)
	def.type = "bool"
	def.default = true
	S.Register(ADDON, def)
	I.Labels[def.key] = def.label
end

local function jobCategory(job)
	return isstring(job.category) and job.category ~= "" and job.category or "Autres"
end

function I.Declarer()
	if not istable(RPExtraTeams) or next(RPExtraTeams) == nil then return end

	local used = {}    

	 
	S.Register(ADDON, {
		key = "texte_ferme", type = "text", default = I.MESSAGE, maxlen = 48,
		label = "Texte d'un métier ou d'un achat fermé",
		help = "Affiché sur la carte grisée du F4 et dans le refus du serveur. "
			.. "Ex. « En maintenance », « Bientôt disponible ». Pour un badge sur la carte : Menu F4 > catalogue des badges.",
	})

	 
	S.Register(ADDON, {
		key = "_vue", type = "action",
		label = "Interrupteurs des addons",
		help = "Les cases « Activer… » que les addons ont déjà, réunies dans une seule fenêtre. "
			.. "Chaque case est celle de l'addon lui-même : la changer ici ou dans son onglet revient au même.",
		button = "Ouvrir", icon = "layers",
		onClick = function() if I.OuvrirVue then I.OuvrirVue() end end,
	})

	S.Register(ADDON, {
		key = "_renvoyer", type = "action",
		label = "Vider les métiers fermés",
		help = "Les joueurs déjà dans un métier fermé y restent. Ce bouton les renvoie au métier de base.",
		button = "Renvoyer", icon = "logout", variant = "secondary",
		onClick = function() if I.DemanderRenvoi then I.DemanderRenvoi() end end,
	})

	 
	local byCat, cats = {}, {}

	for _, job in pairs(RPExtraTeams) do
		if istable(job) and isstring(job.command) and job.command ~= "" then
			local cat = jobCategory(job)

			if not byCat[cat] then
				byCat[cat] = {}
				cats[#cats + 1] = cat
			end

			table.insert(byCat[cat], job)
		end
	end

	table.sort(cats)

	for _, cat in ipairs(cats) do
		local jobs = byCat[cat]

		table.sort(jobs, function(a, b)
			local sa, sb = a.sortOrder or 100, b.sortOrder or 100
			if sa ~= sb then return sa < sb end
			return tostring(a.name) < tostring(b.name)
		end)

		S.Section(ADDON, "m_" .. slug(cat), "Métiers : " .. cat)

		for _, job in ipairs(jobs) do
			local key = I.CleMetier(job)

			if key and not used[key] then
				used[key] = true

				register({
					key = key,
					label = job.name or job.command,
					help = "Décoché : grisé dans le F4, le serveur refuse le changement.",
				})
			end
		end
	end

	 
	local function rayon(id, label, list, nameOf, filter)
		if not istable(list) or next(list) == nil then return end

		 
		 
		 
		local idx = {}

		for i, item in pairs(list) do
			if isnumber(i) and istable(item) and (not filter or filter(item)) then idx[#idx + 1] = i end
		end

		table.sort(idx)

		local rows = {}

		for _, i in ipairs(idx) do rows[#rows + 1] = list[i] end

		if #rows == 0 then return end

		S.Section(ADDON, "a_" .. id, "Achats du F4 : " .. label)

		for _, item in ipairs(rows) do
			local key = I.CleArticle(item, id)

			if key and not used[key] then
				used[key] = true

				 
				 
				if id == "arme" and isstring(item.name) then
					local ancienne = "arme_" .. slug(item.name)
					if ancienne ~= key then I.Anciennes[ancienne] = key end
				end

				register({
					key = key,
					label = tostring(nameOf(item)),
					help = "Décoché : grisé dans le F4, le serveur refuse l'achat.",
				})
			end
		end
	end

	rayon("entite", "entités", DarkRPEntities,
		function(e) return e.name or e.cmd end)

	rayon("arme", "armes", CustomShipments,
		function(s) return s.name or s.entity end,
		function(s) return s.separate end)

	 
	local gm = GAMEMODE or GM

	rayon("munition", "munitions", gm and gm.AmmoTypes,
		function(a) return a.name or a.ammoType end)
end













local function compte()
	local n = 0
	for _ in ipairs(S.Order[ADDON] or {}) do n = n + 1 end
	return n
end

local function declarerEtRelire()
	local avant = compte()

	I.Declarer()

	 
	 
	 
	if SERVER and compte() > avant and I.Relire and MRP.Data and MRP.Data.IsReady
		and MRP.Data.IsReady() then
		I.Relire()
	end
end

hook.Add("DarkRPFinishedLoading", "MRP_Interrupteurs.Declarer", declarerEtRelire)
hook.Add("Initialize", "MRP_Interrupteurs.Declarer", declarerEtRelire)
hook.Add("InitPostEntity", "MRP_Interrupteurs.Declarer", declarerEtRelire)

for _, delay in ipairs({ 1, 5, 30 }) do timer.Simple(delay, declarerEtRelire) end

 
declarerEtRelire()

 
 
 

 
function I.Message()
	local t = S.Get(ADDON, "texte_ferme")
	return isstring(t) and string.Trim(t) ~= "" and t or I.MESSAGE
end

 
function I.PasseDroit(ply)
	return MRP.Jobs and MRP.Jobs.PasseDroit and MRP.Jobs.PasseDroit(ply) or false
end

 
function I.MetierFerme(job)
	local key = I.CleMetier(job)
	if not key then return false end

	return S.Get(ADDON, key) == false
end

 
function I.ArticleFerme(item)
	local key = I.CleArticle(item)
	if not key then return false end

	return S.Get(ADDON, key) == false
end







local function gate(ply, item)
	if I.ArticleFerme(item) and not I.PasseDroit(ply) then
		return false, false, I.Message()
	end
end

hook.Add("canBuyCustomEntity", "MRP_Interrupteurs", gate)
hook.Add("canBuyPistol", "MRP_Interrupteurs", gate)
hook.Add("canBuyShipment", "MRP_Interrupteurs", gate)
hook.Add("canBuyAmmo", "MRP_Interrupteurs", gate)

