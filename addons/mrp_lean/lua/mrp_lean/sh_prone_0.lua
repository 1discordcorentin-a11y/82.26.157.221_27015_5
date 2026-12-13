-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/sh_prone.lua






































MRP_Prone = MRP_Prone or {}
MRP_Prone.Config = MRP_Prone.Config or {}

local P = MRP_Prone
local C = P.Config

 
 
 

 
C.HullHeight = 24

 
C.ViewHeight = 20






C.In = IN_BULLRUSH

 
C.MoveSpeed = 15

 
C.SeqDown = "pronedown_stand"
C.SeqUp   = "proneup_stand"

 
C.Idle = {
	ar2 = "prone_ar2", camera = "prone_camera", crossbow = "prone_crossbow",
	duel = "prone_crossbow", fist = "prone_knife", grenade = "prone_grenade",
	knife = "prone_knife", magic = "prone_knife", melee = "prone_melee",
	melee2 = "prone_melee2", normal = "prone_passive", passive = "prone_passive",
	pistol = "prone_pistol", physgun = "prone_physgun", revolver = "prone_revolver",
	rpg = "prone_rpg", shotgun = "prone_shotgun", slam = "prone_slam",
	smg = "prone_smg1",
}

C.Moving = {
	ar2 = "prone_walktwohand", camera = "prone_walkonehand", crossbow = "prone_walkcrossbow",
	duel = "prone_walkcrossbow", fist = "prone_walkpassive", grenade = "prone_walkonehand",
	knife = "prone_walkpassive", magic = "prone_walkpassive", melee = "prone_walkonehand",
	melee2 = "prone_walkonehand", normal = "prone_walkpassive", passive = "prone_walkpassive",
	pistol = "prone_walkonehand", physgun = "prone_walkphysgun", revolver = "prone_walkonehand",
	rpg = "prone_walkrpg", shotgun = "prone_walktwohand", slam = "prone_walkonehand",
	smg = "prone_walktwohand",
}

 
P.NOT, P.DOWN, P.PRONE, P.UP = 0, 1, 2, 3

local NOT, DOWN, PRONE, UP = P.NOT, P.DOWN, P.PRONE, P.UP

local NW_AT, NW_VIEW = "mrp_prone.at", "mrp_prone.view"

 
local DEFAULT_VIEW = Vector(64, 28, 64)

 
 
 












P.Caps = {}

local caps = P.Caps

local function capsOf(ply)
	local mdl = ply:GetModel() or ""
	local c = caps[mdl]

	if c and (c.ok or c.untilTime > RealTime()) then return c end

	local down, up = ply:LookupSequence(C.SeqDown), ply:LookupSequence(C.SeqUp)
	local idle = ply:LookupSequence(C.Idle.normal)

	c = { ok = down >= 0 and up >= 0 and idle >= 0, down = down, up = up, seq = {} }

	if c.ok then
		c.downDur = math.max(ply:SequenceDuration(down), 0.1)
		c.upDur = math.max(ply:SequenceDuration(up), 0.1)
	else
		c.downDur, c.upDur, c.untilTime = 1, 1, RealTime() + 5
	end

	caps[mdl] = c

	return c
end

 
function P.ModelCan(ply)
	return capsOf(ply).ok
end

 
local function seqOf(ply, c, name)
	local id = c.seq[name]

	if id == nil then
		id = ply:LookupSequence(name)
		c.seq[name] = id
	end

	return id
end

 
 
 

 
 
 
 
 
 
function P.State(ply, t)
	local at = ply:GetNW2Int(NW_AT, 0)
	if at == 0 then return NOT, 1 end

	local c = capsOf(ply)
	local el = (t or CurTime()) - math.abs(at) * engine.TickInterval()

	if at > 0 then
		if el < 0 then return NOT, 1 end
		if el < c.downDur then return DOWN, el / c.downDur end

		return PRONE, 1
	end

	if el < 0 then return PRONE, 1 end
	if el < c.upDur then return UP, el / c.upDur end

	 
	return NOT, 1
end

 
function P.IsProne(ply)
	if ply:GetNW2Int(NW_AT, 0) == 0 then return false end

	return P.State(ply, CurTime()) ~= NOT
end






PRONE_GETTINGDOWN, PRONE_INPRONE, PRONE_GETTINGUP, PRONE_NOTINPRONE = 0, 1, 2, 3

local LEGACY = { [NOT] = 3, [DOWN] = 0, [PRONE] = 1, [UP] = 2 }
local PLAYER = FindMetaTable("Player")

function PLAYER:IsProne() return P.IsProne(self) end
function PLAYER:GetProneAnimationState() return LEGACY[P.State(self, CurTime())] end

 
 
 

 
local function inEmote(ply)
	local E = MRP_Emotes
	if not E then return false end

	local t = SERVER and E.Active or E.Playing

	return t ~= nil and t[ply] ~= nil
end

 
 
 
 
