-- oink.industries
-- lua source: addons/mrp_billard/lua/autorun/mrp_billard.lua




























AddCSLuaFile()

MRP_Billard = MRP_Billard or {}
MRP_Billard.Version = "1.0.0"

local SHARED = { "sh_geo.lua", "sh_config.lua", "sh_sim.lua", "sh_regles.lua", "sh_codec.lua", "sh_settings.lua" }
local CLIENT_FILES = { "cl_rendu.lua", "cl_jeu.lua" }
local SERVER_FILES = { "sv_tables.lua", "sv_partie.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_billard/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_billard/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end
	if not istable(MRP) or not MRP.Settings or not MRP.Net then
		MsgC(Color(255, 179, 64), "[mrp_billard] mrp_core introuvable : billard non chargé.\n")
		return
	end
	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_billard/" .. f) end
	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_billard/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_billard/" .. f) end
	end
end

if istable(MRP) and MRP.Settings and MRP.Net then
	boot()
else
	hook.Add("Initialize", "MRP_Billard.Boot", boot)
end

