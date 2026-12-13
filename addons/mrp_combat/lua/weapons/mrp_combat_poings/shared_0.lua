-- oink.industries
-- lua source: addons/mrp_combat/lua/weapons/mrp_combat_poings/shared.lua




























SWEP.PrintName    = "Poings et pieds"
SWEP.Author       = "ModernlyRP"
SWEP.Purpose      = "Se battre à mains nues."
SWEP.Instructions = "Clic gauche : jab, double clic : crochet ou uppercut, maintenu : coup chargé. Clic droit : garde. {touche:+reload} : low kick, maintenu : front kick. {touche:@combat_suplex}, jauge pleine : super."
if CLIENT and MRP and MRP.Keys and MRP.Keys.Fill then SWEP.Instructions = MRP.Keys.Fill(SWEP.Instructions) end
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 0
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.HoldType = "fist"
SWEP.ViewModel = Model("models/weapons/c_arms.mdl")
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.mrpCombat = true

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Move")
	self:NetworkVar("Int", 1, "Combo")
	self:NetworkVar("Float", 0, "MoveStart")
	self:NetworkVar("Float", 1, "Meter")
	self:NetworkVar("Float", 2, "DeployedAt")
	self:NetworkVar("Float", 3, "NextIdle")
	self:NetworkVar("Float", 4, "NextStrike")
	self:NetworkVar("Float", 5, "GuardAt")
	self:NetworkVar("Float", 6, "ParryAt")
	self:NetworkVar("Float", 7, "ChargeAt")
	self:NetworkVar("Float", 8, "ChargeEnd")
	self:NetworkVar("Float", 9, "Power")
	self:NetworkVar("Float", 10, "PressAt")
	self:NetworkVar("Float", 11, "KickPressAt")
	self:NetworkVar("Int", 2, "KickKey")
	self:NetworkVar("Int", 3, "ChargeKind")
	self:NetworkVar("Float", 12, "KickReady")
	self:NetworkVar("Bool", 0, "Struck")
	self:NetworkVar("Bool", 1, "Guard")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

local function vmPlay(self, name, rate)
	if not name then return end    

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local vm = owner:GetViewModel()
	if not IsValid(vm) then return end

	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return end

	vm:SendViewModelMatchingSequence(seq)
	vm:SetPlaybackRate(rate or 1)
	self:SetNextIdle(CurTime() + vm:SequenceDuration() / (rate or 1))
end

function SWEP:Deploy()
	local now = CurTime()

	self:SetDeployedAt(now)
	self:SetMove(0)
	self:SetStruck(true)
	self:SetGuard(false)
	self:SetGuardAt(0)
	self:SetPressAt(0)
	self:SetChargeEnd(now)
	self:SetNextStrike(now + 0.25)
	vmPlay(self, "fists_draw", 1.6)

	return true
end

function SWEP:Holster()
	local owner = self:GetOwner()
	if IsValid(owner) and (MRP_Combat.InSuplex(owner) or MRP_Combat.KnockedOut(owner)) then return false end

	self:SetMove(0)
	self:SetGuard(false)
	self:SetChargeEnd(CurTime())

	return true
end

 
 
 
function SWEP:StartMove(id, force)
	local M = MRP_Combat
	local owner = self:GetOwner()
	local def = M.MoveById[id]
	local now = CurTime()

	if not def or not M.CanStrike(owner) then return false end
	if not force and self:GetNextStrike() > now then return false end
	if def.low and not owner:OnGround() then return false end
	if def.air and owner:OnGround() then return false end

	local clip = M.Clip(def.clip)
	if not clip then return false end

	self:SetMove(def.index)
	self:SetMoveStart(now)
	self:SetStruck(false)
	self:SetNextStrike(now + M.Num(def.id .. "_cooldown"))

	vmPlay(self, def.vm, 1.3)

	 
	 
	if SERVER then
		M.Sound(owner, def.swing or "air", owner)
	elseif IsFirstTimePredicted() and M.PlaySound then
		M.PlaySound(owner, def.swing or "air")
	end

	return true
