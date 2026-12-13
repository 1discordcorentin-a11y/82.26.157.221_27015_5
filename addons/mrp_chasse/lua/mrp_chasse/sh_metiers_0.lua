-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_metiers.lua













local C = MRP_Chasse






function C.DeclarerCarnet(force)
	local M = MRP.Metiers
	if not (M and M.Collection) then return end
	local objets = C.CarnetObjets()
	local sig = {}
	for _, o in ipairs(objets) do sig[#sig + 1] = o.id .. ":" .. o.nom .. ":" .. o.rarete .. ":" .. tostring(o.modele) end
	sig = table.concat(sig, "|")
	if not force and sig == C.CarnetSignature then return end
	C.CarnetSignature = sig

	M.Collection(C.Metier, {
		titre = "Carnet de chasse", couverture = "bois", onglet = C.ID,
		records = { { cle = "poids", nom = "Poids", unite = "kg" }, { cle = "taille", nom = "Taille", unite = "cm" } },
		objets = objets,
	})
end

hook.Add("MRP_Chasse.Catalogue", "MRP_Chasse.Carnet", function()
	if C.MetiersDeclares then C.DeclarerCarnet() end
end)

function C.DeclarerMetiers()
	 
	 
	 
	if C.MetiersDeclares == 4 then return true end

	local M = MRP.Metiers
	if not (M and M.Collection and M.Amelioration) then return false end

	C.DeclarerCarnet(true)

	 
	 
	C.ToutesAmeliorationsCache = C.ToutesAmeliorations()
	 
	 
	for _, d in ipairs(C.ToutesAmeliorationsCache) do
		local f = d.fusil and C.FusilParId[d.fusil]
		M.Amelioration(C.Metier, { id = d.id, nom = d.nom, icone = d.icone, description = d.description, niveaux = d.niveaux,
			requiert = (f and f.prix > 0) and { id = C.AchatId(f), niveau = 1 } or nil,
			cacheValeur = d.achat ~= nil })
	end

	 
	 
	if M.Bureau then
		M.Bureau(C.Metier, {
			titre = "Chasseur", icone = "target", sousTitre = "Chasse au gibier",
			equipe = function(ply) return C.IsHunter(ply) end,
			ameliorations = false,    
			actions = {
				{ id = "etabli", label = "Établi du fusil", icon = "tool", tone = "success",
				  client = function() if C.OuvrirEtabliClient then C.OuvrirEtabliClient(NULL) end end },
				{ id = "trophees", label = "Salle des trophées", icon = "star" },
				{ id = "encyclopedie", label = "Encyclopédie du gibier", icon = "info",
				  client = function() if C.OuvrirEncyclopedie then C.OuvrirEncyclopedie() end end },
			},
		})
	end

	C.MetiersDeclares = 4
	return true
end

if not C.DeclarerMetiers() then
	 
	hook.Add("MRP.Metiers.Pret", "MRP_Chasse.Metiers", function() C.DeclarerMetiers() end)
	hook.Add("InitPostEntity", "MRP_Chasse.Metiers", function() C.DeclarerMetiers() end)
end

 
function C.Amelio(ply, id)
	local M = MRP.Metiers
	if not (SERVER and M and M.Valeur and IsValid(ply)) then return 1 end

	local ok, v = pcall(M.Valeur, ply, C.Metier, id)
	v = ok and tonumber(v) or 1

	return (v and v > 0) and v or 1
end

