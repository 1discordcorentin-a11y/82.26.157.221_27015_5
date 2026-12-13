-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/weapons/zgo2_backpack/shared.lua





if SERVER then
	AddCSLuaFile("shared.lua")
end

SWEP.PrintName = "Backpack"
SWEP.Author = "ZeroChain"  
SWEP.Instructions = "LBM: Pickup | RMB: Open interface"  
SWEP.Contact = "https://www.gmodstore.com/users/76561198013322242"  
SWEP.Purpose = "LBM: Pickup | RMB: Open interface"
SWEP.AdminSpawnable = true  
SWEP.Spawnable = true  
SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix = "rpg"

SWEP.ViewModel = "models/zerochain/props_growop2/zgo2_backpack.mdl"
SWEP.WorldModel = "models/zerochain/props_growop2/zgo2_backpack.mdl"

                                                                                                                                                                                                                                                                                                                                                                                                                                                        

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("zerochain/zgo2/vgui/zgo2_backpack")
end

SWEP.AutoSwitchTo = true  
SWEP.AutoSwitchFrom = false  
SWEP.Slot = 3  
SWEP.SlotPos = 4  
SWEP.FiresUnderwater = false  
SWEP.Weight = 5  
SWEP.DrawCrosshair = true  
SWEP.Category = "Zeros GrowOP 2"
SWEP.DrawAmmo = false  
SWEP.base = "weapon_base"  
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.UseHands = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function SWEP:Initialize()
	self:SetWeaponHoldType("normal")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function SWEP:DrawWorldModel()
end

function SWEP:PreDrawViewModel(vm)
	return true
end

function SWEP:Holster()
	if not SERVER then return true end
	self:GetOwner():DrawViewModel(true)
	self:GetOwner():DrawWorldModel(true)

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

