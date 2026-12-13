-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/cl_model.lua


















local P = MRP_Printer

local SPEED = 0.35    

 
 
local function paperSpeed(ent)
	local def = P.Anchors and P.AnchorKey and P.Anchors[P.AnchorKey[ent:GetModel() or ""] or ""]
	return def and def.paper and def.paper.speed or SPEED
end

 
 
 
local function printing(ent)
	return IsValid(ent) and ent:GetClass() == P.Class and isfunction(ent.GetOn) and ent:GetOn()
		and ent:GetBattery() > 0 and not ent:IsFull() and ent:GetActionKind() ~= P.ACT_SEIZE
end

matproxy.Add({
	name = "RPMoneyPaper",

	init = function(self, mat, values)
		self.ResultTo = values.resultvar
	end,

	bind = function(self, mat, ent)
		if not self.ResultTo then return end

		 
		 
		local offset = 0

		if IsValid(ent) then
			local now = RealTime()
			local last = ent.mrpPaperTime or now

			offset = ent.mrpPaper or 0

			if printing(ent) then offset = (offset + (now - last) * paperSpeed(ent)) % 1 end

			ent.mrpPaper = offset
			ent.mrpPaperTime = now
		end

		 
		 
		 
		local m = Matrix()
		m:Translate(Vector(0, -offset, 0))

		mat:SetMatrix(self.ResultTo, m)
	end,
})





















local LAMP_ON = Vector(1, 1, 1)
local LAMP_OFF = Vector(0.1, 0.1, 0.1)
local BLINK = 2.5                     
local UNDO_MAX = 12                   

local function blink()
	return (RealTime() * BLINK) % 1 < 0.55
end

local function untinted(v, ent)
	local c = IsValid(ent) and ent:GetColor() or color_white
	return Vector(v.x * math.min(255 / math.max(c.r, 1), UNDO_MAX), v.y * math.min(255 / math.max(c.g, 1), UNDO_MAX),
		v.z * math.min(255 / math.max(c.b, 1), UNDO_MAX))
end

 
 
local LED = {
	green = Vector(0.3, 1, 0.45),
	amber = Vector(1, 0.6, 0.12),
	red = Vector(1, 0.15, 0.1),
	off = Vector(0.08, 0.08, 0.08),
}

 
 
local function statusColor(ent)
	if not IsValid(ent) or ent:GetClass() ~= P.Class or not isfunction(ent.Status) then return LED.off end

	local status = ent:Status()

	if status == "steal" or status == "seize" then return blink() and LED.red or LED.off end
	if printing(ent) then return ent:GetHP() < ent:GetMaxHP() * 0.35 and LED.red or LED.green end
	if status == "full" or status == "empty" then return LED.amber end

	return LED.off
end

 
local function lampOn(ent, lamp)
	if not IsValid(ent) or ent:GetClass() ~= P.Class or not isfunction(ent.Status) then return false end

	local status = ent:Status()

	if lamp == "green" or lamp == "uv" then return printing(ent) end
	if lamp == "amber" then return status == "full" or status == "empty" end
	if lamp == "red" then
		if status == "steal" or status == "seize" then return blink() end
		return printing(ent) and ent:GetHP() < ent:GetMaxHP() * 0.35
	end

	return false
end

matproxy.Add({
	name = "MRPPrinterLamp",

	init = function(self, mat, values)
		self.Lamp = values.lamp
	end,

	bind = function(self, mat, ent)
		local v
		if self.Lamp == "status" then v = statusColor(ent) else v = lampOn(ent, self.Lamp) and LAMP_ON or LAMP_OFF end
		mat:SetVector("$selfillumtint", untinted(v, ent))
	end,
})

local function ledColor(rack, slot)
	if not IsValid(rack) or not isfunction(rack.GetSlot) or not slot then return LED.off end

	local ent = rack:GetSlot(slot)
	if not IsValid(ent) or not isfunction(ent.Status) then return LED.off end

	local status = ent:Status()

	if status == "steal" or status == "seize" then return blink() and LED.red or LED.off end
	if status == "damaged" then return LED.red end
	if status == "full" or status == "empty" then return LED.amber end
	if status == "running" then return LED.green end

	return LED.off
end

matproxy.Add({
	name = "MRPRackLed",

	init = function(self, mat, values)
		self.Slot = tonumber(values.slot)
	end,

	bind = function(self, mat, ent)
		mat:SetVector("$selfillumtint", untinted(ledColor(ent, self.Slot), ent))
	end,
})









local ANIM_DIST = 1400

 
P.AnchorKey = P.AnchorKey or {}

local function spinAngle(axis, a)
	if axis == "p" then return Angle(a, 0, 0) end
	if axis == "y" then return Angle(0, a, 0) end
	return Angle(0, 0, a)
end

 
local function bonesOf(ent, def)
	local mdl = ent:GetModel()
	if ent.mrpAnimModel == mdl then return ent.mrpAnimBones end

	local out = {}
	for name in pairs(def.bones or {}) do
		local id = ent:LookupBone(name)
		if id then out[name] = id end
	end

	ent.mrpAnimModel, ent.mrpAnimBones, ent.mrpAnimState = mdl, out, {}
	return out
end

local function setAngle(ent, st, bone, key, ang)
	if st[key] == ang.p + ang.y * 1000 + ang.r * 1000000 then return end
	st[key] = ang.p + ang.y * 1000 + ang.r * 1000000
	ent:ManipulateBoneAngles(bone, ang)
