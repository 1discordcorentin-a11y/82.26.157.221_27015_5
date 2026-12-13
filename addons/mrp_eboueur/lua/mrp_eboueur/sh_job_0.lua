-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/sh_job.lua













local E = MRP_Eboueur

E.JobName = "Éboueur"
E.JobDescription = [[Vous ramassez les poubelles de Rockford au volant du camion-poubelle de la ville.
			Sortez le camion auprès du chef de dépôt, suivez votre tournée : attrapez un sac au conteneur, tenez le clic pour viser et lancez-le dans la benne. Les paniers d'affilée font monter le combo.
			Benne pleine ou tournée finie, rentrez au dépôt et videz la benne d'un geste : c'est là que vous êtes payé.
			Un sac qui brille cache un objet perdu : il rejoint votre carnet. À deux, la paie est meilleure.]]

local function giveGloves(job)
	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, E.Classes.gants) then table.insert(job.weapons, E.Classes.gants) end
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end





local function declare()
	if not DarkRP or not DarkRP.createJob or not DarkRP.getJobByCommand then return end

	local existing, index = DarkRP.getJobByCommand(E.JobCommand)
	if existing then
		TEAM_EBOUEUR = index
		return giveGloves(existing)
	end

	TEAM_EBOUEUR = declarer("TEAM_EBOUEUR", {
		name = E.JobName,
		 
		 
		color = Color(96, 168, 92, 255),
		model = {
			 
			 
			"models/mrp/character/corps/homme_v1.mdl",
			"models/mrp/character/corps/femme_v2.mdl",
		},
		description = E.JobDescription,
		weapons = { E.Classes.gants },
		command = E.JobCommand,
		max = 6,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 60,  
	})
end

hook.Add("loadCustomDarkRPItems", "MRP_Eboueur.Job", declare)

if DarkRP and DarkRP.getJobByCommand and DarkRP.getJobByCommand(E.JobCommand) then declare() end

 
function E.IsEboueur(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if E.TestPlayers and E.TestPlayers[ply] then return true end
	return TEAM_EBOUEUR ~= nil and ply:Team() == TEAM_EBOUEUR
end

