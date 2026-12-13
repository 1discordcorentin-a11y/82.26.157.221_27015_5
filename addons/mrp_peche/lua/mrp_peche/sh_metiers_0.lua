-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_metiers.lua














local P = MRP_Peche






function P.DeclarerCarnet(force)
	local api = MRP.Metiers
	if not (api and api.Collection) then return end

	local objets, sig = {}, {}
	for _, e in ipairs(P.Especes) do
		if e.collection then
			local m = P.ModeleEspece(e)
			objets[#objets + 1] = {
				id = e.id, nom = e.nom, rarete = e.rarete, gold = e.gold, prix = e.prix,
				modele = m, description = e.description ~= "" and e.description or nil,
				 
				modeleAngles = Angle(0, 0, e.roulis or 0),
			}
			sig[#sig + 1] = table.concat({ e.id, e.nom, e.rarete, e.gold, e.prix, m, e.roulis or 0, e.description }, ":")
		end
	end
	sig = table.concat(sig, "|")
	if not force and sig == P.CarnetSignature then return end
	P.CarnetSignature = sig

	api.Collection(P.Metier, {
		titre = "Carnet de pêche", couverture = "bois", onglet = P.SettingsID or "mrp_peche",
		records = { { cle = "taille", nom = "Taille", unite = "cm" }, { cle = "poids", nom = "Poids", unite = "kg" } },
		objets = objets, modeleVue = "profil", reglages = false,
	})
end

hook.Add("MRP_Peche.Catalogue", "MRP_Peche.Carnet", function()
	if P.MetiersDeclared then P.DeclarerCarnet() end
end)

function P.DeclareMetiers()
	local api = MRP.Metiers
	if not api then return false end

	P.DeclarerCarnet(true)

	if api.Amelioration then
		for _, a in ipairs(P.Ameliorations) do
			api.Amelioration(P.Metier, { id = a.id, nom = a.nom, description = a.desc, icone = a.icone,
				niveaux = table.Copy(a.niveaux) })
		end
	end

	 
	 
	 
	if api.Bureau then
		api.Bureau(P.Metier, {
			titre = "Pêcheur", icone = "food", sousTitre = "Pêche en eau douce et en mer",
			equipe = function(ply) return TEAM_PECHEUR ~= nil and ply:Team() == TEAM_PECHEUR end,
			 
			 
			ameliorations = false,
			onglets = { {
				id = "atelier", label = "Améliorations", icon = "tool",
				build = function(body) if P.ConstruireAtelier then return P.ConstruireAtelier(body) end end,
				onShow = function() if api.DemanderBureau then api.DemanderBureau(P.Metier) end end,
			} },
		})
	end

	P.MetiersDeclared = true
	return true
end

 
function P.PrixEspece(e)
	return e and e.prix or 0
end

P.DeclareMetiers()
hook.Add("Initialize", "MRP_Peche.Metiers", function() P.DeclareMetiers() end)
hook.Add("MRP.Metiers.Pret", "MRP_Peche.Metiers", function() P.DeclareMetiers() end)

