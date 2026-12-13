-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/sh_mechanics.lua
 
 
 
 
 
 
 
 
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local SEQ = TFA.Enum.ANIMATION_SEQ
local STATUS_IDLE = TFA.Enum.STATUS_IDLE
local STATUS_SHOOTING = TFA.Enum.STATUS_SHOOTING
local STATUS_PUMP = TFA.Enum.STATUS_PUMP
local STATUS_LOOP_START = TFA.Enum.STATUS_RELOADING_LOOP_START
local STATUS_LOOP = TFA.Enum.STATUS_RELOADING_LOOP
local STATUS_LOOP_END = TFA.Enum.STATUS_RELOADING_LOOP_END
local reloadStatus = TFA.Enum.ReloadStatus

local PHASE_NONE, PHASE_LOOP, PHASE_END = 0, 1, 2

local function isPlayerHeld(self)
	local owner = self:GetOwner()
	return IsValid(owner) and owner:IsPlayer()
end

 
 
 

 
function SWEP:MW_GetAnim(key)
	local mw = self.MW
	local A = mw and mw.Animations
	if not A or key == nil then return nil, nil end

	local anim = A[key]
	if anim ~= nil then return anim, key end

	local cache = mw.m_AnimKeyCache

	if not cache then
		cache = {}
		for k in pairs(A) do cache[string.lower(k)] = k end
		mw.m_AnimKeyCache = cache
	end

	local real = cache[string.lower(key)]
	if real then return A[real], real end

	return nil, nil
end

 
local function animTime(anim, value)
	return (value or 0) * 30 / math.max(anim and anim.Fps or 30, 0.001)
end