function P.StillAllowed(ply)
	if not P.Enabled() then return false end
	if not ply:Alive() or ply:InVehicle() then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK then return false end
	if ply:WaterLevel() > 1 then return false end
	if inEmote(ply) then return false end

	return capsOf(ply).ok
end

 
 
 
 
 
 
 
function P.CanEnter(ply)
	if not P.StillAllowed(ply) then return false end
	if not ply:OnGround() then return false end

	if hook.Run("MRP_Prone.CanEnter", ply) == false then return false end
	if hook.Run("prone.CanEnter", ply) == false then return false end

	return true
end

 
function P.CanExit(ply)
	if hook.Run("MRP_Prone.CanExit", ply) == false then return false end
	if hook.Run("prone.CanExit", ply) == false then return false end

	return true
end

 
 
 






local function applyHull(ply)
	local mins, maxs = ply:GetHull()

	 
	 
	 
	local height = C.HullHeight / ply:GetModelScale()

	if ply.mrpProneHull and math.abs(maxs.z - height) < 0.01 then return end

	if not ply.mrpProneHull then
		local dmins, dmaxs = ply:GetHullDuck()

		ply.mrpProneHull = { mins, maxs, dmins, dmaxs }
	end

	local low = Vector(maxs.x, maxs.y, height)

	 
	ply:SetHull(mins, low)
	ply:SetHullDuck(mins, low)
end

local function restoreHull(ply)
	local h = ply.mrpProneHull
	if not h then return end

	ply.mrpProneHull = nil

	ply:SetHull(h[1], h[2])
	ply:SetHullDuck(h[3], h[4])
end

 
local function savedView(ply)
	local v = ply:GetNW2Vector(NW_VIEW, DEFAULT_VIEW)

	 
	if v.x <= C.ViewHeight then return DEFAULT_VIEW end

	return v
end

 
 
 
 
local function setViewZ(ply, z)
	local vo, vd, cur = ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetCurrentViewOffset()

	if vo.z ~= z then ply:SetViewOffset(Vector(vo.x, vo.y, z)) end
	if vd.z ~= z then ply:SetViewOffsetDucked(Vector(vd.x, vd.y, z)) end
	if cur.z ~= z then ply:SetCurrentViewOffset(Vector(cur.x, cur.y, z)) end
end

local function restoreView(ply)
	local v = savedView(ply)
	local vo, vd, cur = ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetCurrentViewOffset()

	ply:SetViewOffset(Vector(vo.x, vo.y, v.x))
	ply:SetViewOffsetDucked(Vector(vd.x, vd.y, v.y))
	ply:SetCurrentViewOffset(Vector(cur.x, cur.y, v.x))
end

local traceOut = {}
local trace = { mask = MASK_PLAYERSOLID, collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT, output = traceOut }

 
 
 
 
function P.HasRoom(ply, pos)
	local h = ply.mrpProneHull
	if not h then return true end

	pos = pos or ply:GetPos()

	 
	local sc = ply:GetModelScale()

	trace.start, trace.endpos = pos, pos
	trace.mins, trace.maxs = h[1] * sc, h[2] * sc
	trace.filter = ply

	util.TraceHull(trace)

	return not traceOut.Hit
end

 
 
 

local function tickOf(now)
	return math.max(math.floor(now / engine.TickInterval() + 0.5), 2)
end

 
local function holdFire(ply, untilTime)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	wep:SetNextPrimaryFire(math.max(wep:GetNextPrimaryFire(), untilTime))
	wep:SetNextSecondaryFire(math.max(wep:GetNextSecondaryFire(), untilTime))
end

 
 
 
function P.Enter(ply, now, instant)
	now = now or CurTime()

	 
	 
	if ply:GetNW2Int(NW_AT, 0) == 0 then
		ply:SetNW2Vector(NW_VIEW, Vector(
			ply:GetViewOffset().z, ply:GetViewOffsetDucked().z, ply:GetCurrentViewOffset().z))
	end

	ply:SetNW2Int(NW_AT, instant and 1 or tickOf(now))

	local dur = instant and 0 or capsOf(ply).downDur

	ply.mrpProneNext = now + dur + P.Cooldown()
	holdFire(ply, now + dur)

	hook.Run("MRP_Prone.Entered", ply, dur)
end

 
function P.Leave(ply, now)
	now = now or CurTime()

	local dur = capsOf(ply).upDur

	ply:SetNW2Int(NW_AT, -tickOf(now))

	ply.mrpProneNext = now + dur + P.Cooldown()
	holdFire(ply, now + dur)
end

 
function P.Reset(ply)
	local was = ply:GetNW2Int(NW_AT, 0) ~= 0 or ply.mrpProneHull ~= nil

	restoreHull(ply)

	if was then restoreView(ply) end

	ply:SetNW2Int(NW_AT, 0)

	if was then hook.Run("MRP_Prone.Exited", ply) end
