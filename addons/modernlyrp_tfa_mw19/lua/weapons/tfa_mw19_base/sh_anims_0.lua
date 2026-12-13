-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/sh_anims.lua
 
 
local BaseClass = baseclass.Get("tfa_bash_base")
local CV = MW2TFA.CV

local SEQ = TFA.Enum.ANIMATION_SEQ
local STATUS_IDLE = TFA.Enum.STATUS_IDLE

 
 
 
 

local function remap(self, a, t)
	if t == nil and isnumber(a) and a < 0 and a == self:GetLastActivity() then
		return self:GetLastSequence(), SEQ
	end

	return a, t
end

function SWEP:GetAnimationRate(ani, animationType)
	ani, animationType = remap(self, ani, animationType)
	return BaseClass.GetAnimationRate(self, ani, animationType)
end

function SWEP:GetActivityLengthRaw(tanim, status, animType)
	tanim, animType = remap(self, tanim, animType)
	return BaseClass.GetActivityLengthRaw(self, tanim, status, animType)
end

function SWEP:GetActivityLength(tanim, status, animType)
	if not self:VMIVNPC() then return 0 end

	tanim, animType = remap(self, tanim, animType)

	if tanim == nil then
		tanim = self:GetLastSequence()
		animType = SEQ
	end

	local len = self:GetActivityLengthRaw(tanim, status, animType)
	if len <= 0 then return 0 end

	return len / self:GetAnimationRate(tanim, animType)
end

 
 
 

local function entry(anim, enabled)
	if not anim or not istable(anim.Sequences) or not anim.Sequences[1] then return nil end

	return {
		type = SEQ,
		value = anim.Sequences[1],
		enabled = enabled ~= false,
		transition = false
	}
end

function SWEP:MW_BuildTFAAnimations(fmAnims)
	local A = self.MW.Animations or {}
	self.MW.m_AnimKeyCache = nil

	local rate, len, status = {}, {}, {}

	local function register(key, isReload)
		local anim = self:MW_GetAnim(key)
		if not anim or not istable(anim.Sequences) then return nil end

		local r = (anim.Fps or 30) / 30

		for _, seq in ipairs(anim.Sequences) do
			rate[seq] = r

			if anim.Length then
				len[seq] = anim.Length
			end

			if isReload and anim.MagLength then
				status[seq] = istable(anim.MagLength) and anim.MagLength[1] or anim.MagLength
			end
		end

		return anim
	end

	 
	 
	for key, anim in pairs(A) do
		if istable(anim) and istable(anim.Sequences) then
			local lk = string.lower(key)
			local magReload = string.sub(lk, 1, 6) == "reload" and not string.find(lk, "start", 1, true)
				and not string.find(lk, "loop", 1, true) and not string.find(lk, "end", 1, true)

			register(key, magReload)
		end
	end

	local anims = {}

	local function set(tfaKey, mwKey, enabled, isReload)
		local anim = register(mwKey, isReload)
		local e = entry(anim, enabled)

		if e then
			anims[tfaKey] = e
		end

		return e
	end

	set("draw", "Draw")
	set("draw_first", "Equip", MW2TFA.CV.FirstDraws:GetBool())
	set("holster", "Holster")
	set("idle", "Idle")

	local shoot = set("shoot1", "Fire")
	local shootLast = set("shoot1_last", "Fire_Last")

	if shoot and shootLast and shootLast.value ~= shoot.value then
		shoot.value_last = shootLast.value
	end

	 
	 
	set("reload", "Reload", true, true)

	if self:MW_GetAnim("Reload_Empty_Chamber") then
		set("reload_empty", "Reload_Empty_Chamber", true, true)
	else
		set("reload_empty", "Reload_Empty", true, true)
	end

	 
	local inspect = set("inspect", "Inspect")
	local inspectEmpty = register("Inspect_Empty")

	if inspect and inspectEmpty and inspectEmpty.Sequences then
		inspect.value_empty = inspectEmpty.Sequences[1]
	end

	 
	local trigger = self.MW.Trigger or {}
	set("shoot1_empty", trigger.EmptyAnimation or "Land")

	 
	register("Melee")
	register("Melee_Hit")

	 
	for i, name in ipairs(self.FireModes or {}) do
		local key = fmAnims and fmAnims[i]

		if key and A[key] then
			set("rof_" .. string.lower(name), key)
		end
	end

	 
	local adsIn = entry(register("Ads_In"))
	local adsOut = entry(register("Ads_Out"))

	self.IronAnimation = {
		["in"] = adsIn,
		["out"] = adsOut
	}

	 
	 
	local sprintIn = entry(register("Sprint_In"))
	local sprintOut = entry(register("Sprint_Out"))

	self.SprintAnimation = {
		["in"] = sprintIn,
		["out"] = sprintOut
	}

	 
	register("Jog_Out")
	register("Land")
	register("SprayEnd")
	register("Jump")

	self.Animations = anims
	self.SequenceRateOverride = rate
	self.SequenceLengthOverride = len
	self.StatusLengthOverride = status
	self.SequenceTimeOverride = {}

	self:InitializeAnims()
	self.AnimationActivities = nil
