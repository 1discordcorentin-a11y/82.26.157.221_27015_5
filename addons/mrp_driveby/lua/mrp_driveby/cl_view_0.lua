-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/cl_view.lua






















MRP_DriveBy = MRP_DriveBy or {}

local C = MRP_DriveBy.Config

local IsValid = IsValid
local Clamp = math.Clamp

local function smooth(k) return k * k * (3 - 2 * k) end

 
local function carOut()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local mode, veh, seat = MRP_DriveBy.Mode(ply)
	if mode ~= "car" or not IsValid(seat) then return end

	local frac = MRP_DriveBy.Fraction(ply)
	if frac <= 0 then return end

	return ply, veh, seat, frac
end

 
 
 
















if MRP.Keys and MRP.Keys.Option then
	MRP.Keys.Option({
		id = "driveby_shoulder",
		group = "Véhicules",
		label = "Vue par-dessus l'épaule",
		help = "En tirant par la fenêtre, à la troisième personne. Coupée : la vue de poursuite de Glide.",
		convar = "mrp_driveby_shoulder",
		default = 1,
		order = 11,
	})
end

local function shoulderView()
	local cv = GetConVar("mrp_driveby_shoulder")
	return not cv or cv:GetBool()
end

local aimLocal           
local aimPoint           
local fpOrigin, fpAng    

local function clampAim(veh, seat)
	local outYaw, yawMax = MRP_DriveBy.Arc(veh, seat)
	local rel = Clamp(math.NormalizeAngle(aimLocal.y - outYaw), -yawMax, yawMax)

	aimLocal.y = outYaw + rel
	aimLocal.p = Clamp(aimLocal.p, C.AimPitchUp, C.AimPitchDown)
	aimLocal.r = 0
end

 
local function initAim(cam, veh, seat)
	local ang = cam.angles and Angle(cam.angles) or veh:GetAngles()

	if cam:IsFixed() then ang = veh:LocalToWorldAngles(ang) end

	aimLocal = veh:WorldToLocalAngles(ang)
	aimLocal.p = 5
	clampAim(veh, seat)
end

 
local function ownAim(cam)
	return cam.isInFirstPerson or shoulderView()
end

 
 
 
 
function MRP_DriveBy.Kick(dp, dy)
	local ply = LocalPlayer()
	local mode, veh, seat = MRP_DriveBy.Mode(ply)
	local cam = Glide and Glide.Camera
	if not mode or not cam then return end

	local speed = veh:GetVelocity():Length()
	local mult = MRP_DriveBy.RecoilMult() * (1 + Clamp(speed / 1000, 0, 1.5) * C.RecoilSpeedBonus)

	if mode == "car" and aimLocal and ownAim(cam) then
		aimLocal.p = aimLocal.p + dp * mult
		aimLocal.y = aimLocal.y + dy * mult

		clampAim(veh, seat)
	elseif cam.angles then
		cam.angles.p = Clamp(cam.angles.p + dp * mult, -80, 89)
		cam.angles.y = cam.angles.y + dy * mult
	end
end









local function weaponKick(wep)
	local up, side

	if wep.MW_CalculateRecoil then
		local ok, a = pcall(wep.MW_CalculateRecoil, wep)
		math.randomseed(SysTime() * 1000)    

		if ok and isangle(a) then up, side = -a.p, a.y end
	end

	if not up then
		local prim = wep.Primary or {}
		up = tonumber(prim.KickUp) or tonumber(prim.Recoil) or 0
		side = math.Rand(-1, 1) * (tonumber(prim.KickHorizontal) or up * 0.4)
	end

	up = math.max(up * C.RecoilScale, C.RecoilMinUp)
	side = Clamp((side or 0) * C.RecoilScale, -up, up)

	return -up, side
end

local lastWep, lastClip = nil, nil

hook.Add("Think", "MRP_DriveBy.Recoil", function()
	local ply = LocalPlayer()

	if not IsValid(ply) or not MRP_DriveBy.IsOut(ply) or MRP_DriveBy.Fraction(ply) < 1 then
		lastWep, lastClip = nil, nil
		return
	end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then lastWep = nil return end

	local clip = wep:Clip1()

	if wep == lastWep and lastClip and clip < lastClip and lastClip - clip <= 5 then
		for _ = 1, lastClip - clip do
			MRP_DriveBy.Kick(weaponKick(wep))
		end
	end

	lastWep, lastClip = wep, clip
end)

 
 
 

local hullTr = {}
local hull = { mask = MASK_SOLID, output = hullTr,
	mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }

