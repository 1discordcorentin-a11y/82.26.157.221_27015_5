-- oink.industries
-- lua source: addons/mrp_saisons/lua/weapons/mrp_boule_neige.lua












AddCSLuaFile()

SWEP.PrintName = "Boules de neige"
SWEP.Author = "ModernlyRP"
SWEP.Purpose = "Clic droit : ramasser de la neige. Clic gauche : lancer. R : commencer un bonhomme de neige."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Boules")
	self:NetworkVar("Float", 0, "RamasseFin")
end

function SWEP:Initialize()
	self:SetHoldType("grenade")
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + 0.4)

	return true
end

function SWEP:Holster()
	self:SetRamasseFin(0)

	return true
end

local function settings() return MRP_Saisons end

function SWEP:PrimaryAttack()
	local S = settings()
	local owner = self:GetOwner()
	if not IsValid(owner) or not S then return end

	self:SetNextPrimaryFire(CurTime() + (S.BallsRate and S.BallsRate() or 0.7))

	if self:GetRamasseFin() > CurTime() then return end

	if self:GetBoules() <= 0 then
		if SERVER then S.Boules.Throw(owner, self) end
		return
	end

	self:SendWeaponAnim(ACT_VM_THROW)
	owner:SetAnimation(PLAYER_ATTACK1)
	self.RetourA = CurTime() + 0.45

	if IsFirstTimePredicted() then self:EmitSound("weapons/slam/throw.wav", 60, math.random(110, 125), 0.6) end

	if SERVER then S.Boules.Throw(owner, self) end
end

function SWEP:SecondaryAttack()
	local S = settings()
	local owner = self:GetOwner()
	if not IsValid(owner) or not S then return end

	local t = S.BallsScoop and S.BallsScoop() or 1.2

	self:SetNextSecondaryFire(CurTime() + t + 0.2)
	self:SetNextPrimaryFire(CurTime() + 0.3)

	if self:GetBoules() < (S.BallsMax and S.BallsMax() or 6) then
		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		self.RetourA = CurTime() + t
	end

	if SERVER then S.Boules.Scoop(owner, self) end
end

 
function SWEP:Reload()
	if SERVER and MRP_Saisons and MRP_Saisons.Bonhommes then MRP_Saisons.Bonhommes.Start(self:GetOwner()) end
end

function SWEP:Think()
	if self.RetourA and CurTime() >= self.RetourA then
		self.RetourA = nil
		self:SendWeaponAnim(ACT_VM_DRAW)
	end
end

 
function SWEP:CustomAmmoDisplay()
	self.AmmoDisplay = self.AmmoDisplay or {}
	self.AmmoDisplay.Draw = true
	self.AmmoDisplay.PrimaryClip = self:GetBoules()
	self.AmmoDisplay.PrimaryAmmo = -1

	return self.AmmoDisplay
end

if SERVER then return end

 









local SPHERE = "models/hunter/misc/sphere025x025.mdl"    
local BALL_VIEW = 0.36                                    
local BALL_WORLD = 0.34

local SNOW, ball

local function snowMat()
	if not SNOW then
		SNOW = CreateMaterial("mrp_saisons_boule", "VertexLitGeneric", {
			["$basetexture"] = "nature/snowfloor002a",
			["$model"] = 1,
		})
	end

	return SNOW
end

 
local function drawBall(pos, ang, scale)
	if not IsValid(ball) then
		ball = ClientsideModel(SPHERE, RENDERGROUP_OPAQUE)
		if not IsValid(ball) then return end
		ball:SetNoDraw(true)
	end

	ball:SetPos(pos)
	ball:SetAngles(ang)
	ball:SetModelScale(scale, 0)
	ball:SetupBones()

	render.MaterialOverride(snowMat())
	ball:DrawModel()
	render.MaterialOverride()
end

function SWEP:HoldsBall()
	return self:GetBoules() > 0 or self:GetRamasseFin() > CurTime()
end

function SWEP:PreDrawViewModel()
	 
	render.SetBlend(0)
end

function SWEP:ViewModelDrawn(vm)
	render.SetBlend(1)

	if not self:HoldsBall() then return end

	local bone = vm:LookupBone("ValveBiped.cube3")
	local m = bone and vm:GetBoneMatrix(bone)

	if not m then return end

	drawBall(m:GetTranslation(), m:GetAngles(), BALL_VIEW)
end

function SWEP:PostDrawViewModel()
	render.SetBlend(1)
end

function SWEP:DrawWorldModel()
	if self:GetBoules() <= 0 then return end

	local owner = self:GetOwner()
	local pos, ang = self:GetPos(), self:GetAngles()

	if IsValid(owner) then
		local id = owner:LookupAttachment("anim_attachment_RH")
		local at = id and id > 0 and owner:GetAttachment(id)

		if at then
			pos = at.Pos + at.Ang:Forward() * 2.5 + at.Ang:Right() * 1
			ang = at.Ang
		end
	end

	drawBall(pos, ang, BALL_WORLD)
end

function SWEP:DrawHUD()
	local fin = self:GetRamasseFin()

	if fin > CurTime() then
		local S = settings()
		local total = S and S.BallsScoop and S.BallsScoop() or 1.2
		local k = 1 - math.Clamp((fin - CurTime()) / total, 0, 1)
		local w, h = ScrW() * 0.12, 6
		local x, y = (ScrW() - w) / 2, ScrH() * 0.56

		local track = MRP.Color and MRP.Color.OverlayTrack or color_black
		local fill = MRP.Color and MRP.Color.Paper or color_white

		surface.SetDrawColor(track)
		surface.DrawRect(x, y, w, h)
		surface.SetDrawColor(fill)
		surface.DrawRect(x, y, w * k, h)
	end
end

