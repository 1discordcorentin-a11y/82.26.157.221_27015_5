-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_manual.lua
































local F = MRP_Fentanyl
local M, C = F.M, F.Man

 
 
local V = F.ManualView or {}
F.ManualView = V

local OVERLAY = "mrp_fentanyl.geste"

local FOV = 50                  
local MARGIN = 1.24             
local HULL = Vector(4, 4, 4)    
local NEAR = 0.45               
local SEND_EVERY = 1 / 15       
local KEEP_EVERY = 0.2          
local LEAVE_RETRY = 1.5         
local GIVE_UP = 2.5             
local REFRAME = 4               
local DRIFT, DRIFT_FOR = 0.3, 0.6    
local SWEEP = 0.08              
local SWAY = 0.7                

 
 
 

 
function F.ManualMine(e)
	return V.open == true and (e == nil or V.ent == e)
end

 
 
 
function F.ManualClose(instant)
	if IsValid(V.panel) then V.panel:Remove() end
	V.panel = nil

	if not V.open then return end
	V.open = false

	local lost = V.lost
	V.ent, V.S, V.W, V.cam, V.key, V.lost = nil, nil, nil, nil, nil, nil
	V.dragX, V.sweepX, V.notices = nil, nil, nil
	 
	V.backT = not instant and (RealTime() + MRP.Duration.Base) or nil

	if not lost and MRP.Cam and MRP.Cam.Active() then
		MRP.Cam.Release(instant and { instant = true } or { duration = MRP.Duration.Base })
	end

	if MRP.Overlay and MRP.Overlay.Has(OVERLAY) then MRP.Overlay.Leave(OVERLAY) end
end

 
F.ManualClose(true)

 
 
local function giveUp(st)
	V.leftEnt, V.leftT = st, RealTime() + LEAVE_RETRY

	net.Start("mrp_fentanyl.Leave")
	net.SendToServer()
end

 
local function leave()
	giveUp(V.ent)
	F.ManualClose(false)
end

 
 
 

