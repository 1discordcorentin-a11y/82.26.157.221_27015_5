-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/cl_visuals.lua










local B = MRP_Bucheron

local DRAW_RANGE = 2500
local UP = Vector(0, 0, 1)

 
 
 

local function csm(ent, key, model)
	ent.mrpCSM = ent.mrpCSM or {}
	local m = ent.mrpCSM[key]
	if IsValid(m) then return m end

	m = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	ent.mrpCSM[key] = m
	return m
end

function B.ClearVisuals(ent)
	for _, m in pairs(ent.mrpCSM or {}) do
		if IsValid(m) then m:Remove() end
	end
	ent.mrpCSM = nil
end

 
local function measure(m)
	if m.mrpDims then return m.mrpDims end
	local mins, maxs = m:GetModelBounds()
	local size = maxs - mins
	local axes = { { "x", size.x }, { "y", size.y }, { "z", size.z } }
	table.sort(axes, function(a, b) return a[2] > b[2] end)
	m.mrpDims = { mins = mins, maxs = maxs, center = (mins + maxs) * 0.5, size = size, order = axes }
	return m.mrpDims
end







local function axesAngle(m, toLong, toMid, toShort)
	local d = measure(m)
	local dirs = { [d.order[1][1]] = toLong, [d.order[2][1]] = toMid, [d.order[3][1]] = toShort }

	if dirs.x:Dot(dirs.y:Cross(dirs.z)) < 0 then
		dirs[d.order[2][1]] = -toMid
	end

	local mat = Matrix()
	mat:SetForward(dirs.x)
	mat:SetRight(-dirs.y)
	mat:SetUp(dirs.z)
	return mat:GetAngles()
end

local X, Y, Z = Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1)






local function shapeAs(m, L, W, T)
	local key = L .. ":" .. W .. ":" .. T
	if m.mrpShape == key then return m.mrpShapeAng end

	local d = measure(m)
	local want = { [d.order[1][1]] = L, [d.order[2][1]] = W, [d.order[3][1]] = T }
	local scale = Vector(want.x / math.max(d.size.x, 0.1), want.y / math.max(d.size.y, 0.1), want.z / math.max(d.size.z, 0.1))

	local mat = Matrix()
	mat:Scale(scale)
	m:EnableMatrix("RenderMultiply", mat)

	m.mrpShape = key
	m.mrpShapeAng = axesAngle(m, X, Y, Z)
	m.mrpScale = scale
	return m.mrpShapeAng
end

 
local function drawAt(m, pos, base, localAng)
	local wa = base
	if localAng then
		local _, a = LocalToWorld(vector_origin, localAng, vector_origin, base)
		wa = a
	end

	local d = measure(m)
	local off = d.center * (m.mrpScale or Vector(1, 1, 1))
	off:Rotate(wa)

	m:SetPos(pos - off)
	m:SetAngles(wa)
	m:SetupBones()
	m:DrawModel()
end

local function near(ent)
	return ent:GetPos():DistToSqr(EyePos()) < DRAW_RANGE * DRAW_RANGE
end

 
 
 

 
local function millFrame(mill)
	local axis, half, top, side = mill:Frame()
	local ang = mill:GetAngles()
	local fwd = Vector(axis) fwd:Rotate(ang)
	local lat = fwd:Cross(mill:GetUp())
	return fwd, lat, mill:LocalToWorld(top), half, side
end

local function blade(mill, fwd, lat, top)
	local m = csm(mill, "blade", B.Models.blade)
	if not m then return end

	 
	 
	 
	local d = measure(m)
	local radius = d.order[1][2] * 0.5
	local spin = 0
	if mill:GetOn() and mill:GetFuel() > 0 then
		spin = (CurTime() * (mill:GetBusy() and 1440 or 720)) % 360
	end

	local frame = lat:Angle()           
	frame:RotateAroundAxis(frame:Forward(), spin)

	m.mrpDiscAng = m.mrpDiscAng or axesAngle(m, Z, Y, X)
	drawAt(m, top + UP * (radius * 0.15), frame, m.mrpDiscAng)
end

local cutting, millLog, boards, fireBundle    

