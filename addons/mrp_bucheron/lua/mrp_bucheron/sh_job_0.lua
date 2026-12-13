-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_job.lua














local B = MRP_Bucheron

 
 
 
local function giveSaw(job)
	job.weapons = job.weapons or {}
	table.RemoveByValue(job.weapons, B.LegacySaw)
	table.RemoveByValue(job.weapons, B.ChainsawClass)
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_Bucheron.Job", function()
	if B.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	B.JobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(B.JobCommand)
	if existing then return giveSaw(existing) end

	TEAM_BUCHERON = declarer("TEAM_BUCHERON", {
		name = "Bûcheron",
		 
		 
		color = Color(168, 112, 62, 255),
		model = {
			"models/player/Group01/male_02.mdl",
			"models/player/Group01/male_07.mdl",
			"models/player/Group01/female_04.mdl",
		},
		description = [[Vous abattez les arbres de la ville et vendez le bois.
			Vous commencez à la hachette : frappez le tronc là où ondule la zone pour couper vite et bien. Écartez-vous quand l'arbre craque. Améliorez-la, puis passez à la hache et à la tronçonneuse dans « Mon métier » ({touche:gm_showspare2} ou roue {touche:+menu_context}).
			Amenez les grumes à votre scie de tête ({touche:gm_showspare2}) : planches ou bûches. Ce qui sort s'empile sur une palette posée au bout de la scie.
			Chargez la palette sur un véhicule, sanglez-la, et livrez le négociant. Le cours du bois change toutes les demi-heures. Gare aux voleurs : une palette se décharge par n'importe qui.]],
		weapons = {},
		command = B.JobCommand,
		max = 4,
		salary = 200,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 10,  
	})
end)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(B.JobCommand)
	if job then giveSaw(job) end
end


