-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_kit.lua





























































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.KitClass = "mrp_tuning_repairkit"
T.SpareWheelClass = "mrp_tuning_sparewheel"

 
T.KitReach = 130

 
T.KitWheelRadius = 30

 
 
T.KitFrontShare = 0.45






T.Kits = {
	{
		id = "repairkit", class = T.KitClass, supply = "repairkit", repair = "engine", tariff = "engine",
		name = "Kit de réparation", icon = "tool",
		help = "Une caisse à outils, à usage unique. Clic gauche maintenu sur l'avant de la voiture : "
			.. "le moteur est remis à neuf. Ni la carrosserie, ni les pneus. Un seul sur soi.",
		model = "models/modernlyrp/tuning/kit_reparation_01.mdl",
		fallback = "models/props_c17/briefcase001a.mdl",
	},
	{
		id = "sparewheel", class = T.SpareWheelClass, supply = "tyre", repair = "tyres", tariff = "tyres",
		name = "Roue de secours", icon = "tuning_tyres",
		help = "À usage unique. Clic gauche maintenu sur une roue crevée : ce pneu est changé. Une seule sur soi.",
		model = "models/modernlyrp/tuning/roue_secours_01.mdl",
		fallback = "models/props_vehicles/carparts_tire01a.mdl",
	},
}

T.KitByID = {}
T.KitByClass = {}
T.KitBySupply = {}

for _, kit in ipairs(T.Kits) do
	T.KitByID[kit.id] = kit
	T.KitByClass[kit.class] = kit
	T.KitBySupply[kit.supply] = kit
end

 
function T.KitModel(id)
	local kit = T.KitByID[id]
	if not kit then return nil end

	if kit.resolved == nil then
		kit.resolved = file.Exists(kit.model, "GAME") and kit.model or kit.fallback
	end

	return kit.resolved
end

 
 
 

local function ceil10(n)
	return math.ceil(n / 10 - 1e-6) * 10
end

 
 
function T.KitParts(id)
	local kit = T.KitByID[id]
	if not kit then return 0 end

	if kit.repair ~= "engine" then return T.RepairPrice(kit.repair) end

	 
	return math.floor(T.RepairPrice("engine") * (T.CarFactorMax and T.CarFactorMax() or 1) + 0.5) * 10
end

 
function T.KitMechanicRef(id)
	local kit = T.KitByID[id]
	if not kit then return 0 end

	local labour = T.TariffRef and T.TariffRef(kit.tariff) or T.NPCLabour()

	return T.KitParts(id) + labour
end

 
 
function T.KitMechanicMax(id)
	local kit = T.KitByID[id]
	if not kit then return 0 end

	local labour = T.LabourMax()

	if T.TariffBounds then
		local _, hi = T.TariffBounds(kit.tariff)

		labour = hi
	end

	return math.floor(T.KitParts(id) * (1 + T.MarginMax() / 100)) + labour
end

 
 
 
function T.KitPrice(id)
	if not T.KitByID[id] then return 0 end

	 
	 
	 
	if id == "repairkit" and T.KitF4Price then return T.KitF4Price() end

	 
	 
	return math.max(10, ceil10(T.KitMechanicRef(id) * T.KitFactor()), ceil10(T.KitMechanicMax(id) * 1.05))
end

 
 
 
 
 
 
 
 
function T.KitResaleBounds(id)
	local price = T.KitPrice(id)
	local floor = ceil10(T.KitMechanicMax(id) * 1.05)

	return math.min(price, math.max(ceil10(price * T.KitResaleMin()), floor)), price
end

 
 
function T.KitMechTake(id, price)
	return math.floor(math.max(0, tonumber(price) or 0) * T.KitMechShare())
end

 
 
function T.KitNPCSells()
	return T.KitNPCAlways() or not T.MechanicInTown()
end

 
 
 
 

 
 
function T.KitOnFront(car, pos)
	local mins, maxs = car:OBBMins(), car:OBBMaxs()
	local lx = car:WorldToLocal(pos).x

	return lx >= maxs.x - (maxs.x - mins.x) * T.KitFrontShare
end

 
 
 
 
 
function T.KitAimedWheel(car, start, dir, reach)
	local best, bestD
	local any = false
	local wheels = car.wheels

	 
	if not istable(wheels) then wheels = car:GetChildren() end

	for _, w in ipairs(wheels) do
		if IsValid(w) and w.IsBlown and w:GetClass() == "glide_wheel" and w:IsBlown() then
			any = true

			local wpos = w:GetPos()
			local t = (wpos - start):Dot(dir)

			if t > 0 and t <= reach + T.KitWheelRadius then
				local d = (start + dir * t):DistToSqr(wpos)

				if d <= T.KitWheelRadius * T.KitWheelRadius and (not bestD or d < bestD) then
					best, bestD = w, d
				end
			end
		end
	end

	return best, any
