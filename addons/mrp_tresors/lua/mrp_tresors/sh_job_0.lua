-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/sh_job.lua













local B = MRP_Tresors

B.JobName = "Chercheur de trésors"
B.JobDescription = [[Détecteur en main, vous fouillez les sites de Rockford à la recherche de ce que la ville a perdu.
			Tenez le clic sur le détecteur et balayez : les bips s'accélèrent quand vous approchez. Quand il sonne en continu, sortez la pelle et creusez.
			Capsules, vieilles clés, montres, bagues... et, une fois dans une vie, une pièce d'or de la ruée vers l'or. Chaque trouvaille entre dans votre carnet.
			Revendez votre sac à l'antiquaire. Un meilleur détecteur entend plus loin et plus profond, une meilleure pelle creuse plus vite.]]

local function giveTools(job)
	job.weapons = job.weapons or {}
	for _, c in ipairs({ B.Classes.detector, B.Classes.shovel }) do
		if not table.HasValue(job.weapons, c) then table.insert(job.weapons, c) end
	end
end

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

 
 
local function declare()
	if not DarkRP or not DarkRP.createJob or not DarkRP.getJobByCommand then return end

	local existing, index = DarkRP.getJobByCommand(B.JobCommand)
	if existing then
		TEAM_TRESORS = index
		return giveTools(existing)
	end

	TEAM_TRESORS = declarer("TEAM_TRESORS", {
		name = B.JobName,
		 
		 
		color = Color(122, 140, 74, 255),
		 
		 
		 
		model = (MRP and MRP.Jobs and MRP.Jobs.ModelesPersonnage)
			or { "models/mrp/character/corps/homme_v1.mdl", "models/mrp/character/corps/femme_v2.mdl" },
		description = B.JobDescription,
		weapons = { B.Classes.detector, B.Classes.shovel },
		command = B.JobCommand,
		max = 6,
		salary = 200,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 30,  
	})
end

hook.Add("loadCustomDarkRPItems", "MRP_Tresors.Job", declare)