end

 
local function spin(ent, def, bones, dt, on)
	local st = ent.mrpAnimState
	st.angles = st.angles or {}

	for name, m in pairs(def.motions or {}) do
		local bone = bones[name]
		if bone and m.spin then
			if on(name) then st.angles[name] = ((st.angles[name] or 0) + m.rate * dt) % 360 end
			setAngle(ent, st, bone, name, spinAngle(m.spin, st.angles[name] or 0))
		end
	end
end

local function clock(ent)
	local now = RealTime()
	local dt = math.Clamp(now - (ent.mrpAnimTime or now), 0, 0.1)
	ent.mrpAnimTime = now
	return dt
end

function P.Animate(ent)
	local def = P.Anchors and P.Anchors[P.AnchorKey[ent:GetModel() or ""] or ""]
	if not def then return end

	local dt = clock(ent)
	if EyePos():DistToSqr(ent:GetPos()) > ANIM_DIST * ANIM_DIST then return end

	local bones = bonesOf(ent, def)
	local st = ent.mrpAnimState
	local busy = printing(ent)
	local on = isfunction(ent.GetOn) and ent:GetOn()

	 
	spin(ent, def, bones, dt, function(name) return name == "fan" and on or busy end)

	local head, shuttle = bones.head, def.motions and def.motions.head
	if head and shuttle then
		if busy then st.head = ((st.head or 0) + dt / shuttle.period) % 1 end
		local x = math.Round(math.sin((st.head or 0) * math.pi * 2), 3)
		if st.headPos ~= x then
			st.headPos = x
			ent:ManipulateBonePosition(head, shuttle.right.pos * x)
		end
	end

	 
	 
	if isfunction(ent.GetMoney) then
		local frac = math.Clamp(ent:GetMoney() / math.max(ent:GetCapacity(), 1), 0, 1)
		for name, mo in pairs(def.motions or {}) do
			local bone = bones[name]
			if bone and mo.fill then
				local lo, hi = mo.fill[1], mo.fill[2]
				local f = math.Round(math.Clamp((frac - lo) / math.max(hi - lo, 0.001), 0, 1), 3)
				if st[name] ~= f then
					st[name] = f
					ent:ManipulateBoneScale(bone, Vector(1, 1, math.max(f, 0.001)))
				end
			end
		end
	end

	 
	local stack = bones.stack
	if stack and isfunction(ent.GetMoney) then
		local cap = math.max(ent:GetCapacity(), 1)
		local frac = math.Round(math.Clamp(ent:GetMoney() / cap, 0, 1), 3)
		if st.stack ~= frac then
			st.stack = frac
			ent:ManipulateBoneScale(stack, Vector(1, 1, math.max(frac, 0.001)))
		end
	end
end

 
function P.AnimateRack(rack)
	local def = P.Anchors and P.Anchors[P.AnchorKey[rack:GetModel() or ""] or ""]
	if not def then return end

	local dt = clock(rack)
	if EyePos():DistToSqr(rack:GetPos()) > ANIM_DIST * ANIM_DIST then return end

	local bones = bonesOf(rack, def)
	spin(rack, def, bones, dt, function(name)
		local slot = tonumber(name:match("^fan_(%d+)$"))
		local ent = slot and isfunction(rack.GetSlot) and rack:GetSlot(slot)
		return IsValid(ent) and isfunction(ent.GetOn) and ent:GetOn() or false
	end)
end






local SMOKE = "particle/particle_smokegrenade"

local function emit(ent, vents, count)
	local cfg = P.Steam
	local emitter = ParticleEmitter(ent:GetPos())
	if not emitter then return end

	for _, vent in ipairs(vents) do
		local pos = ent:LocalToWorld(vent.pos)
		local dir = LocalToWorld(vent.dir, angle_zero, vector_origin, ent:GetAngles())
		dir:Normalize()

		for _ = 1, count do
			local p = emitter:Add(SMOKE, pos)
			if p then
				p:SetVelocity(dir * math.Rand(cfg.speed[1], cfg.speed[2]) + VectorRand() * 12)
				p:SetDieTime(math.Rand(cfg.life[1], cfg.life[2]))
				p:SetStartAlpha(cfg.alpha)
				p:SetEndAlpha(0)
				p:SetStartSize(cfg.size[1])
				p:SetEndSize(cfg.size[2] * math.Rand(0.8, 1.3))
				p:SetRoll(math.Rand(0, 360))
				p:SetRollDelta(math.Rand(-1.5, 1.5))
				p:SetColor(cfg.shade, cfg.shade, cfg.shade)
				p:SetAirResistance(cfg.drag)
				p:SetGravity(Vector(0, 0, cfg.rise))
				p:SetCollide(true)
			end
		end
	end

	emitter:Finish()
end

 
 
local function puff(ent)
	local vents = P.SteamVents[ent:GetModel() or ""]
	local cfg = P.Steam

	if not vents then
		local c = ent:OBBCenter()
		vents = { { pos = Vector(c.x, ent:OBBMins().y - 0.5, c.z), dir = Vector(0, -1, 0.3) } }
	end

	for i = 0, cfg.bursts - 1 do
		timer.Simple(cfg.duration * i / cfg.bursts, function()
			if IsValid(ent) then emit(ent, vents, cfg.particles) end
		end)
	end
end

net.Receive(P.Net.Steam, function()
	local ent = net.ReadEntity()
	if not IsValid(ent) or ent:GetClass() ~= P.Class then return end

	puff(ent)

	local silent = isfunction(ent.GetUpgrade) and ent:GetUpgrade("silent") > 0
	if not silent then ent:EmitSound(P.SteamSound, 72, math.random(94, 106), 0.8) end
end)

P.SteamPuff = puff

