-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/sh_job.lua














local B = MRP_Cascadeur

B.JobName = "Fraudeur à l'assurance"
B.JobDescription = [[Vous vous jetez sous les voitures, vous tombez des toits, vous ratez vos virages en moto. Exprès. Puis vous encaissez l'assurance.
			Carnet de constats en main, vous êtes assuré : une voiture qui vous percute, une chute de toit ou de moto vous envoie voler au lieu de vous blesser gravement.
			Plus l'accident est spectaculaire (vitesse, hauteur, distance, tonneaux), plus la prime monte. Les témoins comptent, le chauffeur aussi.
			Déclarez vos sinistres à l'assureur. Toujours au même endroit, toujours sans témoin : le service fraude finira par s'intéresser à vous.]]

 
 
 
 
function B.PeutPrendre(ply)
	return IsValid(ply) and MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) == true or false
end

local function giveCarnet(job)
	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, B.CarnetClass) then table.insert(job.weapons, B.CarnetClass) end
end








local function declare()
	if not DarkRP or not DarkRP.createJob or not DarkRP.getJobByCommand then return end

	local existing, index = DarkRP.getJobByCommand(B.JobCommand)
	if existing then
		TEAM_FRAUDEUR = index
		return giveCarnet(existing)
	end

	local def = {
		name = B.JobName,
		 
		 
		color = Color(237, 120, 60, 255),
		model = {
			"models/player/Group01/male_03.mdl",
			"models/player/Group01/male_09.mdl",
			"models/player/Group01/female_02.mdl",
		},
		description = B.JobDescription,
		weapons = { B.CarnetClass },
		command = B.JobCommand,
		max = 4,
		salary = 120,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,  
		category = "Emplois",  
		sortOrder = 10,
		mrp = { ultra = true },
	}

	 
	 
	 
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then
		TEAM_FRAUDEUR = MRP.Jobs.Declarer("TEAM_FRAUDEUR", def)
		return
	end

	 
	def.mrp = nil
	def.customCheck = function(ply) return B.PeutPrendre(ply) end
	def.CustomCheckFailMsg = "Métier réservé à l'Ultra."
	TEAM_FRAUDEUR = DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_Cascadeur.Job", declare)

