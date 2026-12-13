-- oink.industries
-- lua source: addons/mrp_eboueur/lua/autorun/mrp_eboueur.lua
AddCSLuaFile()



















MRP_Eboueur = MRP_Eboueur or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_throw.lua", "sh_cachette.lua" }
local SERVER_FILES = { "sv_points.lua", "sv_camion.lua", "sv_tournee.lua", "sv_sacs.lua", "sv_vidage.lua", "sv_metiers.lua", "sv_net.lua", "sv_cachette.lua" }
local CLIENT_FILES = { "cl_hud.lua", "cl_plates.lua", "cl_cachette.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_eboueur/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_eboueur/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_eboueur/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_eboueur/" .. f) end







local function load(f)
	local path = "mrp_eboueur/" .. f
	if CLIENT and not file.Exists(path, "LUA") then
		MsgC(Color(255, 170, 70), "[mrp_eboueur] " .. f .. " absent (prochain redémarrage du serveur).\n")
		return
	end
	include(path)
end

local function boot()
	if MRP_Eboueur.Booted then return end
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_eboueur] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do load(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_eboueur/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do load(f) end
	end

	MRP_Eboueur.Booted = true
	MsgC(Color(237, 107, 82), "[mrp_eboueur] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Eboueur.Boot", boot)
end

