-- oink.industries
-- lua source: addons/mrp_rappel/lua/entities/mrp_rappel_corde/cl_init.lua
include("shared.lua")













local R = MRP_Rappel

local ROPE = Material("cable/cable2")
local WIDTH = 1.4
local TEX = 1 / 40           

local UP = Vector(0, 0, 1)

 
local ROPE_COLOR = Color(150, 150, 158)








local HOOK_SCALE = 1
local HOOK_DROP = 3.0                     
local HOOK_EYE = Vector(0, 0, -15)        

local pelvisCache = {}

function ENT:ClientInit()
	local m = Matrix()
	m:Scale(Vector(HOOK_SCALE, HOOK_SCALE, HOOK_SCALE))
	self:EnableMatrix("RenderMultiply", m)
	self:SetRenderBoundsWS(self:GetPos() - Vector(400, 400, 4000), self:GetPos() + Vector(400, 400, 64))
end

function ENT:Think()
	 
	local a = self:GetPos()
	local len = math.max(self:GetRopeLength(), 64)
	local lo = a - Vector(320, 320, len + 64)
	local hi = a + Vector(320, 320, 96)

	if self:GetMode() == self.MODE_GRAPPLE and not self:Ready() then
		local f = self:GetLaunchFrom()
		lo = Vector(math.min(lo.x, f.x), math.min(lo.y, f.y), math.min(lo.z, f.z))
		hi = Vector(math.max(hi.x, f.x), math.max(hi.y, f.y), math.max(hi.z, f.z))
	end

	self:SetRenderBoundsWS(lo, hi)
	self:SetNextClientThink(CurTime() + 0.25)
	return true
end

 
local function harnessOf(ply)
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		return R.Harness(ply)
	end

	local bone = pelvisCache[ply:GetModel()]
	if bone == nil then
		bone = ply:LookupBone(R.PelvisBone) or false
		pelvisCache[ply:GetModel()] = bone
	end

	local pos = bone and ply:GetBonePosition(bone)
	if not pos or pos:DistToSqr(ply:GetPos()) > 120 * 120 then return R.Harness(ply) end

	return pos
end

 

local pts, n = {}, 0

local function reset() n = 0 end

local function add(p)
	n = n + 1
	pts[n] = p
end

 
local function addSpan(a, b, steps, wave)
	for i = 1, steps do
		local u = i / steps
		local p = LerpVector(u, a, b)
		if wave then p = p + wave(u) end
		add(p)
	end
end

local function flush()
	if n < 2 then return end

	render.SetMaterial(ROPE)
	render.StartBeam(n)

	local tex = 0
	for i = 1, n do
		if i > 1 then tex = tex + pts[i]:Distance(pts[i - 1]) * TEX end
		render.AddBeam(pts[i], WIDTH, tex, ROPE_COLOR)
	end

	render.EndBeam()
end

 
local function drawCoil(center, extra, side, normal)
	local turns = math.Clamp(extra / 40, 0.6, 4)
	local steps = math.floor(turns * 10)
	if steps < 3 then return end

	reset()
	for i = 0, steps do
		local t = i / 10 * math.pi * 2
		local r = 4 + i * 0.35
		add(center + side * (math.cos(t) * r) + normal * (math.sin(t) * r) + UP * (0.8 + i * 0.08))
	end
	flush()
end

 

 
local function hookOnLip(a, nrm)
	local ang = Angle(0, (-nrm):Angle().y + 45, 0)

	 
	local pos = a - nrm * 0.2 - UP * HOOK_DROP
	local eye = LocalToWorld(HOOK_EYE * HOOK_SCALE, angle_zero, pos, ang)
	return pos, ang, eye
end

 
local function hookInFlight(at, dir)
	local x = dir:Cross(UP)
	if x:LengthSqr() < 1e-3 then x = Vector(1, 0, 0) end
	x:Normalize()

	local ang = x:AngleEx(dir)
	local eye = LocalToWorld(HOOK_EYE * HOOK_SCALE, angle_zero, at, ang)
	return ang, eye
end

