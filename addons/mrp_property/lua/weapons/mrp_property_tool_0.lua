-- oink.industries
-- lua source: addons/mrp_property/lua/weapons/mrp_property_tool.lua





















AddCSLuaFile()

SWEP.PrintName = "Outil immobilier"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "E + clic droit : mode porte ou zone. Clic gauche : porte ou coin. Clic droit : panneau. Recharger : créer ou éditeur."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 9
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

local function trace(owner)
	owner:LagCompensation(true)
	local tr = owner:GetEyeTrace()
	owner:LagCompensation(false)

	return tr
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.25)

	local owner = self:GetOwner()

	if not IsValid(owner) or not MRP_Property then return end

	 
	 
	if CLIENT then
		if IsFirstTimePredicted() and not owner:KeyDown(IN_USE) and MRP_Property.ToolZoneConfirm then
			MRP_Property.ToolZoneConfirm()
		end

		return
	end

	if not MRP_Property.DraftToggleDoor then return end

	if MRP_Property.ToolMode(owner) == "zone" then
		if owner:KeyDown(IN_USE) then return MRP_Property.DraftZoneUndo(owner) end

		return MRP_Property.DraftZoneCorner(owner, trace(owner))
	end

	MRP_Property.DraftToggleDoor(owner, trace(owner).Entity)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.25)

	if CLIENT then return end

	local owner = self:GetOwner()

	if not IsValid(owner) or not MRP_Property or not MRP_Property.DraftPlaceBoard then return end

	if owner:KeyDown(IN_USE) then return MRP_Property.ToggleToolMode(owner) end

	MRP_Property.DraftPlaceBoard(owner, trace(owner))
end

function SWEP:Reload()
	if SERVER then return end
	if not IsFirstTimePredicted() then return end
	if (self.nextEditor or 0) > RealTime() then return end

	self.nextEditor = RealTime() + 0.8

	if not MRP_Property then return end

	if MRP_Property.ToolReload then
		MRP_Property.ToolReload()
	elseif MRP_Property.OpenEditor then
		MRP_Property.OpenEditor()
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

		if IsValid(owner) and MRP_Property and MRP_Property.SendDraft then MRP_Property.SendDraft(owner) end

		return true
	end

	return
end

function SWEP:DrawHUD()
	if MRP_Property and MRP_Property.DrawToolHUD then MRP_Property.DrawToolHUD(self) end
end

