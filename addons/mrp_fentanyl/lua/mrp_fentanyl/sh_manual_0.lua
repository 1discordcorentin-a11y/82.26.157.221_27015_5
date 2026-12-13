-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_manual.lua


































local F = MRP_Fentanyl

 
F.M = {
	POUR = 1,
	FILL = 1,
	OPEN = 1, SLIDE = 2, CLOSE = 3,
	TAKE = 1, SCOOP = 2, ZIP = 3,
}

local M = F.M

 
F.Man = {
	 
	 
	aimX = { -5, 9 },
	aimY = { -9, 9 },
	radius = 3.4,       

	slideEnd = 0.5,     
	flowFrom = 0.55,    
	flowMin  = 0.35,    

	full = 0.92,        
	over = 0.4,         
	done = 0.97,        
	doorOpen = 0.9,     
	doorShut = 0.06,    

	handful = 10,       
	sweepEvery = 0.22,  
	idle = 30,          

	 
	rates = {
		aim = 4, tiltUp = 1 / 0.9, tiltDown = 1 / 0.3,
		valve = 1 / 0.3, door = 1 / 0.35, slide = 1 / 0.3, bag = 1 / 0.25, zip = 1 / 0.2,
	},
}

local C = F.Man

 
C.restA = -C.aimX[1] / (C.aimX[2] - C.aimX[1])
C.restB = -C.aimY[1] / (C.aimY[2] - C.aimY[1])

 
function F.ManAim(a, b)
	return C.aimX[1] + (a or C.restA) * (C.aimX[2] - C.aimX[1]), C.aimY[1] + (b or C.restB) * (C.aimY[2] - C.aimY[1])
end

 
function F.ManAimTo(x, y)
	return math.Clamp((x - C.aimX[1]) / (C.aimX[2] - C.aimX[1]), 0, 1), math.Clamp((y - C.aimY[1]) / (C.aimY[2] - C.aimY[1]), 0, 1)
end

 
function F.ManFlow(c)
	c = c or 0
	if c < C.flowFrom then return 0 end
	return C.flowMin + (1 - C.flowMin) * (c - C.flowFrom) / (1 - C.flowFrom)
end

 
function F.ManRadius(station, item)
	local sock = IsValid(item) and F.SocketFor(station, item.Kind) or nil
	return sock and sock.radius or C.radius
end

 
function F.ManHandful(station)
	return C.handful / math.max(1, F.PillsPerJar(station:GetDose()))
end

local function slew(cur, want, up, down, dt)
	want = math.Clamp(tonumber(want) or cur, 0, 1)
	if want > cur then return math.min(want, cur + up * dt) end
	return math.max(want, cur - down * dt)
end










function F.ManApply(S, wa, wb, wc, dt)
	local R = C.rates
	local k = S.kind

	if k == F.A_POUR then
		 
		if (S.amount or 0) + (S.spill or 0) >= 1 then wa, wb, wc = C.restA, C.restB, 0 end
		S.a = slew(S.a, wa, R.aim, R.aim, dt)
		S.b = slew(S.b, wb, R.aim, R.aim, dt)
		S.c = slew(S.c, wc, R.tiltUp, R.tiltDown, dt)
	elseif k == F.A_DRAIN then
		 
		if (S.spill or 0) >= C.over then wc = 0 end
		S.c = slew(S.c, wc, R.valve, R.valve, dt)
	elseif k == F.A_EJECT and S.skind == "reactor" then
		S.a = slew(S.a, wa, R.slide, R.slide, dt)
	elseif k == F.A_INSERT or k == F.A_EJECT then
		if S.step == M.OPEN then
			S.a = slew(S.a, wa, R.door, R.door, dt)
		elseif S.step == M.SLIDE then
			S.a = slew(S.a, 1, R.door, R.door, dt)
			S.b = slew(S.b, wb, R.slide, R.slide, dt)
		else
			S.b = 1
			S.a = slew(S.a, wa, R.door, R.door, dt)
		end
	elseif k == F.A_BAG then
		if S.step == M.TAKE then
			S.a = slew(S.a, wa, R.bag, R.bag, dt)
		else
			S.a = 1
			if S.step == M.ZIP then S.b = slew(S.b, wb, R.zip, R.zip, dt) end
		end
	end
end

 
function F.IsManual(station)
	return station:GetAnimKind() ~= F.A_NONE and station:GetNW2Bool(F.NW_MAN, false) == true
end

 
 
 

