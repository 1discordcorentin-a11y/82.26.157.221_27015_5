-- oink.industries
-- lua source: addons/mrp_liasses/lua/mrp_liasses/sh_liasses.lua







MRP_Liasses = MRP_Liasses or {}

local L = MRP_Liasses

L.ID = "mrp_liasses"

 
 
 
 
 
 
L.Paliers = nil

L.DossierModeles = "models/modernlyrp/argent/"

local DEPART = {
	{ key = "models/modernlyrp/argent/liasses.mdl", actif = true, seuil = 5000 },
	{ key = "models/modernlyrp/argent/paquet_filme.mdl", actif = true, seuil = 50000 },
	{ key = "models/modernlyrp/argent/mallette.mdl", actif = true, seuil = 250000 },
}

 
local ANCIENS = { "seuil_liasses", "seuil_paquet", "seuil_mallette" }

local function reglage(key)
	if MRP.Settings and MRP.Settings.Get then return MRP.Settings.Get(L.ID, key) end
end

function L.Actif()
	local v = reglage("actif")

	if v == nil then return true end

	return tobool(v)
end

 
 
local function modeleValide(m)
	if not isstring(m) or not string.EndsWith(m, ".mdl") then return false end
	if SERVER and util.IsValidModel and not util.IsValidModel(m) then return false end

	return true
end

 
function L.PaliersActifs()
	local out = {}

	for _, r in ipairs(istable(reglage("paliers")) and reglage("paliers") or DEPART) do
		local seuil = tonumber(r.seuil)

		if r.actif ~= false and seuil and modeleValide(r.key) then
			out[#out + 1] = { model = r.key, seuil = seuil }
		end
	end

	table.sort(out, function(a, b) return a.seuil < b.seuil end)

	return out
end

 
function L.Modele(somme)
	if not L.Actif() then return nil end

	somme = tonumber(somme) or 0

	local choix

	for _, p in ipairs(L.PaliersActifs()) do
		if somme > p.seuil then choix = p.model end
	end

	return choix
end

if not MRP.Settings then return end

MRP.Settings.Addon(L.ID, "Argent au sol",
	"Le tas de billets prend la forme de la somme posée par terre.", "money")

MRP.Settings.Register(L.ID, {
	key = "actif", type = "bool", default = true,
	label = "Modèle selon la somme",
	help = "Décoché, tout l'argent posé au sol reprend le petit tas de billets.",
})

 
 
local function nomModele(chemin)
	local nom = string.StripExtension(string.GetFileFromFilename(chemin)):gsub("_", " ")

	return nom:sub(1, 1):upper() .. nom:sub(2)
end

MRP.Settings.Register(L.ID, {
	key = "paliers", type = "rows", default = DEPART, depart = true, maxrows = 12, maxkey = 96, lowerkey = true,
	label = "Paliers de l'argent au sol",
	help = "Un modèle par ligne : une somme strictement supérieure à son seuil prend ce modèle. "
		.. "L'ordre des lignes ne compte pas, le plus gros seuil dépassé l'emporte. En dessous du plus petit, "
		.. "le petit tas de billets habituel.",
	addlabel = "Ajouter un modèle…",
	allowfree = true,
	keylabel = "… ou saisir le chemin d'un autre modèle (models/….mdl), puis Entrée",
	options = CLIENT and function()
		local out = {}
		for _, f in ipairs((file.Find(L.DossierModeles .. "*.mdl", "GAME"))) do
			local chemin = string.lower(L.DossierModeles .. f)
			out[#out + 1] = { value = chemin, label = nomModele(chemin) }
		end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "seuil", label = "Au-delà de", type = "number", min = 1, max = 100000000, decimals = 0, default = 5000, suffix = " $" },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for i, r in ipairs(DEPART) do
			local v = tonumber(ancien(ANCIENS[i]))
			if v then vu = true end
			out[#out + 1] = { key = r.key, actif = true, seuil = v or r.seuil }
		end
		return vu and out or nil
	end,
})

