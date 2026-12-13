-- oink.industries
-- lua source: addons/mrp_bank/lua/weapons/mrp_bank_hacktool/shared.lua
























AddCSLuaFile()

SWEP.PrintName = "Boîtier de piratage"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche sur un distributeur, une cassette de billets ou les portes d'un fourgon de la banque. "
	.. "Gardez-le sur vous pour le terminal de sécurité de la banque et l'alarme de la bijouterie."
SWEP.Category = "ModernlyRP"

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/zerochain/props_growop2/zgo2_tablet_vm.mdl"
SWEP.WorldModel = "models/modernlyrp/piratage/boitier.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 90

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("slam")
end


function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)

	if not SERVER then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local tr = owner:GetEyeTrace()
	local atm = tr.Entity

	 
	if IsValid(atm) and MRP_Bank and (atm:GetClass() == MRP_Bank.Class.Cassette or atm:GetClass() == MRP_Bank.Class.FundBag)
		and tr.HitPos:DistToSqr(owner:EyePos()) <= 90 * 90 then
		local ok, why = MRP_Bank.Convoy.Crack(owner, atm)

		if ok then
			MRP.NotifyPlayer(owner, "Forçage de la cassette : restez à côté.", "info", 5)
		elseif why then
			MRP.NotifyPlayer(owner, why, "warning", 5)
		end

		return
	end

	 
	local van = MRP_Bank and MRP_Bank.VehicleOf(atm)

	if van and MRP_Bank.IsVan(van) and tr.HitPos:DistToSqr(owner:EyePos()) <= 120 * 120 then
		local ok, why = MRP_Bank.Convoy.CrackVan(owner, van)

		if ok then
			MRP.NotifyPlayer(owner, ("Forçage des portes : restez à côté du fourgon (%d s)."):format(MRP_Bank.CrackTime()), "info", 5)
		elseif why then
			MRP.NotifyPlayer(owner, why, "warning", 5)
		end

		return
	end

	if not IsValid(atm) or not MRP_Bank or atm:GetClass() ~= MRP_Bank.Class.ATM
		or tr.HitPos:DistToSqr(owner:EyePos()) > 90 * 90 then
		return MRP.NotifyPlayer(owner, "Visez un distributeur, de près.", "info", 3)
	end

	local ok, why = MRP_Bank.Hack.Start(owner, atm)

	if not ok then
		if why then MRP.NotifyPlayer(owner, why, "warning", 5) end
		return
	end

	MRP.NotifyPlayer(owner, "Boîtier branché. Restez près de la machine jusqu'au déchiffrement.", "info", 6)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if not CLIENT then return end








 
 
local HAND_POS = Vector(6.798, -6.682, -0.893)
local HAND_ANG = Angle(-69.79, 124.45, -78.42)

local VM_UP, VM_FWD = 3, 1

function SWEP:BoxObject()
	local mdl = self.MRPBox

	if not IsValid(mdl) then
		mdl = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return nil end

		mdl:SetNoDraw(true)
		self.MRPBox = mdl
	end

	return mdl
end

 
function SWEP:DrawBox(pos, ang)
	local mdl = self:BoxObject()
	if not mdl then return end

	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()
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

	self:DrawBox(LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles()))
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

	self:DrawBox(m:GetTranslation(), m:GetAngles())
end

function SWEP:OnRemove()
	if IsValid(self.MRPBox) then self.MRPBox:Remove() end
end

