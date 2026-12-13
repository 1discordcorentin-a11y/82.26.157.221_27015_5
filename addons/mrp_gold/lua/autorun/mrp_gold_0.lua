-- oink.industries
-- lua source: addons/mrp_gold/lua/autorun/mrp_gold.lua
AddCSLuaFile()





















local SHARED = {
	"sh_config.lua",    
	"sh_net.lua",       
	"sh_events.lua",    
}

local SERVER_FILES = {
	"sv_db.lua",        
	"sv_gold.lua",      
	"sv_net.lua",       
	"sv_death.lua",     
	"sv_fouille.lua",   
	"sv_admin.lua",     
	"sv_tebex.lua",     
}

local CLIENT_FILES = {
	"cl_state.lua",     
	"cl_bank.lua",      
	"cl_inventory.lua", 
	"cl_fouille.lua",   
	"cl_f4.lua",        
}

for _, f in ipairs(SHARED) do
	AddCSLuaFile("mrp_gold/" .. f)
	include("mrp_gold/" .. f)
end

for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_gold/" .. f) end

if SERVER then
	for _, f in ipairs(SERVER_FILES) do include("mrp_gold/" .. f) end

	 
	 
	 
	hook.Add("Initialize", "mrp_gold.connect", function()
		MRP_Gold.Connecter()
	end)
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_gold/" .. f) end
end

