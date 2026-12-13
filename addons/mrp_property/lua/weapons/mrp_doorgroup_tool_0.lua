-- oink.industries
-- lua source: addons/mrp_property/lua/weapons/mrp_doorgroup_tool.lua











AddCSLuaFile()

SWEP.PrintName = "Groupe de portes"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : coins puis groupe. Molette : hauteur. Clic droit : annuler. Rechargement : retirer la zone visée."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.HoldType = "pistol"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.25)

	if CLIENT and IsFirstTimePredicted() and MRP_Property and MRP_Property.DoorGroupClick then
		MRP_Property.DoorGroupClick()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.25)

	if CLIENT and IsFirstTimePredicted() and MRP_Property and MRP_Property.DoorGroupCancel then
		MRP_Property.DoorGroupCancel()
	end
end

function SWEP:Reload()
	if CLIENT and IsFirstTimePredicted() and (self.NextRemove or 0) < RealTime()
		and MRP_Property and MRP_Property.DoorGroupRemove then
		self.NextRemove = RealTime() + 0.5
		MRP_Property.DoorGroupRemove()
	end
end

if SERVER then
	function SWEP:Deploy()
		local owner = self:GetOwner()

		 
		if IsValid(owner) and MRP_Property and MRP_Property.CanManage and not MRP_Property.CanManage(owner) then
			timer.Simple(0, function()
				if IsValid(self) then self:Remove() end
			end)

			return false
		end

		return true
	end

	return
end

function SWEP:DrawHUD()
	if MRP_Property and MRP_Property.DrawDoorGroupHUD then MRP_Property.DrawDoorGroupHUD() end
end

