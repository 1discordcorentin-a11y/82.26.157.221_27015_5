-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_m67gnade.lua
DEFINE_BASECLASS("weapon_bgrenade_base")

SWEP.Base = "weapon_bgrenade_base"

SWEP.PrintName = "Grenade M67"
SWEP.Author = "Hozuk | Light"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.SubCategory = "Grenades"
SWEP.Slot = 4

SWEP.ViewModel = "models/simpnades/v_m67.mdl"
SWEP.WorldModel = "models/simpnades/w_m67.mdl"
SWEP.ViewModelFOV = 65

SWEP.Primary.Ammo = "ammo_m67g"

SWEP.GrenadeEntity = "ent_m67nade"
SWEP.SpoonModel = "models/simpnades/gas_grenade_spoon.mdl"

SWEP.AnimSequences = {
	pullpin_high = "pullbackhigh",
	pullpin_low  = "pullbacklow",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "draw",
	idle         = "base_idle"
}

