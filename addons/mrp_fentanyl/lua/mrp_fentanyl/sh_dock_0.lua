-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_dock.lua

















local F = MRP_Fentanyl

 
 
 

 
function F.Anchor(kind)
	local key = F.ModelKey[kind or ""]
	return key and F.Anchors and F.Anchors[key] or nil
end

 
 
local function geom(ent)
	local model = ent:GetModel()
	local c = ent.mrpGeom

	if not c or c.model ~= model or c.kind ~= ent.Kind or c.src ~= F.Anchors then
		local kind = ent.Kind
		 
		 
		local v4 = kind ~= nil and F.Models[kind] ~= nil and string.lower(model or "") == F.Models[kind]

		c = {
			model = model, kind = kind, src = F.Anchors,
			v4 = v4, anchors = v4 and F.Anchor(kind) or false,
			att = {}, miss = {},
		}
		ent.mrpGeom = c
	end

	return c
end

 
function F.AnchorOf(ent)
	return geom(ent).anchors or nil
end

local function attachment(ent, c, name)
	local id = c.att[name]

	if id == nil then
		local now = CurTime()
		if (c.miss[name] or 0) > now then return nil end

		id = ent:LookupAttachment(name)
		if not id or id <= 0 then
			 
			c.miss[name] = now + 5
			return nil
		end

		c.att[name] = id
	end

	return ent:GetAttachment(id)
end

local function fallbackLocal(ent, c, name)
	local anc = c.anchors
	local v = anc and anc.attachments and anc.attachments[name]
	if v then return Vector(v), "anchor" end

	if c.v4 then
		local imposed = F.Imposed[F.ModelKey[ent.Kind] or ""]
		if imposed and imposed[name] then return Vector(imposed[name]), "imposed" end
	end

	return Vector(0, 0, ent:OBBMaxs().z), "top"
end

 
 
function F.PointLocal(ent, name)
	local c = geom(ent)
	local a = attachment(ent, c, name)
	if a then return ent:WorldToLocal(a.Pos), "attachment" end
	return fallbackLocal(ent, c, name)
end

 
function F.Point(ent, name)
	local c = geom(ent)
	local a = attachment(ent, c, name)
	if a then return a.Pos, "attachment" end

	local v, src = fallbackLocal(ent, c, name)
	return ent:LocalToWorld(v), src
end

 
 
function F.DirLocal(ent, name)
	local anc = geom(ent).anchors
	local d = anc and anc.dirs and anc.dirs[name]
	if d then return d:GetNormalized(), true end
	return Vector(0, 0, 1), false
end

 
function F.Dir(ent, name)
	local d, found = F.DirLocal(ent, name)
	d:Rotate(ent:GetAngles())
	return d, found
end

 
 
function F.Motion(ent, bone)
	local anc = geom(ent).anchors
	return anc and anc.motions and anc.motions[bone] or nil
end









