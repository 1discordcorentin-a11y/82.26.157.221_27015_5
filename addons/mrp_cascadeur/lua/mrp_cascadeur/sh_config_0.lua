-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/sh_config.lua








local B = MRP_Cascadeur

B.Privilege = "mrp_cascadeur_manage"
B.JobCommand = "fraudeur"
B.CarnetClass = "mrp_cascadeur_carnet"

B.Classes = {
	insurer = "mrp_cascadeur_assureur",
}

 
B.Models = {
	insurer = "models/player/magnusson.mdl",
}

B.InsurerName = "Prévoyance Rockford"

 
B.U2M = 0.01905
B.U2KMH = 0.06858

 
 
 
 

B.Kinds = {
	vehicle = { name = "Accident de la circulation", short = "Percuté",  icon = "target" },
	moto    = { name = "Accident de deux-roues",     short = "Éjecté",   icon = "gauge" },
	fall    = { name = "Chute de hauteur",           short = "Chute",    icon = "arrowdown" },
	dive    = { name = "Glissade",                   short = "Glissade", icon = "warning" },
}

 
 
 

B.Lines = {
	low = {
		"« Hmm. Vous avez trébuché. Je note. »",
		"« C'est tout ? Ma grand-mère tombe plus fort que ça. »",
		"« Une égratignure. Je vous fais un chèque, ne le dépensez pas d'un coup. »",
	},
	mid = {
		"« Trois tonneaux. Je vois. Signez ici. »",
		"« Le rapport dit que vous avez traversé la rue sans toucher le sol. Intéressant. »",
		"« Le médecin parle de miracle. Moi, je parle de dossier. »",
	},
	high = {
		"« ... Je n'avais jamais vu ça. Je vais devoir m'asseoir. »",
		"« Vous avez atterri sur un autre quartier. La compagnie est impressionnée, et inquiète. »",
		"« Mon supérieur veut une photo de vous. Pour le mur. »",
	},
	refused = {
		"« Encore vous. Encore au même endroit. Non. »",
		"« Le service fraude a votre photo, vous savez. »",
		"« Pas de témoin, pas de chèque. Bonne journée. »",
	},
	blacklist = "« Votre dossier part au service fraude. Ne revenez pas avant un moment. »",
	nothing = "« Vous n'avez rien à déclarer. Revenez avec un sinistre. »",
}

 
 
 

function B.IsStuntman(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == B.JobCommand
end

 
function B.FlightRagdoll(ply)
	local rag = IsValid(ply) and ply:GetNW2Entity("mrpCascadeRag") or NULL
	return IsValid(rag) and rag or nil
end

 
 
 
 
 
 
 
 

local function declareBureau()
	local M = MRP and MRP.Metiers
	if not (M and M.Bureau) then return end
	M.Bureau("fraudeur", {
		titre = "Fraudeur à l'assurance", icone = "shield", sousTitre = "Mes dossiers",
		equipe = function(ply) return B.IsStuntman(ply) end,
	})
end

hook.Add("Initialize", "MRP_Cascadeur.Bureau", declareBureau)
if MRP and MRP.Metiers and MRP.Metiers.Pret then declareBureau() end

