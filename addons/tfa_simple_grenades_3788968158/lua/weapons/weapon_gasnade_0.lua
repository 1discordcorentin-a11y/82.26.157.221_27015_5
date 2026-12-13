-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_gasnade.lua
DEFINE_BASECLASS("weapon_bgrenade_base")

SWEP.Base = "weapon_bgrenade_base"

SWEP.PrintName = "Grenade lacrymogène"
SWEP.Author = "ModernlyRP"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.SubCategory = "Grenades"
SWEP.Slot = 4

 
SWEP.ViewModel = "models/simpnades/v_m84.mdl"
SWEP.WorldModel = "models/modernlyrp/grenades/m18.mdl"
SWEP.ViewModelFOV = 65
SWEP.MaterialTable_V = { [1] = "engine/occlusionproxy" }
SWEP.Skin = 1
SWEP.VMReplace = { model = "models/modernlyrp/grenades/m18.mdl", skin = 1 }

SWEP.Primary.Ammo = "ammo_gas_m18"

SWEP.GrenadeEntity = "ent_gasnade"
SWEP.SpoonModel = "models/simpnades/incendiary_grenade_spoon.mdl"

SWEP.AnimSequences = {
	pullpin_high = "pullbackhigh",
	pullpin_low  = "pullbacklow",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "base_draw",
	idle         = "base_idle"
}