local function logOnTable(mill, key, center, fwd)
	local m = csm(mill, key, B.Models.log)
	if not m then return end
	m.mrpLogAng = m.mrpLogAng or axesAngle(m, X, Y, Z)
	drawAt(m, center, fwd:Angle(), m.mrpLogAng)
end

 
 
local function clipped(draw, n1, p1, n2, p2)
	local old = render.EnableClipping(true)
	render.PushCustomClipPlane(n1, n1:Dot(p1))
	if n2 then render.PushCustomClipPlane(n2, n2:Dot(p2)) end
	draw()
	if n2 then render.PopCustomClipPlane() end
	render.PopCustomClipPlane()
	render.EnableClipping(old)
end

local BOARD_ROWS, BOARD_T, BOARD_GAP = 6, 3.4, 0.5

 
 
millLog = function(mill)
	local log = csm(mill, "current", B.Models.log)
	if not log then return 60, 12, nil end
	local d = measure(log)
	local radius = d.order[2][2] * 0.5
	local len = math.min(d.order[1][2], select(4, millFrame(mill)) - 4)
	log.mrpLogAng = shapeAs(log, len, radius * 2, radius * 2)
	return len, radius, log
end

 
boards = function(mill, center, base, len, radius, clipAt, fwd)
	local board = csm(mill, "boards", B.Models.plank)
	if not board then return end
	local ang = shapeAs(board, len, radius * 1.7, BOARD_T)
	local h0 = center.z - (BOARD_ROWS - 1) * (BOARD_T + BOARD_GAP) * 0.5
	local function draw()
		for i = 0, BOARD_ROWS - 1 do
			drawAt(board, Vector(center.x, center.y, h0 + i * (BOARD_T + BOARD_GAP)), base, ang)
		end
	end
	if clipAt then clipped(draw, fwd, clipAt) else draw() end
end

 
 
local FW_DIA = 6.5
fireBundle = function(mill, center, base, fwd, lat, len, radius, clipAt)
	local m = csm(mill, "fw", B.Models.firewood)
	if not m then return end
	local segs = 4
	local seg = len / segs
	local ang = shapeAs(m, seg - 1.5, FW_DIA, FW_DIA)
	local step = radius * 0.6
	local function draw()
		for k = 0, segs - 1 do
			local along = fwd * ((k - (segs - 1) / 2) * seg)
			for a = -1, 1 do
				for b = -1, 1 do
					drawAt(m, center + along + lat * (a * step) + UP * (b * step), base, ang)
				end
			end
		end
	end
	if clipAt then clipped(draw, fwd, clipAt) else draw() end
end

cutting = function(mill, fwd, lat, top, t)
	local len, radius, log = millLog(mill)
	if not log then return end

	local x = Lerp(t, -len * 0.5, len * 0.5)
	local center = top + fwd * x + UP * radius
	local base = fwd:Angle()

	 
	clipped(function() drawAt(log, center, base, log.mrpLogAng) end, -fwd, top)
	if mill:GetMode() == B.P_FIREWOOD then
		fireBundle(mill, center, base, fwd, lat, len, radius, top)
	else
		boards(mill, center, base, len, radius, top, fwd)
	end
end







function B.SpinBlade(mill, boneName)
	local bone = mill.mrpBladeBone
	if bone == nil then
		bone = mill:LookupBone(boneName) or false
		mill.mrpBladeBone = bone
	end
	if not bone then return end

	if not mill.mrpBladeAxis then
		mill:SetupBones()
		local m = mill:GetBoneMatrix(bone)
		if not m then return end
		local fwd, lat = millFrame(mill)
		local best, which = -1, "p"
		for name, v in pairs({ r = m:GetForward(), p = m:GetRight(), y = m:GetUp() }) do
			local d = math.abs(v:Dot(lat))
			if d > best then best, which = d, name end
		end
		mill.mrpBladeAxis = which
	end

	local speed = 0
	if mill:GetOn() and mill:GetFuel() > 0 then speed = mill:GetBusy() and 1440 or 720 end
	 
	mill.mrpBladeSpeed = Lerp(math.min(1, FrameTime() * 2), mill.mrpBladeSpeed or 0, speed)
	mill.mrpBladeAngle = ((mill.mrpBladeAngle or 0) + mill.mrpBladeSpeed * FrameTime()) % 360

	 
	 
	 
	mill.mrpBeltOffset = ((mill.mrpBeltOffset or 0) + math.rad(mill.mrpBladeSpeed) * 7 / 14 * FrameTime()) % 1

	local a = mill.mrpBladeAngle
	local ang = mill.mrpBladeAxis == "r" and Angle(0, 0, a) or mill.mrpBladeAxis == "y" and Angle(0, a, 0) or Angle(a, 0, 0)
	mill:ManipulateBoneAngles(bone, ang)
