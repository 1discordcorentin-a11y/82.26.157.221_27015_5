-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/sh_state.lua






















MRP_Combat = MRP_Combat or {}

local M = MRP_Combat







local EARLY = 0.05

local function elapsed(now, at)
	local t = (now or CurTime()) - at
	if t < -EARLY then return nil end

	return t > 0 and t or 0
end

 
function M.Holding(ply)
	if not IsValid(ply) then return nil end

	local w = ply:GetActiveWeapon()

	return (IsValid(w) and w:GetClass() == M.Weapon) and w or nil
end

 
 
 
function M.CurrentMove(ply, now)
	local w = M.Holding(ply)
	if not w or not w.GetMove then return end

	local def = M.Moves[w:GetMove()]
	if not def then return end

	local clip = M.Clips[def.clip]
	if not clip then return end

	local t = elapsed(now, w:GetMoveStart())
	if not t or t >= clip.dur then return end

	return def, t, clip, w
end






local stubs = {}

 
function M.SuperClip(sup, role)
	if not sup then return nil end

	if role == 1 then return M.Clips[sup.clipA or ""] end
	if sup.clipV then return M.Clips[sup.clipV] end

	local a = M.Clips[sup.clipA or ""]
	if not a then return nil end

	local at = (a.events and a.events.impact or 0.3) + 0.05
	local st = stubs[sup.id]

	if not st or st.dur ~= at then
		st = { stub = true, dur = at, name = sup.id .. "_v", events = {} }
		stubs[sup.id] = st
	end

	return st
end

 
 
 
function M.SuplexState(ply, now)
	local role = ply:GetNW2Int("mrp_combat.sx", 0)
	if role <= 0 then return end

	local sup = M.Supers[ply:GetNW2Int("mrp_combat.sxId", 1)] or M.Supers[1]
	local clip = M.SuperClip(sup, role)
	if not clip then return end

	local t = elapsed(now, ply:GetNW2Float("mrp_combat.sxAt", 0))
	if not t or t >= clip.dur then return end

	return role, t, clip, sup
end

 
function M.Stunned(ply, now)
	return ply:GetNW2Float("mrp_combat.stunUntil", 0) > (now or CurTime())
end

function M.InSuplex(ply)
	return IsValid(ply) and M.SuplexState(ply) ~= nil
end

 
function M.ReactionState(ply, now)
	local id = ply:GetNW2Int("mrp_combat.rx", 0)
	if id <= 0 then return end

	local clip = M.Clips[M.Reactions[id] or ""]
	if not clip then return end

	local t = elapsed(now, ply:GetNW2Float("mrp_combat.rxAt", 0))
	if not t or t >= clip.dur then return end

	return clip, t
end

 
function M.SlowFactor(ply, now)
	if ply:GetNW2Float("mrp_combat.slowUntil", 0) <= (now or CurTime()) then return 1 end

	local f = M.Num("slow_factor") / 100

	if ply:GetNW2Int("mrp_combat.slowStack", 1) >= 2 then f = f * f end

	return f
end





local GUARD_UP, GUARD_IN, GUARD_OUT = 0.08, 0.10, 0.14

 
function M.GuardWeight(w, now)
	if not (w and w.GetGuard) then return 0 end

	local t = (now or CurTime()) - w:GetGuardAt()
	local u

	if w:GetGuard() then
		u = math.Clamp(t / GUARD_IN, 0, 1)
	else
		u = 1 - math.Clamp(t / GUARD_OUT, 0, 1)
	end

	return u * u * (3 - 2 * u)
end

 
function M.GuardBroken(ply, now)
	return ply:GetNW2Float("mrp_combat.gbUntil", 0) > (now or CurTime())
end






function M.ParryWhiff(w, now)
	if not (w and w.GetParryAt) then return false end

	local at = w:GetParryAt()
	if at <= 0 then return false end

	local t = (now or CurTime()) - at - M.Num("parry_window")

	return t > 0 and t < M.Num("parry_whiff")
end

 
function M.Guarding(ply, now)
	local w = M.Holding(ply)
	if not (w and w.GetGuard and w:GetGuard()) then return false end

	now = now or CurTime()
	if M.GuardBroken(ply, now) or M.ParryWhiff(w, now) then return false end

	return now - w:GetGuardAt() >= GUARD_UP
