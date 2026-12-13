-- oink.industries
-- lua source: addons/mrp_intro/lua/autorun/mrp_intro.lua
AddCSLuaFile()

















MRP_Intro = MRP_Intro or {}
MRP_Intro.Version = "1.6.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_path.lua",       
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_intro.lua",      
}

local CLIENT_FILES = {
	"cl_sound.lua",      
	"cl_intro.lua",      
	"cl_editor.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_intro/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_intro/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_intro/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_intro/" .. f) end

	print(("[mrp_intro] cinematique d'arrivee v%s chargee"):format(MRP_Intro.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_intro/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_intro/" .. f) end

MsgC(MRP.Brand.Coral, "[mrp_intro] ", color_white,
	"cinematique d'arrivee chargee (v" .. MRP_Intro.Version .. ")\n")

