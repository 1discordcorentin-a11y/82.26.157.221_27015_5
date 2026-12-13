-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_tool.lua














local M = MRP_Miner

local SWEP = {}

SWEP.Base = "weapon_base"
SWEP.PrintName = "Éditeur de mine (admin)"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "En main : l'éditeur de mine. Clic : poser, clic droit : retirer, molette : choisir."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true
 
 
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.Slot = 5
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:ShouldDrawViewModel() return false end

function SWEP:Deploy()
	self.mrpClosed = false
	return true
end

 
 
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	if CLIENT then self.mrpClosed = false end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
	function SWEP:DrawWorldModel() end

	function SWEP:Think()
		if self:GetOwner() ~= LocalPlayer() or self.mrpClosed then return end
		if not M.StartEditor or M.EditorActive() then return end

		if not MRP.HasAccess(LocalPlayer(), M.Privilege) then
			self.mrpClosed = true
			return MRP.Notify("L'éditeur de mine est réservé aux administrateurs de la mine.", "danger")
		end

		M.StartEditor()
		M.EditorByTool = true
	end

	function SWEP:Holster()
		if self:GetOwner() == LocalPlayer() then
			if M.Kit then M.Kit.Close() end
			if M.StopEditor then M.StopEditor() end
		end
		return true
	end

	function SWEP:OnRemove()
		if self:GetOwner() == LocalPlayer() then
			if M.Kit then M.Kit.Close() end
			if M.StopEditor then M.StopEditor() end
		end
	end

	 
	hook.Add("Think", "MRP_Miner.ToolWatch", function()
		if not M.EditorByTool or not M.EditorActive or not M.EditorActive() then
			M.EditorByTool = nil
			return
		end

		local wep = LocalPlayer():GetActiveWeapon()
		if not IsValid(wep) or (wep:GetClass() ~= M.ToolClass and wep:GetClass() ~= M.KitClass) then
			M.EditorByTool = nil
			M.StopEditor()
		end
	end)
end

weapons.Register(SWEP, M.ToolClass)









local KIT = table.Copy(SWEP)
KIT.PrintName = "Outil de mine"
KIT.Instructions = "En main : construire vos machines. Clic : construire, clic droit : reprendre, molette : choisir, R : tourner."
KIT.AdminOnly = false
KIT.Spawnable = false
KIT.Slot = 4
KIT.SlotPos = 3

if CLIENT then
	function KIT:Think()
		if self:GetOwner() ~= LocalPlayer() or self.mrpClosed then return end
		if not M.StartEditor or M.EditorActive() then return end
		if M.Kit and M.Kit.Busy() then return end

		if not M.Bool("build", true) then
			self.mrpClosed = true
			return MRP.Notify("La construction est fermée pour le moment.", "warning")
		end
		if not M.IsMiner(LocalPlayer()) and not MRP.HasAccess(LocalPlayer(), M.Privilege) then
			self.mrpClosed = true
			return MRP.Notify("L'outil de mine est réservé aux mineurs.", "danger")
		end

		 
		if M.Kit then return M.Kit.Open() end
		M.StartEditor("build")
		M.EditorByTool = true
	end
end

weapons.Register(KIT, M.KitClass)

