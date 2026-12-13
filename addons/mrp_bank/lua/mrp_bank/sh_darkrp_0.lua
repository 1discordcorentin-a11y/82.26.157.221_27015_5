-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_darkrp.lua












 
 
if MRP_Bank and MRP_Bank.ItemsDeclared then return end
if MRP_Bank then MRP_Bank.ItemsDeclared = true end

local function teams(list)
	local out = {}

	for _, name in ipairs(list) do
		if _G[name] then out[#out + 1] = _G[name] end
	end

	return #out > 0 and out or nil
end

DarkRP.createEntity("Terminal de paiement", {
	ent = "mrp_bank_terminal",
	model = "models/payment_terminal/payment_terminal.mdl",
	price = 750,
	max = 2,
	cmd = "buyterminal",
})

 
 
 
 

 
 
 
local function declarer(id, def)
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then return MRP.Jobs.Declarer(id, def) end

	def.mrp = nil

	return DarkRP.createJob(def.name, def)
end








if not (DarkRP.getJobByCommand and DarkRP.getJobByCommand("banquier")) then
	local GM_ = GAMEMODE or GM

	TEAM_BANKER = declarer("TEAM_BANKER", {
		name = "Banquier",
		 
		 
		color = Color(0, 168, 245, 255),
		model = { "models/player/gman_high.mdl", "models/player/mossman.mdl" },
		description = [[Employé de la banque.
			Au guichet, vous recevez les clients : retraits et dépôts sans limite de billets, déblocage et remplacement des cartes.
			Chaque nouvelle carte remise vous rapporte ses frais.]],
		weapons = {},
		command = "banquier",
		max = 3,
		salary = 450,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Commerces",
		sortOrder = 20,  
		mrpBanker = true,
	})
end

if not (DarkRP.getJobByCommand and DarkRP.getJobByCommand("convoyeur")) then
	local GM_ = GAMEMODE or GM

	TEAM_CONVOY = declarer("TEAM_CONVOY", {
		name = "Convoyeur de fonds",
		 
		color = Color(77, 157, 253, 255),
		 
		 
		 
		model = {
			"models/brinks/security/brinks_homme_01.mdl", "models/brinks/security/brinks_homme_02.mdl",
			"models/brinks/security/brinks_homme_03.mdl", "models/brinks/security/brinks_homme_04.mdl",
			"models/brinks/security/brinks_homme_05.mdl", "models/brinks/security/brinks_homme_06.mdl",
			"models/brinks/security/brinks_homme_07.mdl", "models/brinks/security/brinks_homme_08.mdl",
			"models/brinks/security/brinks_homme_09.mdl", "models/brinks/security/brinks_homme_10.mdl",
			"models/brinks/security/brinks_homme_11.mdl",
			"models/brinks/security/brinks_femme_01.mdl", "models/brinks/security/brinks_femme_02.mdl",
			"models/brinks/security/brinks_femme_03.mdl", "models/brinks/security/brinks_femme_04.mdl",
			"models/brinks/security/brinks_femme_05.mdl", "models/brinks/security/brinks_femme_06.mdl",
		},
		description = [[Vous alimentez les distributeurs de la ville.
			Au guichet de la banque, sortez des cassettes de billets et portez-les aux distributeurs qui en demandent une : ils sont signalés sur votre écran. Posez la cassette contre la machine pour la livrer. Chaque livraison est payée.
			Une cassette se vole, et les voleurs savent la forcer. Ne la lâchez pas en route.]],
		 
		 
		weapons = { "dsr_taser" },
		command = "convoyeur",
		max = 4,
		salary = 350,  
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Emplois",
		sortOrder = 40,  
		 
		 
		 
		mrpUniform = true,
		mrp = { uniforme = true },
		mrpConvoy = true,
	})
end








do
	local bankers = {}

	for i, job in pairs(RPExtraTeams or {}) do
		if job.mrpBanker then bankers[#bankers + 1] = i end
	end

	if #bankers > 0 then AddDoorGroup("Banque de Rockford", unpack(bankers)) end
end