function SWEP:MW_PlayAnim(key)
	local anim = self:MW_GetAnim(key)
	if not anim or not istable(anim.Sequences) or not anim.Sequences[1] then return false, -1 end

	local seqs = anim.Sequences
	local seq = seqs[1]

	if #seqs > 1 then
		seq = seqs[math.Clamp(math.floor(util.SharedRandom("MW2TFA_Anim" .. tostring(key), 1, #seqs + 0.999, CurTime())), 1, #seqs)]
	end

	return self:SendViewModelSeq(seq)
end

 
 
 

 
function SWEP:MW_GetMaxClipWithChamber()
	local mw = self.MW
	if not mw then return self:GetMaxClip1() end

	if isfunction(mw.GetMaxClip1WithChamber) then
		local ok, v = pcall(mw.GetMaxClip1WithChamber, self.MWProxy)
		if ok and isnumber(v) then return v end
	end

	local clip = mw.Primary and mw.Primary.ClipSize or self:GetMaxClip1()

	if mw.CanChamberRound and clip > 0 and self:GetMWRechambered() then
		return clip + 1
	end

	return clip
end

 
function SWEP:GetPrimaryClipSize(calc)
	if not self.MW then return BaseClass.GetPrimaryClipSize(self, calc) end
	return self:MW_GetMaxClipWithChamber()
end

function SWEP:GetPrimaryClipSizeForReload(calc)
	if not self.MW then return BaseClass.GetPrimaryClipSizeForReload(self, calc) end
	return self:MW_GetMaxClipWithChamber()
end

function SWEP:MW_SetRechambered(state)
	self:SetMWRechambered(state)

	if state then
		self:SetMWRoundsUntilRechamber(0)
	end
end

 
function SWEP:MW_OnShot(bullets)
	if not isPlayerHeld(self) then return end

	local count = self:GetMWRoundsUntilRechamber() + (bullets or 1)
	self:SetMWRoundsUntilRechamber(count)

	local rur = self.MW.RoundsUntilRechamber or 1

	if (self:MW_GetAnim("Rechamber") and rur >= 0 and count >= rur) or self:Clip1() <= 0 then
		self:SetMWRechambered(false)
	end
end

 
 
function SWEP:MW_RechamberThink()
	local owner = self:GetOwner()
	local status = self:GetStatus()

	 
	local half = self:GetMWRechamberHalf()

	if status == STATUS_PUMP and half > 0 then
		if not self:GetMWRechambered() and CurTime() >= half then
			self:MW_SetRechambered(true)
		end

		return
	end

	if half > 0 then
		self:SetMWRechamberHalf(0)
	end

	if self:GetMWRechambered() or self:Clip1() <= 0 then return end
	if not self:MW_GetAnim("Rechamber") then return end
	if status ~= STATUS_IDLE and status ~= STATUS_SHOOTING then return end
	if CurTime() < self:GetNextPrimaryFire() then return end
	if self:GetSprinting() or self:GetCustomizing() then return end
	if owner:GetInfoNum("mw2tfa_cl_manualrechamber", 0) > 0 and owner:KeyDown(IN_ATTACK) then return end

	local len = self:MW_GetAnimLength("Rechamber")

	self:MW_PlayAnim("Rechamber")
	self:ScheduleStatus(STATUS_PUMP, len)
	self:SetNextPrimaryFire(CurTime() + len)
	self:SetMWRechamberHalf(CurTime() + len * 0.5)
end

 
 
 

local function callOverride(self, name)
	local fn = self.MW[name]
	if not isfunction(fn) then return nil end

	local ok, key = pcall(fn, self.MWProxy)

	if ok and isstring(key) and self:MW_GetAnim(key) then
		return key
	end

	return nil
end

function SWEP:MW_ChooseReloadAnim()
	local key = callOverride(self, "ChooseReloadAnim")
	if key then return key end

	local empty = self:Clip1() <= 0

	if empty and self:MW_GetAnim("Reload_Empty_Chamber") then return "Reload_Empty_Chamber" end
	if empty and self:MW_GetAnim("Reload_Start_Empty") then return "Reload_Start_Empty" end
	if self:MW_GetAnim("Reload_Start") then return "Reload_Start" end
	if self:MW_GetAnim("Rechamber") and not self:GetMWRechambered() and self:MW_GetAnim("Reload_Empty") then return "Reload_Empty" end
	if empty and self:MW_GetAnim("Reload_Empty") then return "Reload_Empty" end

	return "Reload"
end

function SWEP:MW_ChooseReloadLoopAnim(previous)
	local key = callOverride(self, "ChooseReloadLoopAnim")
	if key then return key end

	if previous == "Reload_Empty_Chamber" then
		return self:MW_GetAnim("Reload_Start_Empty") and "Reload_Start_Empty" or "Reload_Start"
	end

	return self:GetMWReloadEmptyVariant() and "Reload_Loop_Empty" or "Reload_Loop"
end

function SWEP:MW_ChooseReloadEndAnim()
	local key = callOverride(self, "ChooseReloadEndAnim")
	if key then return key end

	local empty = (self:MW_GetAnim("Reload_End_Empty") and not self:GetMWRechambered()) or self:GetMWReloadEmptyVariant()
	return empty and "Reload_End_Empty" or "Reload_End"
end

 
function SWEP:ChooseReloadAnim()
	if not self.MW then return BaseClass.ChooseReloadAnim(self) end

	local key = self:MW_ChooseReloadAnim()
	local success, id = self:MW_PlayAnim(key)

	if not success then
		return BaseClass.ChooseReloadAnim(self)
	end

	self:SetMWReloadSeq(key)

	return success, id, SEQ
end

 
 
function SWEP:CompleteReload()
	if not self.MW then return BaseClass.CompleteReload(self) end
	if hook.Run("TFA_CompleteReload", self) then return end

	local maxClip = self:MW_GetMaxClipWithChamber()
	local amount = math.min(maxClip - self:Clip1(), self:Ammo1())

	if amount > 0 then
		self:TakePrimaryAmmo(-amount)
		self:TakePrimaryAmmo(amount, true)
	end

	self:SetJammed(false)

	local mw = self.MW
	local seqKey = self:GetMWReloadSeq()

	if (string.lower(seqKey) == "reload_empty" and mw.EmptyReloadRechambers) or mw.ReloadRechambers or not self:MW_GetAnim("Rechamber") then
		self:MW_SetRechambered(true)
	end
end

 
 
 

function SWEP:MW_HasLoopReload()
	return self.MW ~= nil and self:MW_GetAnim("Reload_Loop") ~= nil
end

function SWEP:MW_BeginReloadCycle(key)
	local anim = self:MW_GetAnim(key)
	if not anim then return false end

	local now = CurTime()
	local ml = anim.MagLength
	local first = istable(ml) and ml[1] or ml
	local cycle = self:MW_GetAnimLength(key)

	 
	if first ~= nil and not istable(ml) and ml == anim.Length then
		cycle = cycle + engine.TickInterval()
	end

	self:MW_PlayAnim(key)
	self:SetMWReloadSeq(key)
	self:SetMWReloadNextInsert(now + (first ~= nil and animTime(anim, first) or cycle))
	self:SetMWReloadCycleEnd(now + cycle)
	self:SetMWReloadIndex(1)
	self:SetMWMagInserted(false)

	return true
end

function SWEP:MW_StartLoopReload()
	local key = self:MW_ChooseReloadAnim()
	if not self:MW_GetAnim(key) then return false end

	self:SetMWReloadEmptyVariant(self:Clip1() <= 0 and self:MW_GetAnim("Reload_Loop_Empty") ~= nil)
	self:SetMWReloadPhase(PHASE_LOOP)
	self:SetBurstCount(0)

	if not self:MW_BeginReloadCycle(key) then
		self:SetMWReloadPhase(PHASE_NONE)
		return false
	end

	self:SetStatus(STATUS_LOOP_START, math.huge)
	self:GetOwner():SetAnimation(PLAYER_RELOAD)

	return true
end

function SWEP:MW_EndLoopReload()
	if not self:MW_GetAnim("Reload_End") then
		 
		self:SetMWReloadPhase(PHASE_NONE)
		self:ScheduleStatus(STATUS_LOOP_END, 0)
		return
	end

	local key = self:MW_ChooseReloadEndAnim()
	local len = self:MW_GetAnimLength(key)

	self:MW_PlayAnim(key)
	self:SetMWReloadPhase(PHASE_END)
	self:SetMWReloadCycleEnd(CurTime() + len)
	self:ScheduleStatus(STATUS_LOOP_END, len)
	self:SetNextPrimaryFire(CurTime() + len)
end

function SWEP:MW_LoopReloadThink()
	local phase = self:GetMWReloadPhase()
	if phase == PHASE_NONE then return end

	local now = CurTime()

	if phase == PHASE_END then
		if now > self:GetMWReloadCycleEnd() then
			if not self:GetMWRechambered() then
				self:MW_SetRechambered(true)
			end

			self:SetMWReloadPhase(PHASE_NONE)
		end

		return
	end

	 
	if not reloadStatus[self:GetStatus()] then
		self:SetMWReloadPhase(PHASE_NONE)
		return
	end

	local owner = self:GetOwner()
	local key = self:GetMWReloadSeq()
	local anim = self:MW_GetAnim(key) or {}
	local magAmount = anim.MagAmount or 1

	 
	if owner:KeyPressed(IN_ATTACK) and self:Clip1() > 0 then
		self:MW_EndLoopReload()
		return
	end

	 
	if now > self:GetMWReloadNextInsert() and not self:GetMWMagInserted() then
		local amount = math.min(magAmount, self:Ammo1())

		if amount > 0 then
			self:TakePrimaryAmmo(-amount)
			self:TakePrimaryAmmo(amount, true)
		end

		if anim.Rechamber then
			self:MW_SetRechambered(true)
		end

		local ml = anim.MagLength

		if istable(ml) then
			local idx = self:GetMWReloadIndex() + 1
			self:SetMWReloadIndex(idx)

			if idx > #ml then
				self:SetMWMagInserted(true)
				self:SetMWReloadSeq(self:MW_ChooseReloadLoopAnim(key))
			else
				 
				self:SetMWReloadNextInsert(now + animTime(anim, ml[idx]))
			end
		else
			self:SetMWMagInserted(true)
			self:SetMWReloadSeq(self:MW_ChooseReloadLoopAnim(key))
		end
	end

	 
	if now > self:GetMWReloadCycleEnd() then
		local finish = self:Clip1() + magAmount > self:MW_GetMaxClipWithChamber() or self:Ammo1() <= 0

		if finish then
			self:MW_EndLoopReload()
			return
		end

		if self:MW_BeginReloadCycle(self:GetMWReloadSeq()) then
			self:SetStatus(STATUS_LOOP, math.huge)
		else
			self:MW_EndLoopReload()
		end
	end
end

 
hook.Add("TFA_Reload", "MW2TFA_LoopReload", function(wep)
	if not wep.IsMW2TFAWeapon or not wep.MW then return end
	if not isPlayerHeld(wep) or not wep:MW_HasLoopReload() then return end

	if wep:MW_StartLoopReload() then
		return true
	end
end)

 
 
 

 
 
 
 
 
local CV = MW2TFA.CV

function SWEP:MW_TriggerRule()
	local f = MW2TFA.TriggerRule

	if f then
		local ok, simple, memory, delayAuto = pcall(f, self)

		if ok and isbool(simple) and isnumber(memory) and memory == memory and isbool(delayAuto) then
			return simple, math.Clamp(memory, 0, 1), delayAuto
		end
	end

	 
	local simple, memory, delayAuto = CV.TriggerSimple, CV.TriggerMemory, CV.TriggerDelayAuto
	if not (simple and memory and delayAuto) then return false, 0, true end

	return simple:GetBool(), math.Clamp(memory:GetFloat(), 0, 1), delayAuto:GetBool()
end

 
 
 
function SWEP:MW_UsesSimpleTrigger()
	if not self.GetMWClickTime then return false end
	if self:GetStatL("Primary.Automatic") or self:GetMaxBurst() > 1 then return false end

	return (self:MW_TriggerRule())
end

function SWEP:MW_GetTriggerDelay()
	local trigger = self.MW and self.MW.Trigger
	local delay = trigger and trigger.Time or 0
	if delay <= 0 then return 0 end

	if self:GetStatL("Primary.Automatic") then
		local _, _, delayAuto = self:MW_TriggerRule()
		return delayAuto and delay or 0
	end

	if self:MW_UsesSimpleTrigger() then return 0 end

	return delay
end

 
function SWEP:MW_OnTriggerPressed()
	local trigger = self.MW.Trigger
	self:SetMWTriggerStart(CurTime())
	self:SetMWTriggerFired(false)

	if trigger and trigger.PressedAnimation and self:Clip1() > 0 and self:GetStatus() == STATUS_IDLE then
		self:MW_PlayAnim(trigger.PressedAnimation)

		 
		local delay = self:MW_GetTriggerDelay()
		if delay > 0 then
			self:SetNextIdleAnim(math.max(self:GetNextIdleAnim(), CurTime() + delay + 0.1))
		end
	end
end

 
function SWEP:MW_TriggerDelayThink()
	if self:MW_GetTriggerDelay() <= 0 then return end
	if not self:GetMWTriggerDown() or self:GetMWTriggerFired() then return end
	if CurTime() < self:GetMWTriggerStart() + self:MW_GetTriggerDelay() then return end

	 
	self:PrimaryAttack()
	self:SetMWTriggerFired(true)
end

 
 
 

function SWEP:CanPrimaryAttack()
	if self.MW and isPlayerHeld(self) then
		 
		 
		 
		if not self.MW_SimpleFiring and self:MW_UsesSimpleTrigger() and not self:IsSafety() then
			local status = self:GetStatus()

			if TFA.Enum.ReadyStatus[status] or status == STATUS_SHOOTING then return false end
		end

		 
		if not self:GetMWRechambered() and self:Clip1() > 0 then
			if self:MW_GetAnim("Rechamber") then return false end
			self:SetMWRechambered(true)
		end

		 
		local delay = self:MW_GetTriggerDelay()

		if delay > 0 then
			if not self:GetMWTriggerDown() or CurTime() < self:GetMWTriggerStart() + delay then return false end
			if self:GetMWTriggerFired() and not self:GetStatL("Primary.Automatic") then return false end
		end
	end

	return BaseClass.CanPrimaryAttack(self)
end

 
function SWEP:GetFireDelay()
	if not self.MW or not self.MW.Primary then return BaseClass.GetFireDelay(self) end
	return 60 / math.max(self.MW.Primary.RPM or 600, 1)
end

 
function SWEP:IronSights()
	if self.MW and self.MW_CanAim == false and self:GetIronSightsRaw() then
		self:SetIronSightsRaw(false)
	end

	return BaseClass.IronSights(self)
end

 
 
 

 
function SWEP:MW_CallPressHook()
	if isfunction(self.MW.PrimaryAttack) then
		local ok, err = pcall(self.MW.PrimaryAttack, self.MWProxy)
		if not ok then MW2TFA.Debug("%s PrimaryAttack hook failed: %s", self:GetClass(), tostring(err)) end
	end
end

 
function SWEP:MW_CallThinkHook()
	if isfunction(self.MW.Think) then
		local ok, err = pcall(self.MW.Think, self.MWProxy)
		if not ok then MW2TFA.Debug("%s Think hook failed: %s", self:GetClass(), tostring(err)) end
	end
end

 
function SWEP:MW_EvaluateCanAim()
	self.MW_CanAim = true

	if isfunction(self.MW.CanAim) then
		local ok, r = pcall(self.MW.CanAim, self.MWProxy)
		if ok and r == false then self.MW_CanAim = false end
	end
end

 
 
 

function SWEP:MW_MechanicsThink()
	self:MW_CallThinkHook()
	self:MW_LoopReloadThink()
	self:MW_RechamberThink()
	self:MW_TriggerDelayThink()
end

function SWEP:MW_ResetMechanics()
	self:SetMWReloadPhase(PHASE_NONE)
	self:SetMWTriggerFired(false)
	self:SetMWRechamberHalf(0)

	 
	if self.SetMWClickTime then self:SetMWClickTime(0) end
end

