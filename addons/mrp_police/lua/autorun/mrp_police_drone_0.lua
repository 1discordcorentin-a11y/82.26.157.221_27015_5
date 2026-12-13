-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_police_drone.lua
AddCSLuaFile()


























MRP_Drone = MRP_Drone or {}
MRP_Drone.Version = "1.4.1"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_control.lua",    
	"sh_jammer.lua",     
}

local SERVER_FILES = {
	"sv_drone.lua",      
	"sv_mark.lua",       
}

local CLIENT_FILES = {
	"cl_view.lua",       
	"cl_hud.lua",        
	"cl_marks.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_police_drone/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_police_drone/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_police_drone/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_police_drone/" .. f) end

	 
	 
	resource.AddFile("models/r6s/drone_r6s.mdl")
	resource.AddFile("materials/models/r6s/drone/drone_dfs.vmt")
	resource.AddFile("materials/models/r6s/drone/drone_nm.vtf")

	print(("[mrp_police_drone] drone de police v%s charge"):format(MRP_Drone.Version))
else
	for _, f in ipairs(SHARED_FILES) do include("mrp_police_drone/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do include("mrp_police_drone/" .. f) end
end

