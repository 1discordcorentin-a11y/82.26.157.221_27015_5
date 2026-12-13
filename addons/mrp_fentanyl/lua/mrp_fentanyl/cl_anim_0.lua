-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_anim.lua



































local F = MRP_Fentanyl

 
F.AnimRes = F.AnimRes or {}

 
 
 

 
local POSE_RANGE  = 1500    
local PROXY_RANGE = 2500    
local TRAY_RANGE  = 1200    
local FX_RANGE    = 1100    
local FX_FADE     = 500     
local CUE_RANGE   = 2500    
local DUST_RANGE  = 600     
local FAR_POSE    = 0.5     
local SETTLE      = 4       

 
local HOOD_UP, HOOD_DOWN, HOOD_SPEED = 1.6, 2.8, 900

 
local STIR_SPEED = 300      
local STIR_UP    = 1        
local STIR_LOCK  = 4        
local SIMMER     = 0.012    
local RUINED_LVL = 0.7      
local NEEDLE_RUN = 0.75     
local NEEDLE_JIT = 0.012    

 
local PRESS_RATE, PRESS_UP, PRESS_DOWN = 1.4, 0.8, 0.8
 
 
local PUNCH_FROM, PUNCH_TO, PUNCH_HIT = 0.22, 0.78, 0.5
local SHOE_FROM, SHOE_TO, SHOE_HIT = 0.74, 0.98, 0.86
 
local PILL_RING = { [0] = true, [3] = true }

 
local LID_DELAY, LID_TIME = 0.15, 0.45    
local LID_GONE = 0.7                      
 
 
 
local LIFT_OFF = { jar = true, powder = true, solvent = true }

 
local FLUX = {
	grain  = { rate = 90,  size = 0.42, spread = 0.5,  jitter = 2.2, alpha = 240 },
	powder = { rate = 110, size = 0.34, spread = 0.45, jitter = 1.6, alpha = 225 },
	liquid = { rate = 150, size = 0.5,  spread = 0.16, jitter = 0.7, alpha = 215 },
	paste  = { rate = 130, size = 0.7,  spread = 0.2,  jitter = 0.5, alpha = 235 },
}
local FLUX_MAX   = 14       
local FLUX_G     = 220      
local FALL_BASE, FALL_SPEED = 0.16, 60    
local DUSTY = { powder = true, drytray = true, binder = true }    

 
local BAG_ROLL    = 35      
local BAG_SMALL   = 0.3     
local BAG_GROWN   = 0.5     
local PILL_FLIGHT = 0.34    
local PILL_G      = 160     
local PILL_SIZE   = 0.62
local PILL_BURST  = 8       
local PILE_HALF   = { 1.2, 3 }    
 
 
 
local BAG_MOUTH = { 0, 0.72, 0.5 }

 
local LOOP_FADE   = 0.3
local CUE_CATCH   = 0.3     
local THINK_STALE = 0.6     

 
 
 
 
local BOUNDS_FRONT, BOUNDS_SIDE, BOUNDS_TOP, BOUNDS_BACK = 34, 22, 36, 6
local BOUNDS_ITEM_MIN, BOUNDS_ITEM_MAX = Vector(2, 2, 1), Vector(2, 2, 4)

local GRAIN = "particle/particle_smokegrenade"
local DUST = "particle/smokesprites_0001"

local EMPTY = Vector(0.001, 0.001, 0.001)
local ONE = Vector(1, 1, 1)

 
 
 

local function res(e)
	local R = F.AnimRes[e]
	if not R then
		R = { dying = {} }
		F.AnimRes[e] = R
	end
	return R
end

 
local function framed(e)
	if F.ManualMine and F.ManualMine(e) then return true end
	if not F.FocusActive or not F.FocusActive() then return false end
	local me = LocalPlayer()
	return IsValid(me) and me:GetNW2Entity(F.NW_FOCUS) == e
end

local function within(e, range)
	return EyePos():DistToSqr(e:GetPos()) <= range * range or framed(e)
end

 
 
F.AnimModels = F.AnimModels or {}

local function usable(model, kind)
	local c = F.AnimModels[model]
	local now = CurTime()
	if not c or c.t < now then
		c = { ok = util.IsValidModel(model), t = now + 5 }
		F.AnimModels[model] = c
	end
	if c.ok then return model end
	return F.FallbackModels[kind] or model
end

local function clientModel(model)
	local m = ClientsideModel(model, RENDERGROUP_BOTH)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	return m
end

local function emitter(R, pos, now)
	if not IsValid(R.emitter) then R.emitter = ParticleEmitter(pos) end
	 
	R.emitter:SetPos(pos)
	R.emitT = now
	return R.emitter
end

local function dropEmitter(R)
	if IsValid(R.emitter) then R.emitter:Finish() end
	R.emitter, R.emitT = nil, nil
end

