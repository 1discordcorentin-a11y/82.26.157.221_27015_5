-- oink.industries
-- lua source: addons/mrp_fourriere/lua/autorun/mrp_fourriere.lua
























AddCSLuaFile()

MRP_Fourriere = MRP_Fourriere or {}

if SERVER then
	AddCSLuaFile("mrp_fourriere/sh_fourriere.lua")
	AddCSLuaFile("mrp_fourriere/cl_fourriere.lua")

	include("mrp_fourriere/sh_fourriere.lua")
	include("mrp_fourriere/sv_zones.lua")
	include("mrp_fourriere/sv_fourriere.lua")

	return
end

include("mrp_fourriere/sh_fourriere.lua")
include("mrp_fourriere/cl_fourriere.lua")

