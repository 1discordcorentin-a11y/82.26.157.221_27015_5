-- oink.industries
-- lua source: addons/mrp_cycle/lua/autorun/mrp_cycle.lua
































MRP_Cycle = MRP_Cycle or {}
MRP_Cycle.Version = "1.2.4"

local SHARED_FILES = {
	"sh_cycle.lua",      
	"sh_settings.lua",   
	"sh_meteo.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_cycle/" .. f) end
	AddCSLuaFile("mrp_cycle/cl_cycle.lua")
	AddCSLuaFile("mrp_cycle/cl_meteo.lua")

	for _, f in ipairs(SHARED_FILES) do include("mrp_cycle/" .. f) end
	include("mrp_cycle/sv_world.lua")
	include("mrp_cycle/sv_cycle.lua")
	include("mrp_cycle/sv_admin.lua")
	include("mrp_cycle/sv_meteo.lua")

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_cycle/" .. f) end
include("mrp_cycle/cl_cycle.lua")
include("mrp_cycle/cl_meteo.lua")

