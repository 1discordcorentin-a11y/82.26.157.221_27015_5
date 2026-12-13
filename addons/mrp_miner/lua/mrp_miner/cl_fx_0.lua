-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_fx.lua




















local M = MRP_Miner

local FAR = 1800 * 1800
local GLOW = Material("sprites/light_glow02_add")
local STREAM = Material("sprites/physbeama")
local HOT = Color(255, 110, 30)

local function near(ent)
	local me = LocalPlayer()
	return IsValid(me) and me:EyePos():DistToSqr(ent:GetPos()) < FAR
end

 
local function prop(ent, key, model)
	ent.mrpFX = ent.mrpFX or {}
	local m = ent.mrpFX[key]

	if not IsValid(m) or m:GetModel() ~= model then
		if IsValid(m) then m:Remove() end
		m = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		ent.mrpFX[key] = m
	end

	return m
end

local function drawProp(m, pos, ang, r, g, b, scale)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetModelScale(scale or 1, 0)
	m:SetupBones()
	render.SetColorModulation(r, g, b)
	m:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

local function emitter(ent)
	if not ent.mrpEmitter then ent.mrpEmitter = ParticleEmitter(ent:GetPos()) end
	return ent.mrpEmitter
end

function M.FXRemove(ent)
	if ent.mrpLoop then
		ent.mrpLoop:Stop()
		ent.mrpLoop = nil
	end

	for _, m in pairs(ent.mrpFX or {}) do
		if IsValid(m) then m:Remove() end
	end
	ent.mrpFX = nil

	if ent.mrpEmitter then
		ent.mrpEmitter:Finish()
		ent.mrpEmitter = nil
	end
end

local function oreColor(index)
	local o = M.Slot(index)
	return o and o.color or color_white
end

 
 
 

local Think, Draw = {}, {}

 
 
local function fxAt(kind, key, fallback)
	local a = M.Anchors and M.Anchors[kind]
	local v = a and a.fx and a.fx[key]
	return v or fallback
end
local lavaBubbles    

function Think.crusher(ent)
	 
	local power = M.PowerOf(ent)
	local working = ent:GetState() == M.S_WORKING and power > 0

	if working then ent.mrpSpin = ((ent.mrpSpin or 0) + FrameTime() * 240 * power) % 360 end
	 
	local fly = ent:LookupBone("flywheel")
	if fly then ent:ManipulateBoneAngles(fly, Angle(-(ent.mrpSpin or 0), 0, 0)) end

	 
	local l, r = ent:LookupBone("roller_l"), ent:LookupBone("roller_r")
	if l and r then
		ent:ManipulateBoneAngles(l, Angle(ent.mrpSpin or 0, 0, 0))
		ent:ManipulateBoneAngles(r, Angle(-(ent.mrpSpin or 0), 0, 0))
	end

	if not working or not near(ent) or (ent.mrpNextPuff or 0) > CurTime() then return end
	ent.mrpNextPuff = CurTime() + 0.11

	local em = emitter(ent)
	local col = oreColor(ent:GetOre())
	local pos = ent:LocalToWorld(fxAt("crusher", "dust", M.E(0, 0, 62)) + M.E(math.Rand(-11, 11), math.Rand(-8, 8), 0))

	 
	local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos)
	if p then
		p:SetVelocity(Vector(math.Rand(-8, 8), math.Rand(-8, 8), math.Rand(22, 46)))
		p:SetDieTime(math.Rand(1.2, 2.2))
		p:SetStartAlpha(75)
		p:SetEndAlpha(0)
		p:SetStartSize(math.Rand(3, 6))
		p:SetEndSize(math.Rand(14, 22))
		p:SetRoll(math.Rand(0, 360))
		p:SetRollDelta(math.Rand(-1, 1))
		p:SetColor((col.r + 150) / 2, (col.g + 140) / 2, (col.b + 125) / 2)
		p:SetAirResistance(30)
	end

	 
	local d = em:Add("effects/fleck_cement" .. math.random(1, 2), pos)
	if d then
		d:SetVelocity(Vector(math.Rand(-45, 45), math.Rand(-45, 45), math.Rand(70, 150)))
		d:SetDieTime(math.Rand(0.6, 1.1))
		d:SetStartAlpha(255)
		d:SetEndAlpha(255)
		d:SetStartSize(math.Rand(0.8, 1.8))
		d:SetEndSize(0)
		d:SetRoll(math.Rand(0, 360))
		d:SetRollDelta(math.Rand(-6, 6))
		d:SetColor(col.r, col.g, col.b)
		d:SetGravity(Vector(0, 0, -420))
		d:SetCollide(true)
		d:SetBounce(0.2)
	end
end

 
 
 
local PILES_V2 = { M.E(0, -30, 25.2), M.E(-10, -28.5, 25), M.E(10, -28.5, 25), M.E(-5, -33, 25), M.E(5, -33, 25), M.E(0, -26, 25) }

 
 
local pilesCache
local function piles()
	local a, b = fxAt("crusher", "piles_from"), fxAt("crusher", "piles_to")
	if not (a and b) then return PILES_V2 end
	if pilesCache and pilesCache.a == a then return pilesCache end
	pilesCache = { a = a }
	local side = (b - a):Cross(vector_up)
	side:Normalize()
	for k = 1, 6 do
		local t = (k - 0.5) / 6
		pilesCache[k] = LerpVector(t, a, b) + side * ((k % 2 == 0) and 5 or -5)
	end
	return pilesCache
end

function Draw.crusher(ent)
	local m
	local k = 0
	for i = M.ORES, 1, -1 do
		local n = ent:GetOutput(i)
		local PILES = piles()
		if n > 0 and k < #PILES then
			k = k + 1
			m = m or prop(ent, "rubble", M.Models.rubble)
			if not m then return end
			 
			local mat = M.PureMaterial(i)
			local col = mat and Color(210, 210, 210) or oreColor(i)
			m:SetMaterial(mat or "")
			 
			drawProp(m, ent:LocalToWorld(PILES[k]), ent:GetAngles() + Angle(0, (i % 2) * 180, 0), col.r / 255, col.g / 255, col.b / 255, 0.3 + math.min(n, 10) * 0.012)
		end
	end
