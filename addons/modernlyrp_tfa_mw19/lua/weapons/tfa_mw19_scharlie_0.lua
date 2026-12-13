-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_scharlie.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_scharlie.lua")
AddCSLuaFile("mw2tfa/events/mg_scharlie.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_scharlie.lua")
local MW = include("mw2tfa/weapons/mg_scharlie.lua")

SWEP.Base = "tfa_mw19_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_scharlie", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_scharlie", SubCategory = "Fusils d'assaut"})

