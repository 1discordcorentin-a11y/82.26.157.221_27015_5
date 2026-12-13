-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_paquet/shared.lua


















SWEP.Base = "weapon_base"
SWEP.PrintName = "Paquet de cigarettes"
SWEP.Category = "ModernlyRP - Tabac"
SWEP.Instructions = "Clic gauche : sortir une cigarette"
SWEP.Spawnable = false
SWEP.Slot = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.UseHands = false
SWEP.ViewModel = "models/weapons/c_arms_citizen.mdl"
SWEP.WorldModel = "models/modernlyrp/tabac/paquet.mdl"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.PaquetSkin = 0
SWEP.MRPPaquet = true

local T = MRP_Tabac
T.Paquet = T.Paquet or {}
local P = T.Paquet

P.Model = SWEP.WorldModel
 
 
 
 
P.Echelle = 0.65
P.MainJoueur = 1.3
P.Rabat = 0.3                
P.Sortie = 1.0               
P.Monte = 2.6                
P.RabatOuvert = Angle(-105, 0, 0)    

 
 
 
 
 
 
P.PrisePos = Vector(-0.070, -0.170, -0.965)
P.PriseAng = Angle(4.0, 74.0, -13.4)
P.Doigts = {
	["ValveBiped.Bip01_R_Finger0"] = Angle(24.1, -9.8, 0),
	["ValveBiped.Bip01_R_Finger01"] = Angle(-2.3, 6.6, 0),
	["ValveBiped.Bip01_R_Finger02"] = Angle(-6.3, 5.2, 0),
	["ValveBiped.Bip01_R_Finger1"] = Angle(0.4, 7.5, 0),
	["ValveBiped.Bip01_R_Finger12"] = Angle(0, -3.8, 0),
	["ValveBiped.Bip01_R_Finger2"] = Angle(0, 15.6, 0),
	["ValveBiped.Bip01_R_Finger21"] = Angle(0.8, 0, 0),
	["ValveBiped.Bip01_R_Finger3"] = Angle(-0.1, 14.0, 0),
	["ValveBiped.Bip01_R_Finger31"] = Angle(6.2, -1.8, 0),
	["ValveBiped.Bip01_R_Finger32"] = Angle(0.6, -1.2, 0),
	["ValveBiped.Bip01_R_Finger4"] = Angle(1.0, 14.3, 0),
	["ValveBiped.Bip01_R_Finger41"] = Angle(0.6, 7.0, 0),
	["ValveBiped.Bip01_R_Finger42"] = Angle(3.8, -0.9, 0),
}
 
 
P.PouceMax = 0.45

 
 
P.Places = {
	{ 0.26, 1.04 }, { 0.26, 0.52 }, { 0.26, 0 }, { 0.26, -0.52 }, { 0.26, -1.04 },
	{ -0.26, 1.04 }, { -0.26, 0.52 }, { -0.26, 0 }, { -0.26, -0.52 }, { -0.26, -1.04 },
}
P.BasCigarette = 0.1         

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * t * (t * (t * 6 - 15) + 10)
end

function P.Est(w)
	return IsValid(w) and w.MRPPaquet == true
end

 
function P.De(ply)
	for _, w in ipairs(ply:GetWeapons()) do
		if P.Est(w) then return w end
	end
end

 
 
 
function P.Geste(w, now)
	if not w:GetSortie() then return 0, 0, 0 end

	local t = (now or CurTime()) - w:GetSortieAt()
	local pouce = t < P.Rabat and ease(t / P.Rabat) or 1 - ease((t - P.Rabat) / 0.25)

	return pouce, ease(t / P.Rabat), ease((t - P.Rabat) / (P.Sortie - P.Rabat - 0.1))
end

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Count")
	self:NetworkVar("Float", 0, "SortieAt")
	self:NetworkVar("Bool", 0, "Sortie")
end

function SWEP:Initialize()
	self:SetModel(self.WorldModel)
	self:SetHoldType("normal")
	self:SetSkin(self.PaquetSkin or 0)

	if SERVER then self:SetCount(math.floor(T.Num("paquet_cigarettes"))) end
end

 
 
function SWEP:GetButtonAmount() return (P.Geste(self)) * P.PouceMax end
function SWEP:GetMouthLift() return 0 end
function SWEP:GetInserting() return false end
function SWEP:GetInsertAt() return 0 end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)

	if self:GetSortie() or self:GetCount() <= 0 then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	 
	if ply:HasWeapon(T.Cig.Class) then
		if SERVER then T.Notifier(ply, "Vous avez déjà une cigarette.", "warning") end
		return
	end

	self:SetSortie(true)
	self:SetSortieAt(CurTime())
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Deploy()
	self:SetSortie(false)
	return true
end

function SWEP:Holster()
	self:SetSortie(false)
	return true
end

