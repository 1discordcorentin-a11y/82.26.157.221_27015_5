-- oink.industries
-- lua source: addons/mrp_tresors/lua/autorun/mrp_tresors.lua
AddCSLuaFile()

















MRP_Tresors = MRP_Tresors or {}

local EARLY = { "sh_config.lua", "sh_job.lua", "sh_tools.lua" }
local SHARED = { "sh_settings.lua" }
local SERVER_FILES = { "sv_metiers.lua", "sv_sites.lua", "sv_detect.lua", "sv_dig.lua", "sv_antiquaire.lua" }
local CLIENT_FILES = { "cl_fx.lua", "cl_hud.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_tresors/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_tresors/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_tresors/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_tresors/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_tresors] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_tresors/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_tresors/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_tresors/" .. f) end
	end

	MRP_Tresors.Booted = true
	MsgC(Color(237, 107, 82), "[mrp_tresors] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Tresors.Boot", boot)
end

