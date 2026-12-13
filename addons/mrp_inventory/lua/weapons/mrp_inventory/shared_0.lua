-- oink.industries
-- lua source: addons/mrp_inventory/lua/weapons/mrp_inventory/shared.lua


















if SERVER then
	AddCSLuaFile()
end

SWEP.Base      = "weapon_base"
SWEP.PrintName = "Inventaire"
SWEP.Author    = "ModernlyRP"
SWEP.Purpose   = "Range ce qui est visé, ouvre l'inventaire."
SWEP.Instructions = "Clic gauche : ranger ce qui est visé. Clic droit : ouvrir."
SWEP.Category  = "ModernlyRP"

SWEP.Spawnable      = true
SWEP.AdminOnly      = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true
SWEP.Slot           = 2      
SWEP.SlotPos        = 0
SWEP.HoldType       = "normal"

 
 
 
SWEP.ViewModel  = ""
SWEP.WorldModel = ""
SWEP.UseHands   = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

 
 
 
 
 
 

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)

	self:ApplyModels()
end

function SWEP:Deploy()
	self:ApplyModels()

	return true
end

function SWEP:ApplyModels()
	if not MRP_Inventory or not MRP_Inventory.ViewModel then return end

	local view = MRP_Inventory.ViewModel()
	local world = MRP_Inventory.WorldModel()

	if self.ViewModel ~= view then
		self.ViewModel = view

		 
		 
		 
		self.UseHands = view ~= ""

		local owner = self:GetOwner()

		if view ~= "" and IsValid(owner) and owner.GetViewModel then
			local vm = owner:GetViewModel()

			if IsValid(vm) then vm:SetModel(view) end
		end
	end

	if self.WorldModel ~= world then
		self.WorldModel = world

		if SERVER then self:SetModel(world) end
	end
end

 
 
 

 
function SWEP:Cool(delay)
	self:SetNextPrimaryFire(CurTime() + (delay or 0.3))
	self:SetNextSecondaryFire(CurTime() + (delay or 0.3))
end

function SWEP:PrimaryAttack()
	self:Cool(0.4)

	if not CLIENT then return end
	if not IsFirstTimePredicted() then return end

	net.Start("mrp_inventory.StoreAimed")
	net.SendToServer()
end

function SWEP:SecondaryAttack()
	self:Cool(0.4)

	 
	 
	if not CLIENT then return end
	if not IsFirstTimePredicted() then return end

	MRP_Inventory.Open()
end

function SWEP:Reload()
	 
	if (self.m_nextReload or 0) > CurTime() then return end

	self.m_nextReload = CurTime() + 1

	 
end

 
 
 

if CLIENT then
	function SWEP:DrawHUD()
		 
		 
	end
end

