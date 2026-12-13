-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_anovember94.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_anovember94.lua")
AddCSLuaFile("mw2tfa/events/mg_anovember94.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_anovember94.lua")
local MW = include("mw2tfa/weapons/mg_anovember94.lua")

SWEP.Base = "tfa_mw19_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_anovember94", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_anovember94", SubCategory = "Fusils d'assaut"})

