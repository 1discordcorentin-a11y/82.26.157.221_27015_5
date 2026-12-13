-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_job.lua




















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.JobCommand = "mecano"
T.WrenchClass = "mrp_tuning_wrench"
T.SpannerClass = "mrp_tuning_spanner"

 
 
T.ToolClasses = { T.WrenchClass, T.SpannerClass }

 
local function giveTools(job)
	job.weapons = job.weapons or {}

	for _, class in ipairs(T.ToolClasses) do
		if not table.HasValue(job.weapons, class) then table.insert(job.weapons, class) end
	end
end






T.TowJobCommand = "depanneur"

function T.GiveTowTablet()
	local job = DarkRP and DarkRP.getJobByCommand and DarkRP.getJobByCommand(T.TowJobCommand)
	if not job or not T.TabletClass then return end

	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, T.TabletClass) then table.insert(job.weapons, T.TabletClass) end
end

 
 
hook.Add("loadCustomDarkRPItems", "mrp_tuning.towjob", function()
	timer.Simple(0, T.GiveTowTablet)
end)
timer.Simple(0, function() if T.GiveTowTablet then T.GiveTowTablet() end end)

hook.Add("loadCustomDarkRPItems", "mrp_tuning.job", function()
	if T.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	T.JobDeclared = true

	local GM = GAMEMODE or GM
	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(T.JobCommand)

	if existing then
		giveTools(existing)

		return
	end

	TEAM_MECANO = DarkRP.createJob("Mécanicien", {
		 
		 
		color = Color(77, 157, 253, 255),
		model = {
			"models/player/Group02/male_04.mdl",
			"models/player/Group02/male_06.mdl",
			"models/player/Group02/male_08.mdl",
		},
		description = [[Vous réparez et préparez les voitures de la ville.
			Près de la voiture d'un client, sortez votre tablette (donnée avec le métier, ou tuile « Tablette » de la touche {touche:+menu_context}), application Atelier - ou cliquez la voiture avec le cliquet ou le pistolet. La rubrique « État de la voiture » dit ce qui est abîmé : carrosserie, moteur, pneus crevés. Proposez une réparation ou une pièce, fixez votre main-d'œuvre, et le client accepte ou non votre devis.
			Une fois le devis accepté, travaillez chaque point là où il se trouve : les chocs, sous le capot, les roues, et le dessous de caisse sur un pont élévateur. Une pièce se pose à la clé à cliquet, clic maintenu ; une réparation se fait à la clé anglaise, coup par coup, en cliquant sur le point. Votre main-d'œuvre est versée à la fin.
			Les voitures en panne ou en épave, c'est le dépanneur qui vous les ramène. Tant qu'un mécanicien est en service, l'atelier de la ville ferme.]],
		weapons = table.Copy(T.ToolClasses),
		command = T.JobCommand,
		max = 3,  
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,  
		category = "Commerces",
	})
end)

 
 
 
if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(T.JobCommand)

	if job then giveTools(job) end
end

