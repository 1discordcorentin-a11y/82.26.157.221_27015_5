-- oink.industries
-- lua source: addons/mrp_tatouage/lua/autorun/mrp_tatouage.lua
AddCSLuaFile()





























MRP_Tat = MRP_Tat or {}
MRP_Tat.Version = "1.0.5"

local SHARED_FILES = {
	"sh_project.lua",    
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_npc.lua",        
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_salon.lua",      
	"sv_net.lua",        
	"sv_unlocks.lua",    
}

local CLIENT_FILES = {
	"cl_compose.lua",    
	"cl_preview.lua",    
	"cl_shop.lua",       
}

for _, f in ipairs(SHARED_FILES) do
	if SERVER then AddCSLuaFile("mrp_tatouage/" .. f) end
	include("mrp_tatouage/" .. f)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_tatouage/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_tatouage/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_tatouage/" .. f) end
end

