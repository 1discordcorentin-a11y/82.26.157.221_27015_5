-- oink.industries
-- lua source: addons/mrp_vendor/lua/autorun/mrp_vendor.lua
AddCSLuaFile()





























MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}
MRP.Vendor.Version = "1.3.1"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_vendor.lua",    
	"sh_access.lua",    
	"sh_settings.lua",  
}

local SERVER_FILES = {
	"sv_npc.lua",       
	"sv_session.lua",   
	"sv_robbery.lua",   
	"sv_admin.lua",     
}

local CLIENT_FILES = {
	"cl_robbery.lua",   
	"cl_admin.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_vendor/" .. f)
		include("mrp_vendor/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_vendor/" .. f) end

	for _, f in ipairs(SERVER_FILES) do include("mrp_vendor/" .. f) end

	 
	 
	 
	 
	hook.Run("MRP.VendorLoaded")

	 
	 
	 
	 
	hook.Add("InitPostEntity", "MRP.Vendor.Rearm", function()
		hook.Run("MRP.VendorLoaded")
	end)

	print(("[mrp_vendor] mecanique des vendeurs v%s chargee"):format(MRP.Vendor.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_vendor/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_vendor/" .. f) end

hook.Run("MRP.VendorLoaded")

MsgC(Color(0, 100, 253), "[mrp_vendor] ", color_white,
	"mecanique des vendeurs chargee (v" .. MRP.Vendor.Version .. ")\n")

