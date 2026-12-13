-- oink.industries
-- lua source: addons/mrp_saisons/lua/autorun/mrp_saisons.lua












MRP_Saisons = MRP_Saisons or {}
MRP_Saisons.Version = "1.8.9"

 
 
local function avent(f) return file.Exists("mrp_saisons/" .. f, "LUA") end

if SERVER then
	AddCSLuaFile("mrp_saisons/sh_saisons.lua")
	if avent("sh_avent.lua") then AddCSLuaFile("mrp_saisons/sh_avent.lua") end
	AddCSLuaFile("mrp_saisons/cl_decor.lua")
	AddCSLuaFile("mrp_saisons/cl_lumieres.lua")
	AddCSLuaFile("mrp_saisons/cl_boules.lua")
	AddCSLuaFile("mrp_saisons/cl_ciel.lua")
	AddCSLuaFile("mrp_saisons/cl_bataille.lua")

	include("mrp_saisons/sh_saisons.lua")
	if avent("sh_avent.lua") then include("mrp_saisons/sh_avent.lua") end
	include("mrp_saisons/sv_saisons.lua")
	if avent("sh_avent.lua") and avent("sv_avent.lua") then include("mrp_saisons/sv_avent.lua") end
	include("mrp_saisons/sv_boules.lua")
	include("mrp_saisons/sv_bonhommes.lua")
	include("mrp_saisons/sv_ciel.lua")
	include("mrp_saisons/sv_bataille.lua")

	return
end

include("mrp_saisons/sh_saisons.lua")
if avent("sh_avent.lua") then include("mrp_saisons/sh_avent.lua") end
include("mrp_saisons/cl_decor.lua")
include("mrp_saisons/cl_lumieres.lua")
include("mrp_saisons/cl_boules.lua")
include("mrp_saisons/cl_ciel.lua")
include("mrp_saisons/cl_bataille.lua")

