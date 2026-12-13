-- oink.industries
-- lua source: addons/mrp_driveby/lua/autorun/mrp_driveby.lua
AddCSLuaFile()























MRP_DriveBy = MRP_DriveBy or {}
MRP_DriveBy.Version = "0.7.2"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_driveby.lua",    
}

local SERVER_FILES = {
	"sv_driveby.lua",    
	"sv_hits.lua",       
}

local CLIENT_FILES = {
	"cl_pose.lua",       
	"cl_view.lua",       
	"cl_input.lua",      
}











if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_driveby/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_driveby/" .. f) end
end

local function load()
	if MRP_DriveBy.Loaded then return end
	MRP_DriveBy.Loaded = true

	if SERVER then
		for _, f in ipairs(SHARED_FILES) do include("mrp_driveby/" .. f) end
		for _, f in ipairs(SERVER_FILES) do include("mrp_driveby/" .. f) end

		print(("[mrp_driveby] tir en vehicule v%s charge"):format(MRP_DriveBy.Version))
	else
		for _, f in ipairs(SHARED_FILES) do include("mrp_driveby/" .. f) end
		for _, f in ipairs(CLIENT_FILES) do include("mrp_driveby/" .. f) end
	end
end

if GAMEMODE then
	load()
else
	hook.Add("Initialize", "MRP_DriveBy.Load", load)

	







	hook.Add("InitPostEntity", "MRP_DriveBy.Load", function()
		if not MRP_DriveBy.Loaded then
			print("[mrp_driveby] Initialize n'a pas chargé l'addon : chargement à InitPostEntity")
			load()
		end
	end)
end

