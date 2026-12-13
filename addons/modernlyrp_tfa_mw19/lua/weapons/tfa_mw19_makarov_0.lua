-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_makarov.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_makarov.lua")
AddCSLuaFile("mw2tfa/events/mg_makarov.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_makarov.lua")
local MW = include("mw2tfa/weapons/mg_makarov.lua")

SWEP.Base = "tfa_mw19_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_makarov", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_makarov", SubCategory = "Pistolets"})