function ENT:DrawHook(pos, ang)
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:SetupBones()
	self:DrawModel()
	self:SetRenderOrigin(nil)
	self:SetRenderAngles(nil)
end

function ENT:Draw()
	local a = self:GetPos()
	local nrm = self:GetWallNormal()
	if nrm:LengthSqr() < 0.5 then return end

	local side = nrm:Cross(UP)
	local now = CurTime()
	local length = self:GetRopeLength()

	 
	local appareil = R.Appareil(self) ~= nil
	local hookPos, hookAng, eye

	if appareil then
		eye = a
	else
		hookPos, hookAng, eye = hookOnLip(a, nrm)
	end

	 
	local lip = eye

	 
	if self:GetMode() == self.MODE_GRAPPLE and not self:Ready() then
		local from = self:GetLaunchFrom()
		local k = math.Clamp((now - self:GetDeployAt()) / math.max(self:DeployTime() - 0.15, 0.05), 0, 1)
		local dist = from:Distance(a)

		if k >= 1 then
			self:DrawHook(hookPos, hookAng)
			reset()
			add(from)
			addSpan(from, eye, 12, function(u) return -UP * (math.sin(u * math.pi) * dist * 0.02) end)
			flush()
			return
		end

		local hk = LerpVector(k, from, hookPos) + UP * (dist * 0.06 * 4 * k * (1 - k))
		local flyAng, flyEye = hookInFlight(hk, (hookPos - from):GetNormalized())
		self:DrawHook(hk, flyAng)

		 
		reset()
		add(from)
		addSpan(from, flyEye, 12, function(u) return -UP * (math.sin(u * math.pi) * dist * 0.03 * (1 - k * 0.6)) end)
		flush()
		return
	end

	if not appareil then self:DrawHook(hookPos, hookAng) end

	 
	local bottomZ = R.BottomZ(self)
	local hang = R.HangPoint(self)

	if not self:Ready() then
		local k = self:DeployProgress()
		local fallen = math.min(length, (lip.z - bottomZ + 4) * (k * k))

		reset()
		add(lip)

		local steps = 16
		for i = 1, steps do
			local u = i / steps
			local s = fallen * u
			local wob = math.sin(u * 7 + now * 18) * 9 * u * (1 - k * 0.7)
			add(Vector(hang.x, hang.y, lip.z - s) + side * wob + nrm * (u * 6 * (1 - k)))
		end
		flush()
		return
	end

	 
	reset()
	add(lip)

	local used = a.z - lip.z
	local last = lip
	local lastPly

	for _, ply in ipairs(R.Riders(self)) do
		local h = harnessOf(ply)
		local seg = last:Distance(h)

		 
		local bondAt = ply.mrpRapBondAt
		local wave

		if bondAt and now - bondAt < 1.2 then
			local t = now - bondAt
			local amp = 6 * math.exp(-4 * t)
			wave = function(u) return side * (math.sin(u * math.pi) * math.sin(t * 26) * amp) end
		end

		addSpan(last, h, math.Clamp(math.floor(seg / 48), 2, 14), wave)

		used = used + seg
		last = h
		lastPly = ply
	end

	 
	local left = length - used
	local from = lastPly and last or lip
	local drop = from.z - bottomZ

	if left > 4 and drop > 2 then
		local down = math.min(left, drop)
		local base = lastPly and Vector(from.x, from.y, from.z) or Vector(hang.x, hang.y, from.z)

		 
		local lag = vector_origin
		if IsValid(lastPly) then
			local v = lastPly:GetVelocity()
			lag = Vector(-v.x, -v.y, 0) * 0.06
			if lag:LengthSqr() > 40 * 40 then lag = lag:GetNormalized() * 40 end
		end

		local steps = math.Clamp(math.floor(down / 48), 2, 16)
		for i = 1, steps do
			local u = i / steps
			add(Vector(base.x, base.y, from.z - down * u) + lag * math.sin(u * math.pi * 0.5))
		end

		flush()

		local extra = left - drop
		if extra > 10 then
			drawCoil(Vector(base.x, base.y, bottomZ) + lag, extra, side, nrm)
		end
	else
		flush()
	end
end

function ENT:ClientRemove() end

