-- oink.industries
-- lua source: addons/mrp_peche/lua/autorun/mrp_peche.lua
AddCSLuaFile()






















MRP_Peche = MRP_Peche or {}

local EARLY = { "sh_config.lua", "sh_catalogue.lua", "sh_job.lua", "sh_canne.lua" }
local SHARED = { "sh_settings.lua", "sh_metiers.lua" }
local SERVER_FILES = { "sv_metiers.lua", "sv_peche.lua", "sv_catalogue.lua", "sv_criee.lua", "sv_spots.lua", "sv_staff.lua" }
local CLIENT_FILES = { "cl_peche.lua", "cl_hud.lua", "cl_criee.lua", "cl_catalogue.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_peche/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_peche/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_peche/" .. f) end

	 
	 
	 
	resource.AddFile("models/modernlyrp/metiers/peche/canne_v2.mdl")
	local dir = "materials/models/modernlyrp/metiers/peche/canne/"
	for _, f in ipairs(file.Find(dir .. "*.vmt", "GAME") or {}) do resource.AddFile(dir .. f) end
	resource.AddSingleFile(dir .. "n_plat.vtf")
	 
	for _, f in ipairs(file.Find("sound/mrp_peche/*.wav", "GAME") or {}) do resource.AddFile("sound/mrp_peche/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_peche/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_peche] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_peche/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_peche/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_peche/" .. f) end
	end

	MRP_Peche.Booted = true
	MsgC(Color(70, 140, 170), "[mrp_peche] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Peche.Boot", boot)
end