end

 
 
 

 
 
hook.Add("MRP.Inventory.AllowClass", "mrp_tuning.Kit", function(kind, class)
	if kind == "weapon" and T.KitByClass[class] then return true end
end)

 
 
 




















local TUNES = CLIENT and {
	repairkit = {
		direct = true,
		pos = Vector(3.2, -1.6, 0.6),
		ang = Angle(-90, 0, 0),
		view = Vector(-2, -3, -6),
	},
	sparewheel = {
		direct = true,
		pos = Vector(17.5, 2.4, 0.6),
		ang = Angle(-90, 0, 0),
		view = Vector(-2, -4, -8),
	},
} or {}

T.KitTunes = T.KitTunes or TUNES

local INSTRUCTIONS = {
	repairkit = "Visez l'avant d'une voiture au moteur abîmé et maintenez le clic gauche sans bouger : le moteur est remis à neuf. "
		.. "Usage unique, sauf celui du mécanicien, qui ne s'use pas.",
	sparewheel = "Visez une roue crevée et maintenez le clic gauche sans bouger : le pneu est changé. Usage unique.",
}

for _, kit in ipairs(T.Kits) do
	local model = T.KitModel(kit.id)

	 
	 
	if SERVER then util.PrecacheModel(model) end

	local SWEP = { Primary = {}, Secondary = {} }

	SWEP.Base = T.WrenchClass or "mrp_tuning_wrench"
	SWEP.PrintName = kit.name
	SWEP.Author = "ModernlyRP"
	SWEP.Instructions = INSTRUCTIONS[kit.id]
	SWEP.Category = "ModernlyRP"
	SWEP.Spawnable = false
	SWEP.AdminOnly = true

	SWEP.Slot = 4
	SWEP.SlotPos = kit.id == "repairkit" and 5 or 6
	SWEP.UseHands = true
	SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
	SWEP.WorldModel = model
	SWEP.ViewModelFOV = 58
	 
	SWEP.HoldType = "normal"
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = true

	SWEP.Primary.ClipSize = -1
	SWEP.Primary.DefaultClip = -1
	SWEP.Primary.Automatic = true
	SWEP.Primary.Ammo = "none"
	SWEP.Secondary.ClipSize = -1
	SWEP.Secondary.DefaultClip = -1
	SWEP.Secondary.Automatic = false
	SWEP.Secondary.Ammo = "none"

	SWEP.KitID = kit.id
	SWEP.Reach = T.KitReach
	SWEP.ToolModel = model
	SWEP.ToolKind = "kit"

	if CLIENT then SWEP.ToolTune = T.KitTunes[kit.id] end

	





	function SWEP:SetupDataTables()
		self:NetworkVar("Float", 0, "Progress")
		self:NetworkVar("String", 0, "Task")
		self:NetworkVar("Bool", 0, "Working")
		self:NetworkVar("Float", 1, "KitStart")
		self:NetworkVar("Float", 2, "KitEnd")
	end

	function SWEP:Deploy()
		self:SetHoldType(self.HoldType)

		return true
	end

	 
	 
	 
	function SWEP:PrimaryAttack()
		self:SetNextPrimaryFire(CurTime() + 0.25)

		if SERVER and T.KitPress then T.KitPress(self) end
	end

	function SWEP:SecondaryAttack() end

	function SWEP:Reload() end

	function SWEP:Think()
		if SERVER and T.KitThink then T.KitThink(self) end
	end

	 
	function SWEP:Holster()
		if SERVER and T.KitCancel then T.KitCancel(self) end

		return true
	end

	function SWEP:OnDrop()
		if SERVER and T.KitCancel then T.KitCancel(self) end
	end

	function SWEP:OnRemove()
		if SERVER then
			if T.KitCancel then T.KitCancel(self) end

			return
		end

		if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
	end

	if CLIENT then
		function SWEP:DrawHUD()
			if T.DrawKitHUD then T.DrawKitHUD(self) end
		end
	end

	weapons.Register(SWEP, kit.class)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local F4_CATEGORY = "Véhicules"

