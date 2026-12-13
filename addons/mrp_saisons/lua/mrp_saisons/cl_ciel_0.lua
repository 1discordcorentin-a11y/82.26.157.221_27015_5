-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/cl_ciel.lua






















local S = MRP_Saisons

S.Sky = S.Sky or {}

local K = S.Sky
local SND_BELLS = "sound/mrp_saisons/noel/grelots.ogg"
local SND_HOHO = "sound/mrp_saisons/noel/hohoho.ogg"
local DESCENT = 3500

local GLOW = Material("sprites/light_glow02_add")

 
 
 

local function prepare(f)
	f.cum = { 0 }

	for i = 2, #f.pts do f.cum[i] = f.cum[i - 1] + f.pts[i - 1]:Distance(f.pts[i]) end

	f.total = f.cum[#f.pts]
end

 
local function cr(p0, p1, p2, p3, t)
	local t2, t3 = t * t, t * t * t

	return 0.5 * ((p1 * 2) + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3)
end

 
local function at(f, d)
	local pts, cum = f.pts, f.cum
	local n = #pts

	if d <= 0 then return pts[1] end
	if d >= f.total then return pts[n] end

	local i = 1
	while i < n - 1 and cum[i + 1] < d do i = i + 1 end

	local seg = cum[i + 1] - cum[i]
	local t = seg > 0 and (d - cum[i]) / seg or 0

	return cr(pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(n, i + 2)], t)
end

 
 
 

local function stop(f)
	if not f then return end

	for _, e in ipairs(f.ents or {}) do
		if IsValid(e.ent) then e.ent:Remove() end
	end
	if IsValid(f.bells) then f.bells:Stop() end
	if f.emitter then f.emitter:Finish() f.emitter = nil end
	if f.sparks then f.sparks:Finish() f.sparks = nil end

	f.ents, f.bells = nil, nil
end

local function csModel(path, scale)
	if path == "" or not file.Exists(path, "GAME") then return nil end

	local e = ClientsideModel(path, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end

	e:SetNoDraw(true)
	e:SetModelScale(scale or 1, 0)
	e:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))

	return e
end






local function start(f)
	prepare(f)

	f.ents = {}

	local sleigh = csModel(f.model, 1)
	if sleigh then
		local mn = sleigh:GetModelBounds()
		f.ents[#f.ents + 1] = { ent = sleigh, off = Vector(0, 0, 0), phase = 0, lead = false, main = true }
		f.front = 0
	end

	 
	local n = f.beasts or 0
	local s0 = 240

	for k = 1, n do
		local e = csModel(f.team, 1)
		if e then
			local seq = e:LookupSequence("Run")
			if seq and seq >= 0 then e:ResetSequence(seq) end
			local row = math.floor((k - 1) / 2)
			local alone = (k == n) and (n % 2 == 1)
			local side = alone and 0 or ((k % 2 == 1) and -52 or 52)
			f.ents[#f.ents + 1] = {
				ent = e, off = Vector(s0 + row * 175, side, -26), phase = k * 0.37,
				beast = true, side = side == 0 and 1 or (side > 0 and 1 or -1),
			}
		end
	end

	sound.PlayFile(SND_BELLS, "3d noplay noblock", function(ch)
		if not IsValid(ch) then return end
		if K.flight ~= f then ch:Stop() return end

		ch:EnableLooping(true)
		ch:Set3DFadeDistance(1100, 0)
		ch:SetVolume(S.SkyVolume())
		ch:SetPos(f.pos or f.pts[1])
		ch:Play()
		f.bells = ch
	end)
end

net.Receive(S.NetCiel, function()
	if not net.ReadBool() then return end

	local f = { id = net.ReadUInt(16), model = net.ReadString(), team = net.ReadString(), beasts = net.ReadUInt(4), turn = net.ReadFloat(),
		t0 = net.ReadFloat(), speed = net.ReadFloat(), crash = net.ReadBool() }
	f.desc = net.ReadFloat()
	if f.desc <= 0 then f.desc = DESCENT end
	local n = net.ReadUInt(8)

	f.pts = {}
	for i = 1, n do f.pts[i] = net.ReadVector() end

	if #f.pts < 2 or f.speed <= 0 then return end

	if K.flight and K.flight.id == f.id then return end

	stop(K.flight)
	K.flight = f
	start(f)
end)

local function ask()
	net.Start(S.NetCiel)
	net.SendToServer()
end

hook.Add("InitPostEntity", "MRP_Saisons.Ciel", function() timer.Simple(5, ask) end)

if IsValid(LocalPlayer()) then timer.Simple(1, ask) end

 
 
 

local function smokeAt(em, pos, vel, dark, size, life)
	local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos)
	if not p then return end

	p:SetVelocity(vel + VectorRand() * 30)
	p:SetDieTime(life)
	p:SetStartAlpha(200)
	p:SetEndAlpha(0)
	p:SetStartSize(size)
	p:SetEndSize(size * 4)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-1, 1))
	p:SetColor(dark, dark, dark)
	p:SetAirResistance(40)
	p:SetGravity(Vector(0, 0, 25))
