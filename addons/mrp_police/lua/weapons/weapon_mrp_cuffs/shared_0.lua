-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/weapon_mrp_cuffs/shared.lua
















local CFG = MRP_Police and MRP_Police.Config or {}

local VIEW  = CFG.ViewModel or "models/sterling/c_enhanced_handcuffs.mdl"
local WORLD = CFG.WorldModel or "models/sterling/w_enhanced_handcuffs.mdl"

 
 
 
local HAS_VIEW  = file.Exists(VIEW, "GAME")
local HAS_WORLD = file.Exists(WORLD, "GAME")
SWEP.MRPHasView = HAS_VIEW

SWEP.PrintName    = "Menottes"
SWEP.Author       = "ModernlyRP"
SWEP.Instructions = "Clic gauche : menotter. Clic droit : actions sur le suspect. R : escorter, véhicule."
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable      = false
SWEP.AdminOnly      = true

SWEP.Slot    = 1
SWEP.SlotPos = 4

SWEP.ViewModel    = HAS_VIEW and VIEW or (CFG.ViewFallback or "models/weapons/c_arms.mdl")
SWEP.WorldModel   = HAS_WORLD and WORLD or ""
SWEP.ViewModelFOV = CFG.ViewModelFOV or 85
SWEP.UseHands     = true

SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Cible")
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Float", 1, "Fin")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

 
 
function SWEP:Deploy()
	if not HAS_VIEW then return true end

	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	local seq = IsValid(vm) and vm:LookupSequence("deploy") or -1

	if seq >= 0 then
		vm:SendViewModelMatchingSequence(seq)
	else
		self:SendWeaponAnim(ACT_VM_IDLE)
	end

	return true
end

function SWEP:ShouldDropOnDie() return false end

function SWEP:EnCours()
	return self:GetFin() > 0 and IsValid(self:GetCible())
end

 
 
 
 

if CLIENT then
	function SWEP:PrimaryAttack() end
	function SWEP:Reload() end

	function SWEP:SecondaryAttack()
		if not IsFirstTimePredicted() then return end
		if (self.mrpNextMenu or 0) > RealTime() then return end

		self.mrpNextMenu = RealTime() + 0.4

		if MRP_Police and MRP_Police.OuvrirMenuSuspect then MRP_Police.OuvrirMenuSuspect() end
	end

	function SWEP:PreDrawViewModel()
		 
		if not HAS_VIEW then return true end
	end

	function SWEP:DrawHUD()
		if MRP_Police and MRP_Police.DrawCuffTool then MRP_Police.DrawCuffTool(self) end
	end
end

