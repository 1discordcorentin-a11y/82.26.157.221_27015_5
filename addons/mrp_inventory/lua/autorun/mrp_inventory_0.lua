-- oink.industries
-- lua source: addons/mrp_inventory/lua/autorun/mrp_inventory.lua
AddCSLuaFile()



























MRP_Inventory = MRP_Inventory or {}
MRP_Inventory.Version = "1.5.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_rules.lua",      
	"sh_settings.lua",   
	"sh_trunk.lua",      
}

local SERVER_FILES = {
	"sv_owner.lua",      
	"sv_data.lua",       
	"sv_inventory.lua",  
	"sv_search.lua",     
	"sv_bank.lua",       
	"sv_trunk.lua",      
	"sv_trunk_held.lua",  
	"sv_admin.lua",      
	"sv_staff.lua",      
}

local CLIENT_FILES = {
	"cl_inventory.lua",  
	"cl_search.lua",     
	"cl_container.lua",  
	"cl_bank.lua",       
	"cl_trunk.lua",      
	"cl_rules.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_inventory/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_inventory/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_inventory/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_inventory/" .. f) end

	print(("[mrp_inventory] inventaire v%s charge"):format(MRP_Inventory.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_inventory/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_inventory/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_inventory] ", color_white,
	"inventaire charge (v" .. MRP_Inventory.Version .. ")\n")

