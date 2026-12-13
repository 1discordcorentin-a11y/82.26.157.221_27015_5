-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_wrench.lua





























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
T.WrenchModel = "models/modernlyrp/tuning/cle_cliquet_01.mdl"

 
 
if SERVER then util.PrecacheModel(T.WrenchModel) end

 
T.WrenchStep = 0.35

 
T.WrenchReach = 110

 
 
T.NW = {
	Label     = "mrp_tuning.label",      
	Slot      = "mrp_tuning.slot",
	Rarity    = "mrp_tuning.rarity",
	Duration  = "mrp_tuning.duration",
	Progress  = "mrp_tuning.progress",   
	Mech      = "mrp_tuning.mech",
	DoneLabel = "mrp_tuning.done",       
	DoneAt    = "mrp_tuning.doneat",
	Points    = "mrp_tuning.points",     
	PointDone = "mrp_tuning.ptdone",     
	Repair    = "mrp_tuning.repair",     
}

 
T.FX_STROKE = 0    
T.FX_DONE   = 1    
T.FX_DRAW   = 2    
T.FX_POINT  = 3    
T.FX_HIT    = 4    
T.FX_FIXED  = 5    
T.FX_DRAW2  = 6    

local SWEP = { Primary = {}, Secondary = {} }

SWEP.PrintName = "Clé à cliquet"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Visez un point de serrage de la voiture d'un devis accepté et maintenez le clic gauche. Sur une voiture sans intervention, un clic ouvre l'atelier."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = T.WrenchModel
SWEP.ViewModelFOV = 58
 
 
 
SWEP.HoldType = "slam"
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

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("String", 0, "Task")    
	self:NetworkVar("Bool", 0, "Working")   
end










local TARGET_PAD = Vector(24, 24, 24)

function SWEP:TargetVehicle()
	local ply = self:GetOwner()
	if not IsValid(ply) then return nil end

	local reach = self.Reach or T.WrenchReach
	local start, dir = ply:GetShootPos(), ply:GetAimVector()

	local tr = util.TraceLine({
		start = start,
		endpos = start + dir * reach,
		filter = ply,
	})

	local ent = tr.Entity

	for _ = 1, 3 do
		if not IsValid(ent) then break end

		if ent.IsGlideVehicle then return ent, tr end

		ent = ent:GetParent()
	end

	local best, bestTr

	for _, e in ipairs(ents.FindInSphere(start, reach + 160)) do
		if e.IsGlideVehicle then
			local pos, normal, frac = util.IntersectRayWithOBB(start, dir * reach, e:GetPos(), e:GetAngles(),
				e:OBBMins() - TARGET_PAD, e:OBBMaxs() + TARGET_PAD)

			if pos and frac <= tr.Fraction and (not bestTr or frac < bestTr.Fraction) then
				best = e
				bestTr = { Hit = true, Entity = e, HitPos = pos, HitNormal = normal, Fraction = frac }
			end
		end
	end

	return best, bestTr
end


















function T.AimOnPoints(car, points, start, dir, reach)
	local best, bestPos, bestD

	for _, p in ipairs(points or {}) do
		if p.done < p.need and isvector(p.pos) and isvector(p.normal) then
			local wpos = car:LocalToWorld(p.pos)
			local t = (wpos - start):Dot(dir)

			if t > 0 and t <= reach then
				local closest = start + dir * t
				local d = closest:Distance(wpos)
				local radius = T.PointRadius and (T.PointRadius[p.kind] or T.PointRadius.default) or 13
				local wn = car:LocalToWorldAngles(p.normal:Angle()):Forward()

				if d <= radius and -dir:Dot(wn) >= (T.PointApproach or 0.3) and (not bestD or d < bestD) then
					best, bestPos, bestD = p, closest, d
				end
			end
		end
	end

	return bestPos, best
end

 
 
function SWEP:AimAt(car, tr, points)
	local ply = self:GetOwner()
	if not IsValid(ply) or not tr then return nil end

	local pos, point = T.AimOnPoints(car, points, ply:GetShootPos(), ply:GetAimVector(),
		self.Reach or T.WrenchReach)

	return pos or tr.HitPos, point
end

