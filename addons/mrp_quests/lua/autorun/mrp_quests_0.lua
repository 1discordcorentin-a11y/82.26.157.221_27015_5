-- oink.industries
-- lua source: addons/mrp_quests/lua/autorun/mrp_quests.lua
AddCSLuaFile()






















MRP_Quests = MRP_Quests or {}

local SHARED_FILES = {
	"sh_config.lua",      
	"sh_verbs.lua",       
	"sh_context.lua",     
	"sh_rewards.lua",     
	"sh_schema.lua",      
	"sh_settings.lua",    
}

local SERVER_FILES = {
	"sv_data.lua",        
	"sv_cycle.lua",       
	"sv_progress.lua",    
	"sv_context.lua",     
	"sv_perks.lua",       
	"sv_reward.lua",      
	"sv_engine.lua",      
	"sv_gang.lua",        
	"sv_seed.lua",        
	"sv_net.lua",         
	"trackers/tr_darkrp.lua",
	"trackers/tr_mrp.lua",
	"trackers/tr_world.lua",
	"trackers/tr_addons.lua",    
}

local CLIENT_FILES = {
	"cl_state.lua",       
	"cl_hud.lua",         
	"cl_toast.lua",       
	"cl_menu.lua",        
	"cl_f4.lua",          
	"cl_suggest.lua",     
	"cl_editor.lua",      
	"cl_gps.lua",         
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_quests/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_quests/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_quests/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_quests/" .. f) end

	 
	 
	MRP_Quests.Boot()

	print(("[mrp_quests] quetes et succes v%s charges"):format(MRP_Quests.Version))

	return
end

 
 
 
 
local function load(f)
	if file.Exists("mrp_quests/" .. f, "LUA") then include("mrp_quests/" .. f) end
end

for _, f in ipairs(SHARED_FILES) do load(f) end
for _, f in ipairs(CLIENT_FILES) do load(f) end

MsgC(Color(0, 100, 253), "[mrp_quests] ", color_white,
	"quêtes et succès chargés (v" .. MRP_Quests.Version .. ")\n")

