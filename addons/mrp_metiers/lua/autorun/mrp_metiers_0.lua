-- oink.industries
-- lua source: addons/mrp_metiers/lua/autorun/mrp_metiers.lua














AddCSLuaFile()

MRP = MRP or {}
MRP.Metiers = MRP.Metiers or {}

if not (MRP.Settings and MRP.Net) then
	MsgC(Color(255, 90, 90), "[mrp_metiers] mrp_core introuvable : addon non chargé.\n")
	return
end

MRP.Metiers.Version = "0.2.0"

if SERVER then
	AddCSLuaFile("mrp_metiers/sh_metiers.lua")
	AddCSLuaFile("mrp_metiers/cl_metiers.lua")
	AddCSLuaFile("mrp_metiers/cl_bureau.lua")
	include("mrp_metiers/sh_metiers.lua")
	include("mrp_metiers/sv_metiers.lua")
else
	include("mrp_metiers/sh_metiers.lua")
	include("mrp_metiers/cl_metiers.lua")
	 
	 
	 
	 
	if file.Exists("mrp_metiers/cl_bureau.lua", "LUA") then include("mrp_metiers/cl_bureau.lua") end
end

MRP.Metiers.Pret = true
hook.Run("MRP.Metiers.Pret")

