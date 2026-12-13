-- oink.industries
-- lua source: addons/mrp_metiers/lua/mrp_metiers/sh_metiers.lua



























MRP = MRP or {}
MRP.Metiers = MRP.Metiers or {}

local M = MRP.Metiers
local Settings = MRP.Settings

M.Collections = M.Collections or {}    
M.Outils = M.Outils or {}              
M.TAB = "mrp_metiers"

local RARETES = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }
M.Raretes = RARETES

local function cleanId(s, max)
	s = string.lower(tostring(s or ""))
	s = string.gsub(s, "[^%w_%-]", "")
	return string.sub(s, 1, max or 32)
end
M.CleanId = cleanId

 
 
 

if Settings then
	Settings.Addon(M.TAB, "Métiers",
		"Effets, clients PNJ, collections, améliorations d'outil et paie des métiers", "briefcase")

	Settings.Section(M.TAB, "paie", "Paie et collections",
		"Ce que tous les métiers ont en commun quand ils paient ou enregistrent une trouvaille.")

	Settings.Register(M.TAB, {
		key = "paie_max", type = "number", default = 25000, min = 100, max = 500000, decimals = 0, suffix = " $",
		label = "Paie maximale d'un seul coup",
		help = "Filet de sécurité : une paie de métier au-delà est ramenée à ce montant (et signalée en console).",
	})

	Settings.Register(M.TAB, {
		key = "nuit_pct", type = "number", default = 10, min = 0, max = 100, decimals = 0, suffix = " %",
		label = "Bonus de nuit des métiers",
		help = "Appliqué la nuit (mrp_nuit) quand le métier n'a pas son propre taux de nuit. 0 : pas de bonus.",
	})

	Settings.Register(M.TAB, {
		key = "gold_actif", type = "bool", default = true,
		label = "Les collections versent du Gold",
		help = "Les objets de collection qui ont un Gold le versent à la trouvaille, "
			.. "dans la limite du plafond journalier « collection » de la boutique Gold.",
	})

	Settings.Register(M.TAB, {
		key = "gold_premiere", type = "bool", default = false,
		label = "Gold seulement à la première trouvaille",
		help = "Coché : un objet ne verse son Gold qu'une fois par personnage. Décoché : à chaque trouvaille.",
	})

	Settings.Register(M.TAB, {
		key = "atelier_distance", type = "number", default = 250, min = 64, max = 2000, decimals = 0, suffix = " u",
		label = "Distance de l'atelier",
		help = "Un joueur qui s'éloigne du PNJ qui lui a ouvert le menu des améliorations ne peut plus acheter.",
	})
end








M.PoidsDepart = { 60, 25, 11, 4, 1 }

