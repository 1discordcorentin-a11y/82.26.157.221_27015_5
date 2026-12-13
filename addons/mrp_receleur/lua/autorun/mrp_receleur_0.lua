-- oink.industries
-- lua source: addons/mrp_receleur/lua/autorun/mrp_receleur.lua
AddCSLuaFile()











MRP = MRP or {}
MRP.Receleur = MRP.Receleur or {}
MRP.Receleur.Version = "1.1.0"

if SERVER then
	AddCSLuaFile("mrp_receleur/sh_receleur.lua")
	AddCSLuaFile("mrp_receleur/cl_receleur.lua")
end

include("mrp_receleur/sh_receleur.lua")

if SERVER then
	include("mrp_receleur/sv_receleur.lua")
else
	include("mrp_receleur/cl_receleur.lua")
end