end

 
 
 

function SWEP:MW_MeleeTrace()
	local melee = self.MW and self.MW.Animations and self.MW.Animations.Melee
	local owner = self:GetOwner()
	if not melee or not IsValid(owner) then return nil end

	local range = melee.Range or 40
	local size = melee.Size or 15
	local start = owner:EyePos()

	return util.TraceHull({
		start = start,
		endpos = start + owner:EyeAngles():Forward() * range,
		mins = Vector(-size, -size, -size),
		maxs = Vector(size, size, size),
		filter = {owner, self},
		mask = MASK_SHOT
	})
end

function SWEP:ChooseBashAnim()
	if not self:VMIV() or not self.MW then return false, -1, SEQ end

	local A = self.MW.Animations or {}
	local tr = self:MW_MeleeTrace()
	local hit = tr and tr.Hit
	local anim = hit and A.Melee_Hit or A.Melee

	if not anim or not anim.Sequences then return false, -1, SEQ end

	local seqs = anim.Sequences
	local pick = seqs[math.floor(util.SharedRandom("MW2TFA_Melee" .. self:EntIndex(), 1, #seqs + 0.999, CurTime() * 100))] or seqs[1]

	self.MW_MeleeHit = hit
	self.MW_MeleeAnim = anim

	local seqId = self.OwnerViewModel:LookupSequence(pick)
	if not seqId or seqId < 0 then return false, -1, SEQ end

	local success, id = self:SendViewModelSeq(pick)

	return success, id, SEQ
end

 
function SWEP:HandleBashAttack()
	local owner = self:GetOwner()
	local melee = self.MW and self.MW.Animations and self.MW.Animations.Melee
	local meleeHit = self.MW and self.MW.Animations and self.MW.Animations.Melee_Hit
	if not IsValid(owner) or not melee or not meleeHit then return end

	local damage = meleeHit.Damage or 50
	local dir = owner:EyeAngles():Forward()

	owner:LagCompensation(true)

	owner:FireBullets({
		Src = owner:EyePos(),
		Dir = dir,
		Distance = melee.Range or 40,
		HullSize = melee.Size or 15,
		Tracer = 0,
		Damage = damage,
		Callback = function(attacker, tr, dmgInfo)
			dmgInfo:SetDamage(damage)
			dmgInfo:SetInflictor(self)
			dmgInfo:SetAttacker(owner)
			dmgInfo:SetDamagePosition(tr.HitPos)
			dmgInfo:SetDamageForce(dir * damage * 100)
			dmgInfo:SetDamageType(bit.bor(DMG_CLUB, DMG_ALWAYSGIB))

			if IsValid(tr.Entity) then
				self:HandleDoor(tr)
			end
		end
	})

	owner:LagCompensation(false)
end

 
 
 

function SWEP:SendViewModelSeq(seq, rate, targ, blend)
	local success, id = BaseClass.SendViewModelSeq(self, seq, rate, targ, blend)

	 
	if success and CLIENT and IsFirstTimePredicted() then
		self.MW_SeqSerial = (self.MW_SeqSerial or 0) + 1
	end

	 
	if success and SERVER and not game.SinglePlayer() then
		local vm = self.OwnerViewModel

		if IsValid(vm) then
			self.MW_RelaySeq = vm:GetSequenceName(id)
			self.MW_RelayStart = CurTime()
			self.MW_RelayRate = math.max(vm:GetPlaybackRate(), 0.001)
			self.MW_RelayDuration = vm:SequenceDuration(id)
			self.MW_RelayIndex = 1
		end
	end

	return success, id
end

 
 
 
 
 
 
 

if SERVER then
	util.AddNetworkString("mw2tfa_foley")
end

function SWEP:MW_EmitFoleyNet(snd)
	if not isstring(snd) or snd == "" then return end

	 
	if CLIENT or game.SinglePlayer() then
		self:EmitSoundNet(snd)
		return
	end

	local range = CV.FoleyRange:GetFloat()
	if range <= 0 then return end

	local owner = self:GetOwner()
	local pos = (IsValid(owner) and owner:IsPlayer()) and owner:GetShootPos() or self:GetPos()
	local dest = {}

	for _, ply in ipairs(player.GetHumans()) do
		if ply ~= owner and ply:GetPos():DistToSqr(pos) <= range * range then
			dest[#dest + 1] = ply
		end
	end

	if #dest == 0 then return end

	net.Start("mw2tfa_foley", true)
		net.WriteString(snd)
		net.WriteVector(pos)
	net.Send(dest)
end

if CLIENT then
	 
	local function fileOf(snd)
		local props = sound.GetProperties(snd)
		if not props then return snd, 100 end

		local f = props.sound
		if istable(f) then f = f[math.random(#f)] end

		local p = props.pitch
		if istable(p) then p = math.random(p[1] or 100, p[2] or p[1] or 100) end

		return isstring(f) and f or snd, tonumber(p) or 100
	end

	net.Receive("mw2tfa_foley", function()
		local snd = net.ReadString()
		local pos = net.ReadVector()

		local lp = LocalPlayer()
		if not IsValid(lp) or snd == "" then return end

		local range = math.max(CV.FoleyRange:GetFloat(), 1)
		local d = lp:EyePos():Distance(pos)
		if d >= range then return end

		local k = 1 - d / range
		local vol = CV.FoleyVolume:GetFloat() * k * k
		if vol < 0.01 then return end

		local f, pitch = fileOf(snd)

		if d < 600 then
			sound.Play(f, pos, 75, pitch, vol)
		else
			lp:EmitSound(f, 0, pitch, vol, CHAN_STATIC)
		end
	end)
end

 
function SWEP:MW_ProcessSoundRelay()
	local seqName = self.MW_RelaySeq
	if not seqName then return end

	local events = MW2TFA.WeaponEvents[self.MWClass or ""]
	local list = events and events[seqName]

	if not list then
		self.MW_RelaySeq = nil
		return
	end

	local elapsed = (CurTime() - self.MW_RelayStart) * self.MW_RelayRate
	local cycle = elapsed / math.max(self.MW_RelayDuration, 0.001)
	local overrides = self.MW and self.MW.SoundOverrides

	while self.MW_RelayIndex <= #list and list[self.MW_RelayIndex][1] <= cycle do
		local snd = list[self.MW_RelayIndex][2]

		if overrides and overrides[snd] then
			snd = overrides[snd]
		end

		self:MW_EmitFoleyNet(snd)
		self.MW_RelayIndex = self.MW_RelayIndex + 1
	end

	if self.MW_RelayIndex > #list or cycle >= 1 then
		self.MW_RelaySeq = nil
	end
end

 
 
 

function SWEP:OnCustomizationOpen()
	if BaseClass.OnCustomizationOpen then
		BaseClass.OnCustomizationOpen(self)
	end

	local inspect = self.MW and self.MW.Animations and self.MW.Animations.Inspect

	if inspect and inspect.Sequences and self:GetStatus() == STATUS_IDLE then
		self:SendViewModelSeq(inspect.Sequences[1])
		self:SetNextIdleAnim(math.huge)
	end
end

function SWEP:OnCustomizationClose()
	if BaseClass.OnCustomizationClose then
		BaseClass.OnCustomizationClose(self)
	end

	self:SetNextIdleAnim(-1)
end

function SWEP:MW_FreezeInspectPose()
	if not self:GetCustomizing() then return end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end

	local inspect = self.MW.Animations and self.MW.Animations.Inspect
	if not inspect or not inspect.Sequences then return end

	if vm:GetSequenceName(vm:GetSequence()) ~= inspect.Sequences[1] then return end

	local freeze = self.MW.FreezeInspectDelta or 0.15

	if self:Clip1() <= 0 and self.MW.EmptyFreezeInspectDelta then
		freeze = self.MW.EmptyFreezeInspectDelta
	end

	if vm:GetCycle() >= freeze then
		vm:SetPlaybackRate(0)
		vm:SetCycle(freeze)
	end
end

 
 
 
 

function SWEP:MW_PlayIdleAnimation(key)
	local anim = self.MW.Animations and self.MW.Animations[key]
	if not anim or not anim.Sequences then return end
	if self:GetStatus() ~= STATUS_IDLE then return end
	if self:GetIronSights() or self:MW_IsLowered() or self:GetCustomizing() then return end

	self:SendViewModelSeq(anim.Sequences[1])
end

 
function SWEP:MW_SafetyTransition()
	local lowered = self:IsSafety()
	if self.MW_SafetyLowered == nil then self.MW_SafetyLowered = lowered return end
	if lowered == self.MW_SafetyLowered then return end
	if not IsFirstTimePredicted() and not game.SinglePlayer() then return end

	self.MW_SafetyLowered = lowered
	if self:GetSprinting() or self:GetIronSights() or self:GetCustomizing() then return end
	if self:GetStatus() ~= STATUS_IDLE and not TFA.Enum.ReadyStatus[self:GetStatus()] then return end

	local key = lowered and "Sprint_In" or "Sprint_Out"
	local anim = self.MW.Animations and self.MW.Animations[key]

	if anim and anim.Sequences then
		self:SendViewModelSeq(anim.Sequences[1])
		self:SetNextIdleAnim(CurTime() + math.max(self:MW_GetAnimLength(key), 0.1))
	end
end

function SWEP:MW_LocomotionAnims()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	if not IsFirstTimePredicted() and not game.SinglePlayer() then return end

	local vel = owner:GetVelocity()
	vel.z = 0
	local speed = vel:Length() / math.max(owner:GetWalkSpeed(), 1)
	local onGround = owner:IsOnGround()

	self.MW_LocoSpeed = Lerp(math.Clamp(4 * FrameTime(), 0, 1), self.MW_LocoSpeed or 0, onGround and speed or 0)

	local slowPoint = owner:GetSlowWalkSpeed() / math.max(owner:GetWalkSpeed(), 1)
	local slowDelta = math.max(1 - math.abs(slowPoint - self.MW_LocoSpeed) / math.max(slowPoint, 0.001), 0)
	local jogDelta = self.MW_LocoSpeed - slowDelta

	if jogDelta <= 0.5 and not self.MW_MoveStopped then
		if onGround then self:MW_PlayIdleAnimation("Jog_Out") end
		self.MW_MoveStopped = true
	elseif jogDelta > 0.5 then
		self.MW_MoveStopped = false
	end

	if self.MW_LocoSpeed > 0.1 and not self.MW_MoveStarted then
		if onGround then self:MW_PlayIdleAnimation("Land") end
		self.MW_MoveStarted = true
	elseif self.MW_LocoSpeed <= 0.1 then
		self.MW_MoveStarted = false
	end

	 
	local spray = self:GetMWSprayRounds()

	if self.MW_LastSprayRounds ~= spray then
		if spray == 0 and (self.MW_LastSprayRounds or 0) >= 5 then
			local key = self.MW.Animations.SprayEnd and "SprayEnd" or (util.SharedRandom("MW2TFA_Spray", 0, 1, self:EntIndex()) > 0.5 and "Land" or "Jog_Out")
			self:MW_PlayIdleAnimation(key)
		end

		self.MW_LastSprayRounds = spray
	end
end

 
 
 

 
 
function SWEP:MW_IsLowered()
	return self:GetSprinting() or (self:IsSafety() and not self:GetIronSights())
end

function SWEP:MW_GetSprintSequence()
	local anim = self.MW and self.MW.Animations and self.MW.Animations.Sprint_In
	return anim and anim.Sequences and anim.Sequences[1] or nil
end

function SWEP:ChooseIdleAnim()
	if self.MW and self:MW_IsLowered() and not self:GetIronSights() then
		local seq = self:MW_GetSprintSequence()
		local vm = self.OwnerViewModel

		if seq and IsValid(vm) then
			local success, id = true, vm:GetSequence()

			if vm:GetSequenceName(id) ~= seq then
				success, id = self:SendViewModelSeq(seq)
			end

			self:SetNextIdleAnim(CurTime() + 0.25)
			return success, id, SEQ
		end
	end

	return BaseClass.ChooseIdleAnim(self)
end

function SWEP:MW_HoldSprintPose()
	if not self:MW_IsLowered() then return end

	local vm = self.OwnerViewModel
	local seq = self:MW_GetSprintSequence()

	if seq and IsValid(vm) and vm:GetSequenceName(vm:GetSequence()) == seq and vm:GetCycle() >= 0.98 then
		vm:SetPlaybackRate(0)
		vm:SetCycle(0.99)
	end
end

 
 
 
 
 

function SWEP:MW_GetHeldCycle(vm)
	if not self.MW or not IsValid(vm) then return nil end
	if vm:GetPlaybackRate() > 0.0001 then return nil end

	local seqName = vm:GetSequenceName(vm:GetSequence())

	if self:GetCustomizing() then
		local inspect = self.MW.Animations and self.MW.Animations.Inspect

		if inspect and inspect.Sequences and seqName == inspect.Sequences[1] then
			if self:Clip1() <= 0 and self.MW.EmptyFreezeInspectDelta then
				return self.MW.EmptyFreezeInspectDelta
			end

			return self.MW.FreezeInspectDelta or 0.15
		end
	end

	if self:MW_IsLowered() and seqName == self:MW_GetSprintSequence() then
		return 0.99
	end

	return nil
end

