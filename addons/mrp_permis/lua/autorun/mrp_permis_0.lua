-- oink.industries
-- lua source: addons/mrp_permis/lua/autorun/mrp_permis.lua
AddCSLuaFile()





























MRP_Permis = MRP_Permis or {}
MRP_Permis.Version = "1.1.0"

local SHARED_FILES = {
	"sh_config.lua",      
	"sh_school.lua",      
	"sh_settings.lua",    
}

local SERVER_FILES = {
	"sv_data.lua",        
	"sv_license.lua",     
	"sv_points.lua",      
	"sv_police.lua",      
	"sv_code.lua",        
	"sv_drive.lua",       
	"sv_admin.lua",       
}

local CLIENT_FILES = {
	"cl_code.lua",        
	"cl_drive.lua",       
	"cl_card.lua",        
	"cl_editor.lua",      
	"cl_fly.lua",         
	"cl_police.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_permis/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_permis/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_permis/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_permis/" .. f) end

	print(("[mrp_permis] auto-école v%s chargée"):format(MRP_Permis.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_permis/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_permis/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_permis] ", color_white,
	"auto-école chargée (v" .. MRP_Permis.Version .. ")\n")

