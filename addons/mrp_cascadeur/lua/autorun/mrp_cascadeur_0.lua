-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/autorun/mrp_cascadeur.lua
AddCSLuaFile()



















MRP_Cascadeur = MRP_Cascadeur or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua" }
local SERVER_FILES = { "sv_stunt.lua", "sv_claims.lua", "sv_insurer.lua" }
local CLIENT_FILES = { "cl_view.lua", "cl_hud.lua", "cl_plates.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_cascadeur/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_cascadeur/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_cascadeur/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_cascadeur/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_cascadeur] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_cascadeur/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_cascadeur/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_cascadeur/" .. f) end
	end

	MRP_Cascadeur.Booted = true
	MsgC(Color(237, 107, 82), "[mrp_cascadeur] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Cascadeur.Boot", boot)
end

