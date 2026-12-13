-- oink.industries
-- lua source: addons/mrp_gunshop/lua/autorun/mrp_gunshop.lua
AddCSLuaFile()





















MRP_GunShop = MRP_GunShop or {}
MRP_GunShop.Version = "0.22.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_catalog.lua",   
	"sh_type.lua",      
	"sh_settings.lua",  
	"sh_dealer.lua",    
	"sh_f4.lua",        
}

local CLIENT_FILES = {
	"cl_scene.lua",     
	"cl_shop.lua",      
	"cl_editor.lua",    
	"cl_place.lua",     
	"cl_cases.lua",     
}

local SERVER_FILES = {
	"sv_data.lua",      
	"sv_shop.lua",      
	"sv_admin.lua",     
	"sv_dealer.lua",    
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_gunshop/" .. f)
		include("mrp_gunshop/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_gunshop/" .. f) end

	for _, f in ipairs(SERVER_FILES) do include("mrp_gunshop/" .. f) end

	print(("[mrp_gunshop] armurier v%s charge"):format(MRP_GunShop.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_gunshop/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_gunshop/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_gunshop] ", color_white,
	"armurier charge (v" .. MRP_GunShop.Version .. ")\n")