local function fadeLoop(R, now)
	local cur = R.loop
	if not cur then return end
	cur.snd:FadeOut(LOOP_FADE)
	 
	R.dying[#R.dying + 1] = { snd = cur.snd, file = cur.file, t = now + LOOP_FADE + 0.05 }
	R.loop = nil
end

local function reap(R, now, all)
	local d = R.dying
	for i = #d, 1, -1 do
		if all or now >= d[i].t then
			d[i].snd:Stop()
			table.remove(d, i)
		end
	end
end

local function dropProxies(R)
	if IsValid(R.proxy) then R.proxy:Remove() end
	if IsValid(R.bag) then R.bag:Remove() end
	R.proxy, R.proxyModel, R.proxyFail = nil, nil, nil
	R.bag, R.bagModel, R.bagKey, R.bagSent = nil, nil, nil, nil
end

local function dropTray(R)
	if IsValid(R.tray) then R.tray:Remove() end
	R.tray, R.trayModel = nil, nil
end

 
local function free(R)
	if R.loop then
		R.loop.snd:Stop()
		R.loop = nil
	end
	reap(R, 0, true)
	dropProxies(R)
	dropTray(R)
	dropEmitter(R)
end

 
function F.StopAnim(e)
	local R = F.AnimRes[e]
	if not R then return end
	free(R)
	F.AnimRes[e] = nil
end

 
 
 

local function boneId(ent, key)
	local map = F.Bones[ent.Kind or ""]
	local name = map and map[key]
	if not name then return nil end

	local model = ent:GetModel()
	local c = ent.mrpBoneC
	if not c or c.model ~= model then
		c = { model = model, id = {}, miss = {} }
		ent.mrpBoneC = c
	end

	local id = c.id[name]
	if id then return id end

	local now = CurTime()
	if (c.miss[name] or 0) > now then return nil end

	id = ent:LookupBone(name)
	if not id or id < 0 then
		 
		c.miss[name] = now + 5
		return nil
	end

	c.id[name] = id
	return id
end







local function course(ent, key)
	local m = F.Motion(ent, key)
	if not m then return nil end

	local want = F.Courses[F.ModelKey[ent.Kind or ""] or ""]
	want = want and want[key]
	if istable(want) then
		for _, name in ipairs(want) do
			if istable(m[name]) then return m[name] end
		end
	end

	local only
	for name, st in pairs(m) do
		if istable(st) and name ~= "empty" then
			if only then return nil end
			only = st
		end
	end
	return only
end

 
local function pose(ent, key, st, f)
	if not st then return end
	local id = boneId(ent, key)
	if not id then return end

	local a, v = st.ang, st.pos
	if a then ent:ManipulateBoneAngles(id, Angle(a.p * f, a.y * f, a.r * f)) end
	if v then ent:ManipulateBonePosition(id, Vector(v.x * f, v.y * f, v.z * f)) end
end







local function poseBetween(ent, key, from, to, f)
	if not to then return end
	local id = boneId(ent, key)
	if not id then return end

	local a0, a1 = from and from.ang, to.ang
	if a0 or a1 then
		a0, a1 = a0 or angle_zero, a1 or angle_zero
		ent:ManipulateBoneAngles(id, Angle(a0.p + (a1.p - a0.p) * f, a0.y + (a1.y - a0.y) * f, a0.r + (a1.r - a0.r) * f))
	end

	local v0, v1 = from and from.pos, to.pos
	if v0 or v1 then
		v0, v1 = v0 or vector_origin, v1 or vector_origin
		ent:ManipulateBonePosition(id, Vector(v0.x + (v1.x - v0.x) * f, v0.y + (v1.y - v0.y) * f, v0.z + (v1.z - v0.z) * f))
	end
end






local function poseLid(ent, key, st, f, leave)
	if not st then return end
	local id = boneId(ent, key)
	if not id then return end

	local g = leave and math.min(1, f / LID_GONE) or f
	local a, v = st.ang, st.pos
	local fa, fv = g, g
	if a and v then fa, fv = F.Ease(g / 0.6), F.Ease((g - 0.4) / 0.6) end

	if a then ent:ManipulateBoneAngles(id, Angle(a.p * fa, a.y * fa, a.r * fa)) end
	if v then ent:ManipulateBonePosition(id, Vector(v.x * fv, v.y * fv, v.z * fv)) end

	if leave then
		local s = 1 - F.Ease((f - LID_GONE) / (1 - LID_GONE))
		ent:ManipulateBoneScale(id, s >= 0.999 and ONE or Vector(math.max(s, EMPTY.x), math.max(s, EMPTY.y), math.max(s, EMPTY.z)))
	end
end

 
local function spin(ent, key, deg)
	local m = F.Motion(ent, key)
	local axis = m and m.spin
	if not axis then return end
	local id = boneId(ent, key)
	if not id then return end

	local a = deg % 360
	ent:ManipulateBoneAngles(id, axis == "p" and Angle(a, 0, 0) or axis == "y" and Angle(0, a, 0) or Angle(0, 0, a))
end







local function setLevel(ent, key, v)
	local id = boneId(ent, key)
	if not id then return end

	if v < 0.02 then
		local m = F.Motion(ent, key)
		local s = m and m.empty and m.empty.scale
		if s then
			ent:ManipulateBoneScale(id, Vector(math.max(s.x, EMPTY.x), math.max(s.y, EMPTY.y), math.max(s.z, EMPTY.z)))
		else
			ent:ManipulateBoneScale(id, EMPTY)
		end
	elseif v >= 0.999 then
		ent:ManipulateBoneScale(id, ONE)
	else
		ent:ManipulateBoneScale(id, Vector(1, 1, v))
	end
end

 
 
local function since(now, t0, time)
	if t0 <= 0 then return 1 end
	return F.Ease((now - t0) / time)
end

local function pulse(phase, from, to)
	if phase <= from or phase >= to then return 0 end
	local s = math.sin(math.pi * (phase - from) / (to - from))
	return s * s
end

local function wrap180(deg)
	return (deg + 180) % 360 - 180
end






local SETTLE_SPEED = 5    

local function settle(e, key, want)
	local R = res(e)
	local S = R.settle
	if not S then
		S = { at = {}, t = {} }
		R.settle = S
	end

	local now = RealTime()
	local cur, last = S.at[key], S.t[key]
	 
	if not cur or now - last > 0.6 then cur, last = want, now end

	local step = SETTLE_SPEED * math.min(now - last, 0.1)
	if want > cur then cur = math.min(want, cur + step) else cur = math.max(want, cur - step) end

	S.at[key], S.t[key] = cur, now
	return cur
end

 
 
 

local function hoodRamp(r0, on, dt)
	if on then return math.min(1, r0 + dt / HOOD_UP) end
	return math.max(0, r0 - dt / HOOD_DOWN)
end

 
local function hoodSweep(r0, on, dt)
	local full = on and (1 - r0) * HOOD_UP or r0 * HOOD_DOWN    
	local t = math.min(dt, full)
	local slope = on and 1 / HOOD_UP or -1 / HOOD_DOWN
	local deg = HOOD_SPEED * (r0 * t + slope * t * t / 2)
	if on and dt > full then deg = deg + HOOD_SPEED * (dt - full) end
	return deg
end

 
local function hoodRest(r)
	return HOOD_SPEED * HOOD_DOWN * r * r / 2
end


















function F.HoodRegime(e, now)
	now = now or CurTime()

	local on = e:GetOn()
	local t1, t0 = e:GetStateStart(), e:GetStateEnd()

	 
	if t1 <= 0 then
		if on then return 1, HOOD_SPEED * now end
		return 0, 0
	end

	local known = t0 > 0 and t0 < t1
	 
	local dt = math.max(0, now - t1)

	 
	local r1 = on and 0 or 1
	if known then r1 = hoodRamp(on and 1 or 0, not on, t1 - t0) end

	local r = hoodRamp(r1, on, dt)

	if on then
		 
		return r, hoodSweep(r1, true, dt) - hoodRest(r1)
	end

	 
	local a1 = known and hoodSweep(0, true, t1 - t0) or HOOD_SPEED * t1
	local rest1, rest = hoodRest(r1), hoodRest(r)

	if rest1 >= 360 then
		 
		local w = -rest1 + wrap180(a1 + rest1)
		return r, w * rest / rest1
	end

	return r, a1 + rest1 - rest
end







local function hoodLever(e, now)
	local on = e:GetOn()
	local t1, t0 = e:GetStateStart(), e:GetStateEnd()
	if t1 <= 0 then return on and 1 or 0 end

	local time = MRP.Duration.Fast
	local up, down = MRP.Ease.OutBack, MRP.Ease.OutCubic

	local v1 = on and 0 or 1
	if t0 > 0 and t0 < t1 then
		local u = math.Clamp((t1 - t0) / time, 0, 1)
		v1 = on and (1 - down(u)) or up(u)
	end

	local u = math.Clamp((now - t1) / time, 0, 1)
	if on then return v1 + (1 - v1) * up(u) end
	return v1 * (1 - down(u))
end

 
 
 









function F.PressTurns(e, now)
	if e:GetState() == F.S_EMPTY then return 0, 0 end

	local a, b = e:GetStateStart(), e:GetStateEnd()
	local span = b - a
	if span <= 0 then return 0, 0 end

	local up, down = math.min(PRESS_UP, span / 2), math.min(PRESS_DOWN, span / 2)
	local flat = span - up - down
	local full = flat + (up + down) / 2             
	local total = math.max(1, math.floor(PRESS_RATE * full + 0.5))
	local rate = total / full

	local t = math.Clamp((now or CurTime()) - a, 0, span)

	if t < up then return rate * t * t / (2 * up), t / up end
	if t < up + flat then return rate * (up / 2 + t - up), 1 end

	local s = t - up - flat
	return rate * (up / 2 + flat + s - s * s / (2 * down)), 1 - s / down
end

 
 
local function bagLaunched(e, p)
	local B = F.BagT
	local span = math.max(0.1, e:GetAnimEnd() - e:GetAnimStart())
	return math.Clamp((p + PILL_FLIGHT / span - B.bagOut) / (B.fill - B.bagOut), 0, 1)
end

 
 
 

local SLOT_START, SLOT_END = {}, {}
for i = 1, 8 do
	SLOT_START[i], SLOT_END[i] = "GetSlotStart" .. i, "GetSlotEnd" .. i
end







local function stirAngle(e, s, now)
	if s == F.R_HEATING then
		local t0 = e:GetStateStart()
		if t0 <= 0 then return STIR_SPEED * now end
		local dt = math.max(0, now - t0)

		local deg = dt < STIR_UP and STIR_SPEED * dt * dt / (2 * STIR_UP) or STIR_SPEED * (dt - STIR_UP / 2)
		return deg + wrap180(STIR_SPEED * (t0 + STIR_UP / 2)) * F.Ease(dt / STIR_LOCK)
	end

	if s == F.R_REACTING or s == F.R_READY or s == F.R_OVERDONE then return STIR_SPEED * now end
	return 0
end

local function valveOpen(p)
	local T = F.DrainT
	if p < T.open then return F.Ease(p / T.open) end
	if p < T.close then return 1 end
	return 1 - F.Ease((p - T.close) / (1 - T.close))
end

local Pose = {}

function Pose.reactor(e, now, kind, p, M)
	local s = e:GetState()
	local parts = F.MaxCharges * 2

	 
	 
	local L = (e:GetPrec() + e:GetSolv()) / parts
	if M then
		 
		local part = math.min(1, M.amount or 0)
		if kind == F.A_POUR then L = L + part / parts
		elseif kind == F.A_DRAIN then L = L - 2 * part / parts end
	elseif p then
		if kind == F.A_POUR then L = L + F.PourFrac(p) / parts
		elseif kind == F.A_DRAIN then L = L - 2 * F.DrainFrac(p) / parts end
	else
		 
		 
		local part = math.min(1, e:GetNW2Float(F.NW_MAMT, 0))
		if part > 0 then
			if s == F.R_DRAINING then L = L - 2 * part / parts
			elseif e:GetNW2String(F.NW_MPEND, "") ~= "" then L = L + part / parts end
		end
	end

	local calm = math.Clamp(L, 0, 1)
	if s == F.R_REACTING then L = L + SIMMER * math.sin(now * 11)
	elseif s == F.R_OVERDONE then L = L + 2 * SIMMER * math.sin(now * 17)
	elseif s == F.R_RUINED then L = L * RUINED_LVL end
	setLevel(e, "liquid", math.Clamp(L, 0, 1))

	 
	 
	local f = 0
	if s == F.R_HEATING then f = NEEDLE_RUN * F.Ease(e:StepProgress() or 1)
	elseif s == F.R_REACTING then f = NEEDLE_RUN + NEEDLE_JIT * math.sin(now * 7)
	elseif s == F.R_READY then f = NEEDLE_RUN
	elseif s == F.R_OVERDONE then f = NEEDLE_RUN + (1 - NEEDLE_RUN) * (e:StepProgress() or 1) + NEEDLE_JIT * math.sin(now * 23)
	elseif s == F.R_RUINED then f = 1
	elseif s == F.R_DRAINING then f = NEEDLE_RUN * math.min(1, calm * F.MaxCharges) end
	pose(e, "needle", course(e, "needle"), math.Clamp(f, 0, 1))

	 
	local k = 0
	if s == F.R_HEATING then k = since(now, e:GetStateStart(), MRP.Duration.Slow)
	elseif s == F.R_REACTING or s == F.R_READY or s == F.R_OVERDONE then k = 1
	elseif s == F.R_RUINED then k = 1 - since(now, e:GetStateStart(), MRP.Duration.Slow) end
	pose(e, "knob", course(e, "knob"), k)

	spin(e, "stir", stirAngle(e, s, now))

	local valve = 0
	if kind == F.A_DRAIN then
		if M then valve = math.Clamp(M.c or 0, 0, 1) elseif p then valve = valveOpen(p) end
	end
	pose(e, "valve", course(e, "valve"), settle(e, "valve", valve))
end

function Pose.hood(e, now)
	local _, deg = F.HoodRegime(e, now)
	spin(e, "rotor", deg)
	pose(e, "switch", course(e, "switch"), hoodLever(e, now))
end

function Pose.dryer(e, now, kind, p, M)
	local door, handle = 0, 0
	if kind == F.A_INSERT or kind == F.A_EJECT then
		if M then
			 
			door = math.Clamp(M.a or 0, 0, 1)
			handle = math.Clamp(door / 0.12, 0, 1)
		elseif p then
			door, handle = F.DoorOpen(p)
		end
	end
	pose(e, "door", course(e, "door"), settle(e, "door", door))
	pose(e, "handle", course(e, "handle"), settle(e, "handle", handle))

	 
	local k, lastEnd = 0, 0
	for i = 1, F.DryerSlots do
		local st = e:SlotState(i)
		if st == e.SLOT_RUN then
			k = math.max(k, since(now, e[SLOT_START[i]](e), MRP.Duration.Slow))
		elseif st == e.SLOT_DONE then
			lastEnd = math.max(lastEnd, e[SLOT_END[i]](e))
		end
	end
	if k == 0 and lastEnd > 0 then k = 1 - since(now, lastEnd, MRP.Duration.Slow) end
	pose(e, "knob", course(e, "knob"), k)
end

 
local function strokePill(e, turns, now)
	local R = res(e)
	local n = math.floor(turns - SHOE_HIT)
	local last = R.pillN
	R.pillN = n
	if not last or n <= last or not within(e, FX_RANGE) then return end

	local from, a = F.Point(e, "die")
	local to, b = F.Point(e, "out")
	 
	if a == "top" or b == "top" then return end

	local col = (F.Pours.pills and F.Pours.pills.col) or F.PillColor
	local q = emitter(R, to, now):Add(GRAIN, from)
	if not q then return end

	local g = Vector(0, 0, -PILL_G)
	q:SetVelocity((to - from) / PILL_FLIGHT - g * (PILL_FLIGHT / 2))
	q:SetGravity(g)
	q:SetDieTime(PILL_FLIGHT)
	q:SetStartAlpha(255)
	q:SetEndAlpha(255)
	q:SetStartSize(PILL_SIZE)
	q:SetEndSize(PILL_SIZE)
	q:SetColor(col[1], col[2], col[3])
end

function Pose.press(e, now, kind, p, M)
	local s = e:GetState()
	local turns = F.PressTurns(e, now)
	local phase = turns % 1

	spin(e, "wheel", turns * 360)
	pose(e, "punch", course(e, "punch"), pulse(phase, PUNCH_FROM, PUNCH_TO))
	pose(e, "shoe", course(e, "shoe"), pulse(phase, SHOE_FROM, SHOE_TO))

	if s == F.S_RUN then
		strokePill(e, turns, now)
	else
		local R = F.AnimRes[e]
		if R then R.pillN = nil end
	end

	 
	local pile = 0
	if s == F.S_RUN then pile = e:StepProgress() or 0
	elseif s == F.S_DONE then pile = 1 end
	if kind == F.A_BAG then
		 
		if M then pile = pile * (1 - math.min(1, M.amount or 0))
		elseif p then pile = pile * (1 - bagLaunched(e, p)) end
	end
	setLevel(e, "pills", pile)

	 
	 
	local d = e:GetDose()
	local def = F.Doses[d]
	local m = def and F.Motion(e, "dose")
	if m and istable(m[def.key]) then
		local f, from = 1, nil
		if s == F.S_EMPTY and e:GetStateStart() > 0 then
			f = since(now, e:GetStateStart(), MRP.Duration.Base)
			local prev = F.Doses[(d + 1) % 3 + 1]
			from = prev and m[prev.key]
			if not istable(from) then f = 1 end
		end
		poseBetween(e, "dose", from, m[def.key], f)
	end
end

function Pose.scale(e, now)
	 
	local f = since(now, e:GetStateStart(), MRP.Duration.Fast)
	pose(e, "pan", course(e, "pan"), IsValid(e:GetHeld()) and f or 1 - f)
end

 
 
local function working(e, kind, now)
	if kind ~= F.A_NONE then return true end

	local t0 = e:GetStateStart()
	if t0 > 0 and now - t0 < SETTLE then return true end

	local k = e.Kind
	if k == "hood" then return e:GetOn() end
	if k == "reactor" then return e:GetState() ~= F.R_IDLE end
	if k == "dryer" or k == "press" then return e:GetState() == F.S_RUN end
	return false
end

 
function F.AnimateStation(e)
	local fn = Pose[e.Kind or ""]
	if not fn then return end

	local frame = FrameNumber()
	if e.mrpPoseFrame == frame then return end
	e.mrpPoseFrame = frame

	local now = CurTime()
	local kind = e:GetAnimKind()
	local near = within(e, POSE_RANGE)

	 
	 
	 
	if near and (not e.mrpPoseBusy or working(e, kind, now)) then e.mrpPoseBusy = now end

	if not near or now - e.mrpPoseBusy > SETTLE then
		 
		 
		if now < (e.mrpPoseT or 0) then return end
		e.mrpPoseT = now + FAR_POSE
	end

	 
	local M = kind ~= F.A_NONE and F.ManualState and F.ManualState(e) or nil
	fn(e, now, kind, not M and e:AnimProgress() or nil, M)
end

 
 
 







function F.FitRenderBounds(e)
	local now = CurTime()
	local model = e:GetModel()

	 
	 
	 
	if e.mrpRBModel ~= model or e.mrpRBSrc ~= F.Anchors or not e.mrpRBLo then
		local mins, maxs = e:OBBMins(), e:OBBMaxs()
		local anc = F.AnchorOf(e)
		local b = anc and anc.bounds

		if b and b.mins and b.maxs then
			mins = Vector(math.min(mins.x, b.mins.x), math.min(mins.y, b.mins.y), math.min(mins.z, b.mins.z))
			maxs = Vector(math.max(maxs.x, b.maxs.x), math.max(maxs.y, b.maxs.y), math.max(maxs.z, b.maxs.z))
		elseif mins == maxs then
			return    
		end

		if e.MRPFentanylStation and (F.Sockets[e.Kind] or e.Kind == "reactor") then
			local width = maxs.y - mins.y
			e.mrpRBLo = Vector(mins.x - BOUNDS_BACK, mins.y - BOUNDS_SIDE, mins.z - BOUNDS_ITEM_MIN.z)
			e.mrpRBHi = Vector(maxs.x + width + BOUNDS_FRONT, maxs.y + BOUNDS_SIDE, maxs.z + BOUNDS_TOP)
		else
			 
			e.mrpRBLo, e.mrpRBHi = mins - BOUNDS_ITEM_MIN, maxs + BOUNDS_ITEM_MAX
		end

		e.mrpRBModel, e.mrpRBSrc, e.mrpRBT = model, F.Anchors, nil
	end

	 
	 
	 
	if now < (e.mrpRBT or 0) then return end
	e.mrpRBT = now + FAR_POSE
	e:SetRenderBounds(e.mrpRBLo, e.mrpRBHi)
end

 
 
 







function F.DrawDryerTrays(e)
	if e.Kind ~= "dryer" or not within(e, TRAY_RANGE) then return end

	local kind, slot = e:GetAnimKind(), e:GetAnimSlot()
	 
	local moving = (kind == F.A_INSERT or kind == F.A_EJECT) and slot or 0
	local skins = F.Skins.tray
	local px

	for i = 1, F.DryerSlots do
		local st, prog = e:SlotState(i)

		if st ~= e.SLOT_FREE and i ~= moving then
			if not px then
				local R = res(e)
				local model = usable(F.Models.paste, "paste")
				if not IsValid(R.tray) or R.trayModel ~= model then
					dropTray(R)
					R.tray, R.trayModel = clientModel(model), model
				end
				px = R.tray
				if not px then return end
				px.Kind = "paste"
				px:SetAngles(e:LocalToWorldAngles(Angle(0, F.DryerTrayYaw or 0, 0)))
			end

			px:SetPos(e:LocalToWorld(F.SlotLocal(e, i)))
			px:SetupBones()

			if prog < 0.995 then
				px:SetSkin(skins.paste)
				px:DrawModel()
			end

			if prog > 0.02 then
				px:SetSkin(skins.cake)
				if prog < 0.995 then
					render.SetBlend(prog)
					px:DrawModel()
					render.SetBlend(1)
				else
					px:DrawModel()
				end
			end
		end
	end
end

 
 
 

local function fluxLook(kind, spec)
	if kind == "paste" then return FLUX.paste end
	if spec.liquid then return FLUX.liquid end
	return DUSTY[kind] and FLUX.powder or FLUX.grain
end

 
 
local function stream(e, R, from, to, kind, spec, now, flow)
	local look = fluxLook(kind, spec)
	local em = emitter(R, to, now)
	local col = spec.col

	 
	local rate = look.rate * (framed(e) and 1.5 or 1) * (0.35 + 0.65 * math.Clamp(flow or 1, 0, 1))
	local acc = (R.fluxAcc or 0) + rate * math.min(FrameTime(), 0.1)
	local n = math.floor(acc)
	R.fluxAcc = acc - n
	n = math.min(n, FLUX_MAX)

	local life = FALL_BASE + from:Distance(to) / FALL_SPEED
	local g = Vector(0, 0, -FLUX_G)
	local v0 = (to - from) / life - g * (life / 2)

	for _ = 1, n do
		local q = em:Add(GRAIN, from + VectorRand() * look.spread)
		if q then
			q:SetVelocity(v0 + VectorRand() * look.jitter)
			q:SetGravity(g)
			q:SetDieTime(life)
			q:SetStartAlpha(look.alpha)
			q:SetEndAlpha(look.alpha * 0.6)
			q:SetStartSize(look.size)
			q:SetEndSize(look.size * 0.75)
			q:SetColor(col[1], col[2], col[3])
			q:SetRoll(math.Rand(0, 360))
		end
	end

	 
	if DUSTY[kind] and now >= (R.puffT or 0) then
		R.puffT = now + 0.12
		local q = em:Add(DUST, to + VectorRand() * 0.6)
		if q then
			q:SetVelocity(VectorRand() * 2 + Vector(0, 0, 4))
			q:SetAirResistance(30)
			q:SetDieTime(0.8)
			q:SetStartAlpha(55)
			q:SetEndAlpha(0)
			q:SetStartSize(1)
			q:SetEndSize(3.5)
			q:SetColor(col[1], col[2], col[3])
			q:SetRoll(math.Rand(0, 360))
		end
	end
end

 
 
F.PillColor = F.PillColor or { 105, 160, 245 }

 
 
 

local function proxyFor(R, item)
	local model = usable(item:GetModel() or "", item.Kind)
	local px = R.proxy

	if not IsValid(px) or R.proxyModel ~= model then
		if IsValid(px) then px:Remove() end
		px = clientModel(model)
		R.proxy, R.proxyModel = px, model

		if not px then
			 
			R.proxyFail = item
			return nil
		end
	end

	R.proxyFail = nil
	 
	px.Kind = item.Kind
	return px
end

 
local function poseProxy(px, itemKind, kind, info)
	local skins = F.Skins.tray

	if itemKind == "paste" then
		px:SetSkin(skins.paste)
		setLevel(px, "fill", kind == F.A_DRAIN and (info.pour or 0) or 1)
	elseif itemKind == "drytray" then
		px:SetSkin(skins.cake)
		setLevel(px, "fill", kind == F.A_POUR and 1 - (info.pour or 0) or 1)
	elseif itemKind == "powder" then
		setLevel(px, "fill", kind == F.A_POUR and 1 - (info.pour or 0) or 1)
		poseLid(px, "lid", course(px, "lid"), info.lid or 0, true)
	elseif itemKind == "crate" then
		poseLid(px, "lid", course(px, "lid"), info.lid or 0, false)
	elseif itemKind == "solvent" then
		poseLid(px, "cap", course(px, "cap"), info.lid or 0, true)
	end
end

local function bagProxy(R)
	local model = usable(F.Models.pills, "pills")
	local px = R.bag

	if not IsValid(px) or R.bagModel ~= model then
		if IsValid(px) then px:Remove() end
		px = clientModel(model)
		R.bag, R.bagModel = px, model
		if not px then return nil end

		px.Kind = "pills"
		R.bagBody = px:FindBodygroupByName(F.PillsBody.name)
	end

	return px
end

 
 
 
local BAG_ORDER = { "low", "half", "full" }

local function bagBody(fill, units)
	local final = F.PillsBodyFor(units)
	local rank = 1
	for i, name in ipairs(BAG_ORDER) do
		if F.PillsBody[name] == final then rank = i end
	end
	return F.PillsBody[BAG_ORDER[math.min(rank, 1 + math.floor(fill * rank))]]
end








local function bagPose(info)
	local k = math.Clamp((info.bagOut or 0) - (info.zip or 0), 0, 1)
	if k <= 0 then return info.bagPos, info.bagAng end

	local _, ang = LocalToWorld(vector_origin, Angle(0, 0, -BAG_ROLL * k), info.bagPos, info.bagAng)
	return info.bagPos, ang
end

 
local function bagMouth(px, pos, ang)
	local l, src = F.PointLocal(px, "mouth")
	if src == "top" then
		local mins, maxs = px:OBBMins(), px:OBBMaxs()
		l = Vector(BAG_MOUTH[1], mins.y * BAG_MOUTH[2], maxs.z * BAG_MOUTH[3])
	end
	return (LocalToWorld(l, angle_zero, pos, ang))
end







local function pillsFlux(e, R, box, info, p, now, M)
	local px = R.bag
	if not px or not info.target then return end

	 
	local units = F.PillsPerJar(e:GetDose())
	local sent = math.floor(units * (M and math.min(1, M.amount or 0) or bagLaunched(e, p)) + 0.5)
	local key = e:GetAnimStart()

	if R.bagKey ~= key then R.bagKey, R.bagSent = key, sent end

	local n = math.min(sent - R.bagSent, PILL_BURST)
	if n <= 0 then return end
	R.bagSent = R.bagSent + n

	 
	local land = info
	if not M then
		local span = math.max(0.1, e:GetAnimEnd() - e:GetAnimStart())
		local _
		_, _, land = F.AnimPose(e, box, F.A_BAG, math.min(1, p + PILL_FLIGHT / span))
	end
	if not land.bagPos then return end

	local to = bagMouth(px, bagPose(land))
	local fwd, right, up = e:GetForward(), e:GetRight(), e:GetUp()
	local col = (F.Pours.pills and F.Pours.pills.col) or F.PillColor
	local g = Vector(0, 0, -PILL_G)
	local em = emitter(R, to, now)

	for _ = 1, n do
		local from = info.target + fwd * math.Rand(-PILE_HALF[1], PILE_HALF[1]) + right * math.Rand(-PILE_HALF[2], PILE_HALF[2]) - up
		local q = em:Add(GRAIN, from)
		if q then
			q:SetVelocity((to + VectorRand() * 0.35 - from) / PILL_FLIGHT - g * (PILL_FLIGHT / 2))
			q:SetGravity(g)
			q:SetDieTime(PILL_FLIGHT)
			q:SetStartAlpha(255)
			q:SetEndAlpha(255)
			q:SetStartSize(PILL_SIZE)
			q:SetEndSize(PILL_SIZE)
			q:SetColor(col[1], col[2], col[3])
		end
	end
end

 
function F.IsAnimated(item)
	local st = item.GetDock and item:GetDock()
	if not IsValid(st) or not st.GetPrec or not st.GetAnimEnt then return false end
	if st:GetAnimKind() == F.A_NONE or st:GetAnimEnt() ~= item then return false end
	if not within(st, PROXY_RANGE) then return false end

	local R = F.AnimRes[st]
	return not (R and R.proxyFail == item)
end






function F.DrawAnimated(e, flags, translucent)
	local kind = e:GetAnimKind()
	if kind == F.A_NONE then return false end

	local item = e:GetAnimEnt()
	if not IsValid(item) or not within(e, PROXY_RANGE) then return false end

	local R = res(e)
	local frame = FrameNumber()
	local fresh = R.drawFrame ~= frame or R.drawItem ~= item
	local p = e:AnimProgress() or 0
	 
	local M = F.ManualState and F.ManualState(e) or nil

	if fresh then
		R.drawFrame, R.drawItem = frame, item
		if M then
			R.pos, R.ang, R.info = F.ManualPose(e, item, kind, M)
		else
			R.pos, R.ang, R.info = F.AnimPose(e, item, kind, p)
		end
	end

	local info = R.info
	local px = proxyFor(R, item)

	if px then
		px:SetPos(R.pos)
		px:SetAngles(R.ang)
		if fresh then poseProxy(px, item.Kind, kind, info) end
		px:SetupBones()
		px:DrawModel(flags)
	end

	if kind == F.A_BAG and info.bag and info.bagPos then
		local bag = bagProxy(R)
		if bag then
			local pos, ang = bagPose(info)
			bag:SetPos(pos)
			bag:SetAngles(ang)
			if fresh then
				if R.bagBody and R.bagBody >= 0 then
					bag:SetBodygroup(R.bagBody, bagBody(info.fill or 0, F.PillsPerJar(e:GetDose())))
				end
				 
				 
				 
				local size = BAG_SMALL + (1 - BAG_SMALL) * F.Ease((info.bagOut or 1) / BAG_GROWN)
				bag:ManipulateBoneScale(0, size >= 0.999 and ONE or Vector(size, size, size))
			end
			bag:SetupBones()
			bag:DrawModel(flags)
		end
	end

	 
	if fresh and not translucent and within(e, FX_RANGE) then
		local now = CurTime()

		if kind == F.A_BAG then
			pillsFlux(e, R, item, info, p, now, M)
		elseif info.pouring and info.mouth and info.target then
			local spec = kind == F.A_DRAIN and F.Pours.paste or F.Pours[item.Kind]

			if spec then
				local to = info.target
				 
				if kind == F.A_DRAIN then
					to = to + e:GetUp() * (item:OBBMaxs().z * (0.1 + 0.7 * (info.pour or 0)))
				end
				stream(e, R, info.mouth, to, kind == F.A_DRAIN and "paste" or item.Kind, spec, now, info.rate)

				 
				 
				if info.over then
					local edge = info.target + e:GetForward() * item:OBBMaxs().x + e:GetUp() * item:OBBMaxs().z
					stream(e, R, edge, edge - e:GetUp() * (item:OBBMaxs().z + 4), "paste", spec, now, 0.5)
				end
			end
		end
	end

	return true
end

 
 
 

local function drawModel(ent)
	ent:DrawModel(ent.mrpFlags)
end

 
local function poseJar(e, now)
	local fill, lid = 0, 0
	local st = e:GetDock()

	if IsValid(st) and st.Kind == "scale" and st.GetPrec then
		local M = st:GetAnimKind() == F.A_POUR and F.ManualState and F.ManualState(st) or nil

		if M then
			 
			fill, lid = math.min(1, M.amount or 0), 1
		elseif st:GetAnimKind() == F.A_POUR then
			 
			 
			 
			local p = st:AnimProgress() or 0
			local back = F.PourT.back
			fill = F.PourFrac(p)
			lid = 1 - F.Ease((p - back) / (1 - back))
		else
			 
			local t0 = st:GetStateStart()
			lid = t0 > 0 and F.Ease((now - t0 - LID_DELAY) / LID_TIME) or 1
			 
			if st:GetNW2String(F.NW_MPEND, "") ~= "" then fill = math.min(1, st:GetNW2Float(F.NW_MAMT, 0)) end
		end
	end

	setLevel(e, "fill", fill)
	poseLid(e, "lid", course(e, "lid"), lid, true)
end

 
 
local function shakeDust(e, now)
	local untilT = e.GetShakeEnd and e:GetShakeEnd() or 0
	if untilT <= now or now < (e.mrpDustT or 0) then return end
	if EyePos():DistToSqr(e:GetPos()) > DUST_RANGE * DUST_RANGE then return end
	e.mrpDustT = now + 0.12

	local center = e:WorldSpaceCenter()
	local col = F.Pours.powder.col
	local q = emitter(res(e), center, now):Add(DUST, center + VectorRand() * 1.5)
	if not q then return end

	q:SetVelocity(VectorRand() * 8)
	q:SetAirResistance(40)
	q:SetDieTime(0.6)
	q:SetStartAlpha(60)
	q:SetEndAlpha(0)
	q:SetStartSize(0.8)
	q:SetEndSize(3.5)
	q:SetColor(col[1], col[2], col[3])
end

 
function F.DrawItem(e, flags)
	if F.IsAnimated(e) then return end

	 
	 
	local frame = FrameNumber()
	if e.mrpItemFrame ~= frame then
		e.mrpItemFrame = frame
		local now = CurTime()

		F.FitRenderBounds(e)
		if e.Kind == "jar" then poseJar(e, now) end
		if e.Kind == "powder" then shakeDust(e, now) end

		 
		 
		if e.Kind == "paste" then
			local fill = math.Clamp(e:GetNW2Float(F.NW_FILL, 1), 0, 1)
			if e.mrpFillShown ~= fill then
				e.mrpFillShown = fill
				setLevel(e, "fill", fill)
			end
		end
	end

	e.mrpFlags = flags
	if F.DrawWithFallback then
		F.DrawWithFallback(e, drawModel)
	else
		e:DrawModel(flags)
	end
end

 
 
 

 
local function flowKey(e, kind, M)
	if M then
		 
		if kind == F.A_DRAIN then
			return (M.c or 0) > 0.05 and F.Pours.paste and F.Pours.paste.loop or nil
		elseif kind == F.A_POUR then
			if F.ManFlow(M.c) <= 0 or (M.amount or 0) + (M.spill or 0) >= 1 then return nil end
			local item = e:GetAnimEnt()
			local spec = IsValid(item) and F.Pours[item.Kind or ""]
			return spec and spec.loop or nil
		end
		return nil
	end

	local p = e:AnimProgress() or 0

	if kind == F.A_DRAIN then
		local T = F.DrainT
		if p >= T.open and p < T.close then return F.Pours.paste and F.Pours.paste.loop end
	elseif kind == F.A_POUR then
		local T = F.PourT
		if p >= T.pourStart and p < T.pourEnd then
			local item = e:GetAnimEnt()
			local spec = IsValid(item) and F.Pours[item.Kind or ""]
			return spec and spec.loop or nil
		end
	end
end

 
local function holdLoop(e, R, key, vol, now)
	local cur = R.loop
	if cur and (cur.key ~= key or vol <= 0.01) then
		fadeLoop(R, now)
		cur = nil
	end
	if not key or vol <= 0.01 then return end

	if not cur then
		local def = F.Sounds[key]
		if not def or not def.loop then return end

		 
		 
		for i = #R.dying, 1, -1 do
			if R.dying[i].file == def[1] then
				R.dying[i].snd:Stop()
				table.remove(R.dying, i)
			end
		end

		 
		 
		local snd = CreateSound(e, def[1])
		snd:SetSoundLevel(F.SoundLevel(def.level))
		snd:PlayEx(vol, def.pitch[1])
		R.loop = { key = key, file = def[1], snd = snd, vol = vol }
	elseif math.abs(cur.vol - vol) > 0.03 then
		cur.snd:ChangeVolume(vol, 0.15)
		cur.vol = vol
	end
end

 
 
 
local function pressSounds(e, R, now, audible)
	if e:GetState() ~= F.S_RUN then
		R.strokeT = nil
		return false
	end

	local turns = F.PressTurns(e, now)
	local last = R.strokeT or turns
	R.strokeT = turns

	if audible and turns > last then
		if math.floor(turns - PUNCH_HIT) > math.floor(last - PUNCH_HIT) then F.Sound(e, "stamp") end

		local n = math.floor(turns - SHOE_HIT)
		if n > math.floor(last - SHOE_HIT) and PILL_RING[n % 7] then F.Sound(e, "pillsTray") end
	end

	return true
end







local function crossed(prev, cur, level)
	if prev < level and cur >= level then return 1 end
	if prev >= level and cur < level then return -1 end
	return 0
end

local function manualCues(e, R, kind, M, audible, now)
	local H = R.hand
	local item = e:GetAnimEnt()

	if not H or H.kind ~= kind or H.item ~= item then
		H = { kind = kind, item = item, step = M.step, a = M.a or 0, b = M.b or 0, c = M.c or 0, amount = M.amount or 0, t = 0 }
		R.hand = H

		 
		if audible and kind == F.A_POUR and IsValid(item) then
			if item.Kind == "crate" then F.Sound(e, "drumLid") elseif item.Kind == "solvent" then F.Sound(e, "capOff") end
		end
		return
	end

	local a, b, c, amount = M.a or 0, M.b or 0, M.c or 0, M.amount or 0

	if audible then
		if e.Kind == "dryer" and (kind == F.A_INSERT or kind == F.A_EJECT) then
			local door = crossed(H.a, a, 0.06)
			if door > 0 then
				F.Sound(e, "latch")
				F.Sound(e, "doorOpen")
			elseif door < 0 then
				F.Sound(e, "doorClose")
				F.Sound(e, "latch")
			end
			if crossed(H.b, b, 0.12) > 0 then F.Sound(e, "traySlide") end
		elseif kind == F.A_DRAIN then
			local valve = crossed(H.c, c, 0.1)
			if valve > 0 then F.Sound(e, "valveOpen") elseif valve < 0 then F.Sound(e, "valveClose") end
		elseif kind == F.A_EJECT then
			if crossed(H.a, a, 0.1) > 0 then F.Sound(e, "outTray") end
		elseif kind == F.A_BAG then
			if M.step == F.M.TAKE and crossed(H.a, a, 0.15) > 0 then F.Sound(e, "zipOpen") end
			if amount > H.amount + 0.001 and now >= H.t then
				H.t = now + 0.25
				F.Sound(e, "bagFill")
			end
			if M.step == F.M.ZIP and crossed(H.b, b, 0.9) > 0 then F.Sound(e, "zipClose") end
		end
	end

	H.step, H.a, H.b, H.c, H.amount = M.step, a, b, c, amount
end

local dueCues = {}







function F.TickAnimSounds(e)
	local now = CurTime()
	local R = res(e)
	R.thinkT = now
	reap(R, now)

	local kind = e:GetAnimKind()
	local busy = kind ~= F.A_NONE
	 
	local M = busy and F.ManualState and F.ManualState(e) or nil
	if not M then R.hand = nil end

	 
	 
	if not busy then
		dropProxies(R)
		if R.emitter and not (e.Kind == "press" and e:GetState() == F.S_RUN) then dropEmitter(R) end
	end
	if R.tray and e.Kind == "dryer" and e:SlotCounts() == F.DryerSlots then dropTray(R) end

	local d2 = EyePos():DistToSqr(e:GetPos())
	local focus = framed(e)
	local reach = math.min(CUE_RANGE, F.SoundReach())
	local audible = focus or d2 <= reach * reach

	 
	local from = R.cueT or (now - CUE_CATCH)
	R.cueT = now

	local start = busy and e:GetAnimStart() or nil
	if start ~= R.cueAnim then
		R.cueAnim = start
		 
		 
		if start then from = math.min(from, start - 0.001) end
	end
	from = math.max(from, now - CUE_CATCH)

	if M then
		manualCues(e, R, kind, M, audible, now)
	elseif busy and audible then
		for i = #dueCues, 1, -1 do dueCues[i] = nil end
		F.CuesDue(e, from, now, dueCues)
		for i = 1, #dueCues do F.Sound(e, dueCues[i]) end
	end

	 
	 
	local key, vol = nil, 0
	if busy and (focus or d2 < FX_RANGE * FX_RANGE) then
		key = flowKey(e, kind, M)
		local def = key and F.Sounds[key]
		if def then
			local range = math.min(FX_RANGE, F.SoundReach())
			vol = F.SoundVolume(def.volume) * (focus and 1 or math.Clamp((range - math.sqrt(d2)) / FX_FADE, 0, 1))
		end
	end
	holdLoop(e, R, key, vol, now)

	 
	if e.Kind == "press" and pressSounds(e, R, now, audible) then busy = true end

	return busy
end






timer.Create("MRP_Fentanyl.AnimWatch", 1, 0, function()
	local now = CurTime()

	for e, R in pairs(F.AnimRes) do
		if not IsValid(e) then
			free(R)
			F.AnimRes[e] = nil
		else
			if R.loop and (now - (R.thinkT or 0) > THINK_STALE or e:IsDormant()) then fadeLoop(R, now) end
			reap(R, now)

			 
			if R.emitter and not R.thinkT and now - (R.emitT or 0) > 3 then dropEmitter(R) end
		end
	end
end)

 
 
 
 
 
 
 

for _, R in pairs(F.AnimRes) do free(R) end

for _, e in ipairs(ents.GetAll()) do
	if e.MRPFentanylStation or e.MRPFentanylItem then
		 
		if IsValid(e.mrpProxy) then e.mrpProxy:Remove() end
		for _, m in pairs(e.mrpTrays or {}) do
			if IsValid(m) then m:Remove() end
		end
		if IsValid(e.mrpAnimEmitter) then e.mrpAnimEmitter:Finish() end
		if e.mrpFlow then e.mrpFlow:Stop() end

		e.mrpProxy, e.mrpTrays, e.mrpAnimEmitter, e.mrpFlow, e.mrpFlowKey = nil, nil, nil, nil, nil
		e.mrpFill, e.mrpFillIdx, e.mrpBones, e.mrpBounds = nil, nil, nil, nil

		e.mrpBoneC, e.mrpRBModel, e.mrpPoseT, e.mrpPoseFrame, e.mrpPoseBusy = nil, nil, nil, nil, nil
	end
end