local aimTr = {}
local aimTrace = { mask = MASK_SHOT, output = aimTr }

local function traceAim(ply, veh, seat, from, dir)
	aimTrace.start = from
	aimTrace.endpos = from + dir * 30000
	aimTrace.filter = { ply, veh, seat }
	util.TraceLine(aimTrace)

	return aimTr.HitPos
end





local function driveByView(cam, view, ply, veh, seat, frac)
	if not aimLocal then initAim(cam, veh, seat) end

	local e = smooth(frac)

	 
	if not ownAim(cam) then
		aimPoint = cam.lastAimPos and Vector(cam.lastAimPos)
		MRP_DriveBy.LocalAim = aimPoint and (aimPoint - view.origin):Angle() or nil
		MRP_DriveBy.LocalAimFrame = FrameNumber()
		fpOrigin = nil

		return view
	end

	local aim = veh:LocalToWorldAngles(aimLocal)
	MRP_DriveBy.LocalAim = aim
	MRP_DriveBy.LocalAimFrame = FrameNumber()

	local pose = MRP_DriveBy.CarPose(veh, seat, frac, aim)
	local eyes = Vector(pose.eyes)
	local side = pose.side
	local fwd = aim:Forward()
	local origin, drawviewer

	if cam.isInFirstPerson then
		 
		origin = ply:GetShootPos()
		drawviewer = false
	else
		local outward = veh:GetRight() * -side
		local want = eyes + outward * C.CamSide + veh:GetUp() * C.CamUp - fwd * C.CamBack

		hull.start = eyes
		hull.endpos = want
		hull.filter = { ply, veh, seat }
		util.TraceHull(hull)

		origin = hullTr.HitPos

		 
		local t = RealTime()
		local shake = Clamp((veh:GetVelocity():Length() - 300) * 0.0006, 0, 1) * frac
		origin = origin + veh:GetUp() * (math.cos(t * 2.1) * 1.2 + math.cos(t * 27) * 0.25) * shake
			+ outward * math.cos(t * 1.3) * 1.5 * shake

		drawviewer = true
	end

	aimPoint = traceAim(ply, veh, seat, origin, fwd)

	 
	local angles = aim + ply:GetViewPunchAngles()
	angles.r = cam.isInFirstPerson and 0 or -side * C.CamRoll * frac

	local fov = view.fov or 75

	origin = LerpVector(e, view.origin, origin)
	angles = LerpAngle(e, view.angles, angles)

	fpOrigin, fpAng = cam.isInFirstPerson and origin or nil, angles

	return {
		origin = origin,
		angles = angles,
		fov = Lerp(e, fov, fov + (cam.isInFirstPerson and 0 or C.CamFovKick)),
		drawviewer = drawviewer,
	}
end





local function install()
	local cam = Glide and Glide.Camera
	if not cam then return false end

	cam.mrpDriveBy = cam.mrpDriveBy or {
		CalcView = cam.CalcView,
		CreateMove = cam.CreateMove,
		InputMouseApply = cam.InputMouseApply,
		CalcViewModelView = cam.CalcViewModelView,
	}

	local orig = cam.mrpDriveBy

	function cam:CalcView(...)
		local view = orig.CalcView(self, ...)
		if not view then return view end

		local ply, veh, seat, frac = carOut()

		if not ply then
			aimLocal, aimPoint, fpOrigin = nil, nil, nil
			MRP_DriveBy.LocalAim = nil
			return view
		end

		return driveByView(self, view, ply, veh, seat, frac)
	end

	



	










	function cam:CreateMove(cmd, ...)
		local r = orig.CreateMove(self, cmd, ...)

		local ply = LocalPlayer()
		MRP_DriveBy.LastCmdAng = nil

		if not self.isActive or not IsValid(ply) or not MRP_DriveBy.IsOut(ply) then return r end

		local mode, _, seat = MRP_DriveBy.Mode(ply)
		if not mode or not IsValid(seat) then return r end

		local world

		if mode == "car" then
			if not aimPoint or not carOut() then return r end
			world = (aimPoint - ply:GetShootPos()):Angle()
		else
			world = cmd:GetViewAngles()
		end

		world.r = 0
		cmd:SetViewAngles(seat:WorldToLocalAngles(world))
		MRP_DriveBy.LastCmdAng = world

		return r
	end

	function cam:InputMouseApply(cmd, x, y, ...)
		local _, veh, seat = carOut()

		if not veh or not self.isActive or not ownAim(self) then
			return orig.InputMouseApply(self, cmd, x, y, ...)
		end

		if not aimLocal then initAim(self, veh, seat) end

		local cfg = Glide.Config
		local sens = cfg and cfg.lookSensitivity or 1
		local dx = (cfg and cfg.cameraInvertX and -x or x) * 0.05 * sens
		local dy = (cfg and cfg.cameraInvertY and -y or y) * 0.05 * sens

		aimLocal.y = aimLocal.y - dx
		aimLocal.p = aimLocal.p + dy

		clampAim(veh, seat)

		return true
	end

	 
	function cam:CalcViewModelView(weapon, vm, oldPos, oldAng, ...)
		if not fpOrigin or not self.isActive or not self.isInFirstPerson or not carOut() then
			return orig.CalcViewModelView(self, weapon, vm, oldPos, oldAng, ...)
		end

		local pos, ang = fpOrigin, fpAng + self.punchAngle
		local fp, fa

		if IsValid(weapon) then
			if weapon.CalcViewModelView then
				fp, fa = weapon:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
			end

			if weapon.GetViewModelPosition then
				fp, fa = weapon:GetViewModelPosition(pos, ang)
			end
		end

		return fp or pos, fa or ang
	end

	return true
