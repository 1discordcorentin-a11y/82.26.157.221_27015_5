-- oink.industries
-- lua source: addons/mrp_livreur/lua/autorun/mrp_livreur.lua
AddCSLuaFile()






















MRP_Livreur = MRP_Livreur or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_metiers.lua" }
local SERVER_FILES = { "sv_points.lua", "sv_van.lua", "sv_tournee.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_fx.lua", "cl_hud.lua", "cl_menu.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_livreur/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_livreur/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_livreur/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_livreur/" .. f) end

local function boot()
	if MRP_Livreur.Booted then return end

	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_livreur] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_livreur/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_livreur/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_livreur/" .. f) end
	end

	MRP_Livreur.Booted = true
	MsgC(Color(237, 107, 82), "[mrp_livreur] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Livreur.Boot", boot)
end

