-- oink.industries
-- lua source: addons/mrp_heist/lua/autorun/mrp_holdup.lua
AddCSLuaFile()



























MRP_Holdup = MRP_Holdup or {}
MRP_Holdup.Version = "1.0.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_rules.lua",      
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_confiscate.lua", 
	"sv_session.lua",    
	"sv_mute.lua",       
	"sv_surrender.lua",  
	"sv_inventory.lua",  
	"sv_admin.lua",      
}

local CLIENT_FILES = {
	"cl_state.lua",      
	"cl_rules.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_holdup/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_holdup/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_holdup/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_holdup/" .. f) end

	print(("[mrp_holdup] braquage v%s charge"):format(MRP_Holdup.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_holdup/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_holdup/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_holdup] ", color_white,
	"braquage charge (v" .. MRP_Holdup.Version .. ")\n")

