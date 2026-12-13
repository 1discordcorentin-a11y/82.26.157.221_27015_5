-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/sh_job.lua












local B = MRP_BTP

local function giveTools(job)
	job.weapons = job.weapons or {}
	for _, class in ipairs(B.LegacyTools) do table.RemoveByValue(job.weapons, class) end
	for _, class in ipairs(B.JobTools) do
		if not table.HasValue(job.weapons, class) then table.insert(job.weapons, class) end
	end
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_BTP.Job", function()
	if B.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	B.JobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(B.JobCommand)
	if existing then return giveTools(existing) end

	TEAM_OUVRIER = declarer("TEAM_OUVRIER", {
		name = "Ouvrier",
		 
		 
		color = Color(226, 166, 52, 255),
		model = {
			"models/player/Group01/male_03.mdl",
			"models/player/Group01/male_08.mdl",
			"models/player/Group01/female_02.mdl",
		},
		description = [[Le chantier de la zone industrielle ne finit jamais, et il paie à la tâche.
			Le tableau du chef de chantier affiche les commandes ouvertes, et vous les voyez aussi à gauche de l'écran.
			Une dalle à casser : à la masse, frappez le carreau qui brille, il vole en éclats et un autre s'allume. Un carreau éteint demande deux coups. Clic droit : le coup lourd emporte aussi un voisin.
			Un tas de débris : chargeuse dans le tas, godet vidé dans la benne d'un camion, benne basculée à la décharge.
			Un mur : palette de parpaings (au chariot élévateur, c'est plus rapide), touche d'usage pour prendre et poser, marteau pour redresser.
			L'atelier de préfa : regardez la bétonnière, versez les ingrédients dans l'ordre, arrêtez le malaxage dans le vert, coulez, puis démoulez au marteau.
			Une tranchée : pelle dans le tronçon qui brille, trois pelletées par tronçon (clic droit : pelletée lourde).
			Des fers en attente : disqueuse en main, clic tenu sur le trait qui brille.
			À plusieurs sur la même commande, ça va plus vite et la prime grimpe. Les outils du chantier ne blessent personne.]],
		weapons = table.Copy(B.JobTools),
		command = B.JobCommand,
		max = 6,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 90,  
	})
end)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(B.JobCommand)
	if job then giveTools(job) end
end

