-- oink.industries
-- lua source: addons/mrp_glide/lua/weapons/mrp_glide_plug.lua
AddCSLuaFile()

 
 
 
 
 
 
 
 
 

SWEP.Base = "mrp_glide_nozzle"

SWEP.PrintName = "Prise de recharge"
SWEP.Author = "ModernlyRP"
SWEP.Purpose = "Vise un véhicule électrique et maintiens pour le recharger."

SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.Category = "ModernlyRP"

 
 
 
 
SWEP.WorldModel = "models/modernlyrp/glide/prise_recharge.mdl"
SWEP.ViewModel = "models/modernlyrp/glide/prise_recharge.mdl"

SWEP.Tune = {
	vm = { 28, 8, -9, 0, 90, 0, 70 },
	wm = { 2, 0, -1, 0, 90, 0 },
}

 
 
SWEP.Inlet = Vector( 0, 9.86, -5.62 )

SWEP.StationClass = "mrp_glide_charger"
SWEP.Electric = true
SWEP.AimHint = "Vise le véhicule à recharger."

