-- oink.industries
-- lua source: addons/mrp_weapons/lua/autorun/mrp_permaweapons.lua
AddCSLuaFile()






































MRP_Perma = MRP_Perma or {}
MRP_Perma.Version = "1.2.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_packs.lua",     
	"sh_lock.lua",      
	"sh_settings.lua",  
}

local SERVER_FILES = {
	"sv_data.lua",      
	"sv_equip.lua",     
	"sv_owned.lua",     
	"sv_org.lua",       
	"sv_armor.lua",     
	"sv_admin.lua",     
}

local CLIENT_FILES = {
	"cl_admin.lua",     
	"cl_owned.lua",     
}

local function boot()
	if MRP_Perma.Booted then return end
	MRP_Perma.Booted = true

	for _, f in ipairs(SHARED_FILES) do include("mrp_permaweapons/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_permaweapons/" .. f) end

		MsgC(Color(0, 100, 253), "[mrp_permaweapons] ", color_white,
			"armes permanentes chargées (v" .. MRP_Perma.Version .. ")\n")

		return
	end

	for _, f in ipairs(CLIENT_FILES) do include("mrp_permaweapons/" .. f) end
end

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_permaweapons/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_permaweapons/" .. f) end
end

 
MRP_Perma.Booted = nil

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "mrp_permaweapons.Boot", boot)
end

