-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_bureau.lua




















local B = MRP_Bucheron

B.Outils = {
	{ id = "hachette", nom = "Hachette", icone = "tool",
	  description = "L'outil de départ. Chaque niveau coupe plus vite.",
	  niveaux = {
		{ nom = "Hachette affûtée", prix = 4000, valeur = 0.45 },
		{ nom = "Manche long", prix = 10000, valeur = 0.55 },
	  } },
	{ id = "hache", nom = "Hache", icone = "tool",
	  description = "Plus lourde, elle mord plus profond. S'achète hachette au maximum.",
	  requiert = { id = "hachette" },
	  niveaux = {
		{ nom = "Hache de bûcheron", prix = 18000, valeur = 0.70 },
		{ nom = "Fer forgé", prix = 28000, valeur = 0.85 },
	  } },
	{ id = "tronconneuse", nom = "Tronçonneuse", icone = "gauge",
	  description = "Clic tenu, la lame tourne. S'achète hache au maximum.",
	  requiert = { id = "hache" },
	  niveaux = {
		{ nom = "Tronçonneuse", prix = 45000, valeur = 1.00 },
		{ nom = "Chaîne neuve", prix = 40000, valeur = 1.20 },
		{ nom = "Moteur gonflé", prix = 60000, valeur = 1.40 },
	  } },
}

local function bureauActions()
	local out = {}
	for _, def in ipairs(B.Actions.depot or {}) do
		out[#out + 1] = {
			id = def.id, label = def.label, icon = def.icon, tone = def.tone,
			enabled = function(ply) return (def.ready(nil, ply)) == true end,
			why = function(ply) return select(2, def.ready(nil, ply)) end,
		}
	end
	return out
end

function B.RegisterBureau()
	if B.BureauRegistered then return true end
	local M = MRP and MRP.Metiers
	if not (M and M.Bureau and M.Amelioration) then return false end

	local id = B.CarnetID or "bucheron"
	for _, o in ipairs(B.Outils) do
		M.Amelioration(id, table.Copy(o))
	end

	M.Bureau(id, {
		titre = "Bûcheron", icone = "tool", sousTitre = "Exploitation forestière",
		equipe = function(ply) return B.IsLumberjack(ply) end,
		actions = bureauActions(),
	})

	B.BureauRegistered = true
	return true
end

if not B.RegisterBureau() then
	hook.Add("InitPostEntity", "MRP_Bucheron.Bureau.Sh", function() B.RegisterBureau() end)
	hook.Add("MRP.Metiers.Pret", "MRP_Bucheron.Bureau.Sh", function() B.RegisterBureau() end)
end

