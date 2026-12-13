-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/autorun/mw2tfa_shield.lua
 
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

AddCSLuaFile("mw2tfa/shield/sh_shield.lua")
AddCSLuaFile("mw2tfa/shield/cl_shield.lua")

include("mw2tfa/shield/sh_shield.lua")

if SERVER then
	include("mw2tfa/shield/sv_shield.lua")
else
	include("mw2tfa/shield/cl_shield.lua")
end

