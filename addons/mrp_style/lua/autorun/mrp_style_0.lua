-- oink.industries
-- lua source: addons/mrp_style/lua/autorun/mrp_style.lua
AddCSLuaFile()




































MRP_Style = MRP_Style or {}
MRP_Style.Version = "1.1.1"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_anim.lua",       
	"sh_npc.lua",        
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_shop.lua",       
	"sv_net.lua",        
}

local CLIENT_FILES = {
	"cl_state.lua",      
	"cl_anim.lua",       
	"cl_face.lua",       
	"cl_preview.lua",    
	"cl_shop.lua",       
}

for _, f in ipairs(SHARED_FILES) do
	if SERVER then AddCSLuaFile("mrp_style/" .. f) end
	include("mrp_style/" .. f)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_style/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_style/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_style/" .. f) end
end