function SWEP:Deploy()
	if SERVER then
		local ply = self:GetOwner()

		if IsValid(ply) and T.WorkEffect then
			T.WorkEffect(self.DrawFX or T.FX_DRAW, ply:GetShootPos(), vector_up, ply)
		end
	end

	return true
end

function SWEP:Holster()
	if SERVER then
		self:SetTask("")
		self:SetWorking(false)
	end

	return true
end

 
 
SWEP.ToolKind = "ratchet"
SWEP.StrokeFX = T.FX_STROKE
















T.ProposeKinds = { ratchet = true, spray = true }

function SWEP:ProposeOn(ply, car)
	if not T.OpenBench then return false end

	 
	T.OpenBench(ply, car)

	return true
end

 
 
function SWEP:TryPropose(ply, car)
	if not T.ProposeKinds[self.ToolKind] then return false end
	if T.Orders == nil or T.Orders[car] ~= nil then return false end

	if self.mrpProposed then return true end

	self.mrpProposed = true

	if not MRP.Net.Allow(ply, "tuning.toolpropose", 1) then return true end

	return self:ProposeOn(ply, car) and true or false
end

 
 
 
 
 
function SWEP:Strike(step)
	if CLIENT then return end

	local ply = self:GetOwner()
	local car, tr = self:TargetVehicle()

	if not car then
		self:SetTask("")
		self:SetWorking(false)

		return
	end

	 
	 
	if self:TryPropose(ply, car) then
		self:SetTask("")
		self:SetWorking(false)

		return
	end

	 
	 
	local order = T.Orders and T.Orders[car]
	local hitPos, point = self:AimAt(car, tr, order and order.points)
	local fxPos, fxNormal = tr.HitPos + tr.HitNormal, tr.HitNormal

	if point then
		fxNormal = car:LocalToWorldAngles(point.normal:Angle()):Forward()
		fxPos = car:LocalToWorld(point.pos) + fxNormal
	end

	local ok, frac, label = false, 0, nil

	if T.WorkOn then
		ok, frac, label = T.WorkOn(ply, car, step, hitPos, tr.HitNormal, ply:GetAimVector(), self.ToolKind)
	end

	self:SetProgress(frac or 0)
	self:SetTask(label or "")
	self:SetWorking(ok and (frac or 0) < 1 or false)

	if not ok then return end

	 
	if (frac or 0) < 1 then
		T.WorkEffect(self.StrokeFX, fxPos, fxNormal, car)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + T.WrenchStep)
	self:Strike(T.WrenchStep)
end

function SWEP:SecondaryAttack() end

 
 
function SWEP:Think()
	if CLIENT then return end

	local ply = self:GetOwner()
	if not IsValid(ply) or ply:KeyDown(IN_ATTACK) then return end

	self.mrpProposed = nil

	if self:GetTask() ~= "" or self:GetWorking() then
		self:SetTask("")
		self:SetWorking(false)
	end
end

