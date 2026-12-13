-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/mrp_deratiseur/sh_job.lua













local B = MRP_Deratiseur

B.JobName = "Dératiseur"
B.JobDescription = [[Rats, cafards : les commerces et les maisons de Rockford vous appellent.
			Prenez une intervention dans le menu Mon métier ({touche:gm_showspare2} ou {touche:+menu_context}), ou demandez la suivante par radio ({touche:+reload}, pulvérisateur en main).
			Sur place, les nuisibles détalent : les cafards tombent au poison du pulvérisateur (clic gauche), les rats seulement dans une tapette posée sur leur passage (clic droit), une par rat.
			Le bâtiment est propre : la prime tombe. Plus vite c'est fait, mieux c'est payé. À deux, il y a plus de bêtes et plus d'argent.
			Certaines bêtes sont rares : elles entrent dans votre carnet, et paient beaucoup plus.]]

local function giveSprayer(job)
	job.weapons = job.weapons or {}
	if not table.HasValue(job.weapons, B.Classes.sprayer) then table.insert(job.weapons, B.Classes.sprayer) end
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
		TEAM_DERATISEUR = index
		return giveSprayer(existing)
	end

	TEAM_DERATISEUR = declarer("TEAM_DERATISEUR", {
		name = B.JobName,
		 
		 
		color = Color(96, 150, 86, 255),
		model = {
			 
			 
			"models/mrp/character/corps/homme_v1.mdl",
			"models/mrp/character/corps/femme_v2.mdl",
		},
		description = B.JobDescription,
		weapons = { B.Classes.sprayer },
		command = B.JobCommand,
		max = 4,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 50,  
	})
end

hook.Add("loadCustomDarkRPItems", "MRP_Deratiseur.Job", declare)

