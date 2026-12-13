-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_rpapa7.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_rpapa7_mwii.lua")
AddCSLuaFile("mw2tfa/events/mg_rpapa7_mwii.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_rpapa7_mwii.lua")
local MW = include("mw2tfa/weapons/mg_rpapa7_mwii.lua")

SWEP.Base = "tfa_mw19_launcher_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_rpapa7", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_rpapa7_mwii", SubCategory = "Lance-roquettes"})

