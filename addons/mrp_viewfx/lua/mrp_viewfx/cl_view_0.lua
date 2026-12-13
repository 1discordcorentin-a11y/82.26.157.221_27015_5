-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_view.lua



























MRP_ViewFX = MRP_ViewFX or {}
MRP_ViewFX.Layers = MRP_ViewFX.Layers or {}
MRP_ViewFX.LayerOrder = MRP_ViewFX.LayerOrder or {}

local Layers = MRP_ViewFX.Layers
local LayerOrder = MRP_ViewFX.LayerOrder

 
function MRP_ViewFX.Layer(id, fn)
	if not Layers[id] then LayerOrder[#LayerOrder + 1] = id end

	Layers[id] = fn
end

 
 
 

 
 
 
 
function MRP_ViewFX.Active(ply)
	if not IsValid(ply) or not ply:Alive() then return false end
	if GetViewEntity() ~= ply then return false end
	if ply:InVehicle() or ply:ShouldDrawLocalPlayer() then return false end
	if ply:GetObserverMode() ~= OBS_MODE_NONE then return false end

	local mt = ply:GetMoveType()

	return mt == MOVETYPE_WALK
end






function MRP_ViewFX.Aiming(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return 0 end

	local k = wep.IronSightsProgressUnpredicted

	if not isnumber(k) and isfunction(wep.GetIronSightsProgress) then
		k = wep:GetIronSightsProgress()
	end

	return isnumber(k) and math.Clamp(k, 0, 1) or 0
end


















local SUBSTEP = 1 / 240
local SPRING = {}
SPRING.__index = SPRING

function SPRING:Kick(v) self.v = self.v + v end

function SPRING:Step(dt)
	if self.x == 0 and self.v == 0 then return 0 end

	local n = math.ceil(dt / SUBSTEP)
	local h = dt / n

	for _ = 1, n do
		self.v = self.v + (-self.k * self.x - self.d * self.v) * h
		self.x = self.x + self.v * h
	end

	 
	if math.abs(self.x) < 1e-4 and math.abs(self.v) < 1e-3 then self.x, self.v = 0, 0 end

	return self.x
end

function SPRING:Reset() self.x, self.v = 0, 0 end

function MRP_ViewFX.Spring(k, zeta)
	return setmetatable({ x = 0, v = 0, k = k, d = 2 * math.sqrt(k) * (zeta or 1) }, SPRING)
end

 
 
 
 
function MRP_ViewFX.KickFor(spring, peak)
	local w = math.sqrt(spring.k)
	local z = spring.d / (2 * w)
	local f

	if z < 1 then
		local wd = math.sqrt(1 - z * z)
		f = math.exp(-z / wd * math.atan2(wd, z))
	elseif z == 1 then
		f = math.exp(-1)
	else
		local r = math.sqrt(z * z - 1)
		local t = math.log((z + r) / (z - r)) / (2 * r)
		f = (math.exp(-(z - r) * t) - math.exp(-(z + r) * t)) / (2 * r)
	end

	return peak * w / f
end

 
function MRP_ViewFX.Smooth(a, b, dt, k)
	return a + (b - a) * (1 - math.exp(-k * dt))
end

 
 
 

local off = { up = 0, right = 0, forward = 0, p = 0, y = 0, r = 0, fov = 0 }
local lastFrame = -1
local lastActive = false

local function reset()
	off.up, off.right, off.forward = 0, 0, 0
	off.p, off.y, off.r, off.fov = 0, 0, 0, 0
end

 
 
 
 
local broken = {}    

local function compute(ply)
	local frame = FrameNumber()

	if frame == lastFrame then return lastActive and off or nil end

	lastFrame = frame
	reset()

	lastActive = MRP_ViewFX.Active(ply)

	 
	 
	local dt = math.min(FrameTime(), 0.05)

	for _, id in ipairs(LayerOrder) do
		local fn = Layers[id]

		if fn and not broken[id] then
			local ok, err = pcall(fn, ply, off, dt, lastActive)

			if not ok then
				broken[id] = true
				ErrorNoHalt(("[mrp_viewfx] couche %s coupee : %s\n"):format(id, tostring(err)))
			end
		end
	end

	return lastActive and off or nil
end











local function shifted(pos, ang, o)
	local flat = Angle(0, ang.y, 0)

	local p = pos
		+ Vector(0, 0, o.up)
		+ flat:Right() * o.right
		+ flat:Forward() * o.forward

	return p, Angle(ang.p + o.p, ang.y + o.y, ang.r + o.r)
end







function MRP_ViewFX.WeaponCamera(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	return IsValid(wep) and wep.MW ~= nil and wep.Camera ~= nil
end
















function MRP_ViewFX.CalcView(gm, orig, ply, origin, angles, fov, znear, zfar)
	




	local TP = MRP_ViewFX.ThirdPerson

	if TP and origin and angles and TP.Step(ply) > 0 then
		compute(ply)

		local view = orig(gm, ply, origin, angles, fov, znear, zfar)

		if istable(view) and view.origin and view.angles then
			return TP.Apply(ply, origin, view)
		end

		return view
	end

	local o = origin and angles and compute(ply)

	if o then
		origin, angles = shifted(origin, angles, o)
		if fov then fov = fov + o.fov end
	end

	return orig(gm, ply, origin, angles, fov, znear, zfar)
end











function MRP_ViewFX.CalcViewModelView(gm, orig, wep, vm, oldPos, oldAng, pos, ang)
	local p, a = orig(gm, wep, vm, oldPos, oldAng, pos, ang)

	if not p or not a or not oldPos or not oldAng then return p, a end
	if IsValid(wep) and wep.MW_ViewBaseFrame == FrameNumber() then return p, a end

	local o = compute(LocalPlayer())
	if not o then return p, a end

	local lp, la = WorldToLocal(p, a, oldPos, oldAng)
	local np, na = shifted(oldPos, oldAng, o)

	return LocalToWorld(lp, la, np, na)
end

 
 
 











MRP_ViewFX.Originals = MRP_ViewFX.Originals or {}

local O = MRP_ViewFX.Originals

local WRAP_VERSION = 2

 
local function ours(fn)
	local info = isfunction(fn) and debug.getinfo(fn, "S")

	return info and string.find(info.short_src or "", "mrp_viewfx", 1, true) ~= nil
end

local function install(GM)
	function GM:CalcView(ply, origin, angles, fov, znear, zfar)
		return MRP_ViewFX.CalcView(self, O.CalcView, ply, origin, angles, fov, znear, zfar)
	end

	function GM:CalcViewModelView(wep, vm, oldPos, oldAng, pos, ang)
		return MRP_ViewFX.CalcViewModelView(self, O.CalcViewModelView, wep, vm, oldPos, oldAng, pos, ang)
	end

	O.WrapVersion = WRAP_VERSION
end

local function wrap()
	local GM = GAMEMODE or GM
	if not GM or not GM.CalcView or not GM.CalcViewModelView then return end

	if not O.Installed then
		O.CalcView = GM.CalcView
		O.CalcViewModelView = GM.CalcViewModelView
		O.Installed = true

		install(GM)
		return
	end

	






	if O.WrapVersion ~= WRAP_VERSION then
		if ours(GM.CalcView) and ours(GM.CalcViewModelView) then
			install(GM)
		else
			MsgN("[mrp_viewfx] reprise ancienne sous un autre addon : changer de carte pour l'appliquer")
		end
	end
end

 
 
function MRP_ViewFX.ApplyView(ply, view) return view end
function MRP_ViewFX.ApplyViewModel(p, a) return p, a end

hook.Add("Initialize", "MRP_ViewFX.View", wrap)

 
if GAMEMODE then wrap() end