end

 
 
 
 
local SLID = M.Anchors and M.Anchors.smelter and M.Anchors.smelter.lid
local LID_OPEN = math.max(SLID and SLID.open_deg or -90, -95)

local function lidOpen(ent)
	if ent:LookupBone("lid") then return ent:GetNW2Bool("mrpLid", true) end
	local name = ent:GetSequenceName(ent:GetSequence())
	return name == "open" or name == "opened"
end

local function lidAnimate(ent)
	local bone = ent:LookupBone("lid")
	if not bone then return end
	local want = ent:GetNW2Bool("mrpLid", true) and 1 or 0
	local f = math.Approach(ent.mrpLidF or want, want, FrameTime() * 0.9)
	if f == ent.mrpLidF then return end
	ent.mrpLidF = f
	local e = f * f * (3 - 2 * f)
	ent:ManipulateBoneAngles(bone, Angle(0, 0, LID_OPEN * e))
end

function Think.smelter(ent)
	lidAnimate(ent)
	local state = ent:GetState()
	local open = lidOpen(ent)
	 
	local hot = state ~= M.S_OFF and not M.Unpowered(ent)

	if not (hot or open) or not near(ent) then return end
	if open then lavaBubbles(ent) end

	 
	local dl = DynamicLight(ent:EntIndex())
	if dl then
		local mouth = fxAt("smelter", "mouth", Vector(0, 0, 54))
		dl.pos = ent:LocalToWorld(Vector(mouth.x, mouth.y, open and mouth.z + 16 or mouth.z - 14))
		dl.r, dl.g, dl.b = 255, 125, 35
		dl.brightness = open and 3 or 1.4
		dl.Decay = 900
		dl.Size = (open and 230 or 130) + math.sin(CurTime() * 9) * 12
		dl.DieTime = CurTime() + 0.25
	end

	if not open or (ent.mrpNextFlame or 0) > CurTime() then return end
	ent.mrpNextFlame = CurTime() + 0.07

	local em = emitter(ent)
	local pos = ent:LocalToWorld(fxAt("smelter", "mouth", Vector(0, 0, 54)) + Vector(math.Rand(-9, 9), math.Rand(-9, 9), 0))

	local f = em:Add("particles/flamelet" .. math.random(1, 5), pos)
	if f then
		f:SetVelocity(Vector(math.Rand(-5, 5), math.Rand(-5, 5), math.Rand(18, 40)))
		f:SetDieTime(math.Rand(0.35, 0.7))
		f:SetStartAlpha(hot and 230 or 120)
		f:SetEndAlpha(0)
		f:SetStartSize(math.Rand(4, 8))
		f:SetEndSize(1)
		f:SetRoll(math.Rand(0, 360))
		f:SetColor(255, 190, 110)
	end

	if math.random() < 0.35 then
		local s = em:Add("effects/spark", pos)
		if s then
			s:SetVelocity(Vector(math.Rand(-25, 25), math.Rand(-25, 25), math.Rand(60, 130)))
			s:SetDieTime(math.Rand(0.5, 1))
			s:SetStartAlpha(255)
			s:SetEndAlpha(0)
			s:SetStartSize(1.4)
			s:SetEndSize(0)
			s:SetColor(255, 170, 60)
			s:SetGravity(Vector(0, 0, -120))
		end
	end
end

 
 
 
 
local RAM_UP, RAM_HIT = 7, -1

 
local function ramOffset(f)
	if f < 0.35 then local k = f / 0.35 return RAM_UP + (RAM_HIT - RAM_UP) * k * k end
	if f < 0.5 then return RAM_HIT end
	local k = (f - 0.5) / 0.5
	return RAM_HIT + (RAM_UP - RAM_HIT) * (1 - (1 - k) * (1 - k))
end

function Draw.press(ent)
	if not ent.MouldPhase then return end

	local hottest = 0

	for i = 1, M.MOULDS do
		local phase, heat, frac = ent:MouldPhase(i)
		if phase ~= "empty" then
			local ore = ent:GetMould(i)
			local m = prop(ent, "mould" .. i, M.IngotModel(ore))
			if m then
				 
				local fill = phase == "pour" and (0.25 + 0.75 * frac) or 1
				local pos = ent:LocalToWorld(M.MouldPos[i] - Vector(0, 0, (1 - fill) * 2.5))
				drawProp(m, pos, ent:LocalToWorldAngles(Angle(0, 90, 0)), 1, 1 - 0.62 * heat, 1 - 0.9 * heat, M.IngotScale)
			end
			hottest = math.max(hottest, heat)
		end
	end

	ent.mrpHeat = hottest
end

