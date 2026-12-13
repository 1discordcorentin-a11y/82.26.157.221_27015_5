-- oink.industries
-- lua source: addons/mrp_gang/lua/autorun/mrp_gang.lua
AddCSLuaFile()















MRP_Gang = MRP_Gang or {}

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_rules.lua",     
	"sh_settings.lua",  
}

local SERVER_FILES = {
	"sv_store.lua",     
	"sv_gang.lua",      
	"sv_net.lua",       
	"sv_diplo.lua",     
	"sv_zones.lua",     
	"sv_ranking.lua",   
	"sv_chat.lua",      
	"sv_outfit.lua",    
}

local CLIENT_FILES = {
	"cl_state.lua",     
	"cl_pages.lua",     
	"cl_vault.lua",     
	"cl_zones.lua",     
	"cl_ranking.lua",   
	"cl_diplo.lua",     
	"cl_ranks.lua",     
	"cl_outfit.lua",    
	"cl_identity.lua",  
	"cl_found.lua",     
	"cl_panel.lua",     
	"cl_world.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_gang/" .. f)
		include("mrp_gang/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile("mrp_gang/" .. f)
	end

	for _, f in ipairs(SERVER_FILES) do
		include("mrp_gang/" .. f)
	end

	print(("[mrp_gang] chargé (v%s)"):format(MRP_Gang.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do
	include("mrp_gang/" .. f)
end

for _, f in ipairs(CLIENT_FILES) do
	 
	 
	if f ~= "cl_outfit.lua" or file.Exists("mrp_gang/" .. f, "LUA") then
		include("mrp_gang/" .. f)
	end
end

