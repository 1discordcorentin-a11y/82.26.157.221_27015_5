-- oink.industries
-- lua source: addons/mrp_legiste/lua/autorun/mrp_legiste.lua
AddCSLuaFile()























MRP_Legiste = MRP_Legiste or {}
MRP_Legiste.Version = "1.0.0"

local SHARED_FILES = {
	"sh_config.lua",       
	"sh_job.lua",          
	"sh_state.lua",        
}

local SERVER_FILES = {
	"sv_traces.lua",       
	"sv_adn.lua",          
	"sv_poses.lua",        
	"sv_scenes.lua",       
	"sv_generees.lua",     
	"sv_releve.lua",       
	"sv_labo.lua",         
	"sv_morgue.lua",       
	"sv_police.lua",       
	"sv_admin.lua",        
}

local CLIENT_FILES = {
	"cl_hud.lua",          
	"cl_labo.lua",         
	"cl_police.lua",       
	"cl_context.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_legiste/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_legiste/" .. f) end
end

 
include("mrp_legiste/sh_config.lua")
include("mrp_legiste/sh_job.lua")

local function boot()
	if MRP_Legiste.Booted then return end

	if not MRP or not MRP.Settings or not MRP.Net then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_legiste] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	MRP_Legiste.Booted = true

	MRP_Legiste.Settings()
	include("mrp_legiste/sh_state.lua")

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_legiste/" .. f) end
		print(("[mrp_legiste] médecin légiste v%s chargé"):format(MRP_Legiste.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_legiste/" .. f) end
	end
end

 
 
if MRP and MRP.Settings and MRP.Net then boot() end
hook.Add("Initialize", "MRP_Legiste.Boot", boot)