end

 
hook.Remove("CalcView", "MRP_DriveBy.View")
hook.Remove("CreateMove", "MRP_DriveBy.Aim")
hook.Remove("InputMouseApply", "MRP_DriveBy.Aim")

 
 
if not install() then
	hook.Add("InitPostEntity", "MRP_DriveBy.Camera", function() install() end)
end

 
 
 

local wind, windWanted = nil, false
local wasOut = false

local function stopWind()
	if IsValid(wind) then wind:Stop() end
	wind = nil
	windWanted = false
end

hook.Add("Think", "MRP_DriveBy.Sound", function()
	local ply, veh, _, frac = carOut()
	local out = ply ~= nil
	local cam = Glide and Glide.Camera

	if out ~= wasOut then
		wasOut = out

		if not out then
			stopWind()

			local me = LocalPlayer()
			if IsValid(me) then me.mrpDriveByOpen = nil end

			 
			if cam and IsValid(cam.vehicle) and cam.SetFirstPerson then
				cam:SetFirstPerson(cam.isInFirstPerson)
			end
		end
	end

	if not out then return end

	




	if cam and (cam.muffleSound or not ply.mrpDriveByOpen) then
		cam.muffleSound = false
		ply:SetDSP(1)
		ply.mrpDriveByOpen = true
	end

	if IsValid(veh) then veh.isLocalPlayerInFirstPerson = false end

	if not wind and not windWanted then
		windWanted = true

		sound.PlayFile("sound/glide/streams/wind.ogg", "noplay noblock", function(snd)
			if not IsValid(snd) then return end
			if not windWanted then snd:Stop() return end

			wind = snd
			snd:EnableLooping(true)
			snd:SetVolume(0)
			snd:Play()
		end)
	end

	if IsValid(wind) then
		local cfg = Glide and Glide.Config
		local base = cfg and cfg.GetVolume and cfg.GetVolume("windVolume") or 1
		local mult = Clamp((veh:GetVelocity():LengthSqr() - 1000) / 2000000, 0, 1)

		wind:SetVolume(base * (0.15 + mult * 0.85) * frac)
		wind:SetPlaybackRate(0.7 + mult * 0.35)
	end
end)

 
hook.Add("Think", "MRP_DriveBy.BikeCam", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not MRP_DriveBy.IsOut(ply) then return end
	if MRP_DriveBy.Mode(ply) ~= "bike" then return end

	local cam = Glide and Glide.Camera
	if cam and cam.isActive then cam.lastMouseMoveTime = RealTime() end
end)

 
 
 

 
local function armed()
	local ply = LocalPlayer()
	if not IsValid(ply) or not MRP_DriveBy.IsOut(ply) then return end

	local mode, veh = MRP_DriveBy.Mode(ply)
	if not mode or MRP_DriveBy.Fraction(ply) < 1 then return end

	return ply, veh, mode
end







local function firstPerson()
	local cam = Glide and Glide.Camera
	return cam ~= nil and cam.isActive and cam.isInFirstPerson == true
end

hook.Add("TFA_DrawCrosshair", "MRP_DriveBy.Crosshair", function()
	if armed() and not firstPerson() then return true end
end)

local shotTr = {}
local shot = { mask = MASK_SHOT, output = shotTr }

