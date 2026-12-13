-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/autorun/mrp_deratiseur.lua
AddCSLuaFile()














MRP_Deratiseur = MRP_Deratiseur or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_metiers.lua" }
local SERVER_FILES = { "sv_places.lua", "sv_pests.lua", "sv_mission.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_hud.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_deratiseur/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_deratiseur/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_deratiseur/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_deratiseur/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_deratiseur] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_deratiseur/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_deratiseur/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_deratiseur/" .. f) end
	end

	MRP_Deratiseur.Booted = true
	MsgC(Color(237, 107, 82), "[mrp_deratiseur] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Deratiseur.Boot", boot)
end

