-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_canne.lua





















local P = MRP_Peche

local SWEP = {}

local ROD = P.Model("canne")
local FUSION = P.CanneFusion(ROD)

P.CanneModele = ROD
P.CanneFusionnee = FUSION
P.MainsVue = "models/weapons/c_pistol.mdl"

SWEP.Base = "weapon_base"
SWEP.PrintName = "Canne à pêche"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche tenu : lancer. Molette : ramener doucement. Bouchon qui plonge : clic pour ferrer, puis tenir pour remonter. Clic droit : rembobiner. R : appât."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = FUSION and P.MainsVue or "models/weapons/c_arms.mdl"
SWEP.WorldModel = FUSION and ROD or ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = FUSION and "pistol" or "passive"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "State")           
	self:NetworkVar("Int", 1, "Bait")            
	self:NetworkVar("Int", 2, "Rush")            
	self:NetworkVar("Int", 3, "CanneLvl")        
	self:NetworkVar("Int", 4, "MoulinetLvl")
	self:NetworkVar("Int", 5, "Poisson")         
	self:NetworkVar("Float", 0, "StateAt")       
	self:NetworkVar("Float", 1, "StateEnd")      
	self:NetworkVar("Float", 2, "Tension")       
	self:NetworkVar("Float", 3, "Line")          
	self:NetworkVar("Float", 4, "Power")         
	self:NetworkVar("Float", 5, "Approche")      
	self:NetworkVar("Vector", 0, "Bobber")       
	self:NetworkVar("Vector", 1, "CastFrom")     
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)

	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	if IsValid(vm) then
		if FUSION then
			self:SendWeaponAnim(ACT_VM_DRAW)
		else
			local seq = vm:LookupSequence("fists_idle_01")
			if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
		end
	end

	return true
end

function SWEP:Holster()
	if SERVER and P.Holster then P.Holster(self) end
	if CLIENT and P.LacherVue then P.LacherVue(self) end
	return true
end

function SWEP:OnRemove()
	if SERVER and P.Holster then P.Holster(self) end
	if CLIENT and P.LacherVue then P.LacherVue(self) end
end

 
 
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Think()
	if SERVER and P.WeaponThink then P.WeaponThink(self) end
end

if CLIENT then
	function SWEP:DrawWorldModel()
		if P.DrawRodWorld then P.DrawRodWorld(self) elseif FUSION then self:DrawModel() end
	end

	function SWEP:PreDrawViewModel(vm)
		if P.PreDrawRodView then P.PreDrawRodView(self, vm) end
	end

	function SWEP:PostDrawViewModel(vm)
		if P.DrawRodView then P.DrawRodView(self, vm) end
	end

	function SWEP:GetViewModelPosition(pos, ang)
		if P.ViewModelPose then return P.ViewModelPose(self, pos, ang) end
		return pos, ang
	end

	function SWEP:DrawHUD() if P.DrawHUD then P.DrawHUD(self) end end
end

weapons.Register(SWEP, P.CanneClass)

