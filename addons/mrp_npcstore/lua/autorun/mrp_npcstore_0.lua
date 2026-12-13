-- oink.industries
-- lua source: addons/mrp_npcstore/lua/autorun/mrp_npcstore.lua
AddCSLuaFile()




















MRP_NPCStore = MRP_NPCStore or {}
MRP_NPCStore.Version = "1.2.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_catalog.lua",    
	"sh_clerk.lua",      
	"sh_job.lua",        
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_shop.lua",       
	"sv_robbery.lua",    
	"sv_admin.lua",      
	"sv_layout.lua",     
	"sv_clerk.lua",      
	"sv_checkout.lua",   
	"sv_customers.lua",  
	"sv_stock.lua",      
}

local CLIENT_FILES = {
	"cl_backdrop.lua",   
	"cl_shop.lua",       
	"cl_robbery.lua",    
	"cl_editor.lua",     
	"cl_clerk.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_npcstore/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_npcstore/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_npcstore/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_npcstore/" .. f) end

	print(("[mrp_npcstore] epicier v%s charge"):format(MRP_NPCStore.Version))
	return
end

 
 
 
local function includeClient(f)
	local path = "mrp_npcstore/" .. f

	if file.Exists(path, "LUA") then include(path) end
end

for _, f in ipairs(SHARED_FILES) do includeClient(f) end
for _, f in ipairs(CLIENT_FILES) do includeClient(f) end

MsgC(Color(0, 100, 253), "[mrp_npcstore] ", color_white,
	"epicier charge (v" .. MRP_NPCStore.Version .. ")\n")

