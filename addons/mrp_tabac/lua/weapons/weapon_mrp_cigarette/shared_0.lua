-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_cigarette/shared.lua











SWEP.Base = "weapon_base"
SWEP.PrintName = "Cigarette"
SWEP.Category = "ModernlyRP - Tabac"
SWEP.Instructions = "Clic gauche : bouffée - Clic droit : briquet - R : à la bouche - Maj + R : jeter"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.IconOverride = "entities/weapon_interactive_cigarette.jpg"
SWEP.UseHands = true
SWEP.ViewModel = "models/interactive_cigarette/c_cigarette_v23.mdl"
SWEP.WorldModel = "models/interactive_cigarette/cigarette_fbx_v2.mdl"
SWEP.ViewModelFOV = 65
SWEP.ViewModelFlip = false
SWEP.BobScale = 0
SWEP.SwayScale = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 5
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.MRPCigarette = true

local T = MRP_Tabac
local IC = T.Cig

IC.Class = "weapon_mrp_cigarette"
IC.IDLE, IC.DRAG, IC.RECOVER, IC.DISCARD = 0, 1, 2, 3

 
IC.DiscardSeconds, IC.DiscardRelease = 1.6, 0.44
IC.MouthDiscardSeconds, IC.MouthDiscardRelease = 2.4, 1.24
IC.DiscardContact, IC.DiscardRetrieve = 0.4, 0.8
IC.ThrowBlendSeconds = 0.35
IC.Transition = 1.6
IC.ContactTime = 0.8
IC.RaiseTime = 0.8
IC.LowerTime = 0.85

IC.Model = SWEP.WorldModel
IC.ViewModelFOV = SWEP.ViewModelFOV
IC.ViewScale = 1.25
IC.WorldScale = 1.25
IC.ModelHalfLength = 2.15  
IC.BurnStages = 64         

local function smooth01(t) return t * t * t * (t * (t * 6 - 15) + 10) end

function IC.FlickMotion(t)
	local function ease(x) return smooth01(math.Clamp(x, 0, 1)) end

	if t < IC.DiscardRelease then return ease(t / IC.DiscardRelease) end
	return 1 - ease((t - IC.DiscardRelease) / (IC.DiscardSeconds - IC.DiscardRelease))
end

 
 
function IC.ReleaseSocket(ply)
	 
	local a = ply:EyeAngles()
	local p = ply:GetShootPos() + ply:GetAimVector() * 18 + a:Right() * 6 - a:Up() * 5
	return p, Angle(a.p, a.y - 55, a.r)
end

function IC.ThrowVelocity(ply)
	return ply:GetVelocity() + ply:GetAimVector() * 60 + Vector(0, 0, 80)
end

function IC.DiscardTiming(w)
	if w:GetDiscardFromMouth() then return IC.MouthDiscardSeconds, IC.MouthDiscardRelease end
	return IC.DiscardSeconds, IC.DiscardRelease
end

function IC.DiscardHidden(w)
	if w:GetSmokeState() ~= IC.DISCARD then return false end

	 
	if CLIENT then return w.ICThrowVisible == true end

	local _, release = IC.DiscardTiming(w)
	return CurTime() - w:GetDiscardAt() >= release
end

function IC.BurnFraction(w)
	local remaining = w:GetFuel()
	if w:GetLit() then remaining = remaining - math.max(0, CurTime() - w:GetFuelAt()) end
	return 1 - math.Clamp(remaining / T.Num("cig_combustion"), 0, 1)
end

function IC.BurnStage(w)
	return math.Clamp(math.floor(IC.BurnFraction(w) * IC.BurnStages + 0.000001), 0, IC.BurnStages)
end

function IC.ModelBody(w)
	if w:GetSmokeState() == IC.DISCARD then return w:GetThrowBody() end
	if not w:GetLit() and IC.BurnFraction(w) <= 0 then return 0 end
	return 1 + IC.BurnStage(w)
end

 
function IC.TipOffset(firstPerson, w)
	local tip = IC.ModelHalfLength - (IsValid(w) and IC.BurnStage(w) / IC.BurnStages * 2.9 or 0)
	return tip * (firstPerson and IC.ViewScale or IC.WorldScale)
end

function SWEP:SetupDataTables()
	 
	self:NetworkVar("Int", 0, "SmokeState")
	self:NetworkVar("Int", 1, "ThrowBody")
	self:NetworkVar("Entity", 0, "ReleasedButt")

	for i, name in ipairs({ "Lit", "InMouth", "AttackHeld", "ReloadHeld", "LightHeld", "NeedsRelease", "DiscardFromMouth", "ButtReleased" }) do
		self:NetworkVar("Bool", i - 1, name)
	end

	for i, name in ipairs({ "DragStart", "NextAction", "MouthAt", "AshAt", "Fuel", "FuelAt", "RecoverAt", "ReturnLift", "DiscardAt" }) do
		self:NetworkVar("Float", i - 1, name)
	end
