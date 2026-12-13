-- oink.industries
-- lua source: addons/mrp_pets/lua/entities/mrp_pet.lua
AddCSLuaFile()
















ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Animal"
ENT.Spawnable = false
 
 
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = false

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "From")
	self:NetworkVar("Vector", 1, "To")
	self:NetworkVar("Float", 0, "T0")
	self:NetworkVar("Float", 1, "T1")
	self:NetworkVar("Float", 2, "YawFrom")
	self:NetworkVar("Float", 3, "YawTo")
	self:NetworkVar("String", 0, "Mode")
	self:NetworkVar("String", 1, "PetName")
	self:NetworkVar("String", 2, "Species")
end

local function C() return MRP_Pets and MRP_Pets.Config end

 
function ENT:Def()
	local cfg = C()
	return cfg and cfg.Of(self:GetSpecies())
end

 
function ENT:TimelineAt(t)
	local t0, t1 = self:GetT0(), self:GetT1()
	local cfg = C()
	local turn = cfg and cfg.TurnTime or 0.25
	local yaw = Lerp(math.Clamp((t - t0) / turn, 0, 1),
		self:GetYawFrom(), self:GetYawFrom() + math.AngleDifference(self:GetYawTo(), self:GetYawFrom()))
	if self:GetMode() ~= "walk" or t1 <= t0 then return self:GetTo(), yaw end
	return LerpVector(math.Clamp((t - t0) / (t1 - t0), 0, 1), self:GetFrom(), self:GetTo()), yaw
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(self:Def().model)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:DrawShadow(false)
	end

	 
	function ENT:Think()
		self:SetPos(self:TimelineAt(CurTime()))
		self:NextThink(CurTime() + 0.1)
		return true
	end
	return
end

 
 
local seqCache = {}

local function seqOf(ent, name)
	local model = ent:GetModel() or ""
	local byModel = seqCache[model]
	if not byModel then byModel = {} seqCache[model] = byModel end
	local id = byModel[name]
	if not id then
		id = ent:LookupSequence(name)
		byModel[name] = id
	end
	return id
end

local function loop(ent, name, elapsed, rate)
	local id = seqOf(ent, name)
	local dur = math.max(ent:SequenceDuration(id), 0.05)
	return id, (elapsed * (rate or 1) / dur) % 1
end

local function once(ent, name, f)
	return seqOf(ent, name), math.Clamp(f, 0, 0.999)
end

 
local frames = {}

frames.cat = function(ent, def, mode, elapsed, remaining)
	local S, T = def.seq, def.seqTime

	if mode == "walk" then return loop(ent, S.walk, elapsed, def.walkRate) end
	if mode == "eat" then return loop(ent, S.eat, elapsed) end

	if mode == "sit" or mode == "lay" then
		if elapsed < T.standtosit then return once(ent, S.standtosit, elapsed / T.standtosit) end
		if remaining < T.sittostand then return once(ent, S.sittostand, 1 - remaining / T.sittostand) end
		if mode == "sit" then return loop(ent, S.sitting, elapsed) end
		local inT, outT = T.standtosit + T.sittolay, T.sittostand + T.laytosit
		if elapsed < inT then return once(ent, S.sittolay, (elapsed - T.standtosit) / T.sittolay) end
		if remaining < outT then return once(ent, S.laytosit, 1 - (remaining - T.sittostand) / T.laytosit) end
		return loop(ent, S.laying, elapsed)
	end

	if mode == "pet" then
		if elapsed < T.hindlegs then return once(ent, S.hindlegs, elapsed / T.hindlegs) end
		if elapsed < T.hindlegs + T.hindlegsdown then return once(ent, S.hindlegsdown, (elapsed - T.hindlegs) / T.hindlegsdown) end
		return loop(ent, S.sitting, elapsed)
	end

	 
	local variant = S.idle[(math.floor(ent:GetT0()) % #S.idle) + 1]
	return loop(ent, variant, elapsed)
end

 
 
frames.dog = function(ent, def, mode, elapsed, remaining)
	local S, T = def.seq, def.seqTime

	if mode == "walk" then return loop(ent, S.walk, elapsed, def.walkRate) end

	if mode == "eat" then
		 
		return seqOf(ent, S.eat), S.eatAt + math.sin(elapsed * 3) * 0.02
	end

	if mode == "sit" or mode == "lay" then
		local id = seqOf(ent, S.sit)
		if elapsed < T.sitDown then return id, Lerp(elapsed / T.sitDown, S.sitDown[1], S.sitDown[2]) end
		if remaining < T.sitUp then return id, Lerp(1 - remaining / T.sitUp, S.sitUp[1], math.min(S.sitUp[2], 0.999)) end
		return id, S.sitHold
	end

	if mode == "pet" then return loop(ent, S.pet, elapsed) end

	local variant = S.idle[(math.floor(ent:GetT0()) % #S.idle) + 1]
	 
	local id = seqOf(ent, variant)
	if elapsed > ent:SequenceDuration(id) and variant == "idle_scratch" then return loop(ent, S.idle[1], elapsed) end
	return loop(ent, variant, elapsed)
end

local function frame(ent, def, mode, elapsed, remaining)
	return (frames[ent:GetSpecies()] or frames.cat)(ent, def, mode, elapsed, remaining)
end

local heart = Material("sprites/jeezy/hearts")
local sleep = Material("sprites/jeezy/sleep")

 
 
function ENT:FireAnimationEvent() return true end

function ENT:Draw(flags)
	local def = self:Def()
	if not def then return end
	local now = CurTime()
	local pos, yaw = self:TimelineAt(now)
	local mode = self:GetMode()

	local id, cycle = frame(self, def, mode, now - self:GetT0(), self:GetT1() - now)
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(Angle(0, yaw + def.modelYaw, 0))
	if self:GetSequence() ~= id then self:SetSequence(id) end
	self:SetCycle(cycle)
	self:InvalidateBoneCache()
	self:SetupBones()
	self:DrawModel(flags)

	 
	local bone = def.headBone and self:LookupBone(def.headBone)
	local m = bone and self:GetBoneMatrix(bone)
	self.HeadPos = m and m:GetTranslation() or pos + Vector(0, 0, def.head * (def.scale or 1))
	self.HeadAt = now
end

function ENT:DrawTranslucent()
	local def = self:Def()
	local head = self.HeadPos
	if not def or not head or CurTime() - (self.HeadAt or 0) > 0.2 then return end
	local now = CurTime()
	local mode = self:GetMode()

	 
	 
	 
	if mode == "pet" then
		local bob = math.sin(now * 4) * 1.5
		render.SetMaterial(heart)
		render.DrawSprite(head + Vector(0, 0, 11 + bob), 8, 8, color_white)
	elseif mode == "lay" and def.canLay and now - self:GetT0() > 6 and self:GetT1() - now > 2 then
		local bob = (now % 2) * 3
		render.SetMaterial(sleep)
		render.DrawSprite(head + Vector(0, 0, 10 + bob), 7, 7, color_white)
	end
end

function ENT:Think()
	 
	local pos = self:TimelineAt(CurTime())
	self:SetRenderBoundsWS(pos - Vector(48, 48, 4), pos + Vector(48, 48, 56))
end

