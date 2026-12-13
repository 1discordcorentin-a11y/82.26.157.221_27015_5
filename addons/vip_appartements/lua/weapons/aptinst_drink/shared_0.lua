-- oink.industries
-- lua source: addons/vip_appartements/lua/weapons/aptinst_drink/shared.lua














SWEP.PrintName = "Verre"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
 
 
 
 
SWEP.WorldModel = "models/mark2580/gtav/barstuff/TequSunrise.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "slam"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local SIP = 1.4         
local CHEERS = 1.1      
SWEP.SipTime, SWEP.CheersTime = SIP, CHEERS

function SWEP:SetupDataTables()
	self:NetworkVar("String", 0, "Drink")
	self:NetworkVar("Int", 0, "Sips")
	self:NetworkVar("Float", 0, "SipAt")
	self:NetworkVar("Float", 1, "CheersAt")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:DrinkDef()
	local C = AptInst and AptInst.Config
	for _, d in ipairs(C and C.Drinks or {}) do
		if d.id == self:GetDrink() then return d end
	end
end

function SWEP:PrimaryAttack()
	if self:GetSips() <= 0 then return end
	self:SetNextPrimaryFire(CurTime() + SIP + 0.2)
	self:SetNextSecondaryFire(CurTime() + SIP + 0.2)
	self:SetSipAt(CurTime())
	if SERVER then self:ServerSip(SIP) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 2.5)
	self:SetNextPrimaryFire(CurTime() + CHEERS)
	self:SetCheersAt(CurTime())
	if SERVER then self:ServerCheers() end
end

function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end

