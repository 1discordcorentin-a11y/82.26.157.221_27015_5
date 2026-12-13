-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/sh_job.lua












MRP_NPCStore = MRP_NPCStore or {}

local COMMAND = "employe_commerce"
local SCANNER = "mrp_npcstore_scanner"

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end

hook.Add("loadCustomDarkRPItems", "MRP_NPCStore.ClerkJob", function()
	if MRP_NPCStore.ClerkJobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	MRP_NPCStore.ClerkJobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(COMMAND)

	if existing then return end

	TEAM_EMPLOYE_COMMERCE = declarer("TEAM_EMPLOYE_COMMERCE", {
		name = "Employé de commerce",
		 
		 
		color = Color(237, 107, 82, 255),
		model = {
			"models/player/Group01/male_04.mdl",
			"models/player/Group01/male_09.mdl",
			"models/player/Group01/female_02.mdl",
			"models/player/Group01/female_06.mdl",
		},
		description = [[Vous tenez la caisse d'une supérette, d'une station-service ou d'un bar.
			Appuyez sur {touche:+use} sur une caisse pour prendre votre poste : l'épicier rentre chez lui.
			Les clients remplissent leur panier aux étalages et le posent sur le comptoir. Scannez chaque article (clic gauche), le client paie par carte bancaire.
			Clic droit avec la scannette : vos prix, rayon par rayon. Moins cher, les clients prennent plus ; plus cher, ils prennent moins.
			Vous touchez une commission sur chaque vente, et une prime par client de passage servi.]],
		weapons = { SCANNER },
		command = COMMAND,
		 
		max = 3,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		 
		category = "Commerces",
		sortOrder = 50,  
	})
end)