local function f4Category()
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats.weapons then return false end

	for _, c in ipairs(cats.weapons) do
		if c.name == F4_CATEGORY then return true end
	end

	DarkRP.createCategory({
		name = F4_CATEGORY,
		categorises = "weapons",
		startExpanded = true,
		color = Color(237, 107, 82),    
		canSee = function() return true end,
		sortOrder = 75,
	})

	return true
end

local function f4Check(ply)
	if not T.KitF4() then return false end
	if T.MechanicInTown() then return false end

	return not (IsValid(ply) and ply:HasWeapon(T.KitClass))
end

local function f4Why(ply)
	if T.MechanicInTown() then return "Un mécanicien est en ville : c'est lui qui en vend." end
	if IsValid(ply) and ply:HasWeapon(T.KitClass) then return "Vous en avez déjà un." end

	return "Indisponible."
end

function T.SyncKitF4()
	if not T.KitF4Ready or not DarkRP or not DarkRP.createShipment or not CustomShipments then return end
	 
	if not T.KitF4 or not T.KitF4Price then return end
	if not f4Category() then return end

	local found = false

	for i, item in pairs(CustomShipments) do
		if istable(item) and item.mrpTuningKit then
			if found or not T.KitF4() or item.category ~= F4_CATEGORY then
				DarkRP.removeShipment(i)
			else
				item.pricesep = T.KitF4Price()
				found = true
			end
		end
	end

	if found or not T.KitF4() or not weapons.GetStored(T.KitClass) then return end

	DarkRP.createShipment("Kit de réparation", {
		model = T.KitModel("repairkit") or "models/props_c17/BriefCase001a.mdl",
		entity = T.KitClass,
		price = 0,
		amount = 1,
		separate = true,
		pricesep = T.KitF4Price(),
		noship = true,
		category = F4_CATEGORY,
		customCheck = f4Check,
		CustomCheckFailMsg = f4Why,
		mrpTuningKit = true,
	})
end

hook.Add("loadCustomDarkRPItems", "mrp_tuning.KitF4", function()
	T.KitF4Ready = true
	timer.Simple(0, T.SyncKitF4)
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	T.KitF4Ready = true
	timer.Simple(0, T.SyncKitF4)
end

hook.Add("MRP.SettingChanged", "mrp_tuning.KitF4", function(addon, key)
	if addon == "mrp_tuning" and (key == "kit_f4" or key == "kit_f4_price") then T.SyncKitF4() end
end)

if SERVER then
	 
	hook.Add("canBuyPistol", "mrp_tuning.KitF4", function(ply, shipment)
		if not istable(shipment) or not shipment.mrpTuningKit then return end
		if T.KitCarried and T.KitCarried(ply, "repairkit") then return false, false, "Vous avez déjà un kit de réparation." end
	end)

	 
	hook.Add("playerBoughtPistol", "mrp_tuning.KitF4", function(ply, shipment, ent)
		if not istable(shipment) or not shipment.mrpTuningKit or not IsValid(ent) then return end

		local ok = T.KitGive and T.KitGive(ply, "repairkit")
		if ok then ent:Remove() end
	end)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
function T.KitMechFor(ply)
	return T.KitMechFree ~= nil and T.KitMechFree() and T.IsMechanic ~= nil and T.IsMechanic(ply)
end

function T.SyncMechKit()
	if not istable(RPExtraTeams) or not T.MechanicJobs or not T.KitMechFree then return end

	local on = T.KitMechFree()
	local names = {}

	for _, name in ipairs(T.MechanicJobs()) do names[name] = true end

	for _, job in pairs(RPExtraTeams) do
		if istable(job) then
			local mine = names[string.lower(job.name or "")] or names[string.lower(job.command or "")]

			job.weapons = job.weapons or {}

			local has = table.HasValue(job.weapons, T.KitClass)

			if on and mine and not has then
				table.insert(job.weapons, T.KitClass)
				job.mrpKitAdded = true
			elseif has and job.mrpKitAdded and not (on and mine) then
				table.RemoveByValue(job.weapons, T.KitClass)
				job.mrpKitAdded = nil
			end
		end
	end

	 
	if SERVER and T.ApplyMechKit then T.ApplyMechKit() end
end

hook.Add("loadCustomDarkRPItems", "mrp_tuning.KitMech", function()
	timer.Simple(0, T.SyncMechKit)
end)

if not table.IsEmpty(RPExtraTeams or {}) then timer.Simple(0, T.SyncMechKit) end

hook.Add("MRP.SettingChanged", "mrp_tuning.KitMech", function(addon, key)
	if addon == "mrp_tuning" and (key == "kit_mech" or key == "mechanic_jobs") then T.SyncMechKit() end
end)

