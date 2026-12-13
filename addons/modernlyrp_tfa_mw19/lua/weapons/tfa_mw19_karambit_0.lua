-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_karambit.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_karambit.lua")
AddCSLuaFile("mw2tfa/events/mg_karambit.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_karambit.lua")
local MW = include("mw2tfa/weapons/mg_karambit.lua")

SWEP.Base = "tfa_mw19_melee_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_karambit", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_karambit", SubCategory = "Armes blanches"})
MW2TFA.SetupMelee(SWEP, MW)

