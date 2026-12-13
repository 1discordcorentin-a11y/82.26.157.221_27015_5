-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_m84nade.lua
DEFINE_BASECLASS("weapon_bgrenade_base")

SWEP.Base = "weapon_bgrenade_base"

SWEP.PrintName = "Grenade assourdissante M84"
SWEP.Author = "Hozuk | Light"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.SubCategory = "Grenades"
SWEP.Slot = 4

SWEP.ViewModel = "models/simpnades/v_m84.mdl"
SWEP.WorldModel = "models/simpnades/w_m84.mdl"
SWEP.ViewModelFOV = 65

SWEP.Primary.Ammo = "ammo_m84g"

SWEP.GrenadeEntity = "ent_m84nade"
SWEP.SpoonModel = "models/simpnades/incendiary_grenade_spoon.mdl"

SWEP.AnimSequences = {
	pullpin_high = "pullbackhigh",
	pullpin_low  = "pullbacklow",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "base_draw",
	idle         = "base_idle"
}

