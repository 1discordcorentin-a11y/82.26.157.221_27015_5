-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_tow.lua
























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.TowHookClass = "mrp_tuning_towhook"
 
 
 
 
T.TowHookModel = "models/towtruck/hook.mdl"
T.TowHookThroat = Vector(1.5, 0, -19)

if SERVER then util.PrecacheModel(T.TowHookModel) end

 
T.NW_TOW_TRUCK  = "mrpTowTruck"     
T.NW_TOW_OWNER  = "mrpTowOwner"     
T.NW_TOW_BOOM   = "mrpTowBoom"      
T.NW_TOW_HOLDER = "mrpTowHolder"    
T.NW_TOW_CAR    = "mrpTowCar"       
T.NW_TOW_BY     = "mrpTowBy"        
T.NW_TOW_ATTACH = "mrpTowAttach"    
 
 
T.NW_TOW_LIFT0  = "mrpTowLift0"
T.NW_TOW_LIFT1  = "mrpTowLift1"
T.NW_TOW_LIFTT  = "mrpTowLiftT"
T.NW_TOW_LIFTD  = "mrpTowLiftD"

T.TowConfig = {
	 
	 
	 
	RearDepth = 60,
	RearSide = 50,
	 
	TakeReach = 140,
	 
	FrontShare = 0.3,
	HandReach = 120,
	 
	 
	Lift = 22,
	 
	 
	Gap = 59,
	 
	 
	MaxYaw = 65,
	 
	 
	StuckSpeed = 30,
	 
	AttachHeight = 22,
	 
	 
	 
	ApproachTime = 1.2,
	WinchTime = 2.0,
	LowerTime = 1.6,
	 
	MaxLength = 330,
	 
	StillSpeed = 40,
	 
	TorqueMul = 0.8,
	BrakeMul = 0.85,
}

 
 
 

function T.IsTowTruck(ent)
	return IsValid(ent) and ent:GetNW2Bool(T.NW_TOW_TRUCK, false)
end

function T.TowedCar(truck)
	local car = IsValid(truck) and truck:GetNW2Entity(T.NW_TOW_CAR) or NULL

	return IsValid(car) and car or nil
end

function T.TowHolder(truck)
	local ply = IsValid(truck) and truck:GetNW2Entity(T.NW_TOW_HOLDER) or NULL

	return IsValid(ply) and ply or nil
end

 
function T.TowedBy(car)
	local truck = IsValid(car) and car:GetNW2Entity(T.NW_TOW_BY) or NULL

	return IsValid(truck) and truck or nil
end

















T.TowProfiles = {
	 
	glide_towtruck = {
		pose = "tow_lift",
		pivot = Vector(-10.45, 0, 19.03),
		 
		 
		tip = Vector(-185, 0, 72),
		ref = 0.329,
		roll0 = -12.236, rollK = 37.236,
		rest = 0.329, carry = 0.42, low = 0.22,
		rear = -193,
	},
}

function T.TowProfile(truck)
	return IsValid(truck) and T.TowProfiles[truck:GetClass()] or nil
end

local function easeK(k)
	k = math.Clamp(k, 0, 1)

	return k * k * (3 - 2 * k)
end

 
function T.TowLift(truck)
	local prof = T.TowProfile(truck)
	if not prof then return 0 end

	local a = truck:GetNW2Float(T.NW_TOW_LIFT0, prof.rest)
	local b = truck:GetNW2Float(T.NW_TOW_LIFT1, prof.rest)
	local dur = truck:GetNW2Float(T.NW_TOW_LIFTD, 0)

	if dur <= 0 then return b end

	return Lerp(easeK((CurTime() - truck:GetNW2Float(T.NW_TOW_LIFTT, 0)) / dur), a, b)
end

 
function T.TowTipLocal(truck, pose)
	local prof = T.TowProfile(truck)

	if not prof then
		return truck:GetNW2Vector(T.NW_TOW_BOOM, Vector(truck:OBBMins().x, 0, 0))
	end

	pose = pose or T.TowLift(truck)

	local a = math.rad((prof.roll0 + prof.rollK * pose) - (prof.roll0 + prof.rollK * prof.ref))
	local dx, dz = prof.tip.x - prof.pivot.x, prof.tip.z - prof.pivot.z
	local c, sn = math.cos(a), math.sin(a)

	return Vector(prof.pivot.x + dx * c + dz * sn, prof.tip.y, prof.pivot.z - dx * sn + dz * c)
end

 
function T.TowBoomPos(truck)
	return truck:LocalToWorld(T.TowTipLocal(truck))
end

 
function T.TowRearX(truck)
	local prof = T.TowProfile(truck)

	return prof and prof.rear or truck:OBBMins().x
end

 
function T.IsBehindTruck(truck, pos)
	local cfg = T.TowConfig
	local lp = truck:WorldToLocal(pos)
	local rear, maxs = T.TowRearX(truck), truck:OBBMaxs()

	return lp.x < rear + cfg.RearDepth and lp.x > rear - 160
		and math.abs(lp.y) < maxs.y + cfg.RearSide
end

 
function T.TowVehicleOf(ent)
	for _ = 1, 3 do
		if not IsValid(ent) then return nil end
		if ent.IsGlideVehicle then return ent end

		ent = ent:GetParent()
	end
end

 
function T.TowRefusal(car, truck)
	if not IsValid(car) or not car.IsGlideVehicle then return "Visez une voiture." end
	if car == truck then return "C'est votre propre dépanneuse." end
	if T.IsTowTruck(car) then return "On ne remorque pas une dépanneuse." end
	if T.TowedBy(car) then return "Cette voiture est déjà remorquée." end
	 
	if car:GetNW2Bool("mrpSabot", false) then return "Cette voiture porte un sabot de fourrière." end

	local vt = Glide and Glide.VEHICLE_TYPE
	local kind = car.VehicleType

	if vt and kind ~= vt.CAR and kind ~= vt.MOTORCYCLE then
		return "Seules les voitures et les motos se remorquent."
	end

	local len = car:OBBMaxs().x - car:OBBMins().x
	if len > T.TowConfig.MaxLength then return "Trop long pour la dépanneuse." end

	if car.mrpBTPParc then return "Un engin du chantier rentre au parc tout seul." end

	return nil
end

 
 
 
 
 
 
 
 
 
 

local SWEP = { Primary = {}, Secondary = {} }

SWEP.PrintName = "Crochet de remorquage"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche sur le pare-chocs avant d'une voiture pour l'accrocher. Clic droit : ranger le crochet."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.UseHands = false
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.HoldType = "normal"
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

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)

	if SERVER and T.TowTryHook then T.TowTryHook(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)

	if SERVER and T.TowReturnHook then T.TowReturnHook(self:GetOwner(), "rangé") end
end

function SWEP:Reload() end

 
 
 
function SWEP:Holster()
	if SERVER then
		local owner = self:GetOwner()

		timer.Simple(0, function()
			if IsValid(owner) and T.TowReturnHook and owner.mrpTowTruck then
				T.TowReturnHook(owner, "rangé")
			end
		end)
	end

	return true
end

if SERVER then
	function SWEP:Think()
		if T.TowHookThink then T.TowHookThink(self, self:GetOwner()) end
	end
end

if CLIENT then
	function SWEP:PreDrawViewModel() return true end
	function SWEP:DrawWorldModel() end

	function SWEP:DrawHUD()
		if T.DrawTowHookHUD then T.DrawTowHookHUD(self) end
	end
end

weapons.Register(SWEP, T.TowHookClass)

