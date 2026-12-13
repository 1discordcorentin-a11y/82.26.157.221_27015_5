-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/sh_metiers.lua

















local L = MRP_Livreur

function L.HasMetiers()
	return MRP ~= nil and MRP.Metiers ~= nil and isfunction(MRP.Metiers.Collection)
end

local DEFAULTS = {
	fourgon = { icone = "box", niveaux = { { prix = 25000, valeur = 9 }, { prix = 70000, valeur = 12 } } },
	visee = { icone = "target", niveaux = { { prix = 12000, valeur = 1.15 }, { prix = 35000, valeur = 1.3 }, { prix = 80000, valeur = 1.45 } } },
}

function L.MaxLevel(id) return #DEFAULTS[id].niveaux end

function L.DeclareMetiers()
	if not L.HasMetiers() then return false end

	local objets = {}
	for _, m in ipairs(L.Mysteres) do
		objets[#objets + 1] = {
			id = m.id, nom = m.nom, rarete = m.rarete, gold = m.gold, prix = m.prime,
			modele = L.MystereModel(m), description = m.desc,
		}
	end

	MRP.Metiers.Collection(L.Metier, {
		titre = "Colis mystères",
		couverture = "cuir",
		onglet = L.ID,
		objets = objets,
	})

	for id, a in pairs(L.Ameliorations) do
		MRP.Metiers.Amelioration(L.Metier, {
			id = id, nom = a.nom, icone = DEFAULTS[id].icone, description = a.desc,
			niveaux = table.Copy(DEFAULTS[id].niveaux),
		})
	end

	 
	 
	 
	if MRP.Metiers.Bureau then
		MRP.Metiers.Bureau(L.Metier, {
			titre = "Livreur", icone = "box", sousTitre = L.DepotName,
			equipe = function(ply) return L.IsLivreur(ply) end,
		})
	end

	L.MetiersDeclared = true
	return true
end

 
 
hook.Add("Initialize", "MRP_Livreur.Metiers", function() L.DeclareMetiers() end)
 
if L.HasMetiers() then L.DeclareMetiers() end

 
 
 
 
 
 
 
 
 

local function registerDepot()
	if not (MRP.Vendor and isfunction(MRP.Vendor.Register)) then return end

	MRP.Vendor.Register(L.VendorType, {
		label = "Dépôt (livreurs)",
		icon = "box",
		defaultTitle = L.DepotName,
		model = "models/mrp/character/corps/homme_v1.mdl",
		models = { "models/mrp/character/corps/homme_v1.mdl", "models/mrp/character/corps/femme_v2.mdl" },
		tab = L.ID,
		robbable = false,
		dress = true,

		onOpen = SERVER and function(ply, npc) L.OuvrirDepot(ply, npc) end or nil,

		describe = CLIENT and function(plate)
			if not L.IsLivreur(LocalPlayer()) then
				plate.subtitle = "Colis et livraisons"
				return
			end
			local key = MRP.Keys.Bind("+use")
			plate.subtitle = (L.State and L.State.active) and ("%s : recharger ou rendre le fourgon"):format(key)
				or ("%s : prendre une tournée"):format(key)
		end or nil,
	})

	if MRP.PNJ and MRP.PNJ.ParVendeur then MRP.PNJ.ParVendeur[L.VendorType] = "comptoir" end
end

registerDepot()
hook.Add("MRP.VendorLoaded", "MRP_Livreur.Depot", registerDepot)

 
 
 

 
function L.Niveau(ply, id)
	if not IsValid(ply) then return 0 end
	if CLIENT then return ply:GetNW2Int("mrpLiv_" .. id, 0) end

	if L.HasMetiers() and isfunction(MRP.Metiers.Niveau) then
		local ok, n = pcall(MRP.Metiers.Niveau, ply, L.Metier, id)
		if ok and tonumber(n) then return math.max(0, math.floor(n)) end
	end
	return 0
end

 
function L.Palier(id, n)
	if n <= 0 or not (L.HasMetiers() and isfunction(MRP.Metiers.Palier)) then return nil end
	local ok, p = pcall(MRP.Metiers.Palier, L.Metier, id, n)
	if ok and istable(p) then return tonumber(p.valeur) end
	return nil
end

 
function L.PrixObjet(id)
	if L.HasMetiers() and isfunction(MRP.Metiers.Objet) then
		local ok, o = pcall(MRP.Metiers.Objet, L.Metier, id)
		if ok and istable(o) and tonumber(o.prix) then return tonumber(o.prix) end
	end
	local m = L.MystereById[id]
	return m and m.prime or 0
end

 
function L.VanFor(ply)
	local lvl = math.Clamp(L.Niveau(ply, "fourgon"), 0, L.MaxLevel("fourgon"))
	local class = L.VanClass(lvl)
	local capacity = L.Int("capacity_0")
	local v = L.Palier("fourgon", lvl)
	if v then capacity = math.Clamp(math.floor(v), 1, 30) end
	return class, capacity, lvl
end

 
function L.Visee(ply)
	local lvl = math.Clamp(L.Niveau(ply, "visee"), 0, L.MaxLevel("visee"))
	local arc = math.Clamp((L.Num("arc_base") + lvl * L.Num("visee_arc")) / 100, 0.05, 1)
	local mult = math.Clamp(L.Palier("visee", lvl) or 1, 1, 5)
	return arc, mult, lvl
end