function F.CourseGaps(key)
	local want, anc = F.Courses[key], F.Anchors and F.Anchors[key]
	local gaps = {}
	if not want or not anc then return gaps end

	for bone, spec in pairs(want) do
		local m = anc.motions and anc.motions[bone]

		if not m then
			gaps[#gaps + 1] = bone
		elseif spec == "spin" then
			if m.spin ~= "p" and m.spin ~= "y" and m.spin ~= "r" then gaps[#gaps + 1] = bone .. ".spin" end
		elseif spec.all then
			 
			for _, st in ipairs(spec) do
				if not istable(m[st]) then gaps[#gaps + 1] = bone .. "." .. st end
			end
		else
			local found = false
			for _, st in ipairs(spec) do
				local s = m[st]
				if istable(s) and (s.ang or s.pos) then found = true break end
			end
			if not found then gaps[#gaps + 1] = bone .. "." .. table.concat(spec, "|") end
		end
	end

	table.sort(gaps)
	return gaps
end

 
function F.FocusDef(ent, name)
	local anc = geom(ent).anchors
	return anc and anc.focus and anc.focus[name] or nil
end

 
function F.Display(ent)
	local anc = geom(ent).anchors
	return anc and anc.display or nil
end

 
 
 

local GROUND    = 0.5    
local POUR_GAP  = 3      
local POUR_BACK = 4      
local BAG_OVER  = 3.5    
local BAG_HAND  = 6      
local BAG_TILT  = -20    

 
local TRAY_HALF = Vector(7.9, 10.5, 4.2)

 
 
local GROUND_SIDE = { crate = -1, solvent = 1, binder = -1, bags = 1 }

 
local function reach(item)
	return math.max(math.abs(item:OBBMins().x), math.abs(item:OBBMaxs().x))
end

local function halfWidth(item)
	return math.max(math.abs(item:OBBMins().y), math.abs(item:OBBMaxs().y))
end

 
local function front(station, side)
	return side > 0 and station:OBBMaxs().x or -station:OBBMins().x
end

local function trayHalf()
	local a = F.Anchor("paste")
	return a and a.bounds and a.bounds.maxs or TRAY_HALF
end

 
function F.SocketFor(station, kind)
	for _, sock in ipairs(F.Sockets[station.Kind] or {}) do
		if sock.accepts[kind] then return sock end
	end
end

 
function F.PourTarget(station, sock, item)
	if sock.accepts[item.Kind] == "fill" then
		local jar = station:GetHeld()
		if IsValid(jar) then return (F.Point(jar, "mouth")) end
	end
	return (F.Point(station, sock.target))
end

 
function F.SeatLocal(station, sock)
	return (F.PointLocal(station, sock.target))
end

 
function F.FreeSlot(station)
	for i = 1, F.DryerSlots do
		if station:SlotState(i) == station.SLOT_FREE then return i end
	end
end

 
function F.SlotLocal(station, slot)
	slot = math.Clamp(math.floor(tonumber(slot) or 1), 1, F.DryerSlots)
	return (F.PointLocal(station, F.DryerSlotAttach[slot]))
end

 
 
 
local function doorFront(station, item, slot)
	local door = F.PointLocal(station, "door")
	local swing = station:OBBMaxs().y - station:OBBMins().y
	return Vector(door.x + swing + (IsValid(item) and reach(item) or trayHalf().x), slot.y, slot.z)
end

 
 
 
 
function F.DryerExitLocal(station, slot, item)
	local from = F.SlotLocal(station, slot)
	local half = IsValid(item) and Vector(reach(item), halfWidth(item), item:OBBMaxs().z) or Vector(trayHalf())
	return from, doorFront(station, item, from), half
end

 
local function preLocal(station, sock, item)
	local t = station:WorldToLocal(F.PourTarget(station, sock, item))
	local mouth = F.PointLocal(item, "mouth")
	local s = sock.side

	 
	local x = math.max(s * t.x + POUR_BACK + mouth.x, front(station, s) + reach(item) + 0.5)
	return Vector(s * x, t.y, math.max(1, t.z + 2 - mouth.z))
end

 
 
local function bagDockLocal(station, sock, box)
	local out = F.PointLocal(station, sock.target)
	local s, r = sock.side, reach(box)
	local x = math.max(s * out.x + r + 4.5, front(station, s) + r + 0.5)
	return Vector(s * x, out.y, math.max(1, out.z - box:OBBMaxs().z)), out
end

 
 
function F.RestLocal(station, sock, item)
	local field = sock.accepts[item.Kind]
	local s = sock.side

	if field == "insert" then
		return doorFront(station, item, F.SlotLocal(station, station:GetAnimSlot()))
	end

	if field == "bag" then
		local d = bagDockLocal(station, sock, item)
		return Vector(d.x + s * 3, d.y, math.max(1, d.z - 4))
	end

	local pre = preLocal(station, sock, item)
	return Vector(pre.x + s * 6, pre.y, math.max(1, pre.z - 4))
end

 
 
function F.GroundSpot(station, sock, item)
	local s = sock and sock.side or 1
	local y = (GROUND_SIDE[item.Kind] or 1) * (trayHalf().y + halfWidth(item) + 2)
	return Vector(s * (front(station, s) + reach(item) + 4), y, GROUND)
end

 
function F.ComesBack(item)
	local def = F.Items[item.Kind]
	return def ~= nil and (def.units or 0) > 1 and item:GetUnits() > 1
end









function F.EjectPath(station, item)
	if station.Kind == "dryer" then return F.DryerExitLocal(station, station:GetAnimSlot(), item) end

	if station.Kind == "reactor" then
		local shelf = F.PointLocal(station, "shelf")
		local r = reach(item)
		local out = front(station, 1) + r + 2
		 
		 
		 
		 
		local n = math.Clamp(station:GetSolv(), 0, F.MaxCharges - 1)
		local side = (n == 0 and 0) or (n == 1 and -1) or 1
		local y = shelf.y + side * (2 * halfWidth(item) + 1.5)
		return shelf, Vector(out, y, GROUND), Vector(out, shelf.y, shelf.z)
	end
end

 
 
F.Geom = {
	preLocal = preLocal, bagDockLocal = bagDockLocal, doorFront = doorFront,
	reach = reach, halfWidth = halfWidth, front = front, trayHalf = trayHalf,
	GROUND = GROUND, POUR_GAP = POUR_GAP,
}

 
 
 






function F.Accepts(station, sock, item)
	local field = sock.accepts[item.Kind]
	if not field then return nil end
	if station:IsBusy() then return nil, "Appareil occupé." end

	 
	local pending = station:GetNW2String(F.NW_MPEND, "")
	if pending ~= "" and pending ~= field and field ~= "seat" then
		return nil, "Finissez d'abord le versement commencé."
	end

	local k = station.Kind

	if k == "reactor" then
		if station:GetState() ~= F.R_IDLE then return nil, "Le réacteur tourne déjà." end
		local p, s = station:GetPrec(), station:GetSolv()
		if item:GetUnits() < 1 then return nil, "Récipient vide." end
		if field == "Prec" then
			if p >= F.MaxCharges then return nil, "Réacteur plein (" .. F.MaxCharges .. " charges)." end
			if p > s then return nil, "Versez d'abord le solvant de cette charge." end
		elseif field == "Solv" then
			if s >= p then return nil, "Versez d'abord des précurseurs." end
		end
	elseif k == "dryer" then
		if not F.FreeSlot(station) then return nil, "Le rack de l'étuve est plein." end
	elseif k == "press" then
		if field == "bag" then
			if station:GetState() ~= F.S_DONE then return nil, "Rien à ensacher pour l'instant." end
			if item:GetUnits() < 1 then return nil, "Boîte vide." end
			return field
		end
		if station:GetState() ~= F.S_EMPTY then return nil, "La presse tourne." end
		if station["Get" .. field](station) then return nil, "Déjà chargée." end
		if item.Kind == "powder" and not item:GetShaken() then
			return nil, "Tenez le bocal et secouez la souris d'abord : la poudre a fait des blocs."
		end
		if item.Kind == "binder" and item:GetUnits() < 1 then return nil, "Sac vide." end
	elseif k == "scale" then
		 
		local jar = station:GetHeld()
		if field == "seat" then
			if IsValid(jar) then return nil, "Un bocal est déjà sur la balance." end
		elseif field == "fill" then
			if not IsValid(jar) then return nil, "Posez d'abord un bocal vide sur la balance." end
			if jar.Kind ~= "jar" then return nil, "Reprenez d'abord le bocal plein, puis posez un bocal vide." end
		end
	end

	return field
end

 
 
 

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
F.Ease = ease







F.PourT = { approach = 0.14, tilt = 0.30, pourStart = 0.32, pourEnd = 0.68, back = 0.84, down = 1 }

 
function F.PourFrac(p)
	local T = F.PourT
	return ease(((p or 0) - T.pourStart) / (T.pourEnd - T.pourStart))
end

 
 
 
F.DoorT = { handle = 0.10, open = 0.30, slide = 0.72, close = 0.92 }

 
function F.DoorOpen(p)
	local T = F.DoorT
	p = p or 0

	local handle = 1
	if p < T.handle then handle = ease(p / T.handle)
	elseif p >= T.close then handle = 1 - ease((p - T.close) / (1 - T.close)) end

	local door = 0
	if p >= T.close then door = 0
	elseif p >= T.slide then door = 1 - ease((p - T.slide) / (T.close - T.slide))
	elseif p >= T.open then door = 1
	elseif p >= T.handle then door = ease((p - T.handle) / (T.open - T.handle)) end

	return door, handle
end

 
F.DrainT = { open = 0.08, close = 0.92 }

 
function F.DrainFrac(p)
	local T = F.DrainT
	return math.Clamp(((p or 0) - T.open) / (T.close - T.open), 0, 1)
end

 
 
F.EjectT = { slide = 0.55 }

 
 
 
F.BagT = { dock = 0.12, bagOut = 0.30, fill = 0.66, zip = 0.80, leave = 1 }

 
 
 

local function pourPose(station, item, p, info)
	local sock = F.SocketFor(station, item.Kind)
	if not sock then return item:GetPos(), item:GetAngles(), info end

	local T = F.PourT
	local spec = F.Pours[item.Kind]
	local s = sock.side
	local tilt = spec and spec.tilt or 110
	 
	local yaw = s > 0 and 180 or 0

	 
	 
	local function tilted(deg) return station:LocalToWorldAngles(Angle(deg, yaw, 0)) end

	local upAng = tilted(0)
	local target = F.PourTarget(station, sock, item)
	local mouth = F.PointLocal(item, "mouth")

	local preL = preLocal(station, sock, item)
	local pre = station:LocalToWorld(preL)
	local rest = station:LocalToWorld(Vector(preL.x + s * 6, preL.y, math.max(1, preL.z - 4)))

	 
	 
	 
	local mouthUp = LocalToWorld(mouth, angle_zero, pre, upAng)
	local mouthPour = target + Vector(0, 0, POUR_GAP)

	local function tipped(t, shake)
		local ang = tilted(tilt * t + (shake or 0))
		local m = Vector(mouth)
		m:Rotate(ang)
		return LerpVector(t, mouthUp, mouthPour) - m, ang
	end

	local pos, ang
	if p < T.approach then
		pos, ang = LerpVector(ease(p / T.approach), rest, pre), upAng
	elseif p < T.tilt then
		pos, ang = tipped(ease((p - T.approach) / (T.tilt - T.approach)))
	elseif p < T.pourEnd then
		info.pouring = p >= T.pourStart
		 
		 
		local shake = math.Clamp(math.min(p - T.pourStart, T.pourEnd - p) / 0.04, 0, 1)
		pos, ang = tipped(1, math.sin(CurTime() * 9) * 2.5 * shake)
	elseif p < T.back then
		pos, ang = tipped(1 - ease((p - T.pourEnd) / (T.back - T.pourEnd)))
	else
		pos, ang = pre, upAng

		 
		if F.ComesBack(item) then
			local t = ease((p - T.back) / (T.down - T.back))
			local ground = station:LocalToWorld(F.GroundSpot(station, sock, item))
			pos = LerpVector(t, pre, ground)
			info.down, info.ground = t, ground
		end
	end

	 
	if p < T.approach then info.lid = ease(p / T.approach)
	elseif p < T.pourEnd then info.lid = 1
	else info.lid = 1 - ease((p - T.pourEnd) / (T.back - T.pourEnd)) end

	info.pour = F.PourFrac(p)
	info.target = target
	info.mouth = LocalToWorld(mouth, angle_zero, pos, ang)
	return pos, ang, info
end

local function insertPose(station, item, p, info)
	local T = F.DoorT
	local slot = F.SlotLocal(station, station:GetAnimSlot())
	local outside = station:LocalToWorld(doorFront(station, item, slot))
	local inside = station:LocalToWorld(slot)

	info.door, info.handle = F.DoorOpen(p)
	info.slide = ease((p - T.open) / (T.slide - T.open))

	 
	 
	return LerpVector(info.slide, outside, inside), station:LocalToWorldAngles(Angle(0, F.DryerTrayYaw, 0)), info
end

local function ejectPose(station, item, p, info)
	local from, to, via = F.EjectPath(station, item)
	if not from then return item:GetPos(), item:GetAngles(), info end

	if station.Kind == "dryer" then
		local T = F.DoorT
		info.door, info.handle = F.DoorOpen(p)
		info.slide = ease((p - T.open) / (T.slide - T.open))

		local pos = LerpVector(info.slide, station:LocalToWorld(from), station:LocalToWorld(to))
		return pos, station:LocalToWorldAngles(Angle(0, F.DryerTrayYaw, 0)), info
	end

	 
	local E = F.EjectT.slide
	local pos
	if p < E then
		info.slide = ease(p / E)
		pos = LerpVector(info.slide, from, via)
	else
		info.slide, info.down = 1, ease((p - E) / (1 - E))
		pos = LerpVector(info.down, via, to)
	end

	info.ground = station:LocalToWorld(to)
	return station:LocalToWorld(pos), station:GetAngles(), info
end

local function drainPose(station, item, p, info)
	local from = F.EjectPath(station, item)
	if not from then return item:GetPos(), item:GetAngles(), info end

	local T = F.DrainT
	local pos = station:LocalToWorld(from)

	 
	if p < T.open then info.valve = ease(p / T.open)
	elseif p < T.close then info.valve = 1
	else info.valve = 1 - ease((p - T.close) / (1 - T.close)) end

	info.pouring = p >= T.open and p < T.close
	info.pour = F.DrainFrac(p)
	info.mouth = F.Point(station, "spout")
	info.target = pos
	return pos, station:GetAngles(), info
end

 
local function bagPhases(p)
	local B = F.BagT

	return {
		dock   = ease(p / B.dock),
		bagOut = ease((p - B.dock) / (B.bagOut - B.dock)),
		 
		fill   = math.Clamp((p - B.bagOut) / (B.fill - B.bagOut), 0, 1),
		zip    = ease((p - B.fill) / (B.zip - B.fill)),
		leave  = ease((p - B.zip) / (B.leave - B.zip)),
		phase  = p < B.dock and "dock" or p < B.bagOut and "bagOut" or p < B.fill and "fill" or p < B.zip and "zip" or "leave",
		bag    = p >= B.dock,
		gone   = p >= B.zip,
	}
end







function F.BagLayout(station, box, ph, info)
	local sock = F.SocketFor(station, box.Kind)
	if not sock then return box:GetPos(), box:GetAngles(), info end

	local s = sock.side
	local boxAng = station:LocalToWorldAngles(Angle(0, s > 0 and 180 or 0, 0))

	local dockL, outL = bagDockLocal(station, sock, box)
	local dock = station:LocalToWorld(dockL)
	local rest = station:LocalToWorld(Vector(dockL.x + s * 3, dockL.y, math.max(1, dockL.z - 4)))

	info.dock, info.bagOut, info.fill, info.zip, info.leave = ph.dock, ph.bagOut, ph.fill, ph.zip, ph.leave
	info.phase = ph.phase
	info.target = station:LocalToWorld(outL)

	 
	local pos = LerpVector(info.dock, rest, dock)
	if ph.gone and F.ComesBack(box) then
		local ground = station:LocalToWorld(F.GroundSpot(station, sock, box))
		pos = LerpVector(info.leave, dock, ground)
		info.boxDown, info.ground = info.leave, ground
	end

	 
	 
	local mouth = LocalToWorld(F.PointLocal(box, "mouth"), angle_zero, dock, boxAng)
	local over = station:LocalToWorld(Vector(outL.x, outL.y, outL.z + BAG_OVER))
	local hand = station:LocalToWorld(Vector(dockL.x + s * (reach(box) + BAG_HAND), outL.y, outL.z + BAG_OVER + 2))

	info.bag = ph.bag
	info.bagPos = ph.gone and LerpVector(info.leave, over, hand) or LerpVector(info.bagOut, mouth, over)
	info.bagAng = station:LocalToWorldAngles(Angle(BAG_TILT * (info.bagOut - info.zip), 0, 0))

	return pos, boxAng, info
end

local function bagPose(station, box, p, info)
	return F.BagLayout(station, box, bagPhases(p), info)
end
































function F.AnimPose(station, item, kind, p)
	local info = { visible = true, door = 0, handle = 0 }
	if not IsValid(item) then return station:GetPos(), station:GetAngles(), info end

	p = math.Clamp(tonumber(p) or 0, 0, 1)

	if kind == F.A_POUR then return pourPose(station, item, p, info) end
	if kind == F.A_INSERT then return insertPose(station, item, p, info) end
	if kind == F.A_EJECT then return ejectPose(station, item, p, info) end
	if kind == F.A_DRAIN then return drainPose(station, item, p, info) end
	if kind == F.A_BAG then return bagPose(station, item, p, info) end

	return item:GetPos(), item:GetAngles(), info
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 

do
	local D, B = F.DoorT, F.BagT

	F.Cues = {
		[F.A_POUR] = {
			{ p = 0.02, key = "drumLid", item = "crate" },
			{ p = 0.02, key = "capOff", item = "solvent" },
		},
		[F.A_INSERT] = {
			{ p = 0, key = "latch" },
			{ p = D.handle, key = "doorOpen" },
			 
			{ p = D.slide, dt = -0.42, key = "traySlide" },
			{ p = D.close, dt = -0.08, key = "doorClose" },
			{ p = D.close, dt = 0.04, key = "latch" },
		},
		[F.A_EJECT] = {
			{ p = 0, key = "latch", station = "dryer" },
			{ p = D.handle, key = "doorOpen", station = "dryer" },
			{ p = D.open, key = "traySlide", station = "dryer" },
			{ p = D.close, dt = -0.08, key = "doorClose", station = "dryer" },
			{ p = D.close, dt = 0.04, key = "latch", station = "dryer" },
			{ p = 0, key = "outTray", station = "reactor" },
		},
		[F.A_DRAIN] = {
			{ p = 0, key = "valveOpen" },
			{ p = F.DrainT.close, key = "valveClose" },
		},
		[F.A_BAG] = {
			{ p = B.dock, key = "zipOpen" },
			{ p = B.bagOut, key = "bagFill" },
			{ p = B.fill, key = "zipClose" },
			{ p = B.zip, key = "outBag" },
		},
	}
end







function F.CuesDue(station, since, now, out)
	out = out or {}

	local list = F.Cues[station:GetAnimKind()]
	if not list then return out end

	local a, b = station:GetAnimStart(), station:GetAnimEnd()
	local item = station:GetAnimEnt()
	local itemKind = IsValid(item) and item.Kind or nil

	for _, c in ipairs(list) do
		if (not c.station or c.station == station.Kind) and (not c.item or c.item == itemKind) then
			local t = a + c.p * (b - a) + (c.dt or 0)
			if t > since and t <= now then out[#out + 1] = c.key end
		end
	end

	return out
end

 
 
 

 
function F.SkinFor(ent)
	local k = ent.Kind

	if k == "reactor" then
		local s = ent:GetState()
		if s == F.R_HEATING or s == F.R_REACTING or s == F.R_OVERDONE then return F.Skins.reactor.heat end
		if s == F.R_READY then return F.Skins.reactor.ready end
		if s == F.R_RUINED then return F.Skins.reactor.ruined end
		return F.Skins.reactor.off
	end

	if k == "hood" then return ent:GetOn() and F.Skins.hood.on or F.Skins.hood.off end

	if k == "dryer" then
		local _, run, done = ent:SlotCounts()
		if run > 0 then return F.Skins.dryer.run end
		return done > 0 and F.Skins.dryer.done or F.Skins.dryer.empty
	end

	if k == "press" then
		local s = ent:GetState()
		if s == F.S_RUN then return F.Skins.press.run end
		return s == F.S_DONE and F.Skins.press.done or F.Skins.press.empty
	end

	if k == "drytray" then return F.Skins.tray.cake end

	return 0
end