local function reticle()
	local ply, veh = armed()
	if not ply or firstPerson() then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	local ang = MRP_DriveBy.LastCmdAng or ply:EyeAngles()

	shot.start = ply:GetShootPos()
	shot.endpos = shot.start + ang:Forward() * 30000
	shot.filter = ply
	util.TraceLine(shot)

	local blocked = IsValid(shotTr.Entity) and (shotTr.Entity == veh or shotTr.Entity:GetParent() == veh)
	local p = shotTr.HitPos:ToScreen()
	if not p.visible then return end

	local x, y = math.Round(p.x), math.Round(p.y)
	local r, th = MRP.SH(8), math.max(2, MRP.SH(1.5))   

	 
	 
	MRP.Draw.Arc(x, y, r, th, 0, 360, blocked and MRP.Color.Danger or MRP.Color.Primary)
	MRP.Draw.Circle(x, y, math.max(2, MRP.SH(1.9)), blocked and MRP.Color.Danger or MRP.Color.OverlayText)
end

hook.Add("HUDPaint", "MRP_DriveBy.HUD", function()
	local _, _, _, frac = carOut()

	if frac and C.CinemaBars then
		local h = math.Round(MRP.S(64) * smooth(frac))
		local w = ScrW()

		if h > 0 then
			MRP.Draw.GradientBox(0, ScrH() - h, w, h, MRP.Grad.CinemaShade)
			MRP.Draw.GradientBox(0, 0, w, h, MRP.Grad.CinemaShade, 270)
		end
	end

	reticle()
end)

 
 
 











local ARM_PARTS = { "clavicle", "shoulder", "teres", "elbow", "wrist", "ulna", "upperarm", "forearm",
	"hand", "finger", "thumb", "index", "mid", "pinky", "ring", "webbing", "knuckle", "meta" }

local armBones = {}

local function leftArmBones(vm)
	local model = vm:GetModel()
	if not model then return {} end

	local list = armBones[model]
	if list then return list end

	list = {}

	for i = 0, vm:GetBoneCount() - 1 do
		local n = string.lower(vm:GetBoneName(i) or "")
		local left = n:find("bip01_l_", 1, true) or n:find("_le_", 1, true) or n:sub(-3) == "_le"

		if left and not n:find("tag_", 1, true) then
			for _, part in ipairs(ARM_PARTS) do
				if n:find(part, 1, true) then list[#list + 1] = i break end
			end
		end
	end

	armBones[model] = list

	return list
end

local HIDDEN, SHOWN = Vector(0.001, 0.001, 0.001), Vector(1, 1, 1)
local reloadStatus

local function reloading(wep)
	if not IsValid(wep) or not wep.GetStatus then return false end

	reloadStatus = reloadStatus or (TFA and TFA.Enum and TFA.Enum.ReloadStatus)

	return reloadStatus ~= nil and reloadStatus[wep:GetStatus()] == true
end







local ARM_ROOTS = { "j_clavicle_le", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_L_UpperArm" }

local function armRoot(e)
	for _, n in ipairs(ARM_ROOTS) do
		local b = e:LookupBone(n)
		if b then return b end
	end
end

hook.Add("PreDrawViewModel", "MRP_DriveBy.OneHand", function(vm, ply, wep)
	if not IsValid(vm) or not IsValid(ply) then return end

	local hide = MRP_DriveBy.IsOut(ply) and MRP_DriveBy.Mode(ply) == "bike"
		and MRP_DriveBy.Fraction(ply) >= 1 and not reloading(wep)

	 
	if not hide and not vm.mrpDriveByOneHand then return end

	local scale = hide and HIDDEN or SHOWN

	for _, e in ipairs({ vm, ply:GetHands() }) do
		if IsValid(e) then
			for _, b in ipairs(leftArmBones(e)) do
				if e:GetManipulateBoneScale(b) ~= scale then e:ManipulateBoneScale(b, scale) end
			end
		end
	end

	 
	local root = armRoot(vm)

	if root then
		local offset = vector_origin
		local parent = vm:GetBoneParent(root)
		local pm = hide and parent and parent >= 0 and vm:GetBoneMatrix(parent)

		if pm then
			local ea = ply:EyeAngles()
			local away = ea:Up() * -C.HiddenArmDown - ea:Forward() * C.HiddenArmBack
			offset = WorldToLocal(away, angle_zero, vector_origin, pm:GetAngles())
		end

		vm:ManipulateBonePosition(root, offset)
	end

	vm.mrpDriveByOneHand = hide or nil
end)

