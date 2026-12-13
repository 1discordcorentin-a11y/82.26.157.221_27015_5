-- oink.industries
-- lua source: addons/mrp_tuto/lua/autorun/mrp_tuto.lua
AddCSLuaFile()






















MRP_Tuto = MRP_Tuto or {}
MRP_Tuto.Version = "1.2.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_guide.lua",      
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_tuto.lua",       
	"sv_guide.lua",      
	"sv_metiers.lua",    
}

local CLIENT_FILES = {
	"cl_tuto.lua",       
	"cl_guide.lua",      
	"cl_editor.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_tuto/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_tuto/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_tuto/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_tuto/" .. f) end

	print(("[mrp_tuto] tutoriels de metier v%s charges"):format(MRP_Tuto.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_tuto/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_tuto/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_tuto] ", color_white,
	"tutoriels de metier charges (v" .. MRP_Tuto.Version .. ")\n")

