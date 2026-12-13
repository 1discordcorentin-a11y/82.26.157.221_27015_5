-- oink.industries
-- lua source: addons/mrp_hud/lua/autorun/mrp_hud.lua
AddCSLuaFile()















MRP_HUD = MRP_HUD or {}
MRP_HUD.Version = "1.0.0"

local FILES = {
	"sh_config.lua",    
	"cl_sources.lua",   
	"cl_paint.lua",     
	"cl_hud.lua",       
	"cl_ammo.lua",      
	"cl_tool.lua",      
	"cl_voice.lua",     
	"cl_clock.lua",     
	"cl_couvrefeu.lua",  
	"cl_election.lua",   
	"cl_brand.lua",     
	"cl_vehicle.lua",   
	"cl_votes.lua",     
	"cl_doors.lua",     
	"cl_argent.lua",    
	"cl_death.lua",     
	"cl_foreign.lua",   
}

 
local SV_FILES = {
	"sv_death.lua",     
	"sv_drowning.lua",  
	"sv_voice.lua",     
	"sv_vehicle.lua",   
}

if SERVER then
	for _, f in ipairs(FILES) do
		AddCSLuaFile("mrp_hud/" .. f)
	end

	include("mrp_hud/sh_config.lua")

	for _, f in ipairs(SV_FILES) do
		include("mrp_hud/" .. f)
	end

	print(("[mrp_hud] HUD v%s pret a l'envoi (%d fichier(s) client)")
		:format(MRP_HUD.Version, #FILES))
	return
end

 
 
for _, f in ipairs(FILES) do
	if file.Exists("mrp_hud/" .. f, "LUA") then
		include("mrp_hud/" .. f)
	else
		MsgC(Color(255, 170, 60), "[mrp_hud] " .. f .. " pas encore distribue (Stop/Start)\n")
	end
end

