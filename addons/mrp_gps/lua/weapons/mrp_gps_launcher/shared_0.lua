-- oink.industries
-- lua source: addons/mrp_gps/lua/weapons/mrp_gps_launcher/shared.lua

























SWEP.PrintName = "Lance-traceur"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : tirer une capsule GPS sur un véhicule (elle vole : anticipez). R : changer de cassette."
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 9
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/modernlyrp/lanceurs/traceur.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = true
SWEP.HoldType = "smg"

SWEP.Primary.ClipSize = 4
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "mrp_gps_dart"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DeployTime = 0.8     
SWEP.ReloadTime = 2.1     







SWEP.ReloadCues = {
	{ at = 0.03, snd = "MRPGPS.Launcher.Eject" },
	{ at = 0.40, snd = "MRPGPS.Launcher.Insert" },
	{ at = 0.72, snd = "MRPGPS.Launcher.Arm" },
}

local TR = MRP_GPS.Tracker

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Loaded")           
	self:NetworkVar("Float", 0, "ReloadStart")
	self:NetworkVar("Float", 1, "ReloadEnd")      
	self:NetworkVar("Float", 2, "DeployAt")
	self:NetworkVar("Float", 3, "FiredAt")        
	self:NetworkVar("Float", 4, "DryAt")          
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetDeployAt(CurTime())
	self:SetReloadEnd(0)
	self:SetLoaded(math.max(self:Clip1(), 0))
	self:SetNextPrimaryFire(CurTime() + self.DeployTime)

	if IsFirstTimePredicted() then self:EmitSound("MRPGPS.Launcher.Deploy") end

	return true
end

function SWEP:Holster()
	 
	self:SetReloadEnd(0)

	if IsFirstTimePredicted() and IsValid(self:GetOwner()) then self:EmitSound("MRPGPS.Launcher.Holster") end

	return true
end

local function fireDelay()
	return math.max(0.5, tonumber(TR.Get("launcher_reload")) or 1.5)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()

	if not IsValid(owner) or self:GetReloadEnd() > 0 then return end

	 
	if self:Clip1() <= 0 then
		self:SetNextPrimaryFire(CurTime() + 0.45)
		self:SetDryAt(CurTime())

		if IsFirstTimePredicted() then self:EmitSound("MRPGPS.Launcher.Empty") end

		return
	end

	 
	if not TR.IsPolice(owner) then
		self:SetNextPrimaryFire(CurTime() + 1)

		if SERVER then MRP.NotifyPlayer(owner, "Réservé aux forces de l'ordre.", "danger") end

		return
	end

	self:SetNextPrimaryFire(CurTime() + fireDelay())

	if SERVER and not self:ShootDart() then return end

	self:TakePrimaryAmmo(1)
	self:SetLoaded(math.max(self:Clip1(), 0))
	self:SetFiredAt(CurTime())
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)

	if IsFirstTimePredicted() then
		self:EmitSound("MRPGPS.Launcher.Fire")
		owner:ViewPunch(Angle(-2.2, util.SharedRandom("mrp_gps_kick", -0.6, 0.6), 0))

		 
		local fx = EffectData()
		fx:SetEntity(self)
		util.Effect("mrp_gps_puff", fx)
	end
end

function SWEP:SecondaryAttack() end

function SWEP:Reload()
	local owner = self:GetOwner()

	if not IsValid(owner) or self:GetReloadEnd() > 0 then return end
	if self:Clip1() >= self.Primary.ClipSize then return end
	if owner:GetAmmoCount(self:GetPrimaryAmmoType()) <= 0 then return end
	if CurTime() < self:GetDeployAt() + self.DeployTime then return end

	local t = self.ReloadTime

	 
	 
	self:SendWeaponAnim(ACT_VM_IDLE)
	owner:SetAnimation(PLAYER_RELOAD)

	self:SetReloadStart(CurTime())
	self:SetReloadEnd(CurTime() + t)
	self:SetNextPrimaryFire(CurTime() + t)
end

 
function SWEP:ReloadFrac()
	local e = self:GetReloadEnd()
	if e <= 0 then return nil end

	local s = self:GetReloadStart()

	return math.Clamp((CurTime() - s) / math.max(e - s, 0.01), 0, 1)
end

function SWEP:Think()
	local e = self:GetReloadEnd()
	if e <= 0 then return end

	local frac = self:ReloadFrac()

	 
	 
	if IsFirstTimePredicted() then
		local s = self:GetReloadStart()

		if self.MRPCueFor ~= s then self.MRPCueFor, self.MRPCue = s, 0 end

		local cue = self.ReloadCues[self.MRPCue + 1]

		while cue and frac >= cue.at do
			self.MRPCue = self.MRPCue + 1
			self:EmitSound(cue.snd)
			cue = self.ReloadCues[self.MRPCue + 1]
		end
	end

	if CurTime() < e then return end

	self:SetReloadEnd(0)

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	local ammo = self:GetPrimaryAmmoType()
	local n = math.min(self.Primary.ClipSize - self:Clip1(), owner:GetAmmoCount(ammo))

	if n > 0 then
		self:SetClip1(self:Clip1() + n)
		owner:RemoveAmmo(n, ammo)
	end

	self:SetLoaded(math.max(self:Clip1(), 0))
end

