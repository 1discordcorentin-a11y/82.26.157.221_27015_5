-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_outil.lua

























local SWEP = {}

SWEP.Base = "weapon_base"
SWEP.PrintName = "Outil"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.UseHands = true                  
SWEP.ViewModelFOV = 50
SWEP.Slot = 0
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = "melee2"
SWEP.Reach = 75                       

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }

SWEP.DrawRate = 1.3

 
 
 
SWEP.Quick = { seq = "Attack_Quick", rate = 1.8, hit = 0.25, next = 0.55 }

 
 
 
SWEP.Heavy = nil

 
 
 
SWEP.Motor = nil

 
 
SWEP.Pack = nil
SWEP.Offset = nil

SWEP.SwingSound = "Weapon_Melee.FireaxeLight"
SWEP.MotorHoldType = "ar2"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ChopAt")       
	self:NetworkVar("Float", 1, "HitAt")        
	self:NetworkVar("Float", 2, "IdleAt")       
	self:NetworkVar("Float", 3, "MotorUntil")   
	self:NetworkVar("Bool", 0, "HeavyHit")
	self:NetworkVar("Bool", 1, "Sawing")        
	self:NetworkVar("Bool", 2, "MotorOn")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
 
 

if CLIENT then
	local function offsetOf(self)
		if self.Offset then return self.Offset end
		local pack = self.Pack and weapons.GetStored(self.Pack)
		return pack and pack.Offset
	end

	 
	 
	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		local bone = IsValid(owner) and owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		local off = offsetOf(self)
		if not m or not off then
			self:SetRenderOrigin(nil)
			self:SetRenderAngles(nil)
			return self:DrawModel()
		end
		local pos, ang = m:GetTranslation(), m:GetAngles()
		local p, a = off.Pos or {}, off.Ang or {}
		pos = pos + ang:Forward() * (p.Forward or 0) + ang:Right() * (p.Right or 0) + ang:Up() * (p.Up or 0)
		ang:RotateAroundAxis(ang:Up(), a.Up or 0)
		ang:RotateAroundAxis(ang:Right(), a.Right or 0)
		ang:RotateAroundAxis(ang:Forward(), a.Forward or 0)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
	end
end

 
 
 

