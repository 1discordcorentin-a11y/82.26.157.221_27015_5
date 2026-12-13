-- oink.industries
-- lua source: addons/mrp_livreur/lua/weapons/mrp_livreur_colis/shared.lua









SWEP.PrintName = "Colis"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Livrer les colis de Rockford Parcel Service."
SWEP.Instructions = "Clic droit près du fourgon : prendre un colis. Clic gauche tenu puis relâché : lancer."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 1
SWEP.SlotPos = 6

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ChargeStart")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

local function hasParcel(ply)
	return IsValid(ply) and ply:GetNW2Bool("mrpLivHand", false)
end

function SWEP:HasParcel() return hasParcel(self:GetOwner()) end

 
function SWEP:ParcelKind()
	local ply = self:GetOwner()
	return IsValid(ply) and ply:GetNW2String("mrpLivKind", "") or ""
end

 
function SWEP:Power()
	local start = self:GetChargeStart()
	if start <= 0 then return 0 end
	local L = MRP_Livreur
	local full = (L and L.Booted) and L.Num("throw_charge") or 1.1
	return math.Clamp((CurTime() - start) / full, 0, 1)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.1)
	if self:GetChargeStart() > 0 then return end

	local ply = self:GetOwner()
	if not hasParcel(ply) then
		if SERVER and (self.mrpNextHint or 0) < CurTime() then
			self.mrpNextHint = CurTime() + 3
			MRP.NotifyPlayer(ply, "{touche:+attack2} près de l'arrière du fourgon pour prendre un colis.", "info", 4)
		end
		self:SetNextPrimaryFire(CurTime() + 0.5)
		return
	end

	 
	local L = MRP_Livreur
	if L and L.KindNoThrow and L.KindNoThrow(self:ParcelKind()) then
		self:SetNextPrimaryFire(CurTime() + 0.6)
		if SERVER and L.Booted then L.HandPrimary(ply) end
		return
	end

	self:SetChargeStart(CurTime())
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
	if CLIENT then return end

	local L = MRP_Livreur
	if not L or not L.Booted then return end

	local ok, why = L.TakeParcel(self:GetOwner())
	if not ok and why then MRP.NotifyPlayer(self:GetOwner(), why, "warning", 4) end
end

function SWEP:Think()
	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local kind = self:ParcelKind()
	self:SetHoldType(hasParcel(ply) and (kind == "encombrant" and "duel" or "slam") or "normal")

	local start = self:GetChargeStart()
	if start <= 0 then return end

	if not hasParcel(ply) then
		self:SetChargeStart(0)
		return
	end

	if ply:KeyDown(IN_ATTACK) then return end

	 
	local power = self:Power()
	self:SetChargeStart(0)
	self:SetNextPrimaryFire(CurTime() + 0.4)

	if SERVER then
		local L = MRP_Livreur
		if L and L.Booted then L.Throw(ply, power) end
		ply:SetAnimation(PLAYER_ATTACK1)
	end
end

function SWEP:Holster()
	self:SetChargeStart(0)
	return true
end

function SWEP:Reload() end

 
 
local HINTS = {
	none = { { bind = "+attack2", text = "Prendre un colis au fourgon" } },
	encombrant = { { bind = "+attack", text = "Poser sur le paillasson" } },
	retour = { { bind = "+attack2", text = "Charger au fourgon" } },
	lancer = { { bind = "+attack", text = "Tenir puis lâcher pour lancer" } },
}

function SWEP:MRPHints()
	if not self:HasParcel() then return HINTS.none end

	local kind = self:ParcelKind()
	if kind == "encombrant" then return HINTS.encombrant end
	if kind == "retour" then return HINTS.retour end

	return HINTS.lancer
end

