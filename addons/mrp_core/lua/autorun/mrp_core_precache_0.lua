-- oink.industries
-- lua source: addons/mrp_core/lua/autorun/mrp_core_precache.lua
 
 
 
AddCSLuaFile()

if SERVER then
	AddCSLuaFile("mrp_core/sh_precache.lua")
	AddCSLuaFile("mrp_core/cl_precache.lua")
end

include("mrp_core/sh_precache.lua")

if SERVER then
	include("mrp_core/sv_precache.lua")
else
	include("mrp_core/cl_precache.lua")
end

