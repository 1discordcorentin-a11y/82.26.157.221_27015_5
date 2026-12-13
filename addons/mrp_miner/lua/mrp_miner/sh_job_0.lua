-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_job.lua













local M = MRP_Miner

local function givePickaxe(job)
	job.weapons = job.weapons or {}
	table.RemoveByValue(job.weapons, M.OldPickaxeClass)
	table.RemoveByValue(job.weapons, M.PickaxeClass)
	 
	if not table.HasValue(job.weapons, "mrp_miner_pioche") then table.insert(job.weapons, "mrp_miner_pioche") end
	if not table.HasValue(job.weapons, "mrp_miner_kit") then table.insert(job.weapons, "mrp_miner_kit") end
end

hook.Add("loadCustomDarkRPItems", "MRP_Miner.Job", function()
	if M.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	M.JobDeclared = true

	local existing = DarkRP.getJobByCommand and DarkRP.getJobByCommand(M.JobCommand)
	if existing then givePickaxe(existing) return end

	TEAM_MINEUR = DarkRP.createJob("Mineur", {
		 
		 
		color = Color(120, 128, 140, 255),
		 
		 
		model = (function()
			local list = {}
			for i = 1, 11 do list[#list + 1] = string.format("models/player/miner_homme_%02d.mdl", i) end
			for i = 1, 6 do list[#list + 1] = string.format("models/player/miner_femme_%02d.mdl", i) end
			return list
		end)(),
		description = [[Vous extrayez le minerai des gisements de la ville et le vendez en lingots.
			Pioche en main, frappez un gisement : tenez la cadence pour trouver plus de minerai, et guettez les veines riches.
			Chargez votre minerai dans une fonderie, sortez le creuset avant qu'il ne fige et portez-le à la presse à lingots.
			Le négociant en métaux rachète lingots et minerai brut ; le cours change régulièrement. Votre sac tombe en partie si vous mourez.]],
		weapons = { "mrp_miner_pioche", "mrp_miner_kit" },
		command = M.JobCommand,
		max = 4,  
		salary = 200,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,  
		category = "Emplois",
	})
end)

if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(M.JobCommand)
	if job then givePickaxe(job) end
end