end






function M.Charging(w, now)
	if not (w and w.GetChargeAt) then return end

	local at = w:GetChargeAt()
	if at <= 0 or w:GetChargeEnd() >= at then return end

	local t = elapsed(now, at)
	if not t then return end

	return math.Clamp(t / M.Num("charge_time"), 0, 1), t
end

 
function M.KnockedOut(ply)
	local rag = ply:GetNW2Entity("mrp_combat.rag")
	return IsValid(rag) and rag or nil
end

 
 
hook.Add("MRP_ID.Blocked", "MRP_Combat", function(ply)
	if M.Holding(ply) then return true end
end)

 
 
 
 
 
local function duckFrac(ply, now)
	local target = ply:Crouching() and 1 or 0
	local k, t = ply.mrpDuckK, ply.mrpDuckT

	ply.mrpDuckT = now

	if not k then
		ply.mrpDuckK = target
		return target
	end

	local dt = math.Clamp(now - t, 0, 0.1)
	local dur = target > k and ply:GetDuckSpeed() or ply:GetUnDuckSpeed()
	local step = dt / math.max(dur or 0.3, 0.05)

	k = target > k and math.min(target, k + step) or math.max(target, k - step)
	ply.mrpDuckK = k

	return k * k * (3 - 2 * k)
end

 
function M.CanStrike(ply)
	if not M.Bool("enabled") then return false end
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
	if M.InSuplex(ply) or M.KnockedOut(ply) or M.Stunned(ply) then return false end
	if ply.IsProne and ply:IsProne() then return false end

	return true
end

 
 
 

hook.Add("SetupMove", "MRP_Combat.Move", function(ply, mv)
	local now = CurTime()

	if M.InSuplex(ply) or M.KnockedOut(ply) then
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		mv:SetUpSpeed(0)
		mv:SetMaxClientSpeed(0)
		mv:SetMaxSpeed(0)

		local v = mv:GetVelocity()
		mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))

		return
	end

	local factor = M.SlowFactor(ply, now)

	 
	 
	 
	local w = M.Holding(ply)

	if w then
		local def = M.CurrentMove(ply, now)

		if def then factor = factor * def.speed end
		if M.Guarding(ply, now) then factor = factor * M.Num("guard_speed") / 100 end
		if M.Charging(w, now) then factor = factor * M.Num("charge_speed") / 100 end
	end

	if M.Stunned(ply, now) then factor = factor * 0.45 end

	if factor < 1 then
		mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * factor)
		mv:SetMaxSpeed(mv:GetMaxSpeed() * factor)
	end
end)

 
 
local FROZEN = bit.bor(IN_ATTACK, IN_ATTACK2, IN_JUMP, IN_DUCK, IN_RELOAD, IN_USE, IN_SPEED, IN_WALK)

hook.Add("StartCommand", "MRP_Combat.Freeze", function(ply, cmd)
	if not M.InSuplex(ply) and not M.KnockedOut(ply) then return end

	cmd:ClearMovement()
	cmd:RemoveKey(FROZEN)
end)

hook.Add("PlayerSwitchWeapon", "MRP_Combat.Suplex", function(ply)
	if M.InSuplex(ply) or M.KnockedOut(ply) then return true end
end)

 
 
 

M.Rigs = M.Rigs or {}












function M.RigKey(ent)
	return (ent:GetModel() or "") .. "#" .. tostring(ent:GetBoneCount() or 0)
end











local function skeleton(ent, model)
	if SERVER then return ent end

	local ref = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(ref) then return nil end

	ref:SetNoDraw(true)
	ref:SetupBones()

	return ref, true
end

local retry = {}