end

 
 
matproxy.Add({
	name = "MRPBeltScroll",
	init = function() end,
	bind = function(_, mat, ent)
		local off = IsValid(ent) and ent.mrpBeltOffset or 0
		local m = Matrix()
		m:Translate(Vector(off, 0, 0))
		mat:SetMatrix("$basetexturetransform", m)
		mat:SetMatrix("$bumptransform", m)
	end,
})

function B.DrawMill(mill)
	if not near(mill) or not mill.Frame then return end

	local fwd, lat, top, half = millFrame(mill)

	 
	 
	local spec = B.MillSpecs[mill:GetModel()]
	if spec and spec.bone then
		B.SpinBlade(mill, spec.bone)
	else
		blade(mill, fwd, lat, top)
	end

	 
	 
	local q = math.min(mill:GetQueue(), 4)
	if q > 0 then
		local len, radius = millLog(mill)
		local ground = mill:GetPos().z
		for i = 1, q do
			local c = top - fwd * (half + len * 0.5 + 8) + lat * ((i - (q + 1) / 2) * (radius * 2 + 1.5))
			c.z = ground + radius
			logOnTable(mill, "queue" .. i, c, fwd)
		end
	end

	 
	 
	 
	if mill:GetBusy() then
		local a, b = mill:GetProcStart(), mill:GetProcEnd()
		local t = math.Clamp((CurTime() - a) / math.max(b - a, 0.01), 0, 1)
		cutting(mill, fwd, lat, top, t)
	end

	 
	 
	 
	local n = mill:GetBuffer()
	if n > 0 then
		local fire = mill:GetBufferProduct() == B.P_FIREWOOD
		local count = fire and math.ceil(n / B.Int("yield_firewood")) or math.ceil(n / B.Int("yield_planks"))
		local len, radius = millLog(mill)
		local base = fwd:Angle()
		for k = 1, math.min(count, 6) do
			 
			local layer, col = math.floor((k - 1) / 2) + (mill:GetBusy() and 1 or 0), (k - 1) % 2
			local side = (count == 1) and 0 or (col == 0 and -1 or 1) * (radius + 0.5)
			local c = top + fwd * (len * 0.5) + lat * side + UP * (radius + layer * radius * 2)
			if fire then fireBundle(mill, c, base, fwd, lat, len, radius) else boards(mill, c, base, len, radius) end
		end
	end
end

 
 
 

local emitter
local function getEmitter()
	if not emitter or not emitter:IsValid() then emitter = ParticleEmitter(Vector(0, 0, 0)) end
	return emitter
end

