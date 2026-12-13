-- oink.industries
-- lua source: addons/mrp_trotloc/lua/autorun/mrp_trotloc.lua







AddCSLuaFile()

MRP_TrotLoc = MRP_TrotLoc or {}

if SERVER then
	AddCSLuaFile("mrp_trotloc/sh_config.lua")
	AddCSLuaFile("mrp_trotloc/cl_app.lua")
	AddCSLuaFile("mrp_trotloc/cl_stations.lua")
	AddCSLuaFile("mrp_trotloc/cl_hud.lua")

	include("mrp_trotloc/sh_config.lua")
	include("mrp_trotloc/sv_trotloc.lua")
	include("mrp_trotloc/sv_app.lua")
else
	include("mrp_trotloc/sh_config.lua")
	include("mrp_trotloc/cl_app.lua")

	 
	 
	for _, f in ipairs({ "mrp_trotloc/cl_stations.lua", "mrp_trotloc/cl_hud.lua" }) do
		if file.Exists(f, "LUA") then include(f) end
	end
end

