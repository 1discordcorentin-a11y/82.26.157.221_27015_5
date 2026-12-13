-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_matraque.lua
















AddCSLuaFile()

SWEP.Base = "tfa_melee_base"
SWEP.Category = "ModernlyRP"
SWEP.PrintName = "Matraque"
SWEP.Author = "ModernlyRP"
SWEP.Purpose = "Repousser et étourdir sans blesser."
SWEP.Instructions = "Clic gauche : frapper."
SWEP.Spawnable = false
SWEP.AdminSpawnable = true

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.ViewModel = "models/drover/baton.mdl"
SWEP.ViewModelFOV = 70

 
 
 
 
 
 
SWEP.Idle_Mode = TFA and TFA.Enum and TFA.Enum.IDLE_LUA or 1
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.WorldModel = "models/drover/w_baton.mdl"

SWEP.HoldType = "melee"
SWEP.DefaultHoldType = "melee"

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/mrp_police_matraque")
	killicon.Add("mrp_police_matraque", "vgui/entities/mrp_police_matraque", Color(255, 255, 255))
end

 
 
SWEP.Primary.Damage = 4
SWEP.Primary.Automatic = false
SWEP.Primary.Blunt = true
SWEP.Primary.SplitDamage = true
SWEP.Primary.MaxCombo = 1

SWEP.Primary.Attacks = {
	{
		act = ACT_VM_PRIMARYATTACK,
		len = 72,                    
		src = Vector(0, 0, 0),
		 
		 
		dir = Vector(-10, 4, -6),    
		dmg = 4,
		dmgtype = DMG_CLUB,
		force = 2,                   
		delay = 0.18,                
		spr = false,
		snd = "WeaponFrag.Throw",
		hitflesh = "Flesh.ImpactHard",
		hitworld = "Wood.ImpactHard",
		viewpunch = Angle(2, -3, 0),
		["end"] = 0.75,              
		hull = 10,
		maxhits = 1,
		 
		 
		callback = function(attk, wep)
			if SERVER and MRP_Police and MRP_Police.CoupMatraque then
				MRP_Police.CoupMatraque(wep, attk.len)
			end
		end,
	},
}

 
SWEP.Secondary.Attacks = {}
SWEP.Secondary.CanBash = false
SWEP.Secondary.PrimaryFallback = false
SWEP.Secondary.Automatic = false
SWEP.CanBlock = false

SWEP.MoveSpeed = 1
SWEP.IronSightsMoveSpeed = 1