end

 
 
 
function P.Request(ply, now, pos)
	now = now or CurTime()

	local state = P.State(ply, now)

	if state == DOWN or state == UP then return false, "busy" end
	if (ply.mrpProneNext or 0) > now then return false, "busy" end

	if state == NOT then
		if not capsOf(ply).ok then return false, "model" end
		if not P.CanEnter(ply) then return false, "rule" end

		P.Enter(ply, now)

		return true
	end

	if not P.CanExit(ply) then return false, "rule" end
	if not P.HasRoom(ply, pos) then return false, "room" end

	P.Leave(ply, now)

	return true
end

 
 
 

local STRIP = bit.bnot(bit.bor(IN_JUMP, IN_DUCK))

 
 
local function limitSpeed(ply, mv, state)
	if state ~= PRONE then
		 
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)

		return
	end

	





	local speed = P.Speed()
	local client, max = mv:GetMaxClientSpeed(), mv:GetMaxSpeed()

	if client <= 0 or client > speed then mv:SetMaxClientSpeed(speed) end
	if max <= 0 or max > speed then mv:SetMaxSpeed(speed) end

	




	if P.FireStops() and mv:KeyDown(IN_ATTACK) and ply:OnGround() then
		local wep = ply:GetActiveWeapon()

		if IsValid(wep) and wep:Clip1() > 0 then
			mv:SetForwardSpeed(0)
			mv:SetSideSpeed(0)
		end
	end
end

hook.Add("SetupMove", "MRP_Prone.Move", function(ply, mv)
	local pressed = mv:KeyPressed(C.In)

	 
	 
	if not pressed and not ply.mrpProneHull and ply:GetNW2Int(NW_AT, 0) == 0 then return end

	local now = CurTime()

	



	local first = SERVER or IsFirstTimePredicted()

	if pressed and first then
		local ok, why = P.Request(ply, now, mv:GetOrigin())

		if not ok then P.Refused(ply, why) end
	end

	local state, k = P.State(ply, now)

	if state == NOT then
		if not first then return end

		




		if ply:GetNW2Int(NW_AT, 0) < 0 and P.StillAllowed(ply) and not P.HasRoom(ply, mv:GetOrigin()) then
			P.Enter(ply, now, true)
			P.Refused(ply, "room")
		else
			P.Reset(ply)
		end

		return
	end

	if not P.StillAllowed(ply) then
		if first then P.Reset(ply) end

		return
	end

	applyHull(ply)

	 
	local v = savedView(ply)

	if state == PRONE then
		setViewZ(ply, C.ViewHeight)
	else
		local s = k * k * (3 - 2 * k)

		if state == DOWN then
			setViewZ(ply, Lerp(s, v.z, C.ViewHeight))
		else
			setViewZ(ply, Lerp(s, C.ViewHeight, v.x))
		end
	end

	 
	mv:SetButtons(bit.band(mv:GetButtons(), STRIP))

	limitSpeed(ply, mv, state)
end)







hook.Add("Move", "MRP_Prone.Move", function(ply, mv)
	if ply:GetNW2Int(NW_AT, 0) == 0 then return end

	local state = P.State(ply, CurTime())

	if state ~= NOT then limitSpeed(ply, mv, state) end
end)

 
 
 

local moveSqr = C.MoveSpeed * C.MoveSpeed

local function holdSequence(ply, c, moving)
	local wep = ply:GetActiveWeapon()
	local hold = "normal"

	if IsValid(wep) then
		hold = wep:GetHoldType()

		if not hold or hold == "" then hold = wep.HoldType or "normal" end
	end

	local set = moving and C.Moving or C.Idle
	local id = seqOf(ply, c, set[hold] or set.normal)

	 
	if id < 0 then id = seqOf(ply, c, set.normal) end

	return id
end






hook.Add("CalcMainActivity", "MRP_Prone.Anim", function(ply, velocity)
	if ply:GetNW2Int(NW_AT, 0) == 0 then return end

	local state = P.State(ply, CurTime())
	if state == NOT then return end

	local c = capsOf(ply)
	if not c.ok then return end

	local seq

	if state == DOWN then
		seq = c.down
	elseif state == UP then
		seq = c.up
	else
		seq = holdSequence(ply, c, velocity:Length2DSqr() >= moveSqr)
	end

	 
	if not seq or seq < 0 then return end

	return ACT_INVALID, seq
end)

hook.Add("UpdateAnimation", "MRP_Prone.Anim", function(ply, velocity, maxSeqGroundSpeed)
	if ply:GetNW2Int(NW_AT, 0) == 0 then return end

	local state, k = P.State(ply, CurTime())
	if state == NOT then return end

	if state == PRONE then
		local len = velocity:Length2D()

		ply:SetPlaybackRate(len > 0.2 and math.min(len / math.max(maxSeqGroundSpeed, 1), 2) or 1)
	else
		





		ply:SetCycle(k)
		ply:SetPlaybackRate(1)
	end

	if CLIENT and (ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer()) then
		local pitch = ply:EyeAngles().p

		if pitch < 89 then
			ply:SetPoseParameter("body_pitch", math.Clamp(-pitch, -10, 50))
			ply:SetPoseParameter("body_yaw", 0)
			ply:InvalidateBoneCache()
		end
	end
end)

