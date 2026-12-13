-- oink.industries
-- lua source: addons/mrp_spray/lua/autorun/mrp_spray.lua




















AddCSLuaFile()

MRP_Spray = MRP_Spray or {}
MRP_Spray.Version = "1.0.0"

if SERVER then
	AddCSLuaFile("mrp_spray/sh_spray.lua")
	AddCSLuaFile("mrp_spray/cl_peinture.lua")
	AddCSLuaFile("mrp_spray/cl_interface.lua")

	include("mrp_spray/sh_spray.lua")
	include("mrp_spray/sv_peinture.lua")
	include("mrp_spray/sv_staff.lua")
else
	include("mrp_spray/sh_spray.lua")
	include("mrp_spray/cl_peinture.lua")
	include("mrp_spray/cl_interface.lua")
end

 
MRP_Spray.DeclarerReglages()
hook.Add("Initialize", "MRP_Spray.Reglages", function() MRP_Spray.DeclarerReglages() end)

