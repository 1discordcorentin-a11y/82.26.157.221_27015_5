-- oink.industries
-- lua source: addons/mrp_liasses/lua/autorun/mrp_liasses.lua
AddCSLuaFile()




















MRP_Liasses = MRP_Liasses or {}

AddCSLuaFile("mrp_liasses/sh_liasses.lua")
include("mrp_liasses/sh_liasses.lua")

if SERVER then
	include("mrp_liasses/sv_liasses.lua")
end

