-- oink.industries
-- lua source: addons/mrp_flechettes/lua/autorun/mrp_flechettes.lua


























AddCSLuaFile()

MRP_Flechettes = MRP_Flechettes or {}
MRP_Flechettes.Version = "1.0.0"

local SHARED = { "sh_geo.lua", "sh_config.lua", "sh_regles.lua", "sh_settings.lua" }
local CLIENT_FILES = { "cl_rendu.lua", "cl_jeu.lua" }
local SERVER_FILES = { "sv_cibles.lua", "sv_partie.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_flechettes/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_flechettes/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end
	if not istable(MRP) or not MRP.Settings or not MRP.Net then
		MsgC(Color(255, 179, 64), "[mrp_flechettes] mrp_core introuvable : fléchettes non chargées.\n")
		return
	end
	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_flechettes/" .. f) end
	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_flechettes/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_flechettes/" .. f) end
	end
end

if istable(MRP) and MRP.Settings and MRP.Net then
	boot()
else
	hook.Add("Initialize", "MRP_Flechettes.Boot", boot)
end