end

local function fireAt(em, pos, vel)
	local p = em:Add("particles/flamelet" .. math.random(1, 5), pos)
	if not p then return end

	p:SetVelocity(vel + VectorRand() * 40)
	p:SetDieTime(math.Rand(0.3, 0.7))
	p:SetStartAlpha(255)
	p:SetEndAlpha(0)
	p:SetStartSize(math.Rand(14, 26))
	p:SetEndSize(4)
	p:SetRoll(math.Rand(0, 360))
	p:SetColor(255, 200, 150)
end

local SPARK = "sprites/light_glow02_add"

 
local function spark(em, at, back)
	local p = em:Add(SPARK, at)
	if not p then return end

	p:SetVelocity(back * math.Rand(20, 60) + VectorRand() * 18 - Vector(0, 0, 10))
	p:SetDieTime(math.Rand(1.2, 2.4))
	p:SetStartAlpha(255)
	p:SetEndAlpha(0)
	p:SetStartSize(math.Rand(9, 18))
	p:SetEndSize(0)
	p:SetGravity(Vector(0, 0, -45))
	p:SetAirResistance(25)
	if math.random() < 0.7 then p:SetColor(255, math.random(190, 225), math.random(90, 140)) else p:SetColor(255, 250, 240) end
end

 
local function star(em, at, back)
	local p = em:Add(SPARK, at)
	if not p then return end

	p:SetVelocity(back * math.Rand(10, 40) + VectorRand() * 10)
	p:SetDieTime(math.Rand(0.6, 1.2))
	p:SetStartAlpha(255)
	p:SetEndAlpha(0)
	p:SetStartSize(math.Rand(26, 44))
	p:SetEndSize(2)
	p:SetColor(255, 235, 190)
end

 
local function dust(em, at)
	local p = em:Add(SPARK, at)
	if not p then return end

	p:SetVelocity(VectorRand() * 30 + Vector(0, 0, -40))
	p:SetDieTime(math.Rand(3, 5))
	p:SetStartAlpha(230)
	p:SetEndAlpha(0)
	p:SetStartSize(math.Rand(4, 8))
	p:SetEndSize(1)
	p:SetGravity(Vector(0, 0, -90))
	p:SetAirResistance(30)
	p:SetRoll(math.Rand(0, 360))
	if math.random() < 0.5 then p:SetColor(255, 215, 120) else p:SetColor(220, 235, 255) end
end

 
local function burst(pos, n, force)
	local em = ParticleEmitter(pos)
	if not em then return end

	for _ = 1, n do
		local p = em:Add(SPARK, pos + VectorRand() * 20)
		if p then
			p:SetVelocity(VectorRand():GetNormalized() * math.Rand(80, 260) * (force or 1))
			p:SetDieTime(math.Rand(0.8, 1.8))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(10, 22))
			p:SetEndSize(0)
			p:SetGravity(Vector(0, 0, -120))
			p:SetAirResistance(60)
			if math.random() < 0.6 then p:SetColor(255, math.random(190, 230), math.random(90, 150)) else p:SetColor(255, 255, 255) end
		end
	end

	em:Finish()
end