end

function SWEP:Initialize()
	self:SetHoldType("slam")
	self:SetModelScale(IC.WorldScale, 0)

	if SERVER then self:InitServer() end
end

function SWEP:BeginDiscard(now)
	if self:GetSmokeState() == IC.DISCARD then return false end

	 
	self:SetThrowBody(IC.ModelBody(self))
	if SERVER then self:CommitFuel(now) end

	self:SetDiscardFromMouth(self:GetInMouth())
	self:SetDiscardAt(now)
	self:SetButtReleased(false)
	self:SetSmokeState(IC.DISCARD)
	self:SetLit(false)
	self:SetAttackHeld(false)
	self:SetNeedsRelease(true)
	self:SetNextAction(now + IC.DiscardTiming(self))

	return true
end

function SWEP:ToggleIgnition(now)
	local owner = self:GetOwner()

	if not IsValid(owner) or not owner:Alive() or owner:WaterLevel() >= 3
		or self:GetSmokeState() == IC.DISCARD or owner:GetActiveWeapon() ~= self
		or now < self:GetNextAction() or self:GetFuel() <= 0 then return false end

	if SERVER then
		self:UpdateBurnState()
		if self:GetFuel() <= 0 then return false end
	end

	self:SetLit(not self:GetLit())
	self:SetFuelAt(now)
	self:SetAshAt(now)
	self:SetSmokeState(IC.IDLE)
	self:SetNextAction(now + 0.25)

	if SERVER then owner:EmitSound("interactive_cigarette/lighter_recorded_v1.wav", 55, 100, 0.85) end

	return true
end

 
 
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.1)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.25)

	if not self:GetLightHeld() then
		self:ToggleIgnition(CurTime())
		self:SetLightHeld(true)
	end
end

function SWEP:Reload() end

function SWEP:Think()
	if SERVER then self:UpdateBurnState() end
	self:UpdateViewAnimation()
end

function SWEP:Holster()
	if self:GetSmokeState() == IC.DISCARD then return false end
	if CurTime() - self:GetMouthAt() < IC.Transition then return false end

	if CLIENT then
		local ply = self:GetOwner()

		if IsValid(ply) and ply == LocalPlayer() then
			local vm = ply:GetViewModel()
			if IsValid(vm) then vm:SetMaterial("") end
		end
	end

	 
	if not self:GetInMouth() then self:SetSmokeState(IC.IDLE) end

	return true
end

function SWEP:FinishDrag(now, number, cough, rings)
	 
	if self:GetSmokeState() ~= IC.DRAG then return end

	local duration = math.Clamp(now - self:GetDragStart(), 0, T.Num("cig_toux") + 0.1)
	self:SetNeedsRelease(cough)

	if SERVER then
		self:UpdateBurnState()
		if self:GetSmokeState() == IC.DISCARD then return end

		self:SetFuel(math.max(0, self:GetFuel() - duration * 2))
		self:SetFuelAt(now)
	end

	self:SetSmokeState(IC.RECOVER)
	self:SetRecoverAt(now)
	self:SetReturnLift(math.Clamp(duration / IC.RaiseTime, 0, 1))
	self:SetNextAction(now + (cough and 1.5 or IC.LowerTime))

	local kind = cough and T.TOUX or (rings and duration >= 0.5 and T.RONDS or T.PUFF)

	if SERVER then
		self:Exhale(kind, duration, number)
	elseif IsFirstTimePredicted() and IC.Event then
		IC.Event(self, kind, duration, number, true)
	end
end