function M.RigFor(ent)
	local model = ent:GetModel() or ""
	local key = M.RigKey(ent)
	local r = M.Rigs[key]

	if r ~= nil then return r or nil end

	local n = ent:GetBoneCount()
	if not n or n <= 0 or model == "" then return nil end

	 
	if (retry[key] or 0) > CurTime() then return nil end
	retry[key] = CurTime() + 1

	local src, temp = skeleton(ent, model)
	if not src then return nil end

	local complete = src:GetBoneCount() == n

	r = { model = model, key = key, n = n, parent = {}, map = {}, tmap = {} }

	local found = 0

	if complete then
		for i = 0, n - 1 do r.parent[i] = src:GetBoneParent(i) end

		for k, short in ipairs(M.Bones) do
			local i = src:LookupBone("ValveBiped.Bip01_" .. short)
			r.map[k] = i

			if i then
				found = found + 1
				 
				if k > 1 and (r.parent[i] or -1) < 0 then complete = false end
			end
		end

		for k, short in ipairs(M.Torso) do
			r.tmap[k] = src:LookupBone("ValveBiped.Bip01_" .. short)
		end

		 
		r.fingersR = {}
		for _, short in ipairs(M.FingersR or {}) do
			local i = src:LookupBone("ValveBiped.Bip01_" .. short)
			if i then r.fingersR[#r.fingersR + 1] = { i = i, thumb = short:sub(1, 9) == "R_Finger0" } end
		end
	end

	if temp then src:Remove() end

	if not complete then return nil end

	retry[key] = nil

	 
	if found < #M.Bones - 2 or not r.map[1] then
		M.Rigs[key] = false
		return nil
	end

	M.Rigs[key] = r

	return r
end

 
function M.ReadPose(ent, rig, O, count)
	local n = math.min(count or rig.n, rig.n)

	for i = 0, rig.n - 1 do
		local m = i < n and ent:GetBoneMatrix(i)
		local ok = false

		if m then
			local e11, e12, e13, e14, e21, e22, e23, e24, e31, e32, e33, e34 = m:Unpack()
			local s = math.sqrt(e11 * e11 + e21 * e21 + e31 * e31)

			if s > 1e-6 then
				local is = 1 / s
				O.qx[i], O.qy[i], O.qz[i], O.qw[i] = M.Q.from(
					e11 * is, e12 * is, e13 * is,
					e21 * is, e22 * is, e23 * is,
					e31 * is, e32 * is, e33 * is)
				O.px[i], O.py[i], O.pz[i] = e14, e24, e34
				O.s[i] = s
				ok = true
			end
		end

		O.ok[i] = ok
	end

	return n
end

 
function M.ToMatrix(mat, x, y, z, w, px, py, pz, s)
	s = s or 1
	local xx, yy, zz = x * x, y * y, z * z
	local xy, xz, yz = x * y, x * z, y * z
	local xw, yw, zw = x * w, y * w, z * w

	mat:SetUnpacked(
		(1 - 2 * (yy + zz)) * s, 2 * (xy - zw) * s, 2 * (xz + yw) * s, px,
		2 * (xy + zw) * s, (1 - 2 * (xx + zz)) * s, 2 * (yz - xw) * s, py,
		2 * (xz - yw) * s, 2 * (yz + xw) * s, (1 - 2 * (xx + yy)) * s, pz,
		0, 0, 0, 1)

	return mat
end

 
 
 
 

local Clamp = math.Clamp

local LG1, LG2, LGH, LMV, LSX, LADD, LRY, LCH = {}, {}, {}, {}, {}, {}, {}, {}

 
 
local CROUCH_YAW = -20

 
 
local CHARGE_IN, CHARGE_OUT = 0.12, 0.15
local layers = {}

local function smooth01(a, b, x)
	local t = Clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

 
 
 
function M.BuildLayers(ply, now)
	local n = 0
	local role, st, sclip = M.SuplexState(ply, now)

	 
	if role and sclip.stub then role = nil end

	if role then
		local pos = ply:GetNW2Vector("mrp_combat.sxPos", vector_origin)

		LSX.clip, LSX.t, LSX.w = sclip, st, M.Fade(st, sclip.dur, 0.12, 0.3)
		LSX.parts, LSX.yaw, LSX.pitch = "full", ply:GetNW2Float("mrp_combat.sxYaw", 0), 0
		LSX.ox, LSX.oy, LSX.oz = pos.x, pos.y, pos.z
		LSX.scale = ply:GetModelScale()

		n = 1
		layers[1] = LSX
	else
		local w = M.Holding(ply)

		 
		 
		 
		local cache = MRP_Eboueur and MRP_Eboueur.Cachette
		local busy = ply:InVehicle() or (ply.IsProne and ply:IsProne())
			or (MRP_Emotes and MRP_Emotes.Current and MRP_Emotes.Current(ply))
			or (cache and cache.Mode and cache.Mode(ply) ~= 0)

		if w and w.GetDeployedAt and not busy then
			local eye = ply:EyeAngles()
			local pos = ply:GetPos()
			local sc = ply:GetModelScale()
			local garde = M.Clips.garde
			local wg = Clamp((now - w:GetDeployedAt()) / 0.25, 0, 1)

			if garde and wg > 0 then
				local tg = now + ply:EntIndex() * 0.37

				 
				 
				 
				local idle = 0

				local grounded = ply:OnGround() and ply:GetMoveType() == MOVETYPE_WALK and ply:WaterLevel() < 2
				local speed = ply:GetVelocity():Length2D()

				 
				 
				 
				local duck = duckFrac(ply, now)

				if grounded then
					idle = (1 - smooth01(12, 70, speed)) * (1 - duck)
				end

				 
				 
				local still = grounded and duck * (1 - smooth01(12, 60, speed)) or 0

				if still > 0 then
					LRY.clip, LRY.reyaw, LRY.w = nil, eye.y + CROUCH_YAW, wg * still
					LRY.ox, LRY.oy = pos.x, pos.y
					n = n + 1
					layers[n] = LRY
				end

				if idle > 0 then
					LG2.clip, LG2.t, LG2.w, LG2.parts = garde, tg, wg * idle, "lower"
					LG2.yaw, LG2.pitch = eye.y, 0
					LG2.ox, LG2.oy, LG2.oz, LG2.scale = pos.x, pos.y, pos.z, sc
					n = n + 1
					layers[n] = LG2
				end

				LG1.clip, LG1.t, LG1.w, LG1.parts = garde, tg, wg, "upper"
				LG1.yaw, LG1.pitch = eye.y, eye.p
				n = n + 1
				layers[n] = LG1
			end

			 
			local gh = M.Clips.garde_haute
			local gw = gh and M.GuardWeight(w, now) * wg or 0

			if gw > 0 then
				LGH.clip, LGH.t, LGH.w, LGH.parts = gh, now, gw, "upper"
				LGH.yaw, LGH.pitch = eye.y, eye.p
				n = n + 1
				layers[n] = LGH
			end

			 
			 
			 
			 
			 
			local chName = M.ChargeClip[w.GetChargeKind and w:GetChargeKind() or 1]
			local chc = chName and M.Clips[chName]
			local cAt = w.GetChargeAt and w:GetChargeAt() or 0

			if chc and cAt > 0 then
				local _, ct = M.Charging(w, now)
				local cw

				if ct then
					cw = Clamp(ct / CHARGE_IN, 0, 1)
				else
					local ended = w:GetChargeEnd()
					ct = ended - cAt
					cw = ct > 0 and 1 - Clamp((now - ended) / CHARGE_OUT, 0, 1) or 0
				end

				if cw > 0 then
					 
					 
					local moving = ply:GetVelocity():Length2D() > 40 or not ply:OnGround() or ply:Crouching()
					LCH.clip, LCH.t, LCH.w = chc, ct, cw * cw * (3 - 2 * cw) * wg
					LCH.parts = moving and "upper" or "full"
					LCH.yaw, LCH.pitch = eye.y, eye.p
					LCH.ox, LCH.oy, LCH.oz, LCH.scale = pos.x, pos.y, pos.z, sc
					n = n + 1
					layers[n] = LCH
				end
			end

			local def, mt, mclip = M.CurrentMove(ply, now)

			if def then
				LMV.clip, LMV.t = mclip, mt
				LMV.w = M.Fade(mt, mclip.dur, def.enter, def.exit)
				 
				 
				 
				local moving = ply:GetVelocity():Length2D() > 40 or not ply:OnGround() or ply:Crouching()
				LMV.parts = (mclip.kind == "full" and not (def.adaptive and moving)) and "full" or "upper"
				LMV.yaw, LMV.pitch = eye.y, eye.p
				LMV.ox, LMV.oy, LMV.oz, LMV.scale = pos.x, pos.y, pos.z, sc
				n = n + 1
				layers[n] = LMV
			end
		end
	end

	for i = n + 1, #layers do layers[i] = nil end

	local add
	local rclip, rt = M.ReactionState(ply, now)

	if rclip then
		LADD.clip, LADD.t, LADD.w = rclip, rt, 1
		add = LADD
	end

	if n == 0 and not add then return nil end

	return layers, add
end

