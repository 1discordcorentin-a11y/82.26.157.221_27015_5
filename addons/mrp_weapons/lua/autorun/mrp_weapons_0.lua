-- oink.industries
-- lua source: addons/mrp_weapons/lua/autorun/mrp_weapons.lua
AddCSLuaFile()






















































MRP_Weapons = MRP_Weapons or {}
MRP_Weapons.Version = "2.6.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_gate.lua",       
	"sh_skins.lua",      
	"sh_settings.lua",   
	"sh_darkrp.lua",     
	"sh_visee.lua",      
	"sh_holsters_data.lua",  
	"sh_holsters.lua",   
	"sh_sons.lua",       
}

local SERVER_FILES = {
	"sv_kit.lua",        
	"sv_netguard.lua",   
	"sv_skins.lua",      
	"sv_holsters.lua",   
	"sv_atelier.lua",    
}

local CLIENT_FILES = {
	"cl_skins.lua",      
	"cl_holsters.lua",   
	"cl_holsters_editor.lua",  
	"cl_atelier.lua",    
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_weapons/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_weapons/" .. f) end
	for _, f in ipairs(SHARED_FILES) do include("mrp_weapons/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_weapons/" .. f) end

	print(("[mrp_weapons] controle TFA v%s charge"):format(MRP_Weapons.Version))
	return
end

 
 
local function inclure(f)
	if file.Exists("mrp_weapons/" .. f, "LUA") then include("mrp_weapons/" .. f) end
end

for _, f in ipairs(SHARED_FILES) do inclure(f) end
for _, f in ipairs(CLIENT_FILES) do inclure(f) end

MsgC(Color(0, 100, 253), "[mrp_weapons] ", color_white,
	"controle TFA charge (v" .. MRP_Weapons.Version .. ")\n")

