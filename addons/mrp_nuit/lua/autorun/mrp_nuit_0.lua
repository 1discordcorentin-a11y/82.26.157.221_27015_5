-- oink.industries
-- lua source: addons/mrp_nuit/lua/autorun/mrp_nuit.lua



















AddCSLuaFile()

MRP_Nuit = MRP_Nuit or {}

if SERVER then
	AddCSLuaFile("mrp_nuit/sh_nuit.lua")

	include("mrp_nuit/sh_nuit.lua")
	include("mrp_nuit/sv_nuit.lua")

	return
end

include("mrp_nuit/sh_nuit.lua")

