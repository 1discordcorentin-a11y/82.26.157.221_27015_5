-- oink.industries
-- lua source: addons/mrp_gps/lua/autorun/mrp_gps.lua
AddCSLuaFile()
















MRP_GPS = MRP_GPS or {}
MRP_GPS.Version = "0.1.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_geo.lua",       
	"sh_rules.lua",     
	"sh_settings.lua",  
	"sh_anchors.lua",   
	"sh_tracker.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",      
	"sv_edit.lua",      
	"sv_poi.lua",       
	"sv_tracker.lua",   
}

local CLIENT_FILES = {
	"cl_gps.lua",       
	"cl_editor.lua",    
	"cl_map.lua",       
	"cl_tracker.lua",   
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_gps/" .. f)
		include("mrp_gps/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile("mrp_gps/" .. f)
	end

	for _, f in ipairs(SERVER_FILES) do
		include("mrp_gps/" .. f)
	end

	MRP_GPS.Server.Boot()

	print(("[mrp_gps] chargé (v%s)"):format(MRP_GPS.Version))
else
	for _, f in ipairs(SHARED_FILES) do include("mrp_gps/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do include("mrp_gps/" .. f) end
end