if CLIENT then
	






















	local HAND_BONE = "ValveBiped.Bip01_R_Hand"
	local HAND_AXIS_POINT = Vector(2.89, -1.46, 0.65)
	local HAND_AXIS_DIR = Vector(0.212, -0.017, -0.977)

	T.WrenchTune = T.WrenchTune or {
		pos = Vector(0, 0, 0),        
		ang = Angle(10, -20, 35),     
		along = 0.6,                  
		view = Vector(-12, 2, 12),    
	}

	local function handOffset(tune)
		tune = tune or T.WrenchTune
		local up = Vector(1, 0, 0) - HAND_AXIS_DIR * HAND_AXIS_DIR:Dot(Vector(1, 0, 0))
		up:Normalize()

		local pos = HAND_AXIS_POINT + HAND_AXIS_DIR * tune.along + tune.pos
		local ang = HAND_AXIS_DIR:AngleEx(up)

		ang:RotateAroundAxis(ang:Forward(), tune.ang.r)
		ang:RotateAroundAxis(ang:Up(), tune.ang.y)
		ang:RotateAroundAxis(ang:Right(), tune.ang.p)

		return pos, ang
	end

	 
	 
	 
	 
	local function toolPose(wep, ent)
		local bone = ent:LookupBone(HAND_BONE)
		local matrix = bone and ent:GetBoneMatrix(bone)
		if not matrix then return nil end

		 
		 
		 
		local tune = wep.ToolTune or T.WrenchTune
		local lpos, lang

		if tune.direct then
			lpos, lang = tune.pos, tune.ang
		else
			lpos, lang = handOffset(tune)
		end

		local pos, ang = LocalToWorld(lpos, lang, matrix:GetTranslation(), matrix:GetAngles())

		if wep.ToolFix then
			pos, ang = LocalToWorld(wep.ToolFix.pos, wep.ToolFix.ang, pos, ang)
		end

		return pos, ang
	end

	T.ToolPose = toolPose

	 
	 
	local function drawInHand(wep, ent, vm)
		 
		 
		local modelPath = wep.ToolModel or T.WrenchModel

		if not IsValid(wep.mrpToolModel) or wep.mrpToolModel:GetModel() ~= modelPath then
			if IsValid(wep.mrpToolModel) then wep.mrpToolModel:Remove() end

			wep.mrpToolModel = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
			if not IsValid(wep.mrpToolModel) then return false end
			wep.mrpToolModel:SetNoDraw(true)
		end

		local pos, ang = toolPose(wep, ent)
		if not pos then return false end

		local model = wep.mrpToolModel

		model:SetPos(pos)
		model:SetAngles(ang)
		model:SetupBones()
		model:DrawModel()

		 
		 
		if wep.OnToolDrawn then wep:OnToolDrawn(pos, ang, vm and true or false) end

		return true
	end

	 
	T.DrawWrenchInHand = drawInHand

	




	function SWEP:GetViewModelPosition(pos, ang)
		local tune = self.ToolTune or T.WrenchTune
		local o = tune.view

		local target = self:GetWorking() and 1 or 0
		self.mrpWorkBlend = math.Approach(self.mrpWorkBlend or 0, target, FrameTime() * 4)

		local w = self.mrpWorkBlend
		local ease = w * w * (3 - 2 * w)

		if ease > 0 then
			local phase = (CurTime() % T.WrenchStep) / T.WrenchStep
			local swing = math.sin(phase * math.pi * 2)

			 
			 
			 
			ang:RotateAroundAxis(ang:Forward(), swing * 4 * ease)
			ang:RotateAroundAxis(ang:Up(), swing * 1.5 * ease)
			pos = pos - ang:Right() * (1.5 * ease) + ang:Up() * (1 * ease)
		end

		return pos + ang:Forward() * o.x - ang:Right() * o.y + ang:Up() * o.z, ang
	end

	 
	 
	 
	function SWEP:PreDrawViewModel(vm)
		if not IsValid(vm) then return true end

		vm:SetupBones()

		local hands = LocalPlayer():GetHands()

		if IsValid(hands) then
			hands:SetupBones()
			hands:DrawModel()
		end

		drawInHand(self, vm, true)

		return true
	end

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()

		if IsValid(owner) and drawInHand(self, owner) then return end

		 
		self:DrawModel()
	end

	function SWEP:DrawHUD()
		if T.DrawWorkHUD then T.DrawWorkHUD(self) end
	end

	function SWEP:OnRemove()
		if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
	end

	












	concommand.Add("mrp_tuning_wrench_tune", function(ply, _, args)
		local wep = IsValid(ply) and ply:GetActiveWeapon()
		local tune = IsValid(wep) and wep.ToolTune or T.WrenchTune
		local key = args[1]
		local n = {}

		for i = 2, 4 do n[#n + 1] = tonumber(args[i]) or 0 end

		if key == "along" then
			tune.along = n[1]
		elseif key == "pos" then
			tune.pos = Vector(n[1], n[2], n[3])
		elseif key == "ang" then
			tune.ang = Angle(n[1], n[2], n[3])
		elseif key == "view" then
			tune.view = Vector(n[1], n[2], n[3])
		end

		print(("%s%s | along %.2f | pos %.2f %.2f %.2f | ang %.1f %.1f %.1f | view %.1f %.1f %.1f"):format(
			IsValid(wep) and wep:GetClass() or "?", tune.direct and " (directe)" or "",
			tune.along or 0, tune.pos.x, tune.pos.y, tune.pos.z,
			tune.ang.p, tune.ang.y, tune.ang.r, tune.view.x, tune.view.y, tune.view.z))
	end)
end

weapons.Register(SWEP, T.WrenchClass)