local function pourPose(station, item, S, info)
	local G = F.Geom
	local sock = F.SocketFor(station, item.Kind)
	if not sock then return item:GetPos(), item:GetAngles(), info end

	local spec = F.Pours[item.Kind]
	local s = sock.side
	local full = spec and spec.tilt or 110
	local yaw = s > 0 and 180 or 0

	local function tilted(deg) return station:LocalToWorldAngles(Angle(deg, yaw, 0)) end

	local target = F.PourTarget(station, sock, item)
	local mouth = F.PointLocal(item, "mouth")
	local pre = station:LocalToWorld(G.preLocal(station, sock, item))

	 
	 
	 
	local mouthUp = LocalToWorld(mouth, angle_zero, pre, tilted(0))
	local mouthPour = target + Vector(0, 0, G.POUR_GAP)

	local c = math.Clamp(S.c or 0, 0, 1)
	local ax, ay = F.ManAim(S.a, S.b)
	local off = Vector(s * ax, ay, 0)
	off:Rotate(station:GetAngles())

	local ang = tilted(full * c)
	local m = Vector(mouth)
	m:Rotate(ang)

	local at = LerpVector(F.Ease(c / C.slideEnd), mouthUp, mouthPour) + off
	local land = Vector(at.x, at.y, target.z)
	local dx, dy = land.x - target.x, land.y - target.y
	local radius = sock.radius or C.radius
	local total = (S.amount or 0) + (S.spill or 0)

	info.hit = dx * dx + dy * dy <= radius * radius
	info.rate = total < 1 and F.ManFlow(c) or 0
	info.pouring = info.rate > 0
	info.pour = math.min(1, total)
	info.fill = math.min(1, S.amount or 0)
	info.lid = 1
	info.mouth = at
	info.land = land
	info.aim = target
	info.radius = radius

	 
	if info.hit then
		info.target = target
	else
		local l = station:WorldToLocal(land)
		info.target = station:LocalToWorld(Vector(l.x, l.y, G.GROUND))
	end

	return at - m, ang, info
end

local function drainPose(station, item, S, info)
	local from = F.EjectPath(station, item)
	if not from then return item:GetPos(), item:GetAngles(), info end

	local pos = station:LocalToWorld(from)
	local v = math.Clamp(S.c or 0, 0, 1)

	info.valve = v
	info.rate = v
	info.pouring = v > 0.05
	info.pour = math.min(1, S.amount or 0)
	info.over = (S.amount or 0) >= 1 and info.pouring
	info.mouth = F.Point(station, "spout")
	info.target = pos
	return pos, station:GetAngles(), info
end

local function pullPose(station, item, S, info)
	local from, _, via = F.EjectPath(station, item)
	if not from then return item:GetPos(), item:GetAngles(), info end

	info.slide = math.Clamp(S.a or 0, 0, 1)
	return station:LocalToWorld(LerpVector(info.slide, from, via)), station:GetAngles(), info
end

local function dryerPose(station, item, S, info, out)
	local G = F.Geom
	local slot = F.SlotLocal(station, station:GetAnimSlot())
	local outside = station:LocalToWorld(G.doorFront(station, item, slot))
	local inside = station:LocalToWorld(slot)

	info.door = math.Clamp(S.a or 0, 0, 1)
	 
	info.handle = math.Clamp(info.door / 0.12, 0, 1)
	info.slide = math.Clamp(S.b or 0, 0, 1)

	local pos = out and LerpVector(info.slide, inside, outside) or LerpVector(info.slide, outside, inside)
	return pos, station:LocalToWorldAngles(Angle(0, F.DryerTrayYaw, 0)), info
end

local BAG_PHASE = { [M.TAKE] = "bagOut", [M.SCOOP] = "fill", [M.ZIP] = "zip" }

local function bagPose(station, box, S, info)
	local step = S.step or M.TAKE

	return F.BagLayout(station, box, {
		dock = 1,
		bagOut = step == M.TAKE and math.Clamp(S.a or 0, 0, 1) or 1,
		fill = step ~= M.TAKE and math.min(1, S.amount or 0) or 0,
		zip = step == M.ZIP and math.Clamp(S.b or 0, 0, 1) or 0,
		leave = 0,
		phase = BAG_PHASE[step] or "bagOut",
		bag = true,
		gone = false,
	}, info)
end












function F.ManualPose(station, item, kind, S)
	local info = { visible = true, door = 0, handle = 0, manual = true }
	if not IsValid(item) then return station:GetPos(), station:GetAngles(), info end

	if kind == F.A_POUR then return pourPose(station, item, S, info) end
	if kind == F.A_DRAIN then return drainPose(station, item, S, info) end
	if kind == F.A_INSERT then return dryerPose(station, item, S, info, false) end
	if kind == F.A_EJECT then
		if station.Kind == "reactor" then return pullPose(station, item, S, info) end
		return dryerPose(station, item, S, info, true)
	end
	if kind == F.A_BAG then return bagPose(station, item, S, info) end

	return item:GetPos(), item:GetAngles(), info
end