local function add(out, st, x, y, z)
	out[#out + 1] = st:LocalToWorld(Vector(x, y, z))
end

 
local function box(out, st, c, hx, hy, h)
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			add(out, st, c.x + sx * hx, c.y + sy * hy, c.z)
			add(out, st, c.x + sx * hx, c.y + sy * hy, c.z + h)
		end
	end
end

 
local function doorParts(st)
	local anc = F.AnchorOf(st)
	local hinge = anc and anc.bones and anc.bones.door
	local handle = anc and anc.bones and anc.bones.handle
	local yaw

	for _, state in pairs(F.Motion(st, "door") or {}) do
		if istable(state) and state.ang then yaw = state.ang.y break end
	end

	if not (hinge and handle and yaw) then return nil end
	return hinge, handle, yaw
end

 
local function doorEdge(st, hinge, handle, yaw, f)
	local arm = Vector(handle.x - hinge.x, handle.y - hinge.y, 0)
	arm:Rotate(Angle(0, yaw * f, 0))
	return st:LocalToWorld(Vector(hinge.x + arm.x, hinge.y + arm.y, handle.z))
end






local function scene(st)
	local kind = st:GetAnimKind()
	local item = st:GetAnimEnt()
	if kind == F.A_NONE or not IsValid(item) then return nil end

	local G = F.Geom
	local out = {}
	local half = G.trayHalf()

	if kind == F.A_POUR then
		local sock = F.SocketFor(st, item.Kind)
		if not sock then return nil end

		local t = st:WorldToLocal(F.PourTarget(st, sock, item))
		local h = item:OBBMaxs().z
		local s = sock.side

		 
		 
		box(out, st, G.preLocal(st, sock, item), G.reach(item), G.halfWidth(item), h)
		box(out, st, Vector(t.x + s * (C.aimX[1] + C.aimX[2]) / 2, t.y, t.z - 3),
			(C.aimX[2] - C.aimX[1]) / 2, C.aimY[2], G.POUR_GAP + 3 + h * 0.85)
		return out, sock.focus
	end

	if st.Kind == "reactor" then
		local from, to, via = F.EjectPath(st, item)
		if not from then return nil end

		box(out, st, from, half.x, half.y, half.z)
		box(out, st, via, half.x, half.y, half.z)
		add(out, st, to.x, to.y, to.z)
		out[#out + 1] = F.Point(st, "spout")

		local anc = F.AnchorOf(st)
		local valve = anc and anc.bones and anc.bones.valve
		if valve then add(out, st, valve.x, valve.y, valve.z + 4) end
		return out, "drain"
	end

	if st.Kind == "dryer" then
		local slot = F.SlotLocal(st, st:GetAnimSlot())
		local outside = G.doorFront(st, item, slot)
		local mins, maxs = st:OBBMins(), st:OBBMaxs()

		box(out, st, outside, half.x, half.y, half.z)
		box(out, st, slot, half.x, half.y, half.z)
		 
		box(out, st, Vector(maxs.x, 0, F.SlotLocal(st, 1).z - 8), 0, math.max(-mins.y, maxs.y), maxs.z - F.SlotLocal(st, 1).z + 8)

		local hinge, handle, yaw = doorParts(st)
		if hinge then out[#out + 1] = doorEdge(st, hinge, handle, yaw, 1) end
		return out, "door"
	end

	if kind == F.A_BAG then
		local sock = F.SocketFor(st, item.Kind)
		if not sock then return nil end

		local dockL, outL = G.bagDockLocal(st, sock, item)
		box(out, st, dockL, G.reach(item), G.halfWidth(item), item:OBBMaxs().z)
		box(out, st, Vector(outL.x, outL.y, outL.z - 3), 4, 6.5, 12)
		add(out, st, dockL.x + sock.side * (G.reach(item) + 7), outL.y, outL.z + 6)
		return out, sock.focus
	end

	return nil
end

 
local function blocks(e)
	return not (e:IsPlayer() or e.MRPFentanylStation or e.MRPFentanylItem)
end

 
 
local function halfTans()
	local th = math.tan(math.rad(FOV) / 2) * 3 / 4
	return th * ScrW() / math.max(1, ScrH()), th
end

 
 
 
local function frame(me, st)
	local pts, name = scene(st)
	if not pts or #pts == 0 then return nil end

	 
	 
	local def = F.FocusDef(st, name)
	local dir = Vector(def and def.dir or Vector(0.85, 0.3, 0.42))
	dir:Rotate(st:GetAngles())
	dir:Normalize()

	local fwd = -dir
	local right = fwd:Cross(Vector(0, 0, 1))
	right:Normalize()
	local up = right:Cross(fwd)

	 
	local lo, hi = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	local seen = {}
	for i, p in ipairs(pts) do
		local v = Vector(p:Dot(right), p:Dot(up), p:Dot(fwd))
		seen[i] = v
		lo.x, lo.y, lo.z = math.min(lo.x, v.x), math.min(lo.y, v.y), math.min(lo.z, v.z)
		hi.x, hi.y, hi.z = math.max(hi.x, v.x), math.max(hi.y, v.y), math.max(hi.z, v.z)
	end

	local c = (lo + hi) / 2
	local center = right * c.x + up * c.y + fwd * c.z

	 
	local tw, th = halfTans()
	local dist = 0
	for _, v in ipairs(seen) do
		local depth = v.z - c.z
		dist = math.max(dist, math.abs(v.x - c.x) * MARGIN / tw - depth, math.abs(v.y - c.y) * MARGIN / th - depth)
	end
	dist = math.max(dist, 24)

	 
	 
	local eye = me:EyePos()
	local tr = util.TraceHull({
		start = eye, endpos = center - fwd * dist,
		mins = -HULL, maxs = HULL, mask = MASK_SOLID, filter = blocks,
	})

	local pos = tr.HitPos
	if tr.StartSolid or pos:Distance(center) < dist * NEAR then pos = eye end

	return pos, (center - pos):Angle()
end

 
 
 

local function setCam(pos, ang)
	local tw, th = halfTans()
	V.cam = { pos = pos, ang = ang, fwd = ang:Forward(), right = ang:Right(), up = ang:Up(), tw = tw, th = th }
end

 
local function project(p)
	local cam = V.cam
	local d = p - cam.pos
	local z = d:Dot(cam.fwd)
	if z < 1 then return nil end

	return ScrW() / 2 * (1 + d:Dot(cam.right) / (z * cam.tw)), ScrH() / 2 * (1 - d:Dot(cam.up) / (z * cam.th))
end

 
local function onPlane(x, y, origin, normal)
	local cam = V.cam
	local dir = cam.fwd + cam.right * ((x / ScrW() * 2 - 1) * cam.tw) + cam.up * ((1 - y / ScrH() * 2) * cam.th)
	dir:Normalize()

	local den = dir:Dot(normal)
	if math.abs(den) < 1e-4 then return nil end

	local t = (origin - cam.pos):Dot(normal) / den
	if t <= 0 then return nil end

	return cam.pos + dir * t
end










local function drag(want, path, held, pull)
	if not held then
		V.dragX = nil
		return want
	end

	if not V.dragX then
		V.dragX, V.dragY = V.mx, V.my
		return want
	end

	local dx, dy = V.mx - V.dragX, V.my - V.dragY
	V.dragX, V.dragY = V.mx, V.my
	if dx == 0 and dy == 0 then return want end

	if path then
		local E = 0.04
		local f = math.Clamp(want, 0, 1 - E)
		local x0, y0 = project(path(f))
		local x1, y1 = project(path(f + E))

		if x0 and x1 then
			local gx, gy = (x1 - x0) / E, (y1 - y0) / E
			local g2 = gx * gx + gy * gy
			 
			if g2 > 3600 then return math.Clamp(want + (dx * gx + dy * gy) / g2, 0, 1) end
		end
	end

	return math.Clamp(want + pull * dy / (ScrH() * 0.35), 0, 1)
end

 
 
 

local Hand = {}

Hand[F.A_POUR] = function(st, item, S, W, held)
	local sock = F.SocketFor(st, item.Kind)
	if not sock then return end

	W.c = held and 1 or 0

	local target = F.PourTarget(st, sock, item)
	local hit = onPlane(V.mx, V.my, target, Vector(0, 0, 1))
	if not hit then return end

	local l, t = st:WorldToLocal(hit), st:WorldToLocal(target)
	local ax, ay = (l.x - t.x) * sock.side, l.y - t.y

	 
	 
	local spec = F.Pours[item.Kind]
	local amp = SWAY * (spec and spec.sway or 1) * (sock.radius or C.radius) * F.ManFlow(S.c)
	if amp > 0 then
		local at = RealTime() + V.seed
		ax = ax + amp * (0.6 * math.sin(2.6 * at) + 0.4 * math.sin(5.3 * at + 1.7))
		ay = ay + amp * (0.6 * math.sin(2.1 * at + 0.9) + 0.4 * math.sin(4.7 * at + 2.3))
	end

	W.a, W.b = F.ManAimTo(ax, ay)
end

Hand[F.A_DRAIN] = function(_, _, _, W, held)
	W.c = held and 1 or 0
end

Hand[F.A_INSERT] = function(st, item, S, W, held)
	if S.step == M.SLIDE then
		local slot = F.SlotLocal(st, st:GetAnimSlot())
		local outside = F.Geom.doorFront(st, item, slot)
		W.b = drag(W.b, function(f) return st:LocalToWorld(LerpVector(f, outside, slot)) end, held, -1)
		return
	end

	local hinge, handle, yaw = doorParts(st)
	W.a = drag(W.a, hinge and function(f) return doorEdge(st, hinge, handle, yaw, f) end or nil, held, 1)
end

Hand[F.A_EJECT] = function(st, item, S, W, held)
	if st.Kind == "reactor" then
		local from, _, via = F.EjectPath(st, item)
		W.a = drag(W.a, from and function(f) return st:LocalToWorld(LerpVector(f, from, via)) end or nil, held, 1)
		return
	end

	if S.step == M.SLIDE then
		local slot = F.SlotLocal(st, st:GetAnimSlot())
		local outside = F.Geom.doorFront(st, item, slot)
		W.b = drag(W.b, function(f) return st:LocalToWorld(LerpVector(f, slot, outside)) end, held, 1)
		return
	end

	local hinge, handle, yaw = doorParts(st)
	W.a = drag(W.a, hinge and function(f) return doorEdge(st, hinge, handle, yaw, f) end or nil, held, 1)
end

local probe = {}

Hand[F.A_BAG] = function(st, item, S, W, held)
	if S.step == M.TAKE then
		 
		W.a = drag(W.a, function(f)
			probe.step, probe.a = M.TAKE, f
			local _, _, info = F.ManualPose(st, item, F.A_BAG, probe)
			return info.bagPos
		end, held, -1)
	elseif S.step == M.ZIP then
		 
		probe.step, probe.a, probe.b, probe.amount = M.ZIP, 1, 0, 1
		local _, _, info = F.ManualPose(st, item, F.A_BAG, probe)
		local along = st:GetForward()
		W.b = drag(W.b, info.bagPos and function(f) return info.bagPos + along * ((f - 0.5) * 8) end or nil, held, 1)
	else
		 
		if not held then
			V.sweepX = nil
		elseif not V.sweepX then
			V.sweepX, V.sweepY, V.swept = V.mx, V.my, false
		elseif not V.swept then
			local dx, dy = V.mx - V.sweepX, V.my - V.sweepY
			local need = ScrH() * SWEEP
			if dx * dx + dy * dy >= need * need then
				V.swept = true
				return true
			end
		end
	end
end

local function send(st, W, sweep, now)
	if not sweep then
		if now < V.sendT then return end

		local still = math.abs(W.a - V.sa) < 0.002 and math.abs(W.b - V.sb) < 0.002 and math.abs(W.c - V.sc) < 0.002
		if still and now < V.keepT then return end
	end

	V.sendT, V.keepT = now + SEND_EVERY, now + KEEP_EVERY
	V.sa, V.sb, V.sc = W.a, W.b, W.c

	 
	net.Start("mrp_fentanyl.Ctl", not sweep)
		net.WriteEntity(st)
		net.WriteUInt(math.floor(math.Clamp(W.a, 0, 1) * 1023 + 0.5), 10)
		net.WriteUInt(math.floor(math.Clamp(W.b, 0, 1) * 1023 + 0.5), 10)
		net.WriteUInt(math.floor(math.Clamp(W.c, 0, 1) * 1023 + 0.5), 10)
		net.WriteBool(sweep == true)
	net.SendToServer()
end






local function tick(st, now)
	local kind, item = st:GetAnimKind(), st:GetAnimEnt()
	local S, W = V.S, V.W

	if kind == F.A_NONE or not IsValid(item) or not st:GetNW2Bool(F.NW_MAN, false) then
		 
		S.live = false
		V.key, V.dragX, V.sweepX = nil, nil, nil
		return
	end

	local step = st:GetNW2Int(F.NW_MSTEP, 1)
	local na, nb, nc = st:GetNW2Float(F.NW_MA, 0), st:GetNW2Float(F.NW_MB, 0), st:GetNW2Float(F.NW_MC, 0)
	local key = kind * 4096 + item:EntIndex()

	if V.key ~= key then
		V.key = key
		S.a, S.b, S.c = na, nb, nc
		W.a, W.b, W.c = na, nb, nc
		V.dragX, V.sweepX, V.driftT = nil, nil, nil
	end

	if S.step ~= step then
		 
		 
		if kind == F.A_INSERT and step == M.CLOSE then W.a = 1 end
		if step == M.SLIDE then W.b = 0 end
		if kind == F.A_BAG and step == M.ZIP then W.b, S.b = 0, 0 end
		V.dragX, V.sweepX = nil, nil
	end

	S.kind, S.skind, S.step, S.live = kind, st.Kind, step, true
	S.amount, S.spill = st:GetNW2Float(F.NW_MAMT, 0), st:GetNW2Float(F.NW_MSPILL, 0)

	 
	local held = now >= V.readyT and input.IsMouseDown(MOUSE_LEFT)
	local sweep = false

	if now >= V.readyT then
		local hand = Hand[kind]
		if hand then sweep = hand(st, item, S, W, held) == true end
	end

	F.ManApply(S, W.a, W.b, W.c, math.min(FrameTime(), 0.1))

	 
	 
	if math.abs(S.a - na) + math.abs(S.b - nb) + math.abs(S.c - nc) > DRIFT then
		V.driftT = V.driftT or now
		if now - V.driftT > DRIFT_FOR then
			S.a, S.b, S.c = na, nb, nc
			V.driftT = nil
		end
	else
		V.driftT = nil
	end

	send(st, W, sweep, now)
end

 
 
 
 
 
function F.ManualState(e)
	if e:GetAnimKind() == F.A_NONE or not e:GetNW2Bool(F.NW_MAN, false) then return nil end

	if V.open and V.ent == e and V.S and V.S.live then return V.S end

	local now = RealTime()
	local kind, item = e:GetAnimKind(), e:GetAnimEnt()
	local a, b, c = e:GetNW2Float(F.NW_MA, 0), e:GetNW2Float(F.NW_MB, 0), e:GetNW2Float(F.NW_MC, 0)
	local R = e.mrpHand

	if not R or R.kind ~= kind or R.item ~= item or now - R.t > 0.5 then
		R = { kind = kind, item = item, a = a, b = b, c = c }
		e.mrpHand = R
	else
		local k = math.min(1, (now - R.t) * 14)
		R.a, R.b, R.c = R.a + (a - R.a) * k, R.b + (b - R.b) * k, R.c + (c - R.c) * k
	end

	R.t = now
	R.skind, R.step = e.Kind, e:GetNW2Int(F.NW_MSTEP, 1)
	R.amount, R.spill = e:GetNW2Float(F.NW_MAMT, 0), e:GetNW2Float(F.NW_MSPILL, 0)
	return R
end

 
 
 

local function unfit(me)
	return not me:Alive() or me:InVehicle() or me:GetObserverMode() ~= OBS_MODE_NONE
		or GetViewEntity() ~= me or F.InOverdose(me)
		or (MRP_Medic ~= nil and MRP_Medic.IsDown ~= nil and MRP_Medic.IsDown(me) == true)
end

 
local function foreign()
	for _, name in ipairs(MRP.Overlay.List()) do
		if name ~= OVERLAY then return true end
	end

	return MRP.Screen ~= nil and MRP.Screen.Focused ~= nil and MRP.Screen.Focused() == true
end

local function jumpKey()
	local key = input.GetKeyCode(input.LookupBinding("+jump") or "SPACE")
	if not key or key <= 0 then key = KEY_SPACE end
	return key
end

local paint    

local function open(me, st, pos, ang)
	V.open, V.ent, V.lost, V.backT = true, st, nil, nil
	V.S = { a = 0, b = 0, c = 0, amount = 0, spill = 0, live = false }
	V.W = { a = 0, b = 0, c = 0 }
	V.key, V.dragX, V.sweepX, V.driftT = nil, nil, nil, nil
	V.sendT, V.keepT, V.sa, V.sb, V.sc = 0, 0, -1, -1, -1
	V.openT = RealTime()
	V.readyT = V.openT + MRP.Duration.Slow + 0.05
	V.seed = math.Rand(0, 60)
	V.eyes = me:EyeAngles()
	V.stPos, V.stAng, V.frameT = st:GetPos(), st:GetAngles(), V.openT + 0.5
	V.mx, V.my = ScrW() / 2, ScrH() / 2
	V.notices = {}
	setCam(pos, ang)

	 
	local serial = (V.serial or 0) + 1
	V.serial = serial
	local function gone()
		if V.open and V.serial == serial then V.lost = true end
	end

	 
	 
	MRP.Cam.Take({ pos = me:EyePos(), ang = V.eyes, fov = me:GetFOV(), duration = 0, drawviewer = false, onRelease = gone })
	MRP.Cam.MoveTo({ pos = pos, ang = ang, fov = FOV, duration = MRP.Duration.Slow })
	MRP.Overlay.Enter(OVERLAY)

	 
	local pnl = vgui.Create("DPanel")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:MakePopup()
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetCursor("blank")
	pnl.Paint = function(_, w, h) paint(w, h) end
	pnl.OnMousePressed = function(_, code)
		if code == MOUSE_RIGHT then leave() end
	end
	V.panel = pnl

	 
	V.jump, V.armed = jumpKey(), false
end

hook.Add("Think", "MRP_Fentanyl.Manual", function()
	local me = LocalPlayer()
	 
	if not IsValid(me) or not MRP.Cam or not MRP.Overlay then return end

	local now = RealTime()
	local st = me:GetNW2Entity(F.NW_MANUAL)

	if V.open then
		 
		if V.lost or not MRP.Cam.Active() then
			V.lost = true
			F.ManualClose(true)
			return
		end

		 
		 
		if unfit(me) or not IsValid(V.ent) or not MRP.Overlay.Has(OVERLAY) or not IsValid(V.panel) then
			F.ManualClose(true)
			return
		end
		if st ~= V.ent then
			F.ManualClose(false)
			return
		end
		if foreign() then return leave() end

		 
		local down = input.IsKeyDown(V.jump)
		if not down then
			V.armed = true
		elseif V.armed then
			return leave()
		end

		V.mx, V.my = input.GetCursorPos()

		 
		if now >= V.frameT then
			V.frameT = now + 0.25
			if st:GetPos():DistToSqr(V.stPos) > REFRAME * REFRAME or math.abs(math.AngleDifference(st:GetAngles().y, V.stAng.y)) > 6 then
				local pos, ang = frame(me, st)
				if pos then
					V.stPos, V.stAng = st:GetPos(), st:GetAngles()
					V.readyT = now + MRP.Duration.Slow + 0.05
					setCam(pos, ang)
					MRP.Cam.MoveTo({ pos = pos, ang = ang, duration = MRP.Duration.Slow })
				end
			end
		end

		tick(st, now)
		return
	end

	if not IsValid(st) then
		V.leftEnt, V.waitT = nil, nil
		return
	end

	 
	 
	if V.leftEnt == st then
		if now >= V.leftT then giveUp(st) end
		return
	end
	V.leftEnt = nil

	 
	if F.FocusActive and F.FocusActive() then F.FocusClose(true) end

	V.waitT = V.waitT or now

	local pos, ang
	if not unfit(me) and not MRP.Cam.Active() and not MRP.Overlay.Active() and not vgui.CursorVisible() and not gui.IsGameUIVisible() then
		pos, ang = frame(me, st)
	end

	if pos then
		V.waitT = nil
		open(me, st, pos, ang)
	elseif now - V.waitT > GIVE_UP then
		 
		 
		V.waitT = nil
		giveUp(st)
	end
end)

 
 
 

hook.Add("CreateMove", "MRP_Fentanyl.Manual", function(cmd)
	if not V.open then return end

	cmd:ClearMovement()
	cmd:ClearButtons()
	if V.eyes then cmd:SetViewAngles(V.eyes) end
end)

 
hook.Add("OnPauseMenuShow", "MRP_Fentanyl.Manual", function()
	if not V.open then return end

	leave()
	return false
end)

hook.Add("PlayerBindPress", "MRP_Fentanyl.Manual", function(_, bind)
	if not V.open then return end

	bind = string.lower(bind or "")
	if bind == "invnext" or bind == "invprev" or bind == "lastinv" or string.sub(bind, 1, 4) == "slot" then return true end
end)

hook.Add("MRP.WeaponSelectBlocked", "MRP_Fentanyl.Manual", function()
	if V.open then return true end
end)

local function away()
	return V.open == true or (V.backT ~= nil and RealTime() < V.backT)
end

hook.Add("PreDrawViewModel", "MRP_Fentanyl.Manual", function()
	if away() then return true end
end)

hook.Add("PreDrawPlayerHands", "MRP_Fentanyl.Manual", function()
	if away() then return true end
end)

 
 
 

local CLICK = "CLIC GAUCHE"

local POURS = {
	crate = "Versez les précurseurs", solvent = "Versez le solvant",
	binder = "Versez le liant", powder = "Versez la poudre", drytray = "Versez le plateau dans le bocal",
}

 
local function trayRank(st, pulled)
	local left = st:GetSolv()
	if left > (V.drainLeft or 0) or V.drainOf ~= st then V.drainTotal = left end
	V.drainLeft, V.drainOf = left, st

	local total = math.max(V.drainTotal or 0, left, 1)
	V.drainTotal = total
	 
	return math.Clamp(total - left + (pulled and 0 or 1), 1, total), total
end

 
 
 
local function says(st, S)
	local kind = S.kind
	local item = st:GetAnimEnt()
	local ik = IsValid(item) and item.Kind or nil

	if kind == F.A_POUR then
		local total = S.amount + S.spill
		local detail

		if st.Kind == "reactor" then
			local n = ik == "crate" and st:GetPrec() or st:GetSolv()
			detail = ("charge %d/%d"):format(math.min(n + 1, F.MaxCharges), F.MaxCharges)
		elseif st.Kind == "scale" then
			detail = "dans le bocal de la balance"
		else
			detail = "dans la trémie"
		end

		if S.spill > 0.02 then detail = detail .. (", %d %% à côté"):format(math.floor(S.spill * 100 + 0.5)) end
		if total >= 1 then return "Versé", detail, 1, nil, {} end

		return POURS[ik] or "Versez", detail, total, nil, {
			{ CLICK, "maintenu : incliner et verser" },
			{ "SOURIS", "garder le filet dans la bouche" },
		}
	end

	if kind == F.A_DRAIN then
		local rank, total = trayRank(st, false)
		local detail = ("bac %d/%d"):format(rank, total)

		if S.spill >= C.over then
			return "Le bac a débordé", detail, 1, nil, {}
		elseif S.amount >= 1 then
			return "Refermez : le bac déborde", detail, 1, C.full, { { CLICK, "relâchez pour fermer la vanne" } }
		elseif S.amount >= C.full then
			return "Bac plein : refermez la vanne", detail, S.amount, C.full, { { CLICK, "relâchez pour fermer la vanne" } }
		end

		return "Ouvrez la vanne", detail, S.amount, C.full, {
			{ CLICK, "maintenu : la vanne s'ouvre" },
			{ "RELÂCHER", "quand le bac est plein" },
		}
	end

	if kind == F.A_EJECT and st.Kind == "reactor" then
		local rank, total = trayRank(st, true)
		return "Sortez le bac", ("bac %d/%d"):format(rank, total), S.a, nil, { { CLICK, "maintenu : tirez le bac à vous" } }
	end

	if kind == F.A_INSERT or kind == F.A_EJECT then
		local detail = ("étage %d"):format(st:GetAnimSlot())
		local out = kind == F.A_EJECT

		if S.step == M.OPEN then
			return "Ouvrez la porte de l'étuve", detail, S.a, nil, { { CLICK, "maintenu : tirez la porte à vous" } }
		elseif S.step == M.SLIDE then
			if out then return "Sortez le plateau sec", detail, S.b, nil, { { CLICK, "maintenu : tirez le plateau à vous" } } end
			return "Enfournez le bac", detail, S.b, nil, { { CLICK, "maintenu : poussez le bac sur la grille" } }
		end

		return "Refermez la porte", detail, 1 - S.a, nil, { { CLICK, "maintenu : repoussez la porte" } }
	end

	if kind == F.A_BAG then
		local units = F.PillsPerJar(st:GetDose())
		local detail = ("%d/%d cachets"):format(math.floor(units * math.min(1, S.amount) + 0.5), units)

		if S.step == M.TAKE then
			return "Sortez un sachet de la boîte", detail, S.a, nil, { { CLICK, "maintenu : tirez le sachet vers le bac" } }
		elseif S.step == M.SCOOP then
			return "Remplissez le sachet", detail, S.amount, nil, { { CLICK, "maintenu : balayez les cachets, une poignée par geste" } }
		end

		return "Fermez le sachet", detail, S.b, nil, { { CLICK, "maintenu : glissez le long de la fermeture" } }
	end
end

 
 
 
 
 
 
 

local TOP, BOTTOM = 30, 27
local GAUGE_W, GAUGE_H = 300, 7

local function exitKey()
	return MRP.Upper(MRP.Keys.Bind("+jump"))
end

local function card(x, y, w, h)
	local r = MRP.SH(MRP.Radius.LG)
	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
end

local TONE = { success = "Success", danger = "Danger", warning = "Warning", brand = "Primary", info = "Info" }

 
 
 
 
local function remember(data, kind, life)
	if not V.open or not V.notices then return end

	local text = data
	if istable(data) then
		text = data.text or data.title
		kind, life = data.kind or kind, data.life or life
	end
	text = tostring(text or "")
	if text == "" then return end

	for _, n in ipairs(V.notices) do
		if n.text == text then
			n.born = RealTime()
			return
		end
	end

	table.insert(V.notices, 1, { text = text, kind = kind or "info", born = RealTime(), life = math.Clamp(tonumber(life) or 4, 2, 8) })
	while #V.notices > 3 do table.remove(V.notices) end
end

if MRP.Notify and MRP.Notify ~= F.ManualNotify then
	local inner = MRP.Notify
	F.ManualNotify = function(data, kind, life, ...)
		remember(data, kind, life)
		return inner(data, kind, life, ...)
	end
	MRP.Notify = F.ManualNotify
end

local function notices(w, y)
	local now = RealTime()
	local font = MRP.Font.HudStrong

	for i = #V.notices, 1, -1 do
		if now - V.notices[i].born > V.notices[i].life then table.remove(V.notices, i) end
	end

	for _, n in ipairs(V.notices) do
		local age = now - n.born
		local tw = MRP.TextWidth(n.text, font)
		local pad, dot, gap = MRP.SH(13), MRP.SH(7), MRP.SH(8)
		local bw, bh = pad + dot + gap + tw + pad, MRP.SH(36)
		local x = (w - bw) / 2

		surface.SetAlphaMultiplier(math.Clamp(math.min(age / 0.15, (n.life - age) / 0.4), 0, 1))
		card(x, y, bw, bh)
		MRP.Draw.Circle(x + pad + dot / 2, y + bh / 2, dot / 2, MRP.Color[TONE[n.kind] or "Primary"] or MRP.Color.Primary)
		MRP.Draw.Text(n.text, font, x + pad + dot + gap, y + bh / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)

		y = y + bh + MRP.SH(6)
	end
end

 
local function target(st, S)
	if S.kind ~= F.A_POUR then return end

	local item = st:GetAnimEnt()
	if not IsValid(item) then return end

	local _, _, info = F.ManualPose(st, item, F.A_POUR, S)
	if not info.aim then return end

	local cx, cy = project(info.aim)
	local ex = project(info.aim + V.cam.right * info.radius)
	if not cx or not ex then return end

	local flowing = info.pouring == true
	local col = (flowing and not info.hit) and MRP.Color.Warning or MRP.Color.Success
	local r = math.max(MRP.SH(6), math.abs(ex - cx))
	MRP.Draw.Arc(cx, cy, r, MRP.SH(flowing and 3 or 2), 0, 360, col)

	local lx, ly = project(info.land)
	if lx then MRP.Draw.Circle(lx, ly, MRP.SH(flowing and 5 or 4), info.hit and MRP.Color.OverlayText or MRP.Color.Warning) end
end

paint = function(w, h)
	local st, S = V.ent, V.S
	if not V.open or not IsValid(st) or not S or not V.cam then return end

	local pad, gap, sep = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS), MRP.SH(MRP.Space.SM)
	local alpha = math.Clamp((RealTime() - V.openT) / MRP.Duration.Base, 0, 1)

	local title, detail, frac, mark, keys
	if S.live then
		title, detail, frac, mark, keys = says(st, S)
		V.said = { title, detail }
	elseif V.said then
		 
		title, detail, frac, keys = V.said[1], V.said[2], 1, {}
	end

	surface.SetAlphaMultiplier(alpha)

	if S.live and RealTime() >= V.readyT then target(st, S) end

	local cy = MRP.SH(TOP)
	local ch = 0

	if title then
		local titleFont, detailFont = MRP.Font.HudTitle, MRP.Font.HudText
		local tw = MRP.TextWidth(title, titleFont)
		local dw = 0
		if detail then
			detail = MRP.Truncate("- " .. detail, detailFont, math.max(0, w * 0.6 - tw - sep))
			dw = sep + MRP.TextWidth(detail, detailFont)
		end

		local lineH = MRP.LineHeight("HudTitle", 1.2)
		local barH = MRP.SH(GAUGE_H)
		local inner = math.max(tw + dw, MRP.SH(GAUGE_W))
		local cw = inner + pad * 2
		ch = pad * 2 + lineH + (frac and (gap + barH) or 0)
		local cx = (w - cw) / 2

		card(cx, cy, cw, ch)

		local tx, ty = cx + (cw - tw - dw) / 2, cy + pad + lineH / 2
		MRP.Draw.Text(title, titleFont, tx, ty, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if detail then
			MRP.Draw.Text(detail, detailFont, tx + tw + sep, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if frac then
			local bx, by = cx + pad, cy + pad + lineH + gap
			MRP.Draw.RoundedBox(bx, by, inner, barH, barH / 2, MRP.Color.OverlayTrack)
			MRP.Draw.GradientRounded(bx, by, math.max(inner * math.Clamp(frac, 0, 1), barH), barH, barH / 2, MRP.Grad.Ruban, 0)
			 
			if mark then
				local mw = math.max(2, MRP.SH(3))
				MRP.Draw.RoundedBox(bx + inner * mark - mw / 2, by - MRP.SH(3), mw, barH + MRP.SH(6), mw / 2, MRP.Color.OverlayText)
			end
		end
	end

	notices(w, cy + ch + MRP.SH(10))

	 
	keys = keys or {}
	keys[#keys + 1] = { exitKey(), "lâcher" }

	local keyFont, hintFont = MRP.Font.HudMicro, MRP.Font.HudText
	local kh = MRP.LineHeight("HudMicro", 1.5)
	local total = pad
	local parts = {}
	for i, k in ipairs(keys) do
		local kw = MRP.TextWidth(k[1], keyFont) + gap * 2
		local tw = MRP.TextWidth(k[2], hintFont)
		parts[i] = { kw = kw, tw = tw }
		total = total + kw + gap + tw + (i < #keys and sep * 2 or 0)
	end
	total = total + pad

	local bh = kh + gap * 2
	local bx, by = (w - total) / 2, h - bh - MRP.SH(BOTTOM)
	card(bx, by, total, bh)

	local x, my = bx + pad, by + bh / 2
	for i, k in ipairs(keys) do
		local p = parts[i]
		MRP.Draw.RoundedBox(x, my - kh / 2, p.kw, kh, MRP.SH(MRP.Radius.SM), MRP.Color.OverlayRaise)
		MRP.Draw.Text(k[1], keyFont, x + p.kw / 2, my, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(k[2], hintFont, x + p.kw + gap, my, i == #keys and MRP.Color.OverlayMuted or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + p.kw + gap + p.tw + sep * 2
	end

	 
	local held = input.IsMouseDown(MOUSE_LEFT)
	local r = MRP.SH(held and 6 or 8)
	MRP.Draw.Circle(V.mx, V.my, r + MRP.SH(2), MRP.Color.OverlayBg)
	MRP.Draw.Circle(V.mx, V.my, r, MRP.Color.Primary)

	surface.SetAlphaMultiplier(1)
end

