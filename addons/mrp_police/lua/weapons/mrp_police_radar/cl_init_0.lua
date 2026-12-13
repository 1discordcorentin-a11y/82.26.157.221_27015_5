-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_radar/cl_init.lua
include("shared.lua")






















local R = MRP_Radar

 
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

concommand.Add("mrp_radar_tune", function(_, _, args)
	local n = {}
	for i = 2, 4 do n[#n + 1] = tonumber(args[i]) or 0 end

	if args[1] == "pos" then TUNE.pos = Vector(n[1], n[2], n[3])
	elseif args[1] == "ang" then TUNE.ang = Angle(n[1], n[2], n[3]) end

	print(("radar : pos %.2f %.2f %.2f | ang %.1f %.1f %.1f"):format(TUNE.pos.x, TUNE.pos.y, TUNE.pos.z,
		TUNE.ang.p, TUNE.ang.y, TUNE.ang.r))
end)

 
local DISP = {
	center = Vector(-4.36, 0, 2.2),
	normal = Vector(-1, 0, 0),
	right = Vector(0, -1, 0),
	w = 2.7, h = 1.45,
}
local SCREEN_ANG = DISP.right:AngleEx(DISP.normal)
local SCREEN_W = 300
local BOOT = 0.55

local SKIN = { off = 0, green = 1, amber = 2, red = 3 }
local VEC0, ONE = Vector(0, 0, 0), Vector(1, 1, 1)

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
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

 
 
 

MRP_Radar.Models = MRP_Radar.Models or {}
local MODELS = MRP_Radar.Models

 
local function hasModel()
	if MRP_Radar.mrpHasModel == nil then MRP_Radar.mrpHasModel = file.Exists(R.Model, "GAME") end
	return MRP_Radar.mrpHasModel
end

function SWEP:MRPModel(key)
	local ent = self[key]
	if IsValid(ent) then return ent end
	if not hasModel() then return nil end

	ent = ClientsideModel(R.Model, RENDERGROUP_BOTH)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	self[key] = ent
	MODELS[ent] = self

	return ent
end

timer.Create("mrp_radar.Models", 5, 0, function()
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

 
 
 

function SWEP:MRPBooting()
	local d = CurTime() - self:GetDeployAt()
	return d >= 0 and d < BOOT, d
end

function SWEP:MRPLed()
	if self:MRPBooting() then return "amber" end

	local speed, _, limit, locked = self:Shown()

	if speed >= 0 and R.Excess(speed, limit) > 0 then return CurTime() * 5 % 1 < 0.5 and "red" or "off" end
	if locked then return "amber" end
	if self:Live() then return CurTime() * 8 % 1 < 0.5 and "amber" or "green" end

	return "green"
end

 
function SWEP:MRPPose(ent)
	local id = ent.MRPTrigger

	if id == nil then
		id = ent:LookupBone("trigger") or false
		ent.MRPTrigger = id
	end

	if id then
		local t = CurTime() - self:GetPullAt()
		local pull = t < 0.32 and 1 or 1 - ease((t - 0.32) / 0.15)
		ent:ManipulateBoneAngles(id, Angle(15 * pull, 0, 0))
	end

	ent:SetSkin(SKIN[self:MRPLed()] or 0)
end

 
 
 

 
 
 
function SWEP:MRPPaintScreen(x, y, w, h, k)
	local C, F, D = MRP.Color, MRP.Font, MRP.Draw
	local pad = 14 * k

	D.RoundedBox(x, y, w, h, 4 * k, C.OverlayBg)

	local booting, d = self:MRPBooting()

	if booting then
		local a = 255 * math.Clamp(d / 0.12, 0, 1)
		local bw, bh = w * 0.5, 4 * k

		D.Text("LTI 20/20", F.HudTitle, x + w / 2, y + h / 2 - 2 * k, MRP.Alpha(C.OverlayText, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		D.Text("TRUSPEED S", F.HudMicro, x + w / 2, y + h / 2 + 4 * k, MRP.Alpha(C.OverlayMuted, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		D.RoundedBox(x + (w - bw) / 2, y + h - pad - bh, bw, bh, bh / 2, C.OverlayTrack)
		D.RoundedBox(x + (w - bw) / 2, y + h - pad - bh, bw * d / BOOT, bh, bh / 2, C.OverlayText)
		return
	end

	local speed, dist, limit, locked = self:Shown()
	local over = speed >= 0 and R.Excess(speed, limit) > 0

	 
	D.Text(("LIMITE %d"):format(limit), F.HudMicro, x + pad, y + pad, C.OverlayMuted)

	if locked then
		D.Text("VERROUILLÉ", F.HudMicro, x + w - pad, y + pad, C.Hunger, TEXT_ALIGN_RIGHT)
	end

	 
	local cy = y + h * 0.5
	local col = speed < 0 and C.OverlayMuted or (over and C.Wanted or C.OverlayText)
	local text = speed < 0 and "---" or tostring(speed)
	local tw = D.Text(text, F.MoneyLarge, x + w / 2 + 14 * k, cy, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	D.Text("km/h", F.HudStrong, x + w / 2 + 20 * k, cy + 8 * k, C.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	if dist >= 0 then
		D.Text(("%d m"):format(dist), F.HudStrong, x + pad, y + h - pad, C.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	local state, scol

	if over then
		state, scol = ("+%d km/h"):format(R.Excess(speed, limit)), C.Wanted
	elseif speed >= 0 then
		state, scol = locked and "DANS LA LIMITE" or "MESURE", C.Money
	elseif self:Live() then
		state, scol = dist >= 0 and "AUCUN VÉHICULE" or "HORS PORTÉE", C.Hunger
	else
		state, scol = "PRÊT", C.Money
	end

	D.Text(state, F.HudStrong, x + w - pad, y + h - pad, scol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

 
 
function SWEP:MRPDrawScreen(ent, vm)
	local k = MRP.S(1)
	local scale = DISP.w / (SCREEN_W * k)
	local w, h = SCREEN_W * k, DISP.h / scale

	if vm then cam.IgnoreZ(true) end

	cam.Start3D2D(ent:LocalToWorld(DISP.center + DISP.normal * 0.05), ent:LocalToWorldAngles(SCREEN_ANG), scale)
		local ok, err = pcall(self.MRPPaintScreen, self, -w / 2, -h / 2, w, h, k)
	cam.End3D2D()

	if vm then cam.IgnoreZ(false) end

	if not ok and not self.MRPScreenErr then
		self.MRPScreenErr = true
		ErrorNoHalt("[mrp_radar] ecran du radar : " .. tostring(err) .. "\n")
	end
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

	ent:SetPos(pos)
	ent:SetAngles(ang)
	self:MRPPose(ent)
	ent:SetupBones()
	ent:DrawModel()

	self:MRPDrawScreen(ent, true)

	 
	return true
end

 
 
SWEP.RenderGroup = RENDERGROUP_TRANSLUCENT

function SWEP:DrawWorldModel() end

function SWEP:DrawWorldModelTranslucent(flags)
	local owner = self:GetOwner()

	if not IsValid(owner) then
		if hasModel() then self:DrawModel(flags) end
		return
	end

	local id = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = id and owner:GetBoneMatrix(id)
	local ent = m and self:MRPModel("MRPWM")

	if not ent then return end

	m = m * L_RH

	ent:SetPos(m:GetTranslation())
	ent:SetAngles(m:GetAngles())
	self:MRPPose(ent)
	ent:SetupBones()
	ent:DrawModel(flags)

	 
	if EyePos():DistToSqr(ent:GetPos()) < 160 * 160 then self:MRPDrawScreen(ent) end
end


 
 
 

local function bind(cmd, fallback)
	return MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind(cmd) or fallback
end

function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local P = MRP_Police
	local C = MRP.Color
	local speed, dist, limit, locked = self:Shown()

	 
	if self:Live() then
		local s = MRP.SH(3)
		MRP.Draw.RoundedBox(ScrW() / 2 - s, ScrH() / 2 - s, s * 2, s * 2, s, C.Wanted)
	end

	 
	if P and P.Pastille and (speed >= 0 or self:Live()) then
		local over = speed >= 0 and R.Excess(speed, limit) > 0
		local text

		if speed >= 0 then
			text = ("%d km/h"):format(speed)
			if dist >= 0 then text = text .. ("   %d m"):format(dist) end
			if over then text = text .. ("   +%d"):format(R.Excess(speed, limit)) end
		else
			text = dist >= 0 and "Aucun véhicule visé" or "Hors de portée"
		end

		P.Pastille(text, ScrH() - MRP.SH(190), locked and "lock" or "gauge", over and C.Wanted or (locked and C.Hunger or nil), nil,
			locked and "radar.lock" or nil)
	end

	if P and P.Consignes then
		P.Consignes({
			{ bind("+attack", "Clic gauche"), "Mesurer" },
			{ bind("+attack2", "Clic droit"), locked and "Libérer" or "Verrouiller" },
			{ bind("+reload", "R"), ("Limite %d km/h"):format(limit) },
		})
	end
end

