-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_metiers.lua






































MRP_GROWOP = MRP_GROWOP or {}

 
MRP_GROWOP.CONFIGS_A_METIERS = {
	"Plants", "Pots", "Lamps", "Racks", "Tents", "Watertanks",
	"Generators", "Mules", "Edibles", "Bongs",
}

 
 
 
 
 
function MRP_GROWOP.EquipeCulture()
	local t = TEAM_CITOYEN
	if not (isnumber(t) and t > 0) then t = GAMEMODE and GAMEMODE.DefaultTeam end
	if isnumber(t) and t > 0 and RPExtraTeams and RPExtraTeams[t] then return t end
	return nil
end

 
 
function MRP_GROWOP.JeuCulture()
	local J = MRP.Jobs
	if J and J.MetierPeut and RPExtraTeams then
		local out = {}
		for t, job in pairs(RPExtraTeams) do
			if istable(job) and isstring(job.command) and J.MetierPeut(job.command, "illegal") then out[t] = true end
		end
		if next(out) then return out end
	end

	local t = MRP_GROWOP.EquipeCulture()
	if not t then return nil end
	return { [t] = true }
end

 
local function clesNumeriques(jobs)
	for k in pairs(jobs) do
		if tonumber(k) == nil then return false end
	end
	return true
end

 
function MRP_GROWOP.CorrigerEntree(entree)
	if not istable(entree) or not istable(entree.jobs) then return false end
	if next(entree.jobs) == nil then return false end
	if not clesNumeriques(entree.jobs) then return false end

	local jeu = MRP_GROWOP.JeuCulture()
	if not jeu then return false end

	entree.jobs = jeu
	return true
end

 
 
 
function MRP_GROWOP.PoserMetiers()
	if not zgo2 or not zgo2.config or not zgo2.Shop or not isfunction(zgo2.Shop.Rebuild) then return false end
	if not MRP_GROWOP.EquipeCulture() then return false end

	local cfg = zgo2.config
	local n = 0

	cfg.Jobs = cfg.Jobs or {}
	cfg.Jobs.Amateur = MRP_GROWOP.JeuCulture()
	cfg.Jobs.Basic = MRP_GROWOP.JeuCulture()
	cfg.Jobs.Pro = MRP_GROWOP.JeuCulture()

	if cfg.NPC then cfg.NPC.jobs = MRP_GROWOP.JeuCulture() end

	for _, famille in ipairs(MRP_GROWOP.CONFIGS_A_METIERS) do
		for _, entree in pairs(cfg[famille] or {}) do
			if MRP_GROWOP.CorrigerEntree(entree) then n = n + 1 end
		end
	end

	 
	 
	 
	zgo2.Shop.Rebuild()

	for _, categorie in pairs(zgo2.Shop.List or {}) do
		for _, objet in pairs(istable(categorie) and categorie.items or {}) do
			if MRP_GROWOP.CorrigerEntree(objet) then n = n + 1 end
		end
	end

	return n
end

 
 
 
hook.Add("zgo2_OnPlantConfigLoaded", "MRP_GROWOP.Metiers", function() MRP_GROWOP.PoserMetiers() end)
hook.Add("zgo2_OnPotConfigLoaded", "MRP_GROWOP.Metiers", function() MRP_GROWOP.PoserMetiers() end)

 
 
hook.Add("MRP.SettingChanged", "MRP_GROWOP.Metiers", function(addon, key)
	if addon == "mrp_metiers" and key == "droit_illegal_exclus" then MRP_GROWOP.PoserMetiers() end
end)