local firework, ring
local FIREWORK = { { 255, 60, 50 }, { 60, 230, 100 }, { 255, 200, 80 }, { 255, 255, 255 }, { 90, 150, 255 } }

 
function firework(at, c)
	local em = ParticleEmitter(at)
	if not em then return end

	for _ = 1, 45 do
		local p = em:Add(SPARK, at)
		if p then
			p:SetVelocity(VectorRand():GetNormalized() * math.Rand(260, 480))
			p:SetDieTime(math.Rand(1.4, 2.4))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(14, 24))
			p:SetEndSize(0)
			p:SetGravity(Vector(0, 0, -170))
			p:SetAirResistance(90)
			p:SetColor(c[1], c[2], c[3])
		end
	end

	local core = em:Add(SPARK, at)
	if core then
		core:SetDieTime(0.35)
		core:SetStartAlpha(255)
		core:SetEndAlpha(0)
		core:SetStartSize(220)
		core:SetEndSize(40)
		core:SetColor(c[1], c[2], c[3])
	end

	em:Finish()
end

 
function ring(em, pos, ang)
	for k = 1, 18 do
		local a = k / 18 * math.pi * 2
		local dir = ang:Right() * math.cos(a) + ang:Forward() * math.sin(a)
		local p = em:Add(SPARK, pos + dir * 90)
		if p then
			p:SetVelocity(dir * 260)
			p:SetDieTime(0.9)
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(16)
			p:SetEndSize(2)
			p:SetAirResistance(120)
			p:SetColor(255, 240, 200)
		end
	end
end

