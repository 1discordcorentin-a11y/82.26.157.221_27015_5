-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_heist_cracker.lua






















AddCSLuaFile()

SWEP.PrintName = "Cracker de digicode"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = ("Gardez-le sur vous : maintenez %s sur un digicode (banque, casino, porte d'un joueur)."):format(CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+use") or "E")
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/zerochain/props_growop2/zgo2_tablet_vm.mdl"
SWEP.WorldModel = "models/modernlyrp/heist/cracker.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 90
SWEP.HoldType = "slam"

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

if not CLIENT then return end






local SCREEN_CORNER = Vector(-3.1, -3.2, 0.21)
local SCREEN_W, SCREEN_H = 6.4, 2.8
local HAND_Y = -3.1

 
 
 
local HAND_POS = Vector(5.864, -6.511, 1.341)
local HAND_ANG = Angle(-59.37, -163.95, -145.04)
local TP_Y = 2.5

 
local VM_UP, VM_FWD = 3, 1

function SWEP:CrackerObject()
	local mdl = self.MRPCracker

	if not IsValid(mdl) then
		mdl = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return nil end

		mdl:SetNoDraw(true)
		self.MRPCracker = mdl
	end

	return mdl
end

 
function SWEP:CrackerScreen()
	return "PRÊT", MRP.Brand.Peach
end

 
function SWEP:DrawCracker(pos, ang, screen)
	local mdl = self:CrackerObject()
	if not mdl then return end

	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()

	if not screen then return end

	local text, col = self:CrackerScreen()
	local s = MRP.S(1)
	local scale = 0.02 / s
	local w, h = SCREEN_W / 0.02 * s, SCREEN_H / 0.02 * s

	cam.Start3D2D(mdl:LocalToWorld(SCREEN_CORNER), (-mdl:GetRight()):AngleEx(mdl:GetUp()), scale)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.XS), MRP.Color.OverlayInk)
		MRP.Draw.Text(text, MRP.Font.MoneyMedium, w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()

	if not IsValid(owner) then
		self:DrawModel(flags)
		return
	end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = bone and owner:GetBoneMatrix(bone)
	if not m then return end

	local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())

	 
	self:DrawCracker(pos - ang:Right() * TP_Y, ang, false)
end

function SWEP:GetViewModelPosition(pos, ang)
	return pos + ang:Up() * VM_UP + ang:Forward() * VM_FWD, ang
end

 
function SWEP:PreDrawViewModel()
	render.SetBlend(0)
end

 
function SWEP:PostDrawViewModel()
	render.SetBlend(1)
end

function SWEP:ViewModelDrawn(vm)
	render.SetBlend(1)

	local bone = vm:LookupBone("tablet_main")
	local m = bone and vm:GetBoneMatrix(bone)
	if not m then return end

	local ang = m:GetAngles()

	self:DrawCracker(m:GetTranslation() - ang:Right() * HAND_Y, ang, true)
end

function SWEP:OnRemove()
	if IsValid(self.MRPCracker) then self.MRPCracker:Remove() end
end

