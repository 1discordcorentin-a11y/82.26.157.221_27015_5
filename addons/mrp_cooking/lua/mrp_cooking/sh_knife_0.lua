-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_knife.lua

















local C = MRP_Cooking

 
function C.AimedBoard(ply)
	local tr = ply:GetEyeTrace()
	if not tr.Hit or tr.HitPos:DistToSqr(ply:EyePos()) > 110 * 110 then return nil end

	local ent = tr.Entity
	if not IsValid(ent) then return nil end
	if ent:GetClass() == C.FoodClass and ent.GetHolder and IsValid(ent:GetHolder()) then ent = ent:GetHolder() end
	if ent:GetClass() == C.Stations.board.class then return ent end
end

local SWING_RATE = 1.6        
local REST = 0.15

local SWEP = {}

SWEP.Base = "weapon_base"
SWEP.PrintName = "Couteau de cuisine"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Posez un ingrédient sur votre planche, visez-le et faites clic gauche pour le découper."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/tfa_nmrih/v_me_kitknife.mdl"
SWEP.WorldModel = "models/weapons/tfa_nmrih/w_me_kitknife.mdl"
SWEP.ViewModelFOV = 50
SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = "knife"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "IdleAt")
end

if CLIENT then
	 
	 
	local SCALE = Matrix()
	SCALE:Scale(Vector(1.3, 1.3, 1.3))

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		local bone = IsValid(owner) and owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		if not m then
			self:SetRenderOrigin(nil)
			self:SetRenderAngles(nil)
			self:DisableMatrix("RenderMultiply")
			return self:DrawModel()
		end
		local pos, ang = m:GetTranslation(), m:GetAngles()
		pos = pos + ang:Forward() * 3.5 + ang:Right() * 1 + ang:Up() * -1
		ang:RotateAroundAxis(ang:Up(), -1)
		ang:RotateAroundAxis(ang:Right(), 5)
		ang:RotateAroundAxis(ang:Forward(), 178)
		self:EnableMatrix("RenderMultiply", SCALE)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

local function play(self, name, rate)
	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	if not IsValid(vm) then return 0 end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	vm:SetPlaybackRate(rate)
	return vm:SequenceDuration(seq) / rate
end

function SWEP:Deploy()
	local t = play(self, "Draw", 1.2)
	self:SetNextPrimaryFire(CurTime() + math.min(t, 0.5))
	self:SetIdleAt(CurTime() + t)
	return true
end

function SWEP:Holster()
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	local board = C.IsCook(owner) and C.AimedBoard(owner)
	if board and C.OwnerOf(board) == owner then
		self:SetNextPrimaryFire(CurTime() + 0.6)
		if SERVER then
			local ok, why = C.Perform(owner, board, "knife")
			if not ok and why then MRP.NotifyPlayer(owner, why, "warning", 3) end
		end
		return
	end

	 
	local t = play(self, "Attack_Quick", SWING_RATE)
	self:SetNextPrimaryFire(CurTime() + t * 0.7 + REST)
	self:SetIdleAt(CurTime() + t)
	owner:SetAnimation(PLAYER_ATTACK1)
	if IsFirstTimePredicted() then self:EmitSound("Weapon_KitKnife.SwingLight") end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Think()
	local idleAt = self:GetIdleAt()
	if idleAt > 0 and CurTime() >= idleAt then
		self:SetIdleAt(0)
		play(self, "Idle", 1)
	end
end

weapons.Register(SWEP, C.KnifeClass)