function SWEP:PlaySeq(name, rate)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner.GetViewModel and owner:GetViewModel()
	if not IsValid(vm) then return 0 end
	if istable(name) then
		name = name[math.floor(util.SharedRandom("mrp_outil", 1, #name + 0.999, CurTime()))] or name[1]
	end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	vm:SetPlaybackRate(rate or 1)
	return vm:SequenceDuration(seq) / (rate or 1)
end

function SWEP:SeqLength(name, rate)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner.GetViewModel and owner:GetViewModel()
	if not IsValid(vm) then return 0.8 / (rate or 1) end
	if istable(name) then name = name[1] end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return 0.8 / (rate or 1) end
	return vm:SequenceDuration(seq) / (rate or 1)
end

function SWEP:IdleSeq()
	if self:GetSawing() then return "Attack_On" end
	if self:GetMotorOn() then return "IdleOn" end
	return "Idle"
end

 
 
 

function SWEP:StopMotorSounds()
	if not SERVER or not self.Motor then return end
	self:StopSound(self.Motor.saw)
	self:StopSound(self.Motor.idle)
	self.mrpLoop = nil
end

function SWEP:ResetState()
	self:SetChopAt(0)
	self:SetHitAt(0)
	self:SetSawing(false)
	self:SetMotorOn(false)
	 
	if self.Motor then self:SetHoldType(self.HoldType) end
end

function SWEP:Deploy()
	self:ResetState()
	local t = self:PlaySeq("Draw", self.DrawRate)
	self:SetNextPrimaryFire(CurTime() + math.min(t, 0.5))
	self:SetNextSecondaryFire(CurTime() + math.min(t, 0.5))
	self:SetIdleAt(CurTime() + t)
	return true
end

function SWEP:Holster()
	self:ResetState()
	return true
end

function SWEP:OnRemove() self:StopMotorSounds() end
function SWEP:OnDrop() self:ResetState() end
function SWEP:OwnerChanged() self:ResetState() end

 
 
 

function SWEP:PrimaryAttack()
	if self.Motor then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local q = self.Quick
	local t = self:PlaySeq(q.seq, q.rate)
	local now = CurTime()
	self:SetHeavyHit(false)
	self:SetChopAt(0)
	self:SetHitAt(now + t * q.hit)
	self:SetIdleAt(now + t)
	self:SetNextPrimaryFire(now + t * q.next)
	self:SetNextSecondaryFire(now + t * q.next)

	owner:SetAnimation(PLAYER_ATTACK1)
	if SERVER then self:EmitSound(self.SwingSound, 65, math.random(95, 110)) end
end

function SWEP:SecondaryAttack()
	local h = self.Heavy
	if self.Motor or not h then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local now = CurTime()
	local raise = self:PlaySeq("Attack_Charge_Begin", h.rate)
	local chop = self:SeqLength("Attack_Charge_End", h.endRate)
	self:SetHeavyHit(true)
	self:SetChopAt(now + raise)
	self:SetHitAt(now + raise + chop * h.hit)
	self:SetIdleAt(now + raise + chop)
	self:SetNextPrimaryFire(now + raise + chop * h.next)
	self:SetNextSecondaryFire(now + raise + chop * h.next)

	owner:SetAnimation(PLAYER_ATTACK1)
end

function SWEP:Reload() end

 
 
function SWEP:OnStrike(tr, heavy) end

function SWEP:Strike(heavy)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:Alive() then return end

	owner:LagCompensation(true)
	local start = owner:GetShootPos()
	local tr = util.TraceHull({
		start = start, endpos = start + owner:GetAimVector() * self.Reach,
		filter = owner, mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SHOT_HULL,
	})
	owner:LagCompensation(false)

	if not tr.Hit then return end
	if self:OnStrike(tr, heavy) == true then return end

	 
	local ent = tr.Entity
	if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then return end

	 
	 
	 
	 
	 
	local line = util.TraceLine({
		start = start, endpos = start + (tr.HitPos - start):GetNormalized() * (self.Reach + 8),
		filter = owner, mask = MASK_SHOT_HULL,
	})
	local hit, from = tr, start
	if line.Hit and line.Entity == tr.Entity then
		hit = line
	else
		 
		 
		from = tr.HitPos + tr.HitNormal * 8
	end
	local origin = hit == line and hit.HitPos or tr.HitPos - tr.HitNormal * 3

	local fx = EffectData()
	fx:SetOrigin(origin)
	fx:SetStart(from)
	fx:SetNormal(hit.HitNormal)
	fx:SetSurfaceProp(hit.SurfaceProps or 0)
	fx:SetHitBox(hit.HitBox or 0)
	fx:SetDamageType(DMG_CLUB)
	if IsValid(hit.Entity) or hit.HitWorld then fx:SetEntity(hit.Entity) end
	util.Effect("Impact", fx, true, true)
	sound.Play(hit.MatType == MAT_WOOD and "Weapon_Melee.Impact_Wood"
		or hit.MatType == MAT_METAL and "Weapon_Melee.Impact_Metal"
		or "Weapon_Melee.Impact_Concrete", origin, 70, math.random(95, 105), 0.8)
end

 
 
 

 
 
 
 
local MotorSounds = SERVER and (MRP_OutilMotorSounds or {}) or nil
if SERVER then
	MRP_OutilMotorSounds = MotorSounds
	hook.Add("Think", "MRP.Outil.MotorSounds", function()
		for wep in pairs(MotorSounds) do
			if not IsValid(wep) then
				MotorSounds[wep] = nil
			else
				local m, owner = wep.Motor, wep:GetOwner()
				local held = IsValid(owner) and owner:GetActiveWeapon() == wep
				local want = held and (wep:GetSawing() and m.saw or wep:GetMotorOn() and m.idle) or nil
				if want ~= wep.mrpLoop then
					if wep.mrpLoop then wep:StopSound(wep.mrpLoop) end
					if want then wep:EmitSound(want) end
					wep.mrpLoop = want
				end
				if not want then MotorSounds[wep] = nil end
			end
		end
	end)
end

function SWEP:Fuel()
	local owner = self:GetOwner()
	return self:Clip1() + (IsValid(owner) and owner:GetAmmoCount(self.Primary.Ammo) or 0)
end

function SWEP:MotorThink(owner, now)
	local m = self.Motor

	 
	if SERVER and self:Clip1() <= 0 then
		local reserve = owner:GetAmmoCount(self.Primary.Ammo)
		if reserve > 0 then
			local take = math.min(reserve, self.Primary.ClipSize)
			self:SetClip1(take)
			owner:RemoveAmmo(take, self.Primary.Ammo)
		end
	end

	local want = owner:KeyDown(IN_ATTACK) and self:Clip1() > 0

	if want and not self:GetSawing() then
		self:SetSawing(true)
		self:SetMotorOn(true)
		self:SetHoldType(self.MotorHoldType)
		self:SetIdleAt(now + self:PlaySeq("Idle_To_Attack", 1.6))
	elseif not want and self:GetSawing() then
		self:SetSawing(false)
		self:SetHoldType(self.HoldType)
		self:SetMotorUntil(now + m.keep)
		self:SetIdleAt(now + self:PlaySeq("Attack_To_Idle", 1.6))
	end

	 
	if self:GetMotorOn() and not self:GetSawing() and (now >= self:GetMotorUntil() or self:Clip1() <= 0) then
		self:SetMotorOn(false)
		self:SetIdleAt(now + self:PlaySeq("TurnOff", 1.5))
	end

	if SERVER then MotorSounds[self] = true end

	if SERVER and self:GetMotorOn() then
		self.mrpDrain = (self.mrpDrain or 0) + (self:GetSawing() and m.drain or m.idleDrain) * FrameTime()
		if self.mrpDrain >= 1 then
			local n = math.floor(self.mrpDrain)
			self.mrpDrain = self.mrpDrain - n
			self:SetClip1(math.max(0, self:Clip1() - n))
		end
	end
end

 
 
 

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local now = CurTime()

	if self.Motor then self:MotorThink(owner, now) end

	local chopAt = self:GetChopAt()
	if chopAt > 0 and now >= chopAt then
		self:SetChopAt(0)
		self:PlaySeq("Attack_Charge_End", self.Heavy and self.Heavy.endRate or 1)
		if SERVER then self:EmitSound(self.SwingSound, 70, math.random(85, 95)) end
	end

	local hitAt = self:GetHitAt()
	if hitAt > 0 and now >= hitAt then
		self:SetHitAt(0)
		local heavy = self:GetHeavyHit()
		owner:ViewPunch(Angle(heavy and 3 or 1.5, math.Rand(-0.6, 0.6), 0))
		if SERVER then self:Strike(heavy) end
	end

	local idleAt = self:GetIdleAt()
	if idleAt > 0 and now >= idleAt and self:GetChopAt() == 0 and self:GetHitAt() == 0 then
		local t = self:PlaySeq(self:IdleSeq(), 1)
		 
		self:SetIdleAt(self:GetSawing() and now + math.max(t, 0.2) or 0)
	end
end

 
 
 
 
 
 
 
 
 

SWEP.HintPrimary = nil
SWEP.HintSecondary = nil

if CLIENT then
	local function capital(s)
		local b = string.byte(s, 1)
		if b and b >= 97 and b <= 122 then return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2) end
		return s
	end

	 
	local function phrase(s)
		s = string.Trim(s)
		s = string.match(s, "^(.-)%s*%(") or s
		s = string.match(s, "^(.-)%s*,") or s
		return s ~= "" and capital(s) or nil
	end

	local function parseInstructions(text)
		if not isstring(text) or text == "" then return nil end

		local prim, sec

		for sentence in string.gmatch(text, "[^%.]+") do
			sentence = string.Trim(sentence)

			local right = string.match(sentence, "^Clic droit%s*:%s*(.+)$")
			local held = string.match(sentence, "^Clic gauche tenu%s*:%s*(.+)$") or string.match(sentence, "^Clic tenu%s*:%s*(.+)$")
			local left = string.match(sentence, "^Clic gauche%s*:%s*(.+)$") or string.match(sentence, "^Clic%s*:%s*(.+)$")

			if right and not sec then
				sec = phrase(right)
			elseif held and not prim then
				local p = phrase(held)
				prim = p and ("Tenir : " .. string.lower(string.sub(p, 1, 1)) .. string.sub(p, 2)) or nil
			elseif left and not prim then
				prim = phrase(left)
			end
		end

		return prim, sec
	end

	local cache = {}

	function SWEP:MRPHints()
		local cls = self:GetClass()
		local c = cache[cls]
		if c then return c end

		local p, s = parseInstructions(self.Instructions)
		 
		if self.Motor then p = nil end

		local prim = self.HintPrimary or p or (self.Motor and "Tenir pour scier" or "Frapper")
		local sec = self.HintSecondary or s or (self.Heavy and "Coup appuyé" or nil)

		c = { { bind = "+attack", text = prim } }
		if sec and sec ~= "" then c[2] = { bind = "+attack2", text = sec } end

		cache[cls] = c
		return c
	end
end

weapons.Register(SWEP, "mrp_outil_base")