local function impact(f)
	local pos = f.pts[#f.pts]

	sound.Play("ambient/explosions/explode_" .. math.random(1, 5) .. ".wav", pos, 140, 95, 1)
	sound.Play("physics/wood/wood_crate_break" .. math.random(1, 5) .. ".wav", pos, 120, 80, 1)
	sound.Play("physics/metal/metal_box_impact_hard" .. math.random(1, 3) .. ".wav", pos, 110, 70, 1)

	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetScale(2)
	ed:SetMagnitude(2)
	util.Effect("ThumperDust", ed)

	 
	local em = ParticleEmitter(pos)
	if em then
		for _ = 1, 40 do
			local dir = VectorRand()
			dir.z = math.abs(dir.z) * 0.6
			smokeAt(em, pos + VectorRand() * 60 + Vector(0, 0, 30), dir:GetNormalized() * math.Rand(120, 320), math.random(225, 250), math.Rand(90, 150), math.Rand(4.5, 7))
		end
		em:Finish()
	end
	if MRP.Fx and MRP.Fx.Burst then
		for _ = 1, 3 do MRP.Fx.Burst(pos + VectorRand() * 80 + Vector(0, 0, 40), "neige") end
	end
end

 
 
local TEAM_OUT = 5000

local function team(f, now)
	local tm = f.pack
	local T = (now - tm.t) * f.speed
	local base = tm.pos + tm.fwd * T

	tm.alpha = math.Clamp((TEAM_OUT - T) / 1500, 0, 1)
	tm.done = T >= TEAM_OUT
	if not tm.poof and TEAM_OUT - T < 600 then
		tm.poof = true
		burst(base, 60, 1.3)
	end

	for _, it in ipairs(f.ents or {}) do
		if it.beast and IsValid(it.ent) then
			it.ent:SetCycle((now * 1.5 + it.phase) % 1)
			local wpos = LocalToWorld(it.off + Vector(0, 0, math.sin(now * 4 + it.phase * 3) * 3), Angle(), base, tm.ang)
			it.ent:SetPos(wpos)
			it.ent:SetAngles(tm.ang)
			it.wpos, it.fade, it.gone = wpos, tm.alpha, tm.done
		end
	end

	if IsValid(f.bells) then
		f.bells:SetPos(base)
		f.bells:SetVolume(S.SkyVolume() * tm.alpha)
	end

	return base
end

hook.Add("Think", "MRP_Saisons.Ciel", function()
	local f = K.flight
	if not f then return end

	local now = CurTime()
	local d = (now - f.t0) * f.speed

	if d >= f.total then
		if f.crash and not f.hit then
			f.hit = true
			impact(f)
			for _, it in ipairs(f.ents or {}) do
				if it.main then it.gone = true end
			end
		end

		 
		if f.pack and not f.pack.done then
			team(f, now)
			return
		end

		stop(f)
		K.flight = nil
		return
	end

	local pos = at(f, d)
	local fwd = at(f, d + 40) - at(f, math.max(0, d - 40))
	local ang = fwd:Angle()

	 
	local ahead = (at(f, d + 300) - at(f, d + 260)):Angle().y
	local behind = (at(f, math.max(0, d - 260)) - at(f, math.max(0, d - 300))):Angle().y
	local roll = math.Clamp(math.AngleDifference(ahead, behind) * -0.6, -25, 25)

	local left = f.total - d
	local fall = f.crash and math.Clamp(1 - left / f.desc, 0, 1) or 0

	if fall > 0 then
		 
		roll = roll + math.sin(now * 2) * 8 * fall
	end

	 
	if f.crash and not f.pack and left < f.desc + 200 then
		local ta = Angle(ang.p, ang.y, 0)
		f.pack = { t = now, pos = pos, ang = ta, fwd = ta:Forward() }
	end

	ang.r = roll
	pos = pos + Vector(0, 0, math.sin(now * 1.3) * 6 * (1 - fall))

	f.pos = pos
	 
	f.alpha = math.Clamp(d / 1500, 0, 1) * (f.crash and 1 or math.Clamp((f.total - d) / 1500, 0, 1))

	 
	 
	local mang = Angle(ang.p, ang.y, ang.r)
	mang:RotateAroundAxis(mang:Up(), f.turn or 0)

	f.mang, f.ang = mang, ang
	f.fall = fall

	if f.pack then team(f, now) end

	for _, it in ipairs(f.ents or {}) do
		if IsValid(it.ent) and not (it.beast and f.pack) then
			local off = it.off
			if it.beast then
				 
				it.ent:SetCycle((now * 1.5 + it.phase) % 1)
				off = off + Vector(0, 0, math.sin(now * 4 + it.phase * 3) * 3)
				local wpos = LocalToWorld(off, Angle(), pos, ang)
				it.ent:SetPos(wpos)
				it.ent:SetAngles(ang)
				it.wpos = wpos
			else
				it.ent:SetPos(pos)
				it.ent:SetAngles(mang)
				it.wpos = pos
			end
		end
	end

	 
	if not f.poofIn and (f.alpha or 0) > 0.05 then
		f.poofIn = true
		burst(pos, 60, 1.3)
		sound.Play("garrysmod/save_load" .. math.random(1, 4) .. ".wav", pos, 95, 90, 1)
	end
	if not f.crash and not f.poofOut and f.total - d < 600 then
		f.poofOut = true
		burst(pos, 60, 1.3)
	end

	 
	if (f.nextSpark or 0) < now and (f.alpha or 1) > 0.2 then
		 
		f.nextSpark = now + (EyePos():DistToSqr(pos) > 5000 * 5000 and 0.07 or 0.035)
		f.sparks = f.sparks or ParticleEmitter(pos)
		if f.sparks then
			local back = -ang:Forward()
			for _ = 1, 4 do
				spark(f.sparks, LocalToWorld(Vector(-110, math.Rand(-50, 50), math.Rand(-40, 10)), Angle(), pos, ang), back)
			end
			if fall <= 0 and math.random() < 0.35 then
				star(f.sparks, LocalToWorld(Vector(math.Rand(-140, -80), math.Rand(-40, 40), math.Rand(-30, 10)), Angle(), pos, ang), back)
			end
			for _ = 1, 2 do
				local it = f.ents[math.random(#f.ents)]
				if it and it.beast and it.wpos and not it.gone then spark(f.sparks, it.wpos + Vector(math.Rand(-40, 40), math.Rand(-20, 20), 6), back) end
			end
			if math.random() < 0.4 then dust(f.sparks, LocalToWorld(Vector(math.Rand(-200, 600), math.Rand(-60, 60), -40), Angle(), pos, ang)) end
		end
	end

	 
	if (f.nextTrail or 0) < now then
		f.nextTrail = now + 0.04
		f.trail = f.trail or {}
		table.insert(f.trail, 1, (LocalToWorld(Vector(-90, 0, -10), Angle(), pos, ang)))
		f.trail[76] = nil
	end

	 
	if (f.alpha or 0) > 0.5 and f.sparks and fall <= 0 then
		if (f.nextFirework or 0) < now then
			f.nextFirework = now + math.Rand(2.2, 4)
			local c = FIREWORK[math.random(#FIREWORK)]
			firework(LocalToWorld(Vector(math.Rand(0, 400), math.Rand(-120, 120), math.Rand(-160, -60)), Angle(), pos, ang), c)
		end
		if (f.nextRing or 0) < now then
			f.nextRing = now + 1.1
			ring(f.sparks, pos, ang)
		end
	end

	 
	local dl = DynamicLight(0x5A15)
	if dl then
		local day = (MRP_Cycle and MRP_Cycle.Running and MRP_Cycle.Running() and MRP_Cycle.GetFactors()) or 1
		dl.pos = LocalToWorld(Vector(300, 0, -40), Angle(), pos, ang)
		dl.r, dl.g, dl.b = 255, 196, 110
		dl.brightness = Lerp(day, 4, 1.5) * (f.alpha or 1) * (1 - fall)
		dl.size = Lerp(day, 1300, 700)
		dl.decay = 3000
		dl.dietime = CurTime() + 0.25
	end

	if IsValid(f.bells) and not f.pack then
		f.bells:SetPos(pos)
		f.bells:SetVolume(S.SkyVolume() * (1 - fall * 0.6) * f.alpha)
	end

	 
	if not f.laughed and not f.crash then
		local eye = EyePos()
		if pos:DistToSqr(eye) < 3000 * 3000 then
			f.laughed = true
			sound.PlayFile(SND_HOHO, "3d noblock", function(ch)
				if not IsValid(ch) then return end
				ch:Set3DFadeDistance(1400, 0)
				ch:SetVolume(S.SkyVolume())
				ch:SetPos(pos)
				ch:Play()
			end)
		end
	end

	 
	if fall > 0 and (f.nextSmoke or 0) < now then
		f.nextSmoke = now + 0.035
		f.emitter = f.emitter or ParticleEmitter(pos)

		if f.emitter then
			f.emitter:SetPos(pos)
			local back = -ang:Forward()
			smokeAt(f.emitter, pos + back * 40 + Vector(0, 0, 20), back * 60, 40 + math.random(0, 30), 26, 3.5)
			if math.random() < 0.6 then fireAt(f.emitter, pos + back * 30 + Vector(0, 0, 18), back * 80) end
		end
	end
end)

 
 
 

local function dayFactor()
	return (MRP_Cycle and MRP_Cycle.Running and MRP_Cycle.Running() and MRP_Cycle.GetFactors()) or 1
end

hook.Add("PostDrawOpaqueRenderables", "MRP_Saisons.Ciel", function(depth, sky)
	if depth or sky then return end

	local f = K.flight
	if not f or not f.ents or #f.ents == 0 then return end

	local day = dayFactor()
	local top = Lerp(day, 0.22, 1.05)
	local side = Lerp(day, 0.13, 0.62)
	local low = Lerp(day, 0.07, 0.34)
	local blue = Lerp(day, 1.25, 1.0)         

	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(f.pos or f.pts[1])
	render.ResetModelLighting(side, side, side * blue)
	render.SetModelLighting(BOX_TOP, top, top, top * blue)
	render.SetModelLighting(BOX_BOTTOM, low, low, low * blue)
	render.SetLocalModelLights({})

	for _, it in ipairs(f.ents) do
		if IsValid(it.ent) and not it.gone then
			local a = (f.alpha or 1) * (it.fade or 1)
			if a < 0.99 then render.SetBlend(a) end
			it.ent:DrawModel()
			render.SetBlend(1)
		end
	end

	render.SuppressEngineLighting(false)
end)

local GOLD = Color(255, 205, 120)
local RIBBON = Material("trails/laser")
local RIB, CORE = Color(255, 190, 90), Color(255, 250, 230)

hook.Add("PostDrawTranslucentRenderables", "MRP_Saisons.CielHalo", function(depth, sky)
	if depth or sky then return end

	local f = K.flight
	if not f or not f.ents or not f.pos then return end

	local day = dayFactor()
	local a0 = (f.alpha or 1) * Lerp(day, 1, 0.55)
	local a = f.hit and 0 or a0 * (1 - (f.fall or 0))
	local t = CurTime()

	 
	if f.trail and #f.trail > 2 then
		local n = #f.trail
		render.SetMaterial(RIBBON)
		render.StartBeam(n)
		for i, p in ipairs(f.trail) do
			local u = (i - 1) / (n - 1)
			RIB.a = 220 * a * (1 - u) ^ 1.3
			render.AddBeam(p, 70 * (1 - u) + 6, u * 3, RIB)
		end
		render.EndBeam()
		render.StartBeam(n)
		for i, p in ipairs(f.trail) do
			local u = (i - 1) / (n - 1)
			CORE.a = 255 * a * (1 - u) ^ 2
			render.AddBeam(p, 22 * (1 - u) + 2, u * 3, CORE)
		end
		render.EndBeam()
	end

	render.SetMaterial(GLOW)

	local pulse = 1 + 0.25 * math.sin(t * 4)
	GOLD.a = 200 * a
	render.DrawSprite(f.pos, 300 * pulse, 300 * pulse, GOLD)

	for _, it in ipairs(f.ents) do
		if it.beast and it.wpos and not it.gone then
			local s = 110 + 20 * math.sin(t * 5 + it.phase * 4)
			GOLD.a = 130 * a0 * (it.fade or 1)
			render.DrawSprite(it.wpos + Vector(0, 0, 40), s, s, GOLD)
		end
	end
end)

 
 
 
 

K.Falls = K.Falls or {}

net.Receive(S.NetLargage, function()
	local from, to, T = net.ReadVector(), net.ReadVector(), math.Clamp(net.ReadFloat(), 0.5, 6)
	local model, col = net.ReadString(), net.ReadColor()

	if not file.Exists(model, "GAME") then return end

	local e = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return end

	e:SetColor(col)
	e:SetPos(from)
	K.Falls[#K.Falls + 1] = { ent = e, from = from, to = to, t0 = CurTime(), T = T, spin = math.Rand(-400, 400), em = ParticleEmitter(from) }
end)

hook.Add("Think", "MRP_Saisons.Largages", function()
	if #K.Falls == 0 then return end

	local now = CurTime()

	for i = #K.Falls, 1, -1 do
		local c = K.Falls[i]
		local u = math.Clamp((now - c.t0) / c.T, 0, 1)

		if u >= 1 or not IsValid(c.ent) then
			if IsValid(c.ent) then c.ent:Remove() end
			if c.em then c.em:Finish() end
			burst(c.to + Vector(0, 0, 10), 40, 0.9)
			sound.Play("player/footsteps/snow" .. math.random(1, 6) .. ".wav", c.to, 80, 90, 1)
			table.remove(K.Falls, i)
		else
			 
			local p = LerpVector(u, c.from, c.to)
			p.z = c.from.z + (c.to.z - c.from.z) * u * u
			c.ent:SetPos(p)
			c.ent:SetAngles(Angle(math.sin(now * 3) * 20, (now - c.t0) * c.spin, math.cos(now * 2.5) * 20))

			if c.em and (c.next or 0) < now then
				c.next = now + 0.03
				spark(c.em, p + VectorRand() * 6, Vector(0, 0, 1))
			end
		end
	end
end)

 
 
 

local wrecks, nextScan, em = {}, 0, nil

hook.Add("Think", "MRP_Saisons.Epave", function()
	local now = CurTime()

	if now > nextScan then
		nextScan = now + 1
		wrecks = {}

		for _, e in MRP.EachOfClass("mrp_event_entity") do
			if e:GetNW2Bool("mrp_saisons.epave") then wrecks[#wrecks + 1] = e end
		end
	end

	if #wrecks == 0 then
		if em then em:Finish() em = nil end
		return
	end

	local eye = EyePos()

	for _, e in ipairs(wrecks) do
		if IsValid(e) and (e.MRP_NextSmoke or 0) < now and e:GetPos():DistToSqr(eye) < 5000 * 5000 then
			e.MRP_NextSmoke = now + 0.14
			em = em or ParticleEmitter(e:GetPos())

			if em then
				local base = e:WorldSpaceCenter() + Vector(0, 0, 20)
				smokeAt(em, base + VectorRand() * 12, Vector(math.Rand(-15, 15), math.Rand(-15, 15), 70), 70 + math.random(0, 40), 22, 6)
				if math.random() < 0.35 then fireAt(em, base + VectorRand() * 10, Vector(0, 0, 50)) end
			end
		end
	end
end)

hook.Add("ShutDown", "MRP_Saisons.Ciel", function() stop(K.flight) end)

