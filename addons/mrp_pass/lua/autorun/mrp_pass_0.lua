-- oink.industries
-- lua source: addons/mrp_pass/lua/autorun/mrp_pass.lua
AddCSLuaFile()




















MRP_Pass = MRP_Pass or {}

local SHARED_FILES = {
	"sh_config.lua",      
	"sh_season.lua",      
	"sh_schema.lua",      
	"sh_settings.lua",    
}

local SERVER_FILES = {
	"sv_data.lua",        
	"sv_reward.lua",      
	"sv_progress.lua",    
	"sv_vip.lua",         
	"sv_net.lua",         
}

local CLIENT_FILES = {
	"cl_state.lua",       
	"cl_ui.lua",          
	"cl_f4.lua",          
	"cl_toast.lua",       
	"cl_editor.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_pass/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_pass/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_pass/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_pass/" .. f) end

	MRP_Pass.Boot()

	print(("[mrp_pass] passe de saison v%s charge"):format(MRP_Pass.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_pass/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_pass/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_pass] ", color_white,
	"passe de saison chargé (v" .. MRP_Pass.Version .. ")\n")

