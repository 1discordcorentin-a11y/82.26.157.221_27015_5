-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/mrp_deratiseur/sh_metiers.lua












local B = MRP_Deratiseur

 
 
local GOLD = { rat_labo = 0.005, albinos = 0.03 }  

 
 
B.Upgrades = {
	{
		id = "pulve", nom = "Pulvérisateur", icone = "gauge",
		desc = "Jet plus long et plus concentré : les cafards tombent plus vite.",
		niveaux = {
			{ prix = 6000,  valeur = 1.2 },
			{ prix = 18000, valeur = 1.45 },
			{ prix = 45000, valeur = 1.75 },
		},
	},
	{
		id = "pieges", nom = "Pièges", icone = "box",
		desc = "Une tapette de plus posée en même temps, à chaque niveau.",
		niveaux = {
			{ prix = 4000,  valeur = 1 },
			{ prix = 12000, valeur = 2 },
			{ prix = 30000, valeur = 3 },
		},
	},
}

local function declare()
	if B.MetiersDeclared then return true end
	if not (MRP and MRP.Metiers and MRP.Metiers.Collection and MRP.Metiers.Amelioration) then return false end

	local objets = {}
	for _, s in ipairs(B.Species) do
		objets[#objets + 1] = {
			id = s.id, nom = s.nom, rarete = s.rarete, gold = GOLD[s.id] or 0,
			modele = B.SpeciesModel and B.SpeciesModel(s.id) or s.model,
			 
			skin = s.skins and s.skins[1] or 0,
			description = s.desc,
		}
	end

	MRP.Metiers.Collection(B.MetierID, {
		titre = "Carnet du dératiseur", couverture = "bois",
		 
		 
		onglet = "mrp_deratiseur",
		records = { { cle = "taille", nom = "Taille", unite = "cm" } },
		objets = objets,
	})

	for _, u in ipairs(B.Upgrades) do
		MRP.Metiers.Amelioration(B.MetierID, { id = u.id, nom = u.nom, icone = u.icone, description = u.desc, niveaux = u.niveaux })
	end

	 
	 
	if MRP.Metiers.Bureau then
		MRP.Metiers.Bureau(B.MetierID, {
			titre = "Dératiseur", icone = "target", sousTitre = B.Company,
			equipe = function(ply) return B.IsExterminator(ply) end,
			actions = {
				{ id = "intervention", label = "Prendre une intervention", icon = "target", tone = "success",
				  enabled = function() return not (CLIENT and B.State ~= nil) end,
				  why = function() return "Vous avez déjà une intervention en cours." end },
			},
		})
	end

	B.MetiersDeclared = true
	return true
end

B.DeclareMetiers = declare

if not declare() then
	 
	 
	hook.Add("Initialize", "MRP_Deratiseur.Metiers", function() declare() end)
	hook.Add("InitPostEntity", "MRP_Deratiseur.Metiers", function() declare() end)
end

 
 
 

function B.UpgradeLevel(ply, id)
	if MRP.Metiers and MRP.Metiers.Niveau then
		return tonumber(MRP.Metiers.Niveau(ply, B.MetierID, id)) or 0
	end
	return 0
end

function B.UpgradeValue(ply, id)
	if MRP.Metiers and MRP.Metiers.Valeur then
		return tonumber(MRP.Metiers.Valeur(ply, B.MetierID, id)) or 1
	end
	return 1
end

function B.UpgradeDef(id)
	for _, u in ipairs(B.Upgrades) do
		if u.id == id then return u end
	end
end

 
function B.SprayMult(ply) return math.max(1, B.UpgradeValue(ply, "pulve")) end

 
 
function B.TrapCount(ply)
	return math.max(1, B.Int("traps_max") + B.UpgradeLevel(ply, "pieges"))
end

