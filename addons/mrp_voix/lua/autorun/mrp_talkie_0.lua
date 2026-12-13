-- oink.industries
-- lua source: addons/mrp_voix/lua/autorun/mrp_talkie.lua
AddCSLuaFile()




















MRP_Talkie = MRP_Talkie or {}
MRP_Talkie.Version = "1.0.0"

if SERVER then
	AddCSLuaFile("mrp_talkie/sh_config.lua")
	AddCSLuaFile("mrp_talkie/sh_darkrp.lua")
	AddCSLuaFile("mrp_talkie/cl_talkie.lua")
	AddCSLuaFile("mrp_talkie/cl_menu.lua")

	include("mrp_talkie/sh_config.lua")
	include("mrp_talkie/sh_darkrp.lua")
	include("mrp_talkie/sv_talkie.lua")
else
	include("mrp_talkie/sh_config.lua")
	include("mrp_talkie/sh_darkrp.lua")
	include("mrp_talkie/cl_talkie.lua")
	include("mrp_talkie/cl_menu.lua")
end