function SWEP:SimulateInput(ply, cmd)
	local now = CurTime()
	if self:GetSmokeState() == IC.DISCARD then return end

	local active = ply:GetActiveWeapon() == self
	local mouth = self:GetInMouth()

	local secondary = active and cmd:KeyDown(IN_ATTACK2)
	if secondary and not self:GetLightHeld() then self:ToggleIgnition(now) end
	self:SetLightHeld(secondary)

	local reload = active and cmd:KeyDown(IN_RELOAD)

	if reload and cmd:KeyDown(IN_SPEED) and not self:GetReloadHeld() and now >= self:GetNextAction() then
		self:SetReloadHeld(true)
		self:BeginDiscard(now)
		return
	end

	 
	local blocked = not mouth and T.VapeALaBouche(ply)

	if reload and blocked and not self:GetReloadHeld() and SERVER then
		T.Notifier(ply, "Vous avez déjà une vape à la bouche.", "warning")
	end

	if reload and not blocked and not self:GetReloadHeld() and now >= self:GetNextAction() and self:GetSmokeState() == IC.IDLE then
		mouth = not mouth
		self:SetInMouth(mouth)
		self:SetMouthAt(now)
		self:SetNextAction(now + IC.Transition)
	end

	self:SetReloadHeld(reload)

	 
	local attack = cmd:KeyDown(IN_ATTACK) or cmd:KeyDown(IN_BULLRUSH)
	local down = attack and (active or (mouth and cmd:KeyDown(IN_WALK)))

	if not down then self:SetNeedsRelease(false) end

	if self:GetSmokeState() == IC.RECOVER and now >= self:GetNextAction() then
		self:SetSmokeState(IC.IDLE)
	end

	if not self:GetLit() or not (active or mouth) then
		self:SetSmokeState(IC.IDLE)
	elseif self:GetSmokeState() == IC.DRAG then
		if now - self:GetDragStart() > T.Num("cig_toux") then
			self:FinishDrag(now, cmd:CommandNumber(), true)
		elseif not down then
			self:FinishDrag(now, cmd:CommandNumber(), false, cmd:KeyDown(IN_USE))
		end
	elseif down and not self:GetNeedsRelease() and T.BouchePrise(ply, self) then
		 
		if SERVER and not self:GetAttackHeld() then T.Notifier(ply, "Vous avez déjà quelque chose à la bouche.", "warning") end
	elseif down and not self:GetNeedsRelease() and now >= self:GetNextAction() then
		self:SetDragStart(now)
		self:SetSmokeState(IC.DRAG)
	end

	self:SetAttackHeld(down)
end

hook.Add("StartCommand", "mrp_tabac.Cigarette", function(ply, cmd)
	local w = ply:GetWeapon(IC.Class)
	if not IsValid(w) or T.HorsJeu(ply) or not w.SimulateInput then return end

	 
	w:SimulateInput(ply, cmd)

	if w:GetInMouth() and ply:GetActiveWeapon() ~= w and cmd:KeyDown(IN_WALK) and cmd:KeyDown(IN_ATTACK) then
		 
		 
		cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_BULLRUSH))
		cmd:RemoveKey(IN_ATTACK)
	end
end)

hook.Add("SetupMove", "mrp_tabac.Cigarette", function(ply, mv)
	if CLIENT and ply ~= LocalPlayer() then return end
	if not ply:Alive() or not IsValid(ply:GetWeapon(IC.Class)) then return end

	 
	mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_BULLRUSH)))
end)

 

function IC.Socket(ply, name, offset, rotation)
	local bone = ply:LookupBone(name)
	local base = bone and ply:GetBoneMatrix(bone)
	if not base then return ply:EyePos(), ply:EyeAngles() end

	 
	local m = Matrix()
	m:SetTranslation(base:GetTranslation())
	m:SetAngles(base:GetAngles())
	m:Translate(offset)
	m:Rotate(rotation)

	return m:GetTranslation(), m:GetAngles()
end

 
 
 
 
 
function IC.HandSocket(ply, matrices)
	local h = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local hand = h and (matrices and matrices[h] or ply:GetBoneMatrix(h))
	if not hand then return ply:EyePos(), ply:EyeAngles() end

	local a = hand:GetAngles()
	a:RotateAroundAxis(a:Up(), 90)

	local b1 = ply:LookupBone("ValveBiped.Bip01_R_Finger11")
	local b2 = ply:LookupBone("ValveBiped.Bip01_R_Finger21")
	local m1 = b1 and (matrices and matrices[b1] or ply:GetBoneMatrix(b1))
	local m2 = b2 and (matrices and matrices[b2] or ply:GetBoneMatrix(b2))

	if m1 and m2 then
		local grip = (m1:GetTranslation() + m2:GetTranslation()) * 0.5
		return grip + a:Forward() * (0.65 * IC.WorldScale), a
	end

	return IC.Socket(ply, "ValveBiped.Bip01_R_Hand", Vector(2, 0.2, -0.2), Angle(0, 90, 0))
end

function IC.MouthSocket(ply)
	local id = ply:LookupAttachment("eyes")
	local eyes = id and id > 0 and ply:GetAttachment(id)
	local p, a

	if eyes then p, a = eyes.Pos, eyes.Ang else p, a = ply:EyePos(), ply:EyeAngles() end

	 
	 
	local lip = p - a:Up() * 3.2 + a:Forward() * 1.2 + a:Right() * 0.35
	local out = Angle(a.p, a.y, a.r)

	return lip + out:Forward() * IC.ModelHalfLength * IC.WorldScale, out
