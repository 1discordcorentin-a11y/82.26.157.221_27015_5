-- oink.industries
-- lua source: addons/mrp_core/lua/autorun/mrp_core_pnj.lua
 
 
 
 
AddCSLuaFile()

if not (MRP and MRP.Settings) then
	MsgC(Color(255, 90, 90), "[mrp_core] PNJ vivants : mrp_core absent, rien n'est chargé.\n")
	return
end

if SERVER then
	AddCSLuaFile("mrp_core/sh_pnj.lua")
	AddCSLuaFile("mrp_core/cl_pnj.lua")
	include("mrp_core/sh_pnj.lua")
	include("mrp_core/sv_pnj.lua")
else
	include("mrp_core/sh_pnj.lua")
	include("mrp_core/cl_pnj.lua")
end

