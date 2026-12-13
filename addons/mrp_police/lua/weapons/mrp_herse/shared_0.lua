-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_herse/shared.lua














SWEP.PrintName = "Herse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : lancer la herse devant soi. {touche:+use} maintenu sur une herse : la reprendre."
if CLIENT and MRP and MRP.Keys and MRP.Keys.Fill then SWEP.Instructions = MRP.Keys.Fill(SWEP.Instructions) end
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("duel")
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