end

function IC.ViewHandSocket(vm)
	local id = vm:LookupAttachment("cigarette_grip")
	local socket = id and id > 0 and vm:GetAttachment(id)

	if socket then
		 
		 
		local ply = vm:GetOwner()
		local worldFOV = IsValid(ply) and ply:GetFOV() or 90
		return IC.ViewToWorld(socket.Pos, worldFOV, IC.ViewModelFOV), socket.Ang
	end

	return IC.ViewMouthSocket()
end

 
function IC.ViewMouthSocket()
	local eye, a = EyePos(), EyeAngles()
	local lip = eye + a:Forward() * 8.2 - a:Right() * 1.05 - a:Up() * 3.4
	local out = Angle(a.p - 12, a.y + 4, a.r + 84.60944257)

	return lip + out:Forward() * IC.ModelHalfLength * IC.ViewScale, out
end

function IC.MouthAttached(w, now)
	now = now or CurTime()

	if w:GetSmokeState() == IC.DISCARD then
		return w:GetDiscardFromMouth() and now - w:GetDiscardAt() < IC.DiscardContact
	end

	local elapsed = now - w:GetMouthAt()
	if elapsed < 0 or elapsed >= IC.Transition then return w:GetInMouth() end

	 
	local touched = elapsed >= IC.ContactTime - 0.000001
	return not touched and not w:GetInMouth() or touched and w:GetInMouth()
end

local function inverseSmooth(v)
	local lo, hi = 0, 1

	for _ = 1, 12 do
		local mid = (lo + hi) * 0.5
		if smooth01(mid) < v then lo = mid else hi = mid end
	end

	return (lo + hi) * 0.5
end

 
 
function IC.DiscardVisualElapsed(w)
	local target = math.max(0, CurTime() - w:GetDiscardAt())
	if not CLIENT then return target end

	local clock = w.ICDiscardClock
	local frame = FrameNumber()

	if not clock then
		clock = { elapsed = target, frame = frame }
		w.ICDiscardClock = clock
	elseif clock.frame ~= frame then
		local dt = math.max(0, FrameTime())
		clock.elapsed = clock.elapsed + dt + math.Clamp(target - clock.elapsed - dt, -dt * 0.1, dt * 0.1)
		clock.frame = frame
	end

	return clock.elapsed
end

function IC.AnimationState(w, now)
	now = now or CurTime()

	if w:GetSmokeState() == IC.DISCARD then
		local duration = IC.DiscardTiming(w)
		return w:GetDiscardFromMouth() and "discard_mouth" or "discard", math.Clamp((now - w:GetDiscardAt()) / duration, 0, 1)
	end

	local mouthElapsed = now - w:GetMouthAt()

	if mouthElapsed >= 0 and mouthElapsed < IC.Transition then
		return w:GetInMouth() and "put_in_mouth" or "take_from_mouth", mouthElapsed / IC.Transition
	end

	if w:GetInMouth() then return "mouth_idle", 0 end

	if w:GetSmokeState() == IC.DRAG then
		local elapsed = math.max(0, now - w:GetDragStart())
		if elapsed < IC.RaiseTime then return "raise", elapsed / IC.RaiseTime end
		return "drag_hold", ((elapsed - IC.RaiseTime) % 1.5) / 1.5
	end

	if w:GetSmokeState() == IC.RECOVER then
		local elapsed = math.max(0, now - w:GetRecoverAt())

		if elapsed < IC.LowerTime then
			 
			local lift = smooth01(w:GetReturnLift()) * (1 - smooth01(elapsed / IC.LowerTime))
			return "lower", inverseSmooth(1 - lift)
		end
	end

	return "idle", (now % 2) / 2
end

function SWEP:UpdateViewAnimation(vm)
	local ply = self:GetOwner()
	if not IsValid(ply) or ply:GetActiveWeapon() ~= self then return end

	vm = vm or ply:GetViewModel()
	if not IsValid(vm) or vm:GetModel() ~= self.ViewModel then return end

	local visualNow = self:GetSmokeState() == IC.DISCARD
		and (self:GetDiscardAt() + IC.DiscardVisualElapsed(self)) or CurTime()
	local name, cycle = IC.AnimationState(self, visualNow)
	local sequence = vm:LookupSequence(name)
	if not sequence or sequence < 0 then return end

	 
	if vm:GetSequence() ~= sequence then vm:SendViewModelMatchingSequence(sequence) end
	vm:SetPlaybackRate(0)
	vm:SetCycle(cycle)
	if CLIENT then vm:InvalidateBoneCache() end
