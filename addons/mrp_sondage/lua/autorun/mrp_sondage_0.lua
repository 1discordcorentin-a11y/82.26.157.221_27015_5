-- oink.industries
-- lua source: addons/mrp_sondage/lua/autorun/mrp_sondage.lua
AddCSLuaFile()























MRP_Sondage = MRP_Sondage or {}
MRP_Sondage.Version = "1.0.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_sondage.lua",    
}

local CLIENT_FILES = {
	"cl_sondage.lua",    
	"cl_editor.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_sondage/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_sondage/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_sondage/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_sondage/" .. f) end

	print(("[mrp_sondage] sondages v%s charges"):format(MRP_Sondage.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_sondage/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_sondage/" .. f) end

