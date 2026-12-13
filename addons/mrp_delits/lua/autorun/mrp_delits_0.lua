-- oink.industries
-- lua source: addons/mrp_delits/lua/autorun/mrp_delits.lua
AddCSLuaFile()











MRP_Delits = MRP_Delits or {}
MRP_Delits.Version = "0.2.2"

local SHARED_FILES = {
	"sh_config.lua",       
}

local SERVER_FILES = {
	"sv_donnees.lua",      
	"sv_receleur.lua",     
	"sv_tire.lua",         
	"sv_admin.lua",        
}

local CLIENT_FILES = {
	"cl_hud.lua",          
	"cl_receleur.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_delits/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_delits/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_delits/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_delits/" .. f) end

	print(("[mrp_delits] delits v%s charges"):format(MRP_Delits.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_delits/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_delits/" .. f) end

