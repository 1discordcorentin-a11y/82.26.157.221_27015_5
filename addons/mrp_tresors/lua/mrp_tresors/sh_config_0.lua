-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/sh_config.lua








local B = MRP_Tresors

B.ID = "tresors"                        
B.Privilege = "mrp_tresors_manage"
B.JobCommand = "tresors"
B.Tag = "@@S14@@"                        

B.Classes = {
	detector = "mrp_tresors_detecteur",
	shovel = "mrp_tresors_pelle",
	dealer = "mrp_tresors_antiquaire",
}

B.PoseKinds = {
	dealer = "tresors.antiquaire",
	site = "tresors.site",
}

 
 
 
 
 
 
 

local FINAL = "models/modernlyrp/metiers/tresors/"

B.ModelPaths = {
	 
	detector   = { FINAL .. "v2/detecteur.mdl" },
	dealer     = { "models/mrp/character/corps/homme_v1.mdl", "models/mrp/character/corps/femme_v2.mdl" },
}

 
function B.Model(key)
	local p = B.ModelPaths[key]
	if not p then return "models/error.mdl" end
	for _, path in ipairs(p) do
		if file.Exists(path, "GAME") then return path end
	end
	return p[1]
end

 
 
 
 
 

B.Finds = {
	{ id = "capsule", nom = "Capsule de soda",       rarete = 1, depth = 1,
	  sous_titre = "Une marque de Rockford disparue en 1971.",
	  modele = FINAL .. "capsule.mdl" },
	{ id = "cle",     nom = "Clé rouillée",          rarete = 1, depth = 1,
	  sous_titre = "Elle ouvrait quelque chose. Quoi, mystère.",
	  modele = FINAL .. "cle.mdl" },
	{ id = "boucle",  nom = "Boucle de ceinturon",   rarete = 2, depth = 1,
	  sous_titre = "Laiton gravé, cavalerie de l'Illinois.",
	  modele = FINAL .. "boucle.mdl" },
	{ id = "montre",  nom = "Montre à gousset",      rarete = 2, depth = 2,
	  sous_titre = "Arrêtée à 4 h 12. Elle ne repart pas.",
	  modele = FINAL .. "montre.mdl" },
	{ id = "bague",   nom = "Bague en argent",       rarete = 3, depth = 2,
	  sous_titre = "Des initiales à l'intérieur : « E. & M. »",
	  modele = FINAL .. "bague.mdl" },
	{ id = "piece",   nom = "Pièce d'or de 1854",    rarete = 4, depth = 3,
	  sous_titre = "Un double eagle de la ruée vers l'or. Introuvable.",
	  modele = FINAL .. "piece_or.mdl" },
}

B.FindsById = {}
for i, f in ipairs(B.Finds) do
	f.index = i
	B.FindsById[f.id] = f
end

function B.FindModel(f)
	return f and f.modele or "models/error.mdl"
end

B.RarityNames = { "Commune", "Peu commune", "Rare", "Très rare" }

 
 
 

function B.IsHunter(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == B.JobCommand
end

 
B.DepthNames = { "en surface", "à mi-profondeur", "en profondeur" }

