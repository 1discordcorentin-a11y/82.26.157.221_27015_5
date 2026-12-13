-- oink.industries
-- lua source: addons/mrp_tuning/lua/weapons/mrp_tuning_zone_tool.lua















AddCSLuaFile()

SWEP.PrintName = "Zone d'atelier"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : coins puis valider. Molette : hauteur. Clic droit : retirer la boîte visée."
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

	local owner = self:GetOwner()
	if not IsValid(owner) or not MRP_Tuning then return end

	 
	 
	if CLIENT then
		if IsFirstTimePredicted() and not owner:KeyDown(IN_USE) and MRP_Tuning.ZoneToolConfirm then
			MRP_Tuning.ZoneToolConfirm()
		end

		return
	end

	if not MRP_Tuning.ZoneCorner then return end

	if owner:KeyDown(IN_USE) then return MRP_Tuning.ZoneCancel(owner) end

	MRP_Tuning.ZoneCorner(owner)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)

	if CLIENT then return end

	local owner = self:GetOwner()

	if IsValid(owner) and MRP_Tuning and MRP_Tuning.ZoneRemoveAimed then MRP_Tuning.ZoneRemoveAimed(owner) end
end

function SWEP:Reload() end

if SERVER then
	function SWEP:Deploy()
		local owner = self:GetOwner()

		 
		if IsValid(owner) and not (MRP_Tuning and MRP_Tuning.PRIV_MANAGE and MRP.HasAccess(owner, MRP_Tuning.PRIV_MANAGE)) then
			timer.Simple(0, function()
				if IsValid(self) then self:Remove() end
			end)

			return false
		end

		if MRP_Tuning.SendAtelierZones then MRP_Tuning.SendAtelierZones(owner) end

		return true
	end

	return
end







function SWEP:Deploy()
	if MRP.Pose and MRP.Pose.IsOpen and MRP.Pose.IsOpen() then return true end

	gui.EnableScreenClicker(false)

	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if p.ClassName == "MRPBackdrop" and not IsValid(p.m_frame) then p:Remove() end
	end

	return true
end

function SWEP:DrawHUD()
	if MRP_Tuning and MRP_Tuning.DrawZoneToolHUD then MRP_Tuning.DrawZoneToolHUD(self) end
end