function Think.press(ent)
	if not near(ent) then return end

	 
	local bone = ent.mrpRamBone
	if bone == nil then bone = ent:LookupBone("ram") or false ent.mrpRamBone = bone end
	if bone and ent.MouldPhase then
		local off, hitting = RAM_UP, false
		ent.mrpRamF = ent.mrpRamF or {}
		for i = 1, M.MOULDS do
			local phase, _, frac = ent:MouldPhase(i)
			if phase ~= "press" and ent.mrpHit then ent.mrpHit[i] = nil end
			if phase ~= "press" then ent.mrpRamF[i] = nil end
			if phase == "press" then
				 
				 
				 
				frac = math.max(ent.mrpRamF[i] or 0, frac)
				ent.mrpRamF[i] = frac
				off = math.min(off, ramOffset(frac))
				 
				 
				ent.mrpHit = ent.mrpHit or {}
				if frac >= 0.33 and not ent.mrpHit[i] then
					ent.mrpHit[i] = true
					local em = emitter(ent)
					local at = ent:LocalToWorld(M.MouldPos[i] + Vector(0, 0, 4))
					for _ = 1, 14 do
						local pt = em:Add("effects/spark", at)
						if pt then
							pt:SetVelocity(VectorRand() * 90 + Vector(0, 0, 60))
							pt:SetDieTime(math.Rand(0.3, 0.7))
							pt:SetStartAlpha(255) pt:SetEndAlpha(0)
							pt:SetStartSize(1.4) pt:SetEndSize(0)
							pt:SetGravity(Vector(0, 0, -400))
							pt:SetColor(255, 190, 90)
						end
					end
					util.ScreenShake(at, 1.5, 20, 0.25, 220)
				end
			end
		end
		ent:ManipulateBonePosition(bone, Vector(0, 0, off))
	end

	local heat = ent.mrpHeat or 0
	if heat <= 0.05 then return end

	local dl = DynamicLight(ent:EntIndex())
	if dl then
		dl.pos = ent:LocalToWorld(M.E(0, -1, 38))
		dl.r, dl.g, dl.b = 255, 110, 30
		dl.brightness = 2 * heat
		dl.Decay = 900
		dl.Size = 120 * heat
		dl.DieTime = CurTime() + 0.25
	end
end

 
 
 
 
 
local LAVA_R, LAVA_Z, LAVA_SEG, LAVA_UV = 10.3, 30, 20, 0.9