if Settings then
	local depart = {}
	for i, nom in ipairs(RARETES) do depart[i] = { key = tostring(i), poids = M.PoidsDepart[i] or 0 } end

	Settings.Section(M.TAB, "raretes", "Raretés des collections",
		"La chance qu'un objet trouvé soit rare, pour les métiers qui tirent par rareté (chantier, éboueur, livreur).")

	Settings.Register(M.TAB, {
		key = "raretes", type = "rows", default = depart, depart = true, maxrows = 5, maxkey = 2,
		label = "Poids de tirage par rareté",
		help = "Plus le poids est haut, plus la rareté sort souvent ; il se partage entre les objets de cette rareté. "
			.. "0 : la rareté ne sort plus.",
		options = CLIENT and function()
			local out = {}
			for i, nom in ipairs(RARETES) do out[#out + 1] = { value = tostring(i), label = nom } end
			return out
		end or nil,
		columns = {
			{ key = "poids", label = "Poids", type = "number", min = 0, max = 1000, decimals = 0, default = 0 },
		},
	})
end

 
function M.PoidsRarete(rarete)
	rarete = math.floor(tonumber(rarete) or 1)

	local rows = Settings and Settings.Get(M.TAB, "raretes")

	for _, row in ipairs(istable(rows) and rows or {}) do
		if tonumber(row.key) == rarete then return math.max(0, tonumber(row.poids) or 0) end
	end

	return M.PoidsDepart[rarete] or 0
end

 
 
 
 
function M.TirerParRarete(liste, rareteDe)
	rareteDe = rareteDe or function(o) return o.rarete end

	local parRarete = {}
	for _, o in ipairs(liste) do
		local r = rareteDe(o) or 1
		parRarete[r] = (parRarete[r] or 0) + 1
	end

	local total, poids = 0, {}
	for i, o in ipairs(liste) do
		local r = rareteDe(o) or 1
		poids[i] = M.PoidsRarete(r) / parRarete[r]
		total = total + poids[i]
	end

	if total <= 0 then return nil end

	local tirage = math.Rand(0, total)
	for i, o in ipairs(liste) do
		tirage = tirage - poids[i]
		if tirage <= 0 and poids[i] > 0 then return o end
	end

	for i = #liste, 1, -1 do if poids[i] > 0 then return liste[i] end end
end

 
function M.Get(key, default)
	local v = Settings and Settings.Get(M.TAB, key)
	if v == nil then return default end
	return v
end

 
 
 

local function objKey(metier, id, champ) return ("c.%s.%s.%s"):format(metier, id, champ) end
local function outKey(metier, id, n, champ) return ("a.%s.%s.%d.%s"):format(metier, id, n, champ) end

 
 
 
hook.Remove("MRP.SettingsLoaded", "MRP.Metiers")

 
 
function M.Collection(metier, def)
	metier = cleanId(metier)
	if metier == "" or not istable(def) or not istable(def.objets) then
		return ErrorNoHalt("[mrp_metiers] collection invalide\n")
	end

	local col = {
		metier = metier,
		titre = isstring(def.titre) and def.titre or ("Carnet - " .. metier),
		couverture = isstring(def.couverture) and def.couverture or "bois",
		onglet = isstring(def.onglet) and def.onglet or M.TAB,
		records = istable(def.records) and def.records or {},
		objets = {}, index = {},
		 
		 
		 
		reglages = def.reglages ~= false,
	}

	 
	local Fx = MRP.Fx
	local angles = function(v) return Fx and Fx.AnglesModele and Fx.AnglesModele(v) or nil end
	local vue = function(v) return Fx and Fx.VueModele and Fx.VueModele(v) or nil end
	local defAngles, defVue = angles(def.modeleAngles), vue(def.modeleVue)

	for _, o in ipairs(def.objets) do
		local id = cleanId(o.id, 48)
		if id ~= "" and not col.index[id] then
			local obj = {
				id = id, nom = tostring(o.nom or id), description = isstring(o.description) and o.description or nil,
				rarete = math.Clamp(math.floor(tonumber(o.rarete) or 1), 1, 5),
				gold = math.max(0, tonumber(o.gold) or 0),
				prix = tonumber(o.prix) and math.max(0, math.floor(o.prix)) or nil,
				modele = isstring(o.modele) and o.modele or nil,
				icone = isstring(o.icone) and o.icone or nil,
				modeleAngles = angles(o.modeleAngles) or defAngles,
				modeleVue = vue(o.modeleVue) or defVue,
			}
			col.objets[#col.objets + 1] = obj
			col.index[id] = obj
		end
	end

	M.Collections[metier] = col

	if Settings and col.reglages then
		local tab = col.onglet
		if not Settings.Addons[tab] then Settings.Addon(tab, tab) end
		Settings.Section(tab, "col_" .. metier, col.titre .. " : rareté, Gold et prix",
			"Rareté (1 commun à 4 très rare), Gold versé à la trouvaille et prix de revente de chaque objet.")
		for _, o in ipairs(col.objets) do
			Settings.Register(tab, {
				key = objKey(metier, o.id, "r"), type = "number", default = o.rarete, min = 1, max = 5, decimals = 0,
				label = o.nom .. " : rareté",
				help = "1 commun, 2 peu commun, 3 rare, 4 très rare, 5 légendaire.",
			})
			Settings.Register(tab, {
				key = objKey(metier, o.id, "g"), type = "number", default = o.gold, min = 0, max = 1, decimals = 3,
				suffix = " G", label = o.nom .. " : Gold",
				help = "Gold versé quand on le trouve (0 : rien).",
			})
			if o.prix then
				Settings.Register(tab, {
					key = objKey(metier, o.id, "p"), type = "number", default = o.prix, min = 0, max = 100000,
					decimals = 0, suffix = " $", label = o.nom .. " : prix",
					help = "Ce que le PNJ paie pour cet objet.",
				})
			end
		end
	end

	return col
end

 
function M.Objet(metier, id)
	local col = M.Collections[metier]
	local o = col and col.index[id]
	if not o then return nil end
	local tab = col.onglet
	local out = table.Copy(o)
	if Settings and col.reglages then
		out.rarete = math.Clamp(math.floor(tonumber(Settings.Get(tab, objKey(metier, id, "r"))) or o.rarete), 1, 5)
		out.gold = math.max(0, tonumber(Settings.Get(tab, objKey(metier, id, "g"))) or o.gold)
		if o.prix then out.prix = math.max(0, math.floor(tonumber(Settings.Get(tab, objKey(metier, id, "p"))) or o.prix)) end
	end
	out.rareteNom = RARETES[out.rarete]
	return out
end

 
 
 

 
 
function M.Amelioration(metier, def)
	metier = cleanId(metier)
	local id = istable(def) and cleanId(def.id, 48) or ""
	if metier == "" or id == "" or not istable(def.niveaux) or #def.niveaux == 0 then
		return ErrorNoHalt("[mrp_metiers] amélioration invalide\n")
	end

	local list = M.Outils[metier] or { _ordre = {} }
	M.Outils[metier] = list

	local out = {
		id = id, metier = metier, nom = tostring(def.nom or id),
		description = isstring(def.description) and def.description or nil,
		icone = isstring(def.icone) and def.icone or "tool",
		onglet = isstring(def.onglet) and def.onglet or (M.Collections[metier] and M.Collections[metier].onglet) or M.TAB,
		 
		 
		requiert = istable(def.requiert) and def.requiert or nil,
		cacheValeur = def.cacheValeur == true or nil,    
		niveaux = {},
	}
	for n, lv in ipairs(def.niveaux) do
		out.niveaux[n] = {
			prix = math.max(0, math.floor(tonumber(lv.prix) or 0)),
			valeur = tonumber(lv.valeur) or 1,
			nom = isstring(lv.nom) and lv.nom or nil,
		}
	end

	if not list[id] then list._ordre[#list._ordre + 1] = id end
	list[id] = out

	if Settings then
		local tab = out.onglet
		Settings.Section(tab, "out_" .. metier .. "_" .. id, "Amélioration - " .. out.nom,
			"Prix de chaque niveau et ce qu'il change (multiplicateur, ou valeur propre au métier).")
		for n, lv in ipairs(out.niveaux) do
			Settings.Register(tab, {
				key = outKey(metier, id, n, "p"), type = "number", default = lv.prix, min = 0, max = 1000000,
				decimals = 0, suffix = " $", label = ("%s - niveau %d - prix"):format(out.nom, n),
			})
			Settings.Register(tab, {
				key = outKey(metier, id, n, "v"), type = "number", default = lv.valeur, min = 0, max = 100,
				decimals = 2, label = ("%s - niveau %d - valeur"):format(out.nom, n),
			})
		end
	end

	return out
end

 
function M.OutilsDe(metier)
	local list = M.Outils[metier]
	local out = {}
	if not list then return out end
	for _, id in ipairs(list._ordre) do out[#out + 1] = list[id] end
	return out
end

 
function M.Palier(metier, id, n)
	local o = M.Outils[metier] and M.Outils[metier][id]
	local lv = o and o.niveaux[n]
	if not lv then return nil end
	local tab = o.onglet
	local prix, valeur = lv.prix, lv.valeur
	if Settings then
		prix = math.max(0, math.floor(tonumber(Settings.Get(tab, outKey(metier, id, n, "p"))) or prix))
		valeur = tonumber(Settings.Get(tab, outKey(metier, id, n, "v"))) or valeur
	end
	return { prix = prix, valeur = valeur, nom = lv.nom }
end

 
function M.Mesures(metier, mesures)
	local col = M.Collections[metier]
	if not istable(mesures) then return "" end
	local parts = {}
	local seen = {}
	for _, r in ipairs(col and col.records or {}) do
		local v = tonumber(mesures[r.cle])
		if v then
			seen[r.cle] = true
			local txt = (math.floor(v) == v) and tostring(v) or string.gsub(string.format("%.1f", v), "%.", ",")
			parts[#parts + 1] = txt .. (r.unite and (" " .. r.unite) or "")
		end
	end
	return table.concat(parts, " - ")
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

M.Bureaux = M.Bureaux or {}    

function M.Bureau(metier, def)
	metier = cleanId(metier)
	if metier == "" or not istable(def) then return ErrorNoHalt("[mrp_metiers] bureau invalide\n") end

	local b = M.Bureaux[metier] or { metier = metier }
	for k, v in pairs(def) do b[k] = v end
	b.metier = metier
	M.Bureaux[metier] = b
	return b
end

 
function M.BureauDe(ply)
	if not IsValid(ply) then return nil end
	for metier, b in SortedPairs(M.Bureaux) do
		if isfunction(b.equipe) then
			local ok, res = pcall(b.equipe, ply)
			if ok and res then return metier, b end
		end
	end
end

 
function M.BureauActionDef(metier, id)
	local b = M.Bureaux[metier]
	for _, a in ipairs(b and b.actions or {}) do
		if a.id == id then return a end
	end
end

