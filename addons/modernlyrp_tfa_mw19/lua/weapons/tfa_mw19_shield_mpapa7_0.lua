-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_shield_mpapa7.lua
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

if not MW2TFA.Shield then
	include("autorun/mw2tfa_shield.lua")
end

MW2TFA.Shield.SetupWeapon(SWEP, "mg_mpapa7", "tfa_mw19_shield_mpapa7")

