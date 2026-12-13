-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_heist_bag.lua
















AddCSLuaFile()

SWEP.PrintName = "Sac de braquage"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = ("%s sur une étagère du coffre : remplir. Clic droit : poser le sac."):format(CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+use") or "E")
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/sports_bag/sports_bag.mdl"
SWEP.WorldModel = "models/sports_bag/sports_bag.mdl"
SWEP.ViewModelFOV = 58
SWEP.UseHands = false
SWEP.HoldType = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

 
 
local GRIP = Vector(0, 0, 17)

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self.mrpDrawnAt = CurTime()

	return true
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)

	if CLIENT then return end

	local ply = self:GetOwner()

	if IsValid(ply) and MRP_Heist and MRP_Heist.DropBag then
		MRP_Heist.DropBag(ply, ply:GetAimVector() * 180 + Vector(0, 0, 60))
	end
end

if SERVER then return end

 
local function bagLoad(self)
	local H = MRP_Heist
	if not H or not H.BankBagCapacity then return 0 end

	local weight = self:GetNW2Int("MRPHeistWeight", 0)

	return math.Clamp(weight / math.max(1, self:GetNW2Int("MRPHeistCap", H.BankBagCapacity())), 0, 1)
end

 






function SWEP:GetViewModelPosition(pos, ang)
	local ply = self:GetOwner()
	local now = CurTime()
	local weight = bagLoad(self)

	 
	local since = now - (self.mrpDrawnAt or 0)
	local rise = 1 - math.Clamp(since / 0.35, 0, 1)
	rise = rise * rise

	 
	 
	local speed = IsValid(ply) and math.Clamp(ply:GetVelocity():Length2D() / 200, 0, 1.4) or 0
	local rate = Lerp(weight, 9, 6.5)
	local swayX = math.sin(now * rate * 0.5) * 1.1 * speed
	local swayZ = math.abs(math.sin(now * rate * 0.5)) * 1.3 * speed + math.sin(now * 1.6) * 0.25

	local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()

	 
	 
	 
	local out = pos
		+ fwd * 20
		+ right * (8 + swayX)
		- up * (21 + 3 * weight + 14 * rise - swayZ)

	 
	local a = Angle(ang.p, ang.y, ang.r)
	a:RotateAroundAxis(a:Up(), -90 + swayX * 1.5)
	a:RotateAroundAxis(a:Forward(), -6 - swayX)

	return out, a
end

 





function SWEP:DrawWorldModel()
	local ply = self:GetOwner()

	if not IsValid(ply) then
		self:DrawModel()
		return
	end

	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local handPos = bone and ply:GetBonePosition(bone)

	if not handPos then return end

	local ang = Angle(0, ply:GetRenderAngles().y - 90, 0)
	local pos = handPos - LocalToWorld(GRIP, angle_zero, vector_origin, ang) + ang:Up() * 2

	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:SetupBones()
	self:DrawModel()
	self:SetRenderOrigin()
	self:SetRenderAngles()
end

