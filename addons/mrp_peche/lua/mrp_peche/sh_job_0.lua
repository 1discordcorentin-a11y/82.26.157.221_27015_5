-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_job.lua












local P = MRP_Peche

local function giveRod(job)
	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, P.CanneClass) then table.insert(job.weapons, P.CanneClass) end
end

 
 
P.ModelesMetier = {
	"models/mrp/character/corps/homme_v1.mdl",
	"models/mrp/character/corps/femme_v2.mdl",
}

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_Peche.Job", function()
	if P.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	P.JobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(P.JobCommand)
	if existing then return giveRod(existing) end

	TEAM_PECHEUR = declarer("TEAM_PECHEUR", {
		name = "Pêcheur",
		 
		 
		color = Color(70, 140, 170, 255),
		model = P.ModelesMetier,
		description = [[Vous pêchez dans les eaux de Rockford et vendez votre prise à la criée.
			Canne en main, tenez le clic gauche et relâchez au bon moment : plus la jauge est haute, plus le bouchon part loin. Il doit tomber dans l'eau.
			Quand le bouchon plonge, cliquez pour ferrer. Ensuite, tenez le clic pour remonter, relâchez quand la ligne se tend trop : si elle casse, le poisson est perdu.
			Le lac, la rivière, la nuit et le bateau ne donnent pas les mêmes poissons. La touche {touche:+reload} change d'appât. Revendez la glacière au poissonnier de la criée, qui vend aussi de quoi améliorer votre canne.]],
		weapons = { P.CanneClass },
		command = P.JobCommand,
		max = 6,
		salary = 200,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 100,  
	})
end)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(P.JobCommand)
	if job then giveRod(job) end
end