function B.MillFX(mill)
	if not near(mill) or not mill.Frame then return end

	local now = CurTime()
	local fwd, lat, top = millFrame(mill)

	if mill:GetBusy() then
		local em = getEmitter()
		for _ = 1, 2 do
			local p = em:Add("particle/particle_smokegrenade", top + UP * 4 + fwd * 6)
			if p then
				p:SetVelocity(fwd * math.Rand(60, 160) + lat * math.Rand(-40, 40) + UP * math.Rand(20, 90))
				p:SetDieTime(math.Rand(0.8, 1.4))
				p:SetStartAlpha(120)
				p:SetEndAlpha(0)
				p:SetStartSize(1.5)
				p:SetEndSize(math.Rand(6, 12))
				p:SetColor(214, 180, 128)
				p:SetGravity(Vector(0, 0, -120))
				p:SetAirResistance(60)
			end
		end

		local c = em:Add("effects/fleck_wood" .. math.random(1, 2), top + UP * 4)
		if c then
			c:SetVelocity(fwd * math.Rand(80, 200) + lat * math.Rand(-60, 60) + UP * math.Rand(60, 160))
			c:SetDieTime(1)
			c:SetStartAlpha(255)
			c:SetEndAlpha(0)
			c:SetStartSize(1.2)
			c:SetEndSize(0.6)
			c:SetGravity(Vector(0, 0, -600))
			c:SetCollide(true)
		end
	elseif mill:GetOn() and mill:GetFuel() > 0 and (mill.mrpSmoke or 0) < now then
		mill.mrpSmoke = now + 0.35
		local _, _, _, _, side = millFrame(mill)
		local p = getEmitter():Add("particle/particle_smokegrenade", top + lat * (side + 6) + UP * 26)
		if p then
			p:SetVelocity(UP * 30 + VectorRand() * 6)
			p:SetDieTime(1.5)
			p:SetStartAlpha(50)
			p:SetEndAlpha(0)
			p:SetStartSize(3)
			p:SetEndSize(14)
			p:SetColor(90, 90, 90)
		end
	end
end

 
 
 

local function palletFrame(pallet)
	local mins, maxs = pallet:OBBMins(), pallet:OBBMaxs()
	local sx, sy = maxs.x - mins.x, maxs.y - mins.y
	local ang = pallet:GetAngles()
	local long, wide, L, W

	if sx >= sy then
		long, wide, L, W = ang:Forward(), -ang:Right(), sx, sy
	else
		long, wide, L, W = -ang:Right(), ang:Forward(), sy, sx
	end

	local c = (mins + maxs) * 0.5
	local top = pallet:LocalToWorld(Vector(c.x, c.y, maxs.z))
	return top, long, wide, L, W
end

local function planks(pallet, n)
	local m = csm(pallet, "plank", B.Models.plank)
	if not m then return end

	local top, long, wide, L, W = palletFrame(pallet)
	local bw = W / 3 * 0.92
	local localAng = shapeAs(m, L * 0.94, bw, 2.2)
	local base = long:Angle()
	local up = long:Cross(wide)
	if up.z < 0 then up = -up end

	 
	for unit = 0, n - 1 do
		for layer = 0, 1 do
			local z = (unit * 2 + layer) * 2.3 + 1.2
			for col = -1, 1 do
				drawAt(m, top + up * z + wide * (col * W / 3), base, localAng)
			end
		end
	end
end

local function firewood(pallet, n)
	local m = csm(pallet, "wood", B.Models.firewood)
	if not m then return end

	local top, long, wide, L, W = palletFrame(pallet)
	local dia = 6.5
	local localAng = shapeAs(m, W * 0.46, dia, dia)
	local base = wide:Angle()
	local up = long:Cross(wide)
	if up.z < 0 then up = -up end

	 
	local perRow = math.max(1, math.floor(L / (dia + 0.6)))
	local perLayer = perRow * 2
	local count = n * 4

	for i = 0, count - 1 do
		local layer = math.floor(i / perLayer)
		local k = i % perLayer
		local colSide = (k % 2 == 0) and -1 or 1
		local row = math.floor(k / 2)
		local x = (row - (perRow - 1) / 2) * (dia + 0.6)
		 
		if layer % 2 == 1 then x = x + dia * 0.5 end
		drawAt(m, top + up * (layer * (dia - 0.8) + dia * 0.5) + long * x + wide * (colSide * W * 0.24), base, localAng)
	end
end

function B.DrawPallet(pallet)
	local n = pallet:GetUnits()
	if n <= 0 or not near(pallet) then return end

	if pallet:GetProduct() == B.P_PLANKS then
		planks(pallet, math.min(n, 30))
	elseif pallet:GetProduct() == B.P_FIREWOOD then
		firewood(pallet, math.min(n, 60))
	end

	 
	 
	if not pallet.mrpBounds then
		pallet:SetRenderBounds(pallet:OBBMins(), pallet:OBBMaxs() + Vector(0, 0, 60))
		pallet.mrpBounds = true
	end
end

