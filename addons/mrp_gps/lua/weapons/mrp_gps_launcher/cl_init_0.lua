-- oink.industries
-- lua source: addons/mrp_gps/lua/weapons/mrp_gps_launcher/cl_init.lua
include("shared.lua")























local TR = MRP_GPS.Tracker
 
 
 
if not (MRP_GPS.Anchors and MRP_GPS.Anchors.traceur) then include("mrp_gps/sh_anchors.lua") end

local A = MRP_GPS.Anchors.traceur
local M = A.motions

 
 
 
local L_VM = Matrix({
	{ 0, 1, 0, -0.4176 },
	{ 0, 0, 1, -1.0691 },
	{ 1, 0, 0, -0.8437 },
	{ 0, 0, 0, 1 },
})

local L_RH = Matrix({
	{ 0.9811, 0.0428, -0.1887, 3.957 },
	{ 0.0311, -0.9974, -0.0642, -0.3241 },
	{ -0.191, 0.0571, -0.9799, -3.6826 },
	{ 0, 0, 0, 1 },
})







local TUNE = { pos = Vector(0, 0, 0), ang = Angle(0, 0, 0) }

concommand.Add("mrp_gps_launcher_tune", function(_, _, args)
	local n = {}
	for i = 2, 4 do n[#n + 1] = tonumber(args[i]) or 0 end

	if args[1] == "pos" then TUNE.pos = Vector(n[1], n[2], n[3])
	elseif args[1] == "ang" then TUNE.ang = Angle(n[1], n[2], n[3]) end

	print(("lance-traceur : pos %.2f %.2f %.2f | ang %.1f %.1f %.1f"):format(TUNE.pos.x, TUNE.pos.y, TUNE.pos.z,
		TUNE.ang.p, TUNE.ang.y, TUNE.ang.r))
end)

local VEC0, ONE = Vector(0, 0, 0), Vector(1, 1, 1)
local BONES = { "trigger", "safety", "needle", "cassette", "lever", "dart1", "dart2", "dart3", "dart4" }
local UNIT_M = 0.01905
local BAR, BAR_MAX = 185, 250       

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end












local function cassetteDrop(r)
	if r < 0.05 or r >= 0.50 then return Vector(0, 0, 0) end

	local t = math.min((r - 0.05) / 0.25, 1)

	return Vector(-1.5 * t, 0, -30 * t * t)
end

local function lowered(r)
	return ease(r / 0.22) * (1 - ease((r - 0.68) / 0.22))
end

local LEFT_ARM = {}    

local function leftArm(vm)
	local key = vm:GetModel()
	local arm = LEFT_ARM[key]

	if not arm then
		arm = { all = {}, roots = {} }
		local left = {}

		for i = 0, vm:GetBoneCount() - 1 do
			local name = vm:GetBoneName(i)
			if name and string.find(name, "_L_", 1, true) then left[i] = true; arm.all[#arm.all + 1] = i end
		end

		for _, i in ipairs(arm.all) do
			if not left[vm:GetBoneParent(i)] then arm.roots[#arm.roots + 1] = i end
		end

		LEFT_ARM[key] = arm
	end

	return arm
end

 
 
 
local function hideLeftArm(vm, on)
	local arm = leftArm(vm)

	for _, id in ipairs(arm.all) do vm:ManipulateBoneScale(id, on and VEC0 or ONE) end

	for _, id in ipairs(arm.roots) do
		local off = Vector(0, 0, 0)
		local pm = on and vm:GetBoneMatrix(vm:GetBoneParent(id))

		if pm then
			local eye = EyeAngles()
			local away = -eye:Forward() * 80 - eye:Up() * 40
			off = WorldToLocal(away, angle_zero, vector_origin, pm:GetAngles())
		end

		vm:ManipulateBonePosition(id, off)
	end
end

 
 
local KEYS_WORLD = {
	{ 0.00, 0, 0 },
	{ 0.04, 0, 0 },
	{ 0.12, 0, -3 },
	{ 0.30, -2, -12 },
	{ 0.45, -2, -12 },
	{ 0.58, 0, -3 },
	{ 0.65, 0, 0 },
	{ 1.00, 0, 0 },
}

local function keyed(keys, f)
	for i = 2, #keys do
		local b = keys[i]

		if f <= b[1] then
			local a = keys[i - 1]
			local t = ease((f - a[1]) / math.max(b[1] - a[1], 1e-4))
			return Lerp(t, a[2], b[2]), Lerp(t, a[3], b[3])
		end
	end

	return 0, 0
end

 
 
 

 
 
MRP_GPS.LauncherModels = MRP_GPS.LauncherModels or {}
local MODELS = MRP_GPS.LauncherModels

function SWEP:MRPModel(key)
	local ent = self[key]
	if IsValid(ent) then return ent end

	ent = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	self[key] = ent
	MODELS[ent] = self

	return ent
end

timer.Create("mrp_gps.LauncherModels", 5, 0, function()
	for ent, wep in pairs(MODELS) do
		if not IsValid(ent) then
			MODELS[ent] = nil
		elseif not IsValid(wep) then
			MODELS[ent] = nil
			ent:Remove()
		end
	end
end)

function SWEP:OnRemove()
	for _, key in ipairs({ "MRPVM", "MRPWM" }) do
		local ent = self[key]

		if IsValid(ent) then
			MODELS[ent] = nil
			ent:Remove()
		end

		self[key] = nil
	end
end

 
 
 

 
 
 
 
function SWEP:MRPPressure()
	local now = CurTime()
	local p = BAR

	local d = now - self:GetDeployAt()
	if d >= 0 and d < self.DeployTime then p = BAR * ease((d / self.DeployTime - 0.3) / 0.6) end

	local f = now - self:GetFiredAt()
	if f >= 0 and f < 2 then p = p - 70 * math.min(1, f / 0.04) * math.exp(-f * 2.6) end

	local r = self:ReloadFrac()
	if r and r > 0.72 then p = p - 45 * math.sin(math.Clamp((r - 0.72) / 0.28, 0, 1) * math.pi) end

	return math.Clamp(p + math.sin(now * 23 + self:EntIndex()) * 0.7, 0, BAR_MAX)
end

 
 
 
function SWEP:MRPShown()
	local n = self:GetLoaded()
	local r = self:ReloadFrac()

	if r and r >= 0.4 then
		local owner = self:GetOwner()

		if owner == LocalPlayer() then
			n = math.min(self.Primary.ClipSize, n + owner:GetAmmoCount(self:GetPrimaryAmmoType()))
		else
			n = self.Primary.ClipSize
		end
	end

	return n
end

 
 
function SWEP:MRPLed(lock)
	local now = CurTime()

	if now - self:GetDeployAt() < self.DeployTime or self:ReloadFrac() then return "amber" end
	if self:GetLoaded() <= 0 then return now % 1 < 0.5 and "red" or "off" end
	if lock then return now * 6 % 1 < 0.5 and "green" or "off" end

	return "green"
end

 
 
function SWEP:MRPPose(ent, vm, lock)
	local b = ent.MRPBones

	if not b then
		b = {}
		for _, n in ipairs(BONES) do b[n] = ent:LookupBone(n) end
		ent.MRPBones = b
	end

	local now = CurTime()

	 
	local t = math.min(now - self:GetFiredAt(), now - self:GetDryAt())
	local pull = 0

	if t >= 0 and t < 0.3 then pull = t < 0.05 and t / 0.05 or 1 - ease((t - 0.08) / 0.2) end
	if b.trigger then ent:ManipulateBoneAngles(b.trigger, M.trigger.pull.ang * pull) end

	 
	local d = (now - self:GetDeployAt()) / self.DeployTime
	if b.safety then ent:ManipulateBoneAngles(b.safety, M.safety.fire.ang * ease((d - 0.45) / 0.2)) end

	if b.needle then ent:ManipulateBoneAngles(b.needle, M.needle.max.ang * (self:MRPPressure() / BAR_MAX)) end

	 
	local r = self:ReloadFrac()
	local cas, lever = Vector(0, 0, 0), 0

	if r then
		lever = ease(r / 0.04) * (1 - ease((r - 0.10) / 0.04))

		if vm then
			cas = cassetteDrop(r)
		else
			local x, z = keyed(KEYS_WORLD, r)
			cas = Vector(x, 0, z)
		end
	end

	if b.cassette then ent:ManipulateBonePosition(b.cassette, cas) end
	if b.lever then ent:ManipulateBoneAngles(b.lever, M.lever.open.ang * lever) end

	 
	local shown = self:MRPShown()

	for i = 1, 4 do
		local id = b["dart" .. i]
		if id then ent:ManipulateBoneScale(id, i > 4 - shown and ONE or VEC0) end
	end

	ent:SetSkin(A.skins[self:MRPLed(lock)] or 0)
end

 
 
 

 
 
 
function SWEP:MRPRange()
	local now = RealTime()

	if self.MRPRangeAt and now - self.MRPRangeAt < 0.1 then return self.MRPRangeData end

	self.MRPRangeAt = now

	local owner = self:GetOwner()
	local eye, aim = owner:EyePos(), owner:GetAimVector()
	local own = owner:InVehicle() and TR.VehicleOf(owner:GetVehicle()) or nil
	local tr = util.TraceLine({ start = eye, endpos = eye + aim * 8000, filter = { owner, owner:GetVehicle(), own }, mask = MASK_SHOT })
	local data = { dist = tr.Hit and not tr.HitSky and tr.HitPos:Distance(eye) or nil }
	local veh = tr.Hit and TR.VehicleOf(tr.Entity)

	if veh and veh ~= own and data.dist then
		data.veh = true
		data.inRange = data.dist <= math.max(200, tonumber(TR.Get("launcher_range")) or 2500)
	end

	local lock = data.inRange and veh or nil

	if lock then
		if lock ~= self.MRPLock then self:EmitSound("MRPGPS.Launcher.Lock") end
		self.MRPLock, self.MRPLockSeen = lock, now
	elseif self.MRPLock and now - (self.MRPLockSeen or 0) > 0.4 then
		self.MRPLock = nil
	end

	data.lock = lock ~= nil
	self.MRPRangeData = data

	return data
end

 
 
 

 
 
 
local SCREEN_W = 300
local SCREEN_ANG = A.display.right:AngleEx(A.display.normal)
local BOOT = 0.55

function SWEP:MRPStatus(range)
	local C = MRP.Color

	if self:ReloadFrac() then return "RECHARGE", C.Hunger end

	if self:GetLoaded() <= 0 then
		local owner = self:GetOwner()
		local empty = range and IsValid(owner) and owner:GetAmmoCount(self:GetPrimaryAmmoType()) <= 0

		return empty and "VIDE : ARMURERIE" or "VIDE : RECHARGER", C.Wanted
	end

	if range and range.lock then return "CIBLE", C.Money end
	if range and range.veh then return "HORS PORTÉE", C.Hunger end

	return "PRÊT", C.Money
end

 
 
 
function SWEP:MRPPaintScreen(x, y, w, h, k, range)
	local C, F, D = MRP.Color, MRP.Font, MRP.Draw
	local pad = 14 * k
	local d = CurTime() - self:GetDeployAt()

	 
	 
	D.RoundedBox(x, y, w, h, 4 * k, C.OverlayBg)

	 
	if d >= 0 and d < BOOT then
		local a = 255 * math.Clamp(d / 0.12, 0, 1)
		local bw, bh = w * 0.5, 4 * k

		D.Text("TG-40", F.HudTitle, x + w / 2, y + h / 2 - 2 * k, MRP.Alpha(C.OverlayText, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		D.Text("LANCE-TRACEUR GPS", F.HudMicro, x + w / 2, y + h / 2 + 4 * k, MRP.Alpha(C.OverlayMuted, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		D.RoundedBox(x + (w - bw) / 2, y + h - pad - bh, bw, bh, bh / 2, C.OverlayTrack)
		D.RoundedBox(x + (w - bw) / 2, y + h - pad - bh, bw * d / BOOT, bh, bh / 2, C.OverlayText)
		return
	end

	 
	D.Text("TG-40", F.HudMicro, x + pad, y + pad, C.OverlayMuted)
	D.Text(("%d bar"):format(math.Round(self:MRPPressure())), F.HudMicro, x + w - pad, y + pad, C.OverlayMuted, TEXT_ALIGN_RIGHT)

	 
	local n = self:GetLoaded()
	local cy = y + h * 0.5
	local tw = D.Text(tostring(n), F.HudNumber, x + pad, cy, n > 0 and C.OverlayText or C.Wanted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	D.Text("/" .. self.Primary.ClipSize, F.HudStrong, x + pad + tw + 3 * k, cy + 5 * k, C.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local owner = self:GetOwner()

	if range and IsValid(owner) then
		D.Text(("réserve %d"):format(owner:GetAmmoCount(self:GetPrimaryAmmoType())), F.HudMicro, x + pad, cy + 22 * k, C.OverlayMuted)
	end

	local pw, ph, gap = 11 * k, 30 * k, 6 * k

	for i = 1, self.Primary.ClipSize do
		local px = x + w - pad - (self.Primary.ClipSize - i + 1) * pw - (self.Primary.ClipSize - i) * gap
		D.RoundedBox(px, cy - ph / 2, pw, ph, 4 * k, i <= n and C.OverlayText or C.OverlayTrack)
	end

	 
	local text, col = self:MRPStatus(range)

	D.Text(text, F.HudStrong, x + pad, y + h - pad, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	if range and range.dist then
		D.Text(("%d m"):format(range.dist * UNIT_M), F.HudStrong, x + w - pad, y + h - pad,
			range.lock and C.Money or C.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end

	local r = self:ReloadFrac()

	if r then
		local bh = 3 * k
		D.RoundedBox(x + pad, y + h - 7 * k, w - pad * 2, bh, bh / 2, C.OverlayTrack)
		D.RoundedBox(x + pad, y + h - 7 * k, (w - pad * 2) * r, bh, bh / 2, C.Hunger)
	end
end

 
 
 
function SWEP:MRPDrawScreen(ent, range, vm)
	local disp = A.display
	local k = MRP.S(1)
	local scale = disp.w / (SCREEN_W * k)
	local w, h = SCREEN_W * k, disp.h / scale

	if vm then cam.IgnoreZ(true) end

	cam.Start3D2D(ent:LocalToWorld(disp.center + disp.normal * 0.04), ent:LocalToWorldAngles(SCREEN_ANG), scale)
		local ok, err = pcall(self.MRPPaintScreen, self, -w / 2, -h / 2, w, h, k, range)
	cam.End3D2D()

	if vm then cam.IgnoreZ(false) end

	if not ok and not self.MRPScreenErr then
		self.MRPScreenErr = true
		ErrorNoHalt("[mrp_gps] ecran du lance-traceur : " .. tostring(err) .. "\n")
	end
end

 
 
 

 
function SWEP:GetViewModelPosition(pos, ang)
	local r = self:ReloadFrac()
	if not r then return pos, ang end

	local low = lowered(r)
	local right, up = ang:Right(), ang:Up()

	ang = Angle(ang.p, ang.y, ang.r)
	ang:RotateAroundAxis(right, -28 * low)
	ang:RotateAroundAxis(ang:Forward(), 16 * low)

	return pos - up * (7 * low) + right * (2 * low), ang
end

function SWEP:PreDrawViewModel(vm, _, ply)
	if not IsValid(vm) then return true end

	 
	 
	hideLeftArm(vm, true)

	vm:InvalidateBoneCache()
	vm:SetupBones()

	local hands = IsValid(ply) and ply:GetHands()

	if IsValid(hands) then
		hands:InvalidateBoneCache()
		hands:SetupBones()
		hands:DrawModel()
	end

	hideLeftArm(vm, false)

	local base = vm:LookupBone("ValveBiped.base")
	local m = base and vm:GetBoneMatrix(base)
	local ent = m and self:MRPModel("MRPVM")

	if not ent then return true end

	m = m * L_VM

	local pos, ang = LocalToWorld(TUNE.pos, TUNE.ang, m:GetTranslation(), m:GetAngles())
	local range = self:MRPRange()

	ent:SetPos(pos)
	ent:SetAngles(ang)
	self:MRPPose(ent, true, range.lock)
	ent:SetupBones()
	ent:DrawModel()

	self:MRPDrawScreen(ent, range, true)

	 
	return true
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()

	 
	if not IsValid(owner) then
		self:MRPPose(self, nil, false)
		self:DrawModel(flags)
		return
	end

	local id = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = id and owner:GetBoneMatrix(id)
	local ent = m and self:MRPModel("MRPWM")

	if not ent then return end

	m = m * L_RH

	local mine = owner == LocalPlayer()
	local range = mine and self:MRPRange() or nil

	ent:SetPos(m:GetTranslation())
	ent:SetAngles(m:GetAngles())
	self:MRPPose(ent, nil, range and range.lock)
	ent:SetupBones()
	ent:DrawModel(flags)

	 
	if EyePos():DistToSqr(ent:GetPos()) < 140 * 140 then self:MRPDrawScreen(ent, range) end
end

 
 
 
function SWEP:MRPMuzzle()
	local owner = self:GetOwner()
	local lp = LocalPlayer()
	local muzzle = A.attachments.muzzle

	if owner == lp and not lp:ShouldDrawLocalPlayer() and IsValid(self.MRPVM) then
		local vm = self.MRPVM
		local eye, eyeAng = lp:EyePos(), lp:EyeAngles()
		local rel = WorldToLocal(vm:LocalToWorld(muzzle), angle_zero, eye, eyeAng)
		local k = math.tan(math.rad(lp:GetFOV() / 2)) / math.tan(math.rad(self.ViewModelFOV / 2))

		rel.y = rel.y * k
		rel.z = rel.z * k

		return LocalToWorld(rel, angle_zero, eye, eyeAng), vm:GetForward()
	end

	if IsValid(self.MRPWM) then return self.MRPWM:LocalToWorld(muzzle), self.MRPWM:GetForward() end

	return self:GetPos(), self:GetForward()
end

function SWEP:DrawHUD()
	local owner = self:GetOwner()

	if not IsValid(owner) or self:Clip1() > 0 or self:ReloadFrac() then return end

	local text = owner:GetAmmoCount(self:GetPrimaryAmmoType()) > 0
		and ("Cassette vide : " .. MRP.Keys.Bind("+reload") .. " pour la changer")
		or "Plus de capsules : ravitaillement à l'armurerie"

	MRP.Draw.Text(text, MRP.Font.HudText, ScrW() / 2, ScrH() / 2 + MRP.SH(60), MRP.Color.OverlayMuted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