local function disc(ent, mat, r, z, col, uvScale, spin)
	local c = ent:LocalToWorld(Vector(0, 0, z))
	local up, fwd, right = ent:GetUp(), ent:GetForward(), ent:GetRight()

	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_POLYGON, LAVA_SEG)
	for k = LAVA_SEG - 1, 0, -1 do
		local a = math.pi * 2 * k / LAVA_SEG
		local x, y = math.cos(a), math.sin(a)
		mesh.Position(c + fwd * (x * r) + right * (y * r))
		mesh.Normal(up)
		local ua = a + spin
		mesh.TexCoord(0, 0.5 + math.cos(ua) * 0.5 * uvScale, 0.5 + math.sin(ua) * 0.5 * uvScale)
		mesh.Color(col.r, col.g, col.b, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()
end

function Draw.smelter(ent)
	if not M.LavaMaterial or not near(ent) then return end

	local hot = ent:GetState() ~= M.S_OFF
	local t = CurTime()
	local base = hot and 255 or 175
	local breathe = 0.75 + 0.25 * math.sin(t * 1.7) * math.sin(t * 0.63 + 1)

	disc(ent, M.LavaMaterial, LAVA_R, LAVA_Z, Color(base, base, base), LAVA_UV, t * 0.01)
	local g = (hot and 255 or 150) * breathe
	disc(ent, M.LavaGlowMaterial, LAVA_R, LAVA_Z + 0.15, Color(g, g, g), LAVA_UV * 1.15, -t * 0.02)
end

lavaBubbles = function(ent)
	if (ent.mrpNextBubble or 0) > CurTime() then return end
	ent.mrpNextBubble = CurTime() + math.Rand(0.15, 0.45)

	local em = emitter(ent)
	local a, r = math.Rand(0, math.pi * 2), math.Rand(0, LAVA_R - 3)
	local pos = ent:LocalToWorld(Vector(math.cos(a) * r, math.sin(a) * r, LAVA_Z + 0.5))

	local b = em:Add("sprites/light_glow02_add", pos)
	if b then
		b:SetVelocity(Vector(0, 0, math.Rand(4, 10)))
		b:SetDieTime(math.Rand(0.4, 0.8))
		b:SetStartAlpha(220)
		b:SetEndAlpha(0)
		b:SetStartSize(math.Rand(1.5, 3))
		b:SetEndSize(math.Rand(5, 8))
		b:SetColor(255, 150, 50)
	end

	for _ = 1, math.random(2, 4) do
		local s = em:Add("effects/spark", pos)
		if s then
			s:SetVelocity(Vector(math.Rand(-18, 18), math.Rand(-18, 18), math.Rand(30, 70)))
			s:SetDieTime(math.Rand(0.4, 0.8))
			s:SetStartAlpha(255)
			s:SetEndAlpha(0)
			s:SetStartSize(0.9)
			s:SetEndSize(0)
			s:SetColor(255, 180, 70)
			s:SetGravity(Vector(0, 0, -200))
		end
	end
end

 
 







local surfCache = {}
local function surfacePoints(model)
	if surfCache[model] then return surfCache[model] end
	local out = {}
	for _, m in ipairs(util.GetModelMeshes(model) or {}) do
		for _, v in ipairs(m.triangles or m.verticies or {}) do
			if v.pos and v.normal and v.normal.z > 0.35 then
				local n = v.normal:GetNormalized()
				out[#out + 1] = { pos = Vector(-v.pos.y, v.pos.x, v.pos.z), normal = Vector(-n.y, n.x, n.z) }
			end
		end
	end
	surfCache[model] = out
	return out
end

local function nuggetSpots(ent, count)
	local key = ent:GetModel() .. ":" .. count
	if ent.mrpNuggetKey == key then return ent.mrpNuggets end
	local pts = surfacePoints(ent:GetModel())
	local spots = {}
	if #pts > 0 then
		math.randomseed(ent:EntIndex() * 7919)
		for _ = 1, count * 6 do
			if #spots >= count then break end
			local p = pts[math.random(#pts)]
			local far = true
			for _, s in ipairs(spots) do if s.pos:DistToSqr(p.pos) < 9 * 9 then far = false break end end
			if far then
				spots[#spots + 1] = { pos = p.pos, normal = p.normal, yaw = math.random(0, 359), scale = math.Rand(0.75, 1.3) }
			end
		end
		math.randomseed(os.time())
	end
	ent.mrpNuggetKey, ent.mrpNuggets = key, spots
	return spots
end

local function drawNuggets(ent)
	local ore = ent:GetOre()
	if ore == M.STONE or not M.Ores[ore] or ent:GetState() ~= M.R_READY then return end
	local me = LocalPlayer()
	if not IsValid(me) or me:EyePos():DistToSqr(ent:GetPos()) > 1300 * 1300 then return end

	local m = prop(ent, "nugget", M.Model("raw", ore))
	if not m then return end
	local mat = M.PureMaterial and M.PureMaterial(ore)
	m:SetMaterial(mat or "")

	local scale = ent:GetModelScale()
	for _, s in ipairs(nuggetSpots(ent, ent:GetRich() and 7 or 4)) do
		local pos = ent:LocalToWorld(s.pos * scale - s.normal * 1.2)
		local ang = s.normal:Angle()
		ang:RotateAroundAxis(ang:Forward(), s.yaw)
		drawProp(m, pos, ent:LocalToWorldAngles(ang), 1, 1, 1, s.scale * scale)
	end
end

function Draw.rock(ent)
	drawNuggets(ent)

	local mat = M.CrackMaterial
	if not mat or mat:IsError() or ent:GetState() ~= M.R_READY then return end
	 
	local me = LocalPlayer()
	if not IsValid(me) or me:EyePos():DistToSqr(ent:GetPos()) > 1000 * 1000 then return end

	local max = ent.GetReserveMax and ent:GetReserveMax() or 0
	if max <= 0 then return end

	 
	local worn = 1 - (ent:GetReserve() - ent:GetProgress()) / max
	if worn <= 0.02 then return end

	render.SetBlend(math.Clamp(worn * 1.15, 0, 1))
	render.MaterialOverride(mat)
	ent:DrawModel()
	render.MaterialOverride(nil)
	render.SetBlend(1)
end

 
 
 
local SPLIT_YAW = { [2] = 0, [3] = 90, [4] = -90 }

function Think.splitter(ent)
	local bone = ent:LookupBone("turret")
	if not bone then return end

	local target = SPLIT_YAW[ent:GetNW2Int("mrpPulseOut", 2)] or (ent.mrpYaw or 0)
	local yaw = ent.mrpYaw or target
	 
	if ent.mrpYawTarget ~= nil and ent.mrpYawTarget ~= target and near(ent) then
		ent:EmitSound("mrp_miner/bras_servo_court2.ogg", 60, 86, 0.4)
	end
	ent.mrpYawTarget = target
	if math.abs(math.AngleDifference(target, yaw)) < 0.5 and ent.mrpYawSet then return end
	ent.mrpYawSet = true
	yaw = math.ApproachAngle(yaw, target, FrameTime() * 260 * math.max(0.2, M.PowerOf(ent)))
	ent.mrpYaw = yaw
	ent:ManipulateBoneAngles(bone, Angle(0, yaw, 0))
end

 
 
 
 

local function anchor(kind, key, fallback)
	local a = M.Anchors and M.Anchors[kind]
	return (a and a.fx and a.fx[key]) or fallback
end

function Think.plant(ent)
	local running = ent:Running()
	local load = math.Clamp(ent:GetLoad(), 0, 1.3)

	local shaft = ent:LookupBone("shaft")
	if shaft then
		local speed = running and (180 + 900 * math.min(load, 1)) or 0
		ent.mrpShaftSpeed = math.Approach(ent.mrpShaftSpeed or 0, speed, FrameTime() * 260)
		ent.mrpShaft = ((ent.mrpShaft or 0) + FrameTime() * ent.mrpShaftSpeed) % 360
		ent:ManipulateBoneAngles(shaft, Angle(0, 0, ent.mrpShaft))
	end

	if not running or not near(ent) then return end

	local fire = anchor("plant", "fire")
	if fire then
		local dl = DynamicLight(ent:EntIndex())
		if dl then
			dl.pos = ent:LocalToWorld(fire)
			dl.r, dl.g, dl.b = 255, 120, 40
			dl.brightness = 1.2 + load
			dl.Decay = 800
			dl.Size = 140 + 60 * load + math.sin(CurTime() * 8) * 10
			dl.DieTime = CurTime() + 0.25
		end
	end

	local smoke = anchor("plant", "smoke")
	if smoke and (ent.mrpNextSmoke or 0) < CurTime() then
		ent.mrpNextSmoke = CurTime() + math.max(0.08, 0.35 - 0.25 * load)
		local em = emitter(ent)
		local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), ent:LocalToWorld(smoke))
		if p then
			p:SetVelocity(Vector(math.Rand(-6, 6), math.Rand(-6, 6), math.Rand(40, 70)))
			p:SetDieTime(math.Rand(5, 9))
			p:SetStartAlpha(110)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(8, 12))
			p:SetEndSize(math.Rand(50, 80))
			p:SetRoll(math.Rand(0, 360))
			p:SetRollDelta(math.Rand(-0.4, 0.4))
			local g = math.random(70, 95)
			p:SetColor(g, g, g)
			p:SetAirResistance(15)
			p:SetGravity(Vector(4, 2, 6))
		end
	end
end

 
 
 
 
 
 
 
 

local E = M.E

 
local function U(v, fallback)
	if not isvector(v) then return fallback end
	return Vector(v.y, -v.x, v.z)
end

local PA = M.Anchors and M.Anchors.packer or {}
local PFX, PARM = PA.fx or {}, PA.arm or {}
local ARM_S = U(PFX.shoulder, Vector(19, -8, 32))
local ARM_L1, ARM_L2 = PARM.l1 or 18, PARM.l2 or 16
local GRIP = PARM.grip or 6.97          
local SQUASH = PARM.squash or 0.2       
local ING_SCALE = PARM.ingot_scale or 0.53
local PICK = U(PFX.pick, Vector(0, 10, 23)) + Vector(0, 0, 0.05)    
local IDLE = U(PFX.idle, Vector(4, -6, 36))
local FLOOR = U(PFX.crate_floor, Vector(0, -8, 7.3))                
local HOVER_Z = 32
 
 
 
local ING_TOP = { 4.8, 4.15, 2.775, 3.59, 3.845, 5.37 }
local ING_REF = 2.12
local ING_LEN = 16.5 * ING_SCALE
 
 
 
local PRFX = M.Anchors and M.Anchors.press and M.Anchors.press.fx or {}
local CHUTE_TOP = U(PRFX.chute_top, Vector(0, -12.6, 34.96)) + Vector(0, 50, 0)
local CHUTE_FOOT = U(PRFX.chute_foot, Vector(0, -24.2, 23)) + Vector(0, 50, 0)
local LAYER = 2.35
 
 
local LID_OPEN = -((PA.lid or {}).open_deg or 105)
 
 
local EXIT = Vector(0, -29, -5.1)
local ENTER = Vector(-28, 0, 0.8)       
local T_CLOSE, T_OUT, T_IN = 0.45, 0.95, 0.7

local SND = "mrp_miner/"

local function slotPos(k)
	local layer, j = math.floor(k / 10), k % 10
	local col, row = math.floor(j / 2), j % 2
	return Vector(FLOOR.x - 7.8 + col * 3.9, FLOOR.y + (row == 0 and -4.6 or 4.6), FLOOR.z + layer * LAYER)
end

local function smooth(f) f = math.Clamp(f, 0, 1) return f * f * (3 - 2 * f) end

 
 
 
local function trayAt(f)
	local slope = math.atan2(CHUTE_TOP.z - CHUTE_FOOT.z, CHUTE_TOP.y - CHUTE_FOOT.y)
	local c, s = math.cos(slope), math.sin(slope)
	local len = math.sqrt((CHUTE_TOP.y - CHUTE_FOOT.y) ^ 2 + (CHUTE_TOP.z - CHUTE_FOOT.z) ^ 2)
	local L = ING_LEN
	 
	local q0, q1 = -(len - L / 2), (CHUTE_FOOT.y - PICK.y) + L / 2
	local q = q0 + (q1 - q0) * smooth(f)
	local fy, fz, ry, rz
	if q <= 0 then
		fy, fz = CHUTE_FOOT.y - q * c, PICK.z - q * s
		ry, rz = fy + L * c, fz + L * s
	elseif q < L then
		local b = -q * c + math.sqrt(L * L - q * q * s * s)
		fy, fz = CHUTE_FOOT.y - q, PICK.z
		ry, rz = CHUTE_FOOT.y + b * c, PICK.z + b * s
	else
		fy, fz = CHUTE_FOOT.y - q, PICK.z
		ry, rz = fy + L, fz
	end
	return Vector(PICK.x, (fy + ry) / 2, (fz + rz) / 2), math.deg(math.atan2(rz - fz, ry - fy))
end

local function armBones(ent)
	if ent.mrpArmBones then return ent.mrpArmBones end
	local b = {}
	for _, n in ipairs({ "arm_base", "arm_upper", "arm_fore", "arm_wrist", "arm_hand", "cup_l", "cup_r", "crate", "lid" }) do
		b[n] = ent:LookupBone(n)
		if not b[n] then return nil end
	end
	ent.mrpArmBones = b
	return b
end

 
local function armTo(ent, b, p)
	local v = p + Vector(0, 0, GRIP) - ARM_S
	local psi = math.deg(math.atan2(v.x, -v.y))
	local s, h = math.sqrt(v.x * v.x + v.y * v.y), v.z
	local d = math.min(math.sqrt(s * s + h * h), ARM_L1 + ARM_L2 - 0.05)
	local c2 = math.Clamp((d * d - ARM_L1 * ARM_L1 - ARM_L2 * ARM_L2) / (2 * ARM_L1 * ARM_L2), -1, 1)
	local a2 = math.acos(c2)
	local a1 = math.atan2(s, h) - math.atan2(ARM_L2 * math.sin(a2), ARM_L1 + ARM_L2 * math.cos(a2))
	a1, a2 = math.deg(a1), math.deg(a2)
	ent:ManipulateBoneAngles(b.arm_base, Angle(0, psi, 0))
	ent:ManipulateBoneAngles(b.arm_upper, Angle(0, 0, a1))
	ent:ManipulateBoneAngles(b.arm_fore, Angle(0, 0, a2))
	ent:ManipulateBoneAngles(b.arm_wrist, Angle(0, 0, 180 - a1 - a2))
	ent:ManipulateBoneAngles(b.arm_hand, Angle(0, psi, 0))
end

 
local function packerSync(ent, now)
	 
	 
	local stale = ent.mrpSyncAt ~= nil and now - ent.mrpSyncAt > 1
	ent.mrpSyncAt = now
	if stale and ent.mrpExit then
		if IsValid(ent.mrpExit.hidden) then ent.mrpExit.hidden:SetNoDraw(false) end
		ent.mrpExit = nil
	end

	local counts = {}
	for i = 1, M.ORES do counts[i] = ent:GetCount(i) end
	local seen = ent.mrpSeen

	local reset, had = not seen, 0
	if seen then
		for i = 1, M.ORES do
			if counts[i] < seen[i] then reset = true end
			had = had + seen[i]
		end
	end
	if reset then
		 
		if seen and had > 0 and not ent.mrpExit and not stale then
			local old = ent.mrpStack or {}
			for _, ore in ipairs(ent.mrpQueue or {}) do old[#old + 1] = ore end
			if ent.mrpCycle and not ent.mrpCycle.dropped then old[#old + 1] = ent.mrpCycle.ore end
			ent.mrpExit = { t0 = now, old = old }
			ent:EmitSound(SND .. "caisse_ferme.ogg", 62, 100, 0.6)
		end
		 
		if ent.mrpCycle then ent.mrpRest, ent.mrpGlide = ent.mrpTip, now end
		 
		ent.mrpStack, ent.mrpQueue, ent.mrpCycle = {}, {}, nil
		for i = 1, M.ORES do for _ = 1, counts[i] do ent.mrpStack[#ent.mrpStack + 1] = i end end
	else
		for i = 1, M.ORES do for _ = 1, counts[i] - seen[i] do ent.mrpQueue[#ent.mrpQueue + 1] = i end end
		 
		while #ent.mrpQueue > 6 do
			ent.mrpStack[#ent.mrpStack + 1] = table.remove(ent.mrpQueue, 1)
		end
	end
	ent.mrpSeen = counts
end

 
 
local STEPS = {
	{ 0.75, "idle",    "pickUp", nil,    "bras_servo_long" },
	{ 0.35, "pickUp",  "pick",   nil,    "bras_servo_court" },
	{ 0.20, "pick",    "pick",   "grip", "bras_pince_ferme" },
	{ 0.35, "pick",    "pickUp", "hold", "bras_servo_court2" },
	{ 0.90, "pickUp",  "slotUp", "hold", "bras_servo_long" },
	{ 0.40, "slotUp",  "slot",   "hold", "bras_servo_court" },
	{ 0.15, "slot",    "slot",   "drop", "bras_pince_ouvre" },
	{ 0.35, "slot",    "slotUp", nil,    "bras_servo_court2" },
}

 
 
local function hideRealCrate(ent, x)
	if x.hidden then return end
	local at = ent:LocalToWorld(E(FLOOR.x + EXIT.x, FLOOR.y + EXIT.y, FLOOR.z + EXIT.z))
	 
	local best, born
	for _, c in MRP.EachOfClass(M.Classes.crate) do
		local t = c:GetCreationTime()
		if CurTime() - t < 2 and (not born or t > born) and not c:GetNoDraw() and c:GetPos():DistToSqr(at) < 24 * 24 then
			best, born = c, t
		end
	end
	if not best then return end
	x.hidden = best
	best:SetNoDraw(true)
	timer.Simple(T_CLOSE + T_OUT + 0.2, function() if IsValid(best) then best:SetNoDraw(false) end end)
end

 
 
local function crateMove(ent, now)
	local x = ent.mrpExit
	if not x then return vector_origin, false end
	local t = now - x.t0
	if t < T_CLOSE then
		hideRealCrate(ent, x)
		return vector_origin, true
	end
	t = t - T_CLOSE
	if t < T_OUT then
		hideRealCrate(ent, x)
		if not x.out then
			x.out = true
			ent:EmitSound(SND .. "caisse_sort.ogg", 66, 100, 0.7)
		end
		local f = t / T_OUT
		 
		return Vector(EXIT.x, EXIT.y * smooth(f), EXIT.z * math.Clamp((f - 0.62) / 0.38, 0, 1) ^ 2), true
	end
	t = t - T_OUT
	if IsValid(x.hidden) then x.hidden:SetNoDraw(false) x.hidden = nil end
	if t < T_IN then
		if not x.back then
			x.back = true
			ent:EmitSound(SND .. "caisse_sort.ogg", 60, 128, 0.4)
		end
		local f = 1 - smooth(t / T_IN)
		return Vector(ENTER.x * f, ENTER.y * f, ENTER.z * math.min(1, f * 4)), false
	end
	ent.mrpExit = nil
	ent:EmitSound(SND .. "bras_pose2.ogg", 58, 80, 0.5)
	return vector_origin, false
end

function Draw.packer(ent)
	local me = LocalPlayer()
	if not IsValid(me) or me:EyePos():DistToSqr(ent:GetPos()) > 1200 * 1200 then return end
	local b = armBones(ent)
	if not b then return end
	local now = CurTime()
	packerSync(ent, now)

	local off, leaving = crateMove(ent, now)
	ent:ManipulateBonePosition(b.crate, off)
	local moving = ent.mrpExit ~= nil

	local cyc = ent.mrpCycle
	local cap = ent.CrateCap and ent:CrateCap() or M.Int("crate_size")
	if not cyc and not moving and #ent.mrpQueue > 0 and #ent.mrpStack < cap then
		 
		local pc = ent.GetPackCycle and ent:GetPackCycle() or 0
		cyc = { t0 = now, ore = table.remove(ent.mrpQueue, 1), slot = math.min(#ent.mrpStack, cap - 1),
			k = pc > 0 and math.Clamp(pc / 3.45, 0.5, 1.5) or 1,
			from = ent.mrpTip or IDLE }        
		ent.mrpCycle = cyc
	end

	 
	local tip, holding, onTray = IDLE, false, false
	 
	 
	local dz = vector_origin
	if cyc then
		dz = Vector(0, 0, (ING_TOP[cyc.ore] or ING_REF / ING_SCALE) * ING_SCALE - ING_REF - SQUASH)
		local sp = slotPos(cyc.slot)
		local at = { idle = cyc.from or IDLE, pickUp = Vector(PICK.x, PICK.y, HOVER_Z), pick = PICK + dz,
			slotUp = Vector(sp.x, sp.y, HOVER_Z), slot = sp + dz }
		local t, done = now - cyc.t0, true
		for k, st in ipairs(STEPS) do
			local dur = st[1] * (cyc.k or 1)
			if t < dur then
				if cyc.step ~= k then
					 
					cyc.step = k
					ent:EmitSound(SND .. st[5] .. ".ogg", 62, math.Clamp(100 / (cyc.k or 1), 80, 135), 0.55)
				end
				tip = LerpVector(smooth(t / dur), at[st[2]], at[st[3]])
				holding = st[4] == "hold" or (st[4] == "grip" and t > dur * 0.5)
				onTray = k <= 2 or (st[4] == "grip" and not holding)
				if st[4] == "drop" and not cyc.dropped then
					cyc.dropped = true
					ent.mrpStack[#ent.mrpStack + 1] = cyc.ore
					ent:EmitSound(SND .. "bras_pose" .. math.random(1, 2) .. ".ogg", 62, math.random(94, 108), 0.6)
				end
				done = false
				break
			end
			t = t - dur
		end
		if done then
			if not cyc.dropped then ent.mrpStack[#ent.mrpStack + 1] = cyc.ore end
			ent.mrpRest = Vector(sp.x, sp.y, HOVER_Z)
			ent.mrpCycle, ent.mrpLast, ent.mrpGlide = nil, now, now
			tip = ent.mrpRest
		end
	else
		 
		local from = ent.mrpRest or IDLE
		local f = smooth((now - (ent.mrpGlide or 0)) / 1.2)
		tip = LerpVector(f, from, IDLE)
		if f >= 1 then ent.mrpRest = nil end
	end
	ent.mrpTip = tip
	armTo(ent, b, tip)

	 
	local sq = Vector(0, 0, holding and -SQUASH or 0)
	ent:ManipulateBonePosition(b.cup_l, sq)
	ent:ManipulateBonePosition(b.cup_r, sq)

	 
	 
	local want = (not moving and (cyc or (now - (ent.mrpLast or -99)) < 4)) and 1 or 0
	 
	local dt = math.min(now - (ent.mrpLidAt or now), 0.1)
	ent.mrpLidAt = now
	local lid = math.Approach(ent.mrpLid or 0, want, dt * (moving and 1 / T_CLOSE or 1.6))
	if want == 1 and (ent.mrpLidWant or 0) == 0 then ent:EmitSound(SND .. "caisse_ouvre.ogg", 60, 100, 0.55) end
	if want == 0 and lid <= 0 and (ent.mrpLid or 0) > 0 and not moving then ent:EmitSound(SND .. "caisse_ferme.ogg", 60, 100, 0.5) end
	ent.mrpLid, ent.mrpLidWant = lid, want
	ent:ManipulateBoneAngles(b.lid, Angle(LID_OPEN * smooth(lid), 0, 0))

	 
	local ang = ent:LocalToWorldAngles(Angle(0, 90, 0))
	local function ingot(ore, p, roll)
		local m = prop(ent, "ing" .. ore, M.IngotModel(ore))
		if not m then return end
		 
		local a = roll and roll > 0.5 and ent:LocalToWorldAngles(Angle(0, 90, roll)) or ang
		drawProp(m, ent:LocalToWorld(E(p.x, p.y, p.z)), a, 1, 1, 1, ING_SCALE)
	end
	if lid > 0.05 then    
		local stack = leaving and ent.mrpExit.old or (not moving and ent.mrpStack) or nil
		if stack then
			for k, ore in ipairs(stack) do ingot(ore, slotPos(k - 1) + off) end
		end
	end
	if cyc and (holding or onTray) then
		if holding then
			ingot(cyc.ore, tip - dz)
		else
			 
			local at, roll = trayAt((now - cyc.t0) / (0.95 * (cyc.k or 1)))
			ingot(cyc.ore, at, roll)
		end
	end
end

function M.FXThink(ent, kind)
	if Think[kind] then Think[kind](ent) end
end

function M.FXDraw(ent, kind)
	if Draw[kind] then Draw[kind](ent) end
end

 
 
 

local flows = {}

local held = {}    

net.Receive("mrp_miner.Flow", function()
	local kind = net.ReadUInt(2)
	local ore = net.ReadUInt(3)
	local duration = net.ReadFloat()       
	local id, stop
	if kind == 2 then
		id = net.ReadUInt(16)
		stop = net.ReadFloat()
	end
	local n = net.ReadUInt(7)

	local pts, len = {}, { 0 }
	for i = 1, n do
		pts[i] = net.ReadVector()
		if i > 1 then len[i] = len[i - 1] + pts[i]:Distance(pts[i - 1]) end
	end

	if n < 2 or #flows > 80 or duration ~= duration then return end

	local f = { kind = kind, ore = ore, pts = pts, len = len, t0 = CurTime() }
	 
	if kind == 3 then f.kind, f.raw = 0, true end
	if kind == 2 then
		 
		f.kind, f.held = 0, true
		f.d, f.stop, f.speed = 0, stop, math.Clamp(duration, 5, 400)
		f.t1 = CurTime() + 300
		held[id] = f
	else
		f.t1 = CurTime() + math.Clamp(duration, 0.2, 120)
	end
	flows[#flows + 1] = f
end)

net.Receive("mrp_miner.FlowMove", function()
	local f = held[net.ReadUInt(16)]
	local stop = net.ReadFloat()
	if f then f.stop = stop end
end)

local function along(f, frac)
	local d = frac * f.len[#f.len]
	for i = 2, #f.pts do
		if d <= f.len[i] then
			local seg = f.len[i] - f.len[i - 1]
			return LerpVector(seg > 0 and (d - f.len[i - 1]) / seg or 0, f.pts[i - 1], f.pts[i]), (f.pts[i] - f.pts[i - 1]):Angle()
		end
	end
	return f.pts[#f.pts], angle_zero
end

hook.Add("Think", "MRP_Miner.Flows", function()
	for i = #flows, 1, -1 do
		local f = flows[i]
		local frac
		if f.held then
			 
			local total = f.len[#f.len]
			local target = f.stop < 0 and total or math.min(f.stop, total)
			f.d = math.Approach(f.d, target, f.speed * FrameTime())
			frac = (f.stop < 0 and f.d >= total or CurTime() > f.t1) and 1 or f.d / math.max(total, 1)
		else
			frac = (CurTime() - f.t0) / (f.t1 - f.t0)
		end

		if frac >= 1 then
			if f.held then for k, v in pairs(held) do if v == f then held[k] = nil end end end
			if IsValid(f.model) then f.model:Remove() end
			table.remove(flows, i)
		else
			f.pos, f.ang = along(f, frac)

			if f.kind == 0 then
				if not IsValid(f.model) then
					f.model = ClientsideModel(f.raw and M.Models.raw or M.Models.rubble, RENDERGROUP_OPAQUE)
					if IsValid(f.model) then
						if not f.raw then f.model:SetModelScale(0.8, 0) end
						local mat = M.PureMaterial(f.ore)
						if mat then f.model:SetMaterial(mat) else f.model:SetColor(oreColor(f.ore)) end
					end
				end
				if IsValid(f.model) then
					 
					f.model:SetPos(f.pos - Vector(0, 0, 0.3))
					f.model:SetAngles(Angle(f.ang.p, f.ang.y, 0))
				end
			end
		end
	end
end)

 
 
local machines = {}
local function refreshMachines()
	for _, c in ipairs({ M.Classes.smelter, M.Classes.press, M.Classes.crusher, M.Classes.plant,
		M.Classes.hub, M.Classes.splitter, M.Classes.packer }) do machines[c] = MRP.EntsOfClass(c) end
end
refreshMachines()
timer.Create("MRP_Miner.MachineList", 1, 0, refreshMachines)
local function each(class) return machines[class] or {} end

 
hook.Add("PostDrawTranslucentRenderables", "MRP_Miner.Glow", function(_, sky)
	if sky then return end

	render.SetMaterial(GLOW)

	 
	for _, f in ipairs(flows) do
		if f.kind == 1 and f.pos then
			local pulse = 26 + math.sin(CurTime() * 14) * 4
			render.DrawSprite(f.pos, pulse, pulse, HOT)
			render.DrawSprite(f.pos, pulse * 0.45, pulse * 0.45, color_white)
		end
	end

	 
	for _, ent in ipairs(each(M.Classes.smelter)) do
		if IsValid(ent) and ent.MRPMinerKind and lidOpen(ent) and near(ent) then
			local s = (ent:GetState() ~= M.S_OFF and 95 or 60) + math.sin(CurTime() * 7) * 6
			render.DrawSprite(ent:LocalToWorld(fxAt("smelter", "mouth", Vector(0, 0, 54)) + Vector(0, 0, 4)), s, s, HOT)
		end
	end

	 
	 
	for _, ent in ipairs(each(M.Classes.press)) do
		if IsValid(ent) and ent.MouldPhase and near(ent) then
			for i = 1, M.MOULDS do
				local phase, heat, frac = ent:MouldPhase(i)
				if phase == "pour" then
					local bottom = ent:LocalToWorld(M.MouldPos[i] + Vector(0, 0, 1))
					 
					local pour = M.Anchors and M.Anchors.press and M.Anchors.press.fx and M.Anchors.press.fx.pour
					local top = ent:LocalToWorld(pour and pour[i] or (M.MouldPos[i] + Vector(0, 0, 13)))
					local w = 2.2 * math.min(1, (1 - frac) * 4)
					render.SetMaterial(STREAM)
					render.DrawBeam(top, bottom, w, CurTime() * 3, CurTime() * 3 + 1, HOT)
					render.SetMaterial(GLOW)
					render.DrawSprite(bottom, 18, 18, HOT)
				end
				if phase ~= "empty" and heat > 0.05 then
					local s = 34 * heat
					render.DrawSprite(ent:LocalToWorld(M.MouldPos[i] + Vector(0, 0, 4)), s, s, Color(255, 110, 30, 255 * heat))
				end
			end
		end
	end
end)


 
 
 
 
 

 
 
local function busy(ent, now, linger)
	if now then ent.mrpBusyAt = CurTime() end
	return CurTime() - (ent.mrpBusyAt or -99) < linger and not M.Unpowered(ent)
end

local LOOPS = {
	[M.Classes.crusher] = { file = "mrp_miner/concasseur_boucle.wav", level = 72, vol = 0.75 },
	[M.Classes.smelter] = { file = "mrp_miner/four_boucle.wav",       level = 70, vol = 0.6 },
	[M.Classes.plant]   = { file = "mrp_miner/centrale_boucle.wav",   level = 78, vol = 0.8,
		on = function(e) return e:Running() end },
	 
	 
	[M.Classes.press]   = { file = "mrp_miner/presse_boucle.wav",     level = 70, vol = 0.55,
		on = function(e)
			if not e.MouldPhase then return false end
			for i = 1, M.MOULDS do
				local ph = e:MouldPhase(i)
				if ph == "pour" or ph == "cool" or ph == "press" then return not M.Unpowered(e) end
			end
			return false
		end },
	 
	[M.Classes.hub]     = { file = "mrp_miner/crible_boucle.wav",     level = 72, vol = 0.5,
		on = function(e) return busy(e, CurTime() - e:GetPulse() < 0.5, 2) end },
	 
	[M.Classes.splitter] = { file = "mrp_miner/repartiteur_boucle.wav", level = 66, vol = 0.5,
		on = function(e) return CurTime() - e:GetPulse() < 4 and not M.Unpowered(e) end },
	 
	 
	[M.Classes.packer]  = { file = "mrp_miner/emballeur_boucle.wav",  level = 64, vol = 0.18,
		on = function(e) return busy(e, e.mrpCycle ~= nil or e.mrpExit ~= nil, 2) end },
}
local LOOP_RANGE = 1400

timer.Create("MRP_Miner.MachineLoops", 0.3, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local eye = me:EyePos()

	for class, def in pairs(LOOPS) do
		for _, ent in ipairs(each(class)) do
			 
			 
			 
			 
			if not IsValid(ent) or not ent.MRPMinerKind then continue end
			 
			local working
			if def.on then working = def.on(ent) else working = ent:GetState() == M.S_WORKING and not M.Unpowered(ent) end
			local on = working and ent:GetPos():DistToSqr(eye) < LOOP_RANGE * LOOP_RANGE

			if on and not ent.mrpLoop then
				ent.mrpLoop = CreateSound(ent, def.file)
				ent.mrpLoop:SetSoundLevel(def.level)
				ent.mrpLoop:PlayEx(0, 100)
				ent.mrpLoop:ChangeVolume(def.vol, 0.6)
			elseif not on and ent.mrpLoop then
				local snd = ent.mrpLoop
				ent.mrpLoop = nil
				snd:FadeOut(0.6)
			end
		end
	end
end)

