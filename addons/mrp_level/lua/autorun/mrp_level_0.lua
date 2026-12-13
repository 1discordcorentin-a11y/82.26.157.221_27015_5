-- oink.industries
-- lua source: addons/mrp_level/lua/autorun/mrp_level.lua
AddCSLuaFile()



























MRP_Level = MRP_Level or {}

local SHARED = {
	"sh_config.lua",     
	"sh_curve.lua",      
	"sh_settings.lua",   
	"sh_legacy.lua",     
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_level.lua",      
	"sv_sources.lua",    
	"sv_net.lua",        
	"sv_legacy.lua",     
}

local CLIENT_FILES = {
	"cl_state.lua",      
	"cl_hud.lua",        
	"cl_menu.lua",       
}

for _, f in ipairs(SHARED) do
	AddCSLuaFile("mrp_level/" .. f)
	include("mrp_level/" .. f)
end

for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_level/" .. f) end

if SERVER then
	for _, f in ipairs(SERVER_FILES) do include("mrp_level/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_level/" .. f) end
end

