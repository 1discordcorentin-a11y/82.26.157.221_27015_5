-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_tac_knife.lua
 
 
 
AddCSLuaFile()
AddCSLuaFile("mw2tfa/weapons/mg_tac_knife.lua")
AddCSLuaFile("mw2tfa/events/mg_tac_knife.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

include("mw2tfa/events/mg_tac_knife.lua")
local MW = include("mw2tfa/weapons/mg_tac_knife.lua")

SWEP.Base = "tfa_mw19_melee_base"
MW2TFA.SetupWeapon(SWEP, MW, {Class = "tfa_mw19_tac_knife", Category = "ModernlyRP | TFA MW", KillIcon = "VGUI/entities/mg_tac_knife", SubCategory = "Armes blanches"})
MW2TFA.SetupMelee(SWEP, MW)

