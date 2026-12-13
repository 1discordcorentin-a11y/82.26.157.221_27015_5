-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_job.lua














local C = MRP_Chasse

 
 
local function giveRifle(job)
	job.weapons = job.weapons or {}
	for _, w in ipairs({ C.Classes.couteau, C.Classes.trompe, C.Classes.jumelles }) do
		if not table.HasValue(job.weapons, w) then table.insert(job.weapons, w) end
	end
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_Chasse.Job", function()
	if C.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	C.JobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(C.JobCommand)
	if existing then return giveRifle(existing) end

	TEAM_CHASSEUR = declarer("TEAM_CHASSEUR", {
		name = "Chasseur",
		 
		 
		color = Color(96, 112, 64, 255),
		model = {
			"models/player/Group01/male_03.mdl",
			"models/player/Group01/male_09.mdl",
			"models/player/Group01/female_02.mdl",
		},
		description = [[Vous chassez le gibier dans les bois autour de Rockford, licence en poche.
			Votre fusil ne tire que dans une zone de chasse, et ne blesse que les animaux. Approchez à couvert, visez accroupi ou allongé, retenez votre souffle ({touche:+speed}) avant de tirer. Fusil chargé, la touche de rechargement ({touche:+reload}) souffle dans l'appeau.
			Au couteau, dépecez l'animal abattu : la viande, la peau, et la tête du gros gibier pour votre salle des trophées.
			Revendez viande et peaux au comptoir du gibier, où l'établi améliore votre fusil. Un tir sur un promeneur le renverse et vous fait perdre votre licence un moment.]],
		weapons = { C.Classes.couteau, C.Classes.trompe, C.Classes.jumelles },
		command = C.JobCommand,
		max = 4,
		salary = 200,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 20,  
	})
end)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(C.JobCommand)
	if job then giveRifle(job) end
end

 
function C.IsHunter(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	 
	if C.BancChasseurs and C.BancChasseurs[ply] and ply:IsBot() then return true end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == C.JobCommand
end

