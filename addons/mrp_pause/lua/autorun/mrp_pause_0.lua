-- oink.industries
-- lua source: addons/mrp_pause/lua/autorun/mrp_pause.lua
















AddCSLuaFile()

MRP_Pause = MRP_Pause or {}

local CLIENT_FILES = {
	"mrp_pause/cl_registry.lua",    
	"mrp_pause/cl_item.lua",        
	"mrp_pause/cl_pages.lua",       
	"mrp_pause/cl_menu.lua",        
	"mrp_pause/cl_entries.lua",     
	"mrp_pause/cl_connexion.lua",   
}

if SERVER then
	AddCSLuaFile("mrp_pause/sh_settings.lua")

	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end

	include("mrp_pause/sh_settings.lua")

	return
end

include("mrp_pause/sh_settings.lua")

for _, path in ipairs(CLIENT_FILES) do include(path) end

