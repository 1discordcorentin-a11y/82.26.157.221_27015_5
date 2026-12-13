-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_jewelry_cutter.lua








AddCSLuaFile()

SWEP.PrintName = "Coupe-verre"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = ("En main : %s sur une vitrine pour la découper en silence."):format(CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+use") or "E")
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

 
 
 
 
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/glass_cutter/glass_cutter.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.HoldType = "knife"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

if SERVER then return end








local OFFSET_POS = Vector(3, -1.49, -1.34)
local OFFSET_ANG = Angle(1, 90, 77.8)

 
 
local VIEW_POS = OFFSET_POS + Vector(0.212, -0.017, -0.977) * 1.3

 
SWEP.MRPViewOffset = Vector(-14, 3, 14)

local function J() return MRP_Jewelry end

function SWEP:GetViewModelPosition(pos, ang)
	if J() and J().ToolViewPosition then return J().ToolViewPosition(self, pos, ang) end
	return pos, ang
end

 
 
function SWEP:PreDrawViewModel(vm)
	if J() and J().DrawToolView then J().DrawToolView(self, vm, VIEW_POS, OFFSET_ANG) end
	return true
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()

	if IsValid(owner) and J() and J().DrawToolInHand and J().DrawToolInHand(self, owner, OFFSET_POS, OFFSET_ANG) then
		return
	end

	self:DrawModel()
end

function SWEP:OnRemove()
	if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
end

