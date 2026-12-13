-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_f1gnade.lua
DEFINE_BASECLASS("weapon_bgrenade_base")

SWEP.Base = "weapon_bgrenade_base"

SWEP.PrintName = "Grenade F1"
SWEP.Author = "Hozuk | Light"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.SubCategory = "Grenades"
SWEP.Slot = 4

SWEP.ViewModel = "models/simpnades/v_f1.mdl"
SWEP.WorldModel = "models/simpnades/w_f1.mdl"
SWEP.ViewModelFOV = 65

SWEP.Primary.Ammo = "ammo_f1g"

SWEP.GrenadeEntity = "ent_f1grenade"
SWEP.SpoonModel = "models/simpnades/incendiary_grenade_spoon.mdl"

SWEP.AnimSequences = {
	pullpin_high = "pullbackhigh",
	pullpin_low  = "pullbacklow",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "base_draw",
	idle         = "base_idle"
}