end

function IC.ViewToWorld(pos, viewFOV, worldFOV)
	local eye, a = EyePos(), EyeAngles()
	local delta = pos - eye
	local ratio = math.tan(math.rad(worldFOV / 2)) / math.tan(math.rad(viewFOV / 2))

	return eye + a:Forward() * delta:Dot(a:Forward())
		+ a:Right() * delta:Dot(a:Right()) * ratio + a:Up() * delta:Dot(a:Up()) * ratio
end

 
function IC.ExhaleSocket(ply, fp)
	local p, a
	if fp then p, a = IC.ViewMouthSocket() else p, a = IC.MouthSocket(ply) end

	local scale = fp and IC.ViewScale or IC.WorldScale
	local lip = p - a:Forward() * (IC.ModelHalfLength * scale) + a:Forward() * 0.35
	if fp then lip = IC.ViewToWorld(lip, IC.ViewModelFOV, ply:GetFOV()) end

	return lip, a:Forward()
end

function IC.EmissionPosition(w, fp)
	local ply = w:GetOwner()

	if fp and IsValid(ply) then
		if IC.MouthAttached(w) then
			local p, a = IC.ViewMouthSocket()
			return IC.ViewToWorld(p + a:Forward() * IC.TipOffset(true, w), w.ViewModelFOV, ply:GetFOV())
		end

		local vm = ply:GetViewModel()

		if ply:GetActiveWeapon() == w and IsValid(vm) and vm:LookupAttachment("cigarette_grip") > 0 then
			 
			 
			local p, a = IC.ViewHandSocket(vm)
			return IC.ViewToWorld(p + a:Forward() * IC.TipOffset(true, w), w.ViewModelFOV, ply:GetFOV())
		end
	end

	local p, a = IC.Pose(w, fp)
	return p + a:Forward() * IC.TipOffset(fp, w)
end

 
function IC.WorldLift(w, now)
	local name, cycle = IC.AnimationState(w, now)

	if name == "discard" or name == "discard_mouth" or name == "drag_hold" then return 1 end
	if name == "raise" then return smooth01(cycle) end
	if name == "lower" then return 1 - smooth01(cycle) end

	if name == "put_in_mouth" or name == "take_from_mouth" then
		return cycle <= 0.5 and smooth01(cycle * 2) or 1 - smooth01((cycle - 0.5) * 2)
	end

	return 0
end

function IC.Pose(w, firstPerson)
	local ply = w:GetOwner()
	if not IsValid(ply) then return w:GetPos(), w:GetAngles(), 0 end

	local t = math.Clamp((CurTime() - w:GetMouthAt()) / IC.Transition, 0, 1)
	t = t * t * (3 - 2 * t)
	local blend = w:GetInMouth() and t or 1 - t
	local hp, ha, mp, ma

	if firstPerson then
		local eye, a = EyePos(), EyeAngles()
		hp = eye + a:Forward() * 18 + a:Right() * 5 - a:Up() * 5.3
		ha = Angle(a.p, a.y - 55, a.r)

		local vm = ply:GetViewModel()

		if IsValid(vm) and ply:GetActiveWeapon() == w and vm:LookupAttachment("cigarette_grip") > 0 then
			local bp, ba = IC.ViewHandSocket(vm)
			hp = IC.ViewToWorld(bp, w.ViewModelFOV, ply:GetFOV())
			ha = ba
		end

		mp, ma = IC.ViewMouthSocket()

		if IC.MouthAttached(w) then return IC.ViewToWorld(mp, w.ViewModelFOV, ply:GetFOV()), ma, 1 end
		return hp, ha, 0
	end

	if CLIENT then ply:SetupBones() end
	hp, ha = IC.HandSocket(ply)
	mp, ma = IC.MouthSocket(ply)

	 
	if IC.MouthAttached(w) then return mp, ma, 1 end
	if CLIENT and ply.ICArmPosed == w then return hp, ha, 0 end

	local drag = w:GetSmokeState() == IC.DRAG and math.Clamp((CurTime() - w:GetDragStart()) / 0.25, 0, 1) or 0
	if w:GetSmokeState() == IC.RECOVER then drag = math.Clamp((w:GetNextAction() - CurTime()) / 0.35, 0, 1) end

	local poseBlend = w:GetInMouth() and blend or math.max(blend, drag)
	return LerpVector(poseBlend, hp, mp), LerpAngle(poseBlend, ha, ma), poseBlend
end

