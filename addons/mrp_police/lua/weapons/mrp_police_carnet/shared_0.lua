-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_carnet/shared.lua












SWEP.PrintName    = "Carnet d'amendes"
SWEP.Author       = "ModernlyRP"
SWEP.Instructions = "Clic gauche : verbaliser la personne ou le conducteur visé."
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot    = 1
SWEP.SlotPos = 5

SWEP.ViewModel    = "models/weapons/c_arms.mdl"
SWEP.WorldModel   = ""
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

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:ShouldDropOnDie() return false end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
	function SWEP:PrimaryAttack()
		if not IsFirstTimePredicted() then return end
		if (self.mrpNextMenu or 0) > RealTime() then return end

		self.mrpNextMenu = RealTime() + 0.4

		if MRP_Police and MRP_Police.OuvrirCarnet then MRP_Police.OuvrirCarnet() end
	end

	 
	function SWEP:PreDrawViewModel() return true end

	function SWEP:DrawHUD()
		if MRP_Police and MRP_Police.DrawCarnet then MRP_Police.DrawCarnet() end
	end
else
	function SWEP:PrimaryAttack()
		self:SetNextPrimaryFire(CurTime() + 0.4)
	end
end