end

 
 
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

 
function SWEP:LeftClick(now)
	local M = MRP_Combat
	local cur = M.Moves[self:GetMove()]

	 
	if cur and cur.id == "jab" and now - self:GetMoveStart() <= M.Num("combo_window") then
		local n = self:GetCombo()
		local id = M.Combos[(n % #M.Combos) + 1]

		if self:StartMove(id, true) then self:SetCombo(n + 1) end

		return
	end

	self:StartMove("jab")
end

 
 
 
function SWEP:Release(now, power)
	local M = MRP_Combat
	local kick = self:GetChargeKind() == 2

	self:SetChargeEnd(now)

	if power < M.ChargeMin then
		 
		if kick then
			if M.HasTech(self:GetOwner(), "lowkick") then
				self:StartMove(self:LowKick(self:GetChargeAt()), true)
			end
		else
			self:StartMove("crochet", true)
		end
		return
	end

	self:SetPower(power)

	 
	 
	if self:StartMove(kick and "frontkick" or "lourd", true) and kick then
		self:SetKickReady(now + M.Num("frontkick_recharge"))
	end
end

 
 
function SWEP:KickPending()
	local kp = self:GetKickPressAt()
	return kp > 0 and kp > self:GetChargeEnd()
end

 
 
 
 
function SWEP:KickInput(owner, now, def)
	local M = MRP_Combat
	local kp = self:GetKickPressAt()
	local low = M.HasTech(owner, "lowkick")

	if not self:KickHeld(owner) then
		 
		self:SetKickPressAt(0)

		if low then
			self:StartMove(self:LowKick())
		else
			self:TechNotice("lowkick")
		end
	elseif now - kp >= M.ChargeDelay then
		local front = M.HasTech(owner, "frontkick")

		if front and now >= self:GetKickReady() then
			 
			if owner:OnGround() and not owner:Crouching()
				and not (def and not self:GetStruck()) and M.CanStrike(owner) then
				self:SetKickPressAt(0)
				self:SetChargeKind(2)
				self:SetChargeAt(now)
			end
		elseif low then
			 
			 
			if self:StartMove(self:LowKick()) then self:SetKickPressAt(0) end
		else
			self:SetKickPressAt(0)
			self:TechNotice(front and "lowkick" or "frontkick")
		end
	end
end

 
 
 
function SWEP:TechNotice(id)
	local M = MRP_Combat
	if CLIENT and IsFirstTimePredicted() and M.TechReminder then M.TechReminder(id) end
end

 
function SWEP:KickHeld(owner)
	return owner:KeyDown(IN_RELOAD)
end

 
 
 
 
function SWEP:LowKick(at)
	local seed = math.floor((at or self:GetKickPressAt()) * 1000) % 2147483647
	return util.SharedRandom("MRP_Combat.LowKick", 0, 1, seed) < 0.5 and "lowkick" or "lowkick_g"
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	 
	 
	if not self.GetPressAt then self:SetupDataTables() end

	local M = MRP_Combat
	local now = CurTime()
	local def = M.CurrentMove(owner, now)

	






	if owner:KeyPressed(IN_ATTACK2) and not self:GetGuard() and self:GetGuardAt() > 0
		and now - self:GetGuardAt() <= 0.3 and now - self:GetParryAt() >= M.Num("parry_lockout") then
		self:SetParryAt(now)
	end

	if owner:KeyPressed(IN_ATTACK) then self:SetPressAt(now) end

	 
	 
	if owner:KeyPressed(IN_RELOAD) then
		self:SetKickPressAt(now)
		self:SetKickKey(1)
	end

	 
	local power, ct = M.Charging(self, now)

	if power then
		 
		 
		if (owner:KeyDown(IN_ATTACK2) and self:GetChargeKind() ~= 2) or not M.CanStrike(owner) then
			self:SetChargeEnd(now)
			power = nil
		elseif not (self:GetChargeKind() == 2 and self:KickHeld(owner) or self:GetChargeKind() ~= 2 and owner:KeyDown(IN_ATTACK))
			or ct >= M.Num("charge_hold") then
			self:Release(now, power)
			power = nil
			def = M.CurrentMove(owner, now)
		end
	end

	 
	 
	local wantGuard = owner:KeyDown(IN_ATTACK2) and M.CanStrike(owner)
		and not (def and not self:GetStruck())
		and not M.GuardBroken(owner, now) and not M.ParryWhiff(self, now)

	if wantGuard ~= self:GetGuard() then
		self:SetGuard(wantGuard)
		self:SetGuardAt(now)

		if wantGuard then
			 
			if def then self:SetMove(0) end
		end
	end

	if not self:GetGuard() and not power then
		local press = self:GetPressAt()

		if owner:KeyPressed(IN_ATTACK) then
			self:LeftClick(now)
		elseif owner:KeyDown(IN_ATTACK) and press > self:GetChargeEnd() and now - press >= M.ChargeDelay
			and not (def and not self:GetStruck()) and M.CanStrike(owner) then
			 
			 
			 
			if M.HasTech(owner, "lourd") then
				self:SetChargeKind(1)
				self:SetChargeAt(now)
			else
				self:SetChargeEnd(now)
				self:TechNotice("lourd")
			end
		elseif self:KickPending() then
			self:KickInput(owner, now, def)
		elseif owner:KeyPressed(M.InSuplexKey) and not owner:OnGround()
			and owner:GetVelocity():Length2D() >= M.DropkickSpeed then
			 
			local cost = M.Num("dropkick_cost")

			if not M.HasTech(owner, "dropkick") then
				self:TechNotice("dropkick")
			elseif self:GetMeter() >= cost and self:StartMove("dropkick", true) then
				self:SetMeter(self:GetMeter() - cost)
			end
		end
	elseif self:GetGuard() and not power and self:KickPending() then
		self:KickInput(owner, now, def)
	end

	 
	 
	local index = self:GetMove()

	if index > 0 and not self:GetStruck() then
		local mv = M.Moves[index]
		local clip = mv and M.Clip(mv.clip)
		local at = clip and clip.events and clip.events.impact or 0.15
		local el = now - self:GetMoveStart()

		if mv and mv.air then
			 
			if el >= at - 0.08 and el <= at + 0.32 then
				if SERVER and M.DropkickCheck(owner, self) then self:SetStruck(true) end
			elseif el > at + 0.32 then
				self:SetStruck(true)
			end
		elseif el >= at then
			self:SetStruck(true)

			if SERVER and mv then M.Strike(owner, self, mv) end
		end
	end

	if SERVER then
		M.WeaponThink(owner, self)
	end

	 
	local idle = self:GetNextIdle()

	if idle > 0 and now > idle then
		vmPlay(self, "fists_idle_0" .. math.random(1, 2), 1)
	end
end

function SWEP:OnDrop()
	self:Remove()
end

