-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/sh_job.lua














local L = MRP_Livreur

L.JobName = "Livreur"
L.JobDescription = [[Vous livrez les colis de Rockford Parcel Service aux habitants de la ville.
			Au dépôt, prenez votre fourgon : les colis sont chargés, les adresses s'affichent sur votre téléphone.
			Arrivé devant la maison, clic droit près du fourgon pour prendre un colis, puis tenez le clic gauche et lancez-le sur le perron. Pile sur le paillasson, la prime monte. Trop fort, il casse.
			Le client sort le récupérer, et laisse parfois un pourboire. De temps en temps, un colis mystère n'a pas de destinataire : il est pour vous.
			Seul ou à deux. Améliorez votre fourgon et votre visée au dépôt.]]

local function giveColis(job)
	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, L.SwepClass) then table.insert(job.weapons, L.SwepClass) end
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

 
 
local function declare()
	if not DarkRP or not DarkRP.createJob or not DarkRP.getJobByCommand then return end

	local existing, index = DarkRP.getJobByCommand(L.JobCommand)
	if existing then
		TEAM_LIVREUR = index
		return giveColis(existing)
	end

	TEAM_LIVREUR = declarer("TEAM_LIVREUR", {
		name = L.JobName,
		 
		 
		color = Color(196, 140, 84, 255),
		model = {
			"models/player/Group01/male_04.mdl",
			"models/player/Group01/male_08.mdl",
			"models/player/Group01/female_01.mdl",
			"models/player/Group01/female_06.mdl",
		},
		description = L.JobDescription,
		weapons = { L.SwepClass },
		command = L.JobCommand,
		max = 6,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 70,  
	})
end

hook.Add("loadCustomDarkRPItems", "MRP_Livreur.Job", declare)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(L.JobCommand)
	if job then giveColis(job) end
end

