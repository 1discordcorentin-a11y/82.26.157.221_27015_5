-- oink.industries
-- lua source: addons/mrp_eboueur/lua/weapons/mrp_eboueur_gants/shared.lua













SWEP.PrintName = "Gants d'éboueur"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Touche d'usage sur un conteneur : un sac. Clic tenu : viser, relâcher : lancer. Touche de rechargement au point de vidage : vider la benne."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 60

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.MRPEboueur = true

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ChargeStart")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

local function E() return MRP_Eboueur end

function SWEP:Carried()
	local owner = self:GetOwner()
	if not IsValid(owner) or not E() then return 0 end
	return owner:GetNW2Int(E().NW.porte, 0)
end

 
function SWEP:CurrentCharge()
	local start = self:GetChargeStart()
	if start <= 0 or not E() or not E().Charge then return nil end
	return E().Charge(CurTime() - start)
end

function SWEP:PrimaryAttack()
	if self:GetChargeStart() > 0 then return end
	if self:Carried() <= 0 then
		self:SetNextPrimaryFire(CurTime() + 0.4)
		return
	end
	self:SetChargeStart(CurTime())
	self:SetHoldType("grenade")
end

function SWEP:SecondaryAttack()
	if self:GetChargeStart() > 0 then
		self:SetChargeStart(0)
		self:SetHoldType("normal")
	end
end

function SWEP:Reload()
	if SERVER and E() and E().ReloadGloves then E().ReloadGloves(self:GetOwner()) end
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local start = self:GetChargeStart()
	if start > 0 and not owner:KeyDown(IN_ATTACK) then
		local charge = E() and E().Charge(CurTime() - start) or 0.5
		self:SetChargeStart(0)
		self:SetNextPrimaryFire(CurTime() + 0.35)
		self:SetHoldType("normal")
		owner:SetAnimation(PLAYER_ATTACK1)

		if SERVER then
			E().Throw(owner, charge)
		elseif IsFirstTimePredicted() then
			owner:ViewPunch(Angle(-3, 0, 0))
		end
	end
end

function SWEP:Holster()
	self:SetChargeStart(0)
	return true
end

function SWEP:Deploy()
	self:SetChargeStart(0)
	self:SetHoldType("normal")
	return true
end

 
function SWEP:ShouldDropOnDie() return false end

