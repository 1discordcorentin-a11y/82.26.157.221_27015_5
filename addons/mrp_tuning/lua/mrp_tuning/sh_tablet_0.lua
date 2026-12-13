-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_tablet.lua











































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.TabletClass = "mrp_tuning_tablet"
 
T.TabletModel = "models/modernlyrp/tuning/tablette_01.mdl"

if SERVER then util.PrecacheModel(T.TabletModel) end

 
 
if T.ToolClasses and not table.HasValue(T.ToolClasses, T.TabletClass) then
	table.insert(T.ToolClasses, T.TabletClass)
end

 
 
if DarkRP and DarkRP.getJobByCommand and T.JobCommand then
	local job = DarkRP.getJobByCommand(T.JobCommand)

	if job then
		job.weapons = job.weapons or {}
		if not table.HasValue(job.weapons, T.TabletClass) then table.insert(job.weapons, T.TabletClass) end
	end
end







T.TabletScreen = {
	tl = Vector(2.8543, 4.5669, 0.2417),
	w = 9.1339,
	h = 5.7087,
	ang = Angle(0, -90, 0),
}

local SWEP = { Primary = {}, Secondary = {} }

SWEP.Base = T.WrenchClass
SWEP.PrintName = "Tablette d'atelier"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = ("Clic gauche ou %s : lever la tablette (tableau de bord, atelier, magasin, objets, interventions, "
	.. "appels, historique, tarifs). Clic droit ou %s : la baisser."):format(
	CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+reload") or "R", CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+reload") or "R")
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 4

SWEP.ToolKind = "tablet"    
SWEP.ToolModel = T.TabletModel
SWEP.WorldModel = T.TabletModel
 
 
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = true
SWEP.HoldType = "passive"
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"






function SWEP:Deploy()
	if CLIENT then
		self.mrpLower = 1

		 
		if T.Tablet3D and T.Tablet3D.Reset then T.Tablet3D.Reset() end
	end

	return true
end

function SWEP:Holster()
	if CLIENT then self.mrpLower = 1 end

	return true
end

 
 
function SWEP:Think() end

 
local function openTablet(wep)
	if not CLIENT or not IsFirstTimePredicted() then return end
	if (wep.mrpNextOpen or 0) > RealTime() then return end

	wep.mrpNextOpen = RealTime() + 0.3

	if isfunction(T.OpenTablet) then T.OpenTablet() end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)
	openTablet(self)
end

function SWEP:SecondaryAttack() end

 
function SWEP:Reload()
	local owner = self:GetOwner()

	if IsValid(owner) and owner:KeyPressed(IN_RELOAD) then openTablet(self) end
end

if CLIENT then
	









	T.TabletTune = {
		vm = {
			pos = Vector(19, 0, -3.3),
			ang = Angle(-40, 0, 0),
			view = Vector(0, 0, 0),
		},
		world = {
			pos = Vector(4.28, -0.15, -4.22),
			ang = Angle(48.9, 111.2, -111.6),
		},
	}

	












	T.TabletHold = {
		["Spine4"] = { Vector(0, 0, 0), Angle(-79.75, -90.00, -90.00) },
		["L_Clavicle"] = { Vector(-1.994, 2.940, -10.819), Angle(-9.94, 60.56, 88.61) },
		["L_UpperArm"] = { Vector(0.925, 8.111, -9.778), Angle(32.60, 3.24, -68.18) },
		["L_Forearm"] = { Vector(10.760, 8.667, -16.077), Angle(-46.71, -29.42, -62.83) },
		["L_Hand"] = { Vector(17.618, 4.800, -7.720), Angle(-33.83, -37.00, -67.24) },
		["L_Finger4"] = { nil, Angle(-45.33, -78.55, -56.87) },
		["L_Finger41"] = { nil, Angle(-57.98, -95.38, -43.55) },
		["L_Finger42"] = { nil, Angle(-63.71, -111.07, -29.81) },
		["L_Finger3"] = { nil, Angle(-51.09, -62.88, -54.36) },
		["L_Finger31"] = { nil, Angle(-61.89, -81.13, -39.03) },
		["L_Finger32"] = { nil, Angle(-66.41, -97.92, -23.89) },
		["L_Finger2"] = { nil, Angle(-50.29, -47.79, -54.87) },
		["L_Finger21"] = { nil, Angle(-58.47, -60.32, -44.56) },
		["L_Finger22"] = { nil, Angle(-62.46, -70.44, -35.71) },
		["L_Finger1"] = { nil, Angle(-54.76, -40.33, -46.45) },
		["L_Finger11"] = { nil, Angle(-62.02, -58.08, -31.21) },
		["L_Finger12"] = { nil, Angle(-64.79, -72.10, -18.62) },
		["L_Finger0"] = { nil, Angle(-69.83, 85.14, 102.08) },
		["L_Finger01"] = { nil, Angle(-85.14, 38.29, 148.30) },
		["L_Finger02"] = { nil, Angle(-66.62, -73.87, -100.47) },
		["L_Ulna"] = { Vector(14.189, 6.734, -11.899), Angle(-46.71, -29.42, -112.79) },
		["L_Wrist"] = { Vector(17.618, 4.800, -7.720), Angle(-46.71, -29.42, -162.75) },
		["R_Clavicle"] = { Vector(-1.994, -2.934, -10.821), Angle(-9.87, -60.49, 87.29) },
		["R_UpperArm"] = { Vector(0.931, -8.103, -9.787), Angle(32.59, -3.28, -111.85) },
		["R_Forearm"] = { Vector(10.766, -8.667, -16.085), Angle(-46.71, 29.42, -117.21) },
		["R_Hand"] = { Vector(17.624, -4.800, -7.728), Angle(-33.83, 37.00, -112.76) },
		["R_Finger4"] = { nil, Angle(-45.36, 78.99, -123.65) },
		["R_Finger41"] = { nil, Angle(-58.05, 96.32, -137.37) },
		["R_Finger42"] = { nil, Angle(-63.71, 112.47, -151.52) },
		["R_Finger3"] = { nil, Angle(-51.04, 63.35, -126.22) },
		["R_Finger31"] = { nil, Angle(-61.80, 81.96, -141.83) },
		["R_Finger32"] = { nil, Angle(-66.22, 98.95, -157.14) },
		["R_Finger2"] = { nil, Angle(-50.22, 48.20, -125.52) },
		["R_Finger21"] = { nil, Angle(-58.28, 61.05, -136.11) },
		["R_Finger22"] = { nil, Angle(-62.16, 71.34, -145.09) },
		["R_Finger1"] = { nil, Angle(-54.67, 40.69, -133.89) },
		["R_Finger11"] = { nil, Angle(-61.75, 58.60, -149.28) },
		["R_Finger12"] = { nil, Angle(-64.38, 72.60, -161.81) },
		["R_Finger0"] = { nil, Angle(-70.12, -85.89, 78.72) },
		["R_Finger01"] = { nil, Angle(-85.53, -37.96, 31.37) },
		["R_Finger02"] = { nil, Angle(-66.44, 74.69, -80.42) },
		["R_Ulna"] = { Vector(14.195, -6.734, -11.906), Angle(-46.71, 29.42, -67.46) },
		["R_Wrist"] = { Vector(17.624, -4.800, -7.728), Angle(-46.71, 29.42, -17.71) },
	}

	local HAND_BONE = "ValveBiped.Bip01_R_Hand"
	local BONE_PREFIX = "ValveBiped.Bip01_"

	 
	 
	 
	local APPS = {
		{ label = "Atelier", icon = "tool" },
		{ label = "Magasin", icon = "bag" },
		{ label = "Mes objets", icon = "inventory" },
		{ label = "Interventions", icon = "gauge" },
		{ label = "Appels", icon = "phone", calls = true },
		{ label = "Historique", icon = "clock" },
		{ label = "Tarifs", icon = "money" },
	}

	 
	 
	local qualityCvar

	local function economy()
		qualityCvar = qualityCvar or GetConVar("mrp_tuning_paint_quality")

		return qualityCvar ~= nil and qualityCvar:GetInt() <= 0
	end

	 
	 
	local function openCalls()
		local n = 0

		if istable(T.Calls) then
			for _, c in ipairs(T.Calls) do
				if istable(c) and c.status == "open" then n = n + 1 end
			end
		end

		return n
	end

	




	local function paintHome(S, W, H, mine)
		local Col = S.Col
		local D = MRP.Device
		local pad = D.Pad
		local K = S.K()
		local now = RealTime()

		S.Rect(0, 0, W, H, 0, Col("Bg"))

		 
		S.Text("Atelier auto", MRP.Font.Micro, pad, 22, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Outline(W - pad - 30, 15, 26, 14, 3, 1.5, Col("Soft"))
		S.Rect(W - pad - 4, 19, 3, 6, 1, Col("Soft"))
		S.Rect(W - pad - 27, 18, 17, 8, 2, Col("Soft"))
		S.Text((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), MRP.Font.SmallStrong, W - pad - 40, 22, Col("Text"), TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_CENTER)

		 
		if MRP.Logo and MRP.Logo.DrawWord then
			local lh = 62
			local lw = MRP.Logo.WordWidth(lh * K)

			MRP.Logo.DrawWord((W * K - lw) / 2, 58 * K, lh * K)
		end

		 
		local ts, gap = 62, 22
		local x0 = (W - (#APPS * ts + (#APPS - 1) * gap)) / 2
		local ty = 170
		local calls = openCalls()

		for i, app in ipairs(APPS) do
			local x = x0 + (i - 1) * (ts + gap)
			local onBrand = i == 1

			if onBrand then
				S.Grad(x, ty, ts, ts, MRP.Radius.XL, MRP.Grad.Ruban)
			else
				 
				local w = 0.5 + 0.5 * math.cos((now / 6 - i / #APPS) * math.pi * 2)
				S.Rect(x, ty, ts, ts, MRP.Radius.XL, MRP.Mix(Col("Raise"), Col("Track"), w * w))
			end

			S.Icon(app.icon, x + ts * 0.27, ty + ts * 0.27, ts * 0.46, onBrand and MRP.Color.TextOnBrand or Col("Text"))
			S.Text(S.Fit(app.label, MRP.Font.Micro, ts + gap - 4), MRP.Font.Micro, x + ts / 2, ty + ts + 18,
				Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			 
			if app.calls and calls > 0 then
				local beat = 0.5 + 0.5 * math.sin(now * 4)

				S.Circle(x + ts - 4, ty + 4, 15 + 4 * beat, MRP.Alpha(MRP.Color.Danger, 70 * beat))
				S.Circle(x + ts - 4, ty + 4, 14, MRP.Color.Danger)
				S.Text(calls > 9 and "9+" or tostring(calls), MRP.Font.Micro, x + ts - 4, ty + 4, MRP.Color.White,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		 
		if mine then
			S.Text("Clic gauche ou {touche:+reload} : lever la tablette", MRP.Font.Caption, W / 2, H - 28, Col("Muted"), TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end
	end

	 
	local function paintIdle(S, W, H)
		local Col = S.Col
		local K = S.K()

		S.Rect(0, 0, W, H, 0, Col("Bg"))

		if MRP.Logo and MRP.Logo.DrawMark then
			local size = 150

			MRP.Logo.DrawMark((W - size) / 2 * K, (H / 2 - size / 2 - 30) * K, size * K)
		end

		S.Text((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), MRP.Font.H2, W / 2, H / 2 + 96, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	




	local function drawScreen(wep, pos, ang, vm)
		local S = MRP and MRP.Screen
		local D = MRP and MRP.Device
		if not S or not D or not MRP.Draw or not S.Begin then return end

		local sc = T.TabletScreen
		local normal = ang:Up()
		local origin, sang = LocalToWorld(sc.tl, sc.ang, pos, ang)

		origin = origin + normal * D.Lift

		local full = true

		if not vm then
			 
			if economy() and wep:GetOwner() ~= LocalPlayer() then return end

			local eye = EyePos()
			local d2 = eye:DistToSqr(origin)

			if d2 > D.DrawDist * D.DrawDist then return end
			if (eye - origin):Dot(normal) <= 0 then return end    

			full = d2 <= D.FullDist * D.FullDist
		end

		local W = D.Canvas
		local H = W * sc.h / sc.w

		cam.Start3D2D(origin, sang, S.Scale(sc.w, W, 1))
			S.Begin(wep, nil, nil, 1)

			if full then
				paintHome(S, W, H, wep:GetOwner() == LocalPlayer())
			else
				paintIdle(S, W, H)
			end

			S.End()
		cam.End3D2D()
	end

	 
	 
	local function covered()
		return isfunction(T.TabletCovers) and T.TabletCovers() or false
	end

	 
	 
	local function drawTablet(wep, pos, ang, vm)
		if not IsValid(wep.mrpTablet) then
			wep.mrpTablet = ClientsideModel(T.TabletModel, RENDERGROUP_OPAQUE)
			if not IsValid(wep.mrpTablet) then return false end

			wep.mrpTablet:SetNoDraw(true)
		end

		local model = wep.mrpTablet

		model:SetPos(pos)
		model:SetAngles(ang)
		model:SetupBones()
		model:DrawModel()

		if not (vm and covered()) then drawScreen(wep, pos, ang, vm) end

		return true
	end

	 
	 
	local function drawInHand(wep, ent)
		local bone = ent:LookupBone(HAND_BONE)
		local matrix = bone and ent:GetBoneMatrix(bone)
		if not matrix then return false end

		local tune = T.TabletTune.world
		local pos, ang = LocalToWorld(tune.pos, tune.ang, matrix:GetTranslation(), matrix:GetAngles())

		return drawTablet(wep, pos, ang, false)
	end

	



	local holdMats

	local function holdMatrices()
		if holdMats then return holdMats end

		holdMats = {}

		for name, d in pairs(T.TabletHold) do
			local m = Matrix()

			m:SetAngles(d[2])
			if d[1] then m:SetTranslation(d[1]) end

			holdMats[BONE_PREFIX .. name] = { m = m, placed = d[1] ~= nil }
		end

		return holdMats
	end

	








	local oldBones, newBones = {}, {}

	local function poseHands(ent, count)
		local base = ent.mrpBase
		if not base then return end

		local hold = holdMatrices()
		local names = ent.mrpBoneNames

		if not names then
			names = {}
			for i = 0, ent:GetBoneCount() - 1 do names[i] = ent:GetBoneName(i) end
			ent.mrpBoneNames = names
		end

		for i = 0, count - 1 do oldBones[i] = ent:GetBoneMatrix(i) or false end

		for i = 0, count - 1 do
			local old = oldBones[i]
			local m = false

			if old then
				local p = ent:GetBoneParent(i)
				local par, opar = p >= 0 and newBones[p], p >= 0 and oldBones[p]
				local h = hold[names[i] or ""]

				 
				local follow = (par and opar) and par * (opar:GetInverseTR() * old) or old

				if h then
					m = base * h.m
					if not h.placed then m:SetTranslation(follow:GetTranslation()) end
				else
					m = follow
				end

				ent:SetBoneMatrix(i, m)
			end

			newBones[i] = m
		end

		for i = count, #newBones do
			newBones[i] = nil
			oldBones[i] = nil
		end
	end

	local function playerColor()
		local ply = LocalPlayer()

		return IsValid(ply) and ply:GetPlayerColor() or Vector(1, 1, 1)
	end

	





	local function handsDouble(wep)
		local ply = LocalPlayer()
		local hands = IsValid(ply) and ply:GetHands()
		local model = IsValid(hands) and hands:GetModel() or "models/weapons/c_arms_citizen.mdl"
		local ent = wep.mrpHands

		if IsValid(ent) and ent:GetModel() ~= model then
			ent:Remove()
			ent = nil
		end

		if not IsValid(ent) then
			ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
			if not IsValid(ent) then return nil end

			ent:SetNoDraw(true)
			ent:DrawShadow(false)
			ent:SetRenderBounds(Vector(-48, -48, -48), Vector(48, 48, 48))
			ent.GetPlayerColor = playerColor
			ent:AddCallback("BuildBonePositions", poseHands)
			ent.mrpDressAt = 0
			wep.mrpHands = ent
		end

		 
		if IsValid(hands) and RealTime() >= ent.mrpDressAt then
			ent.mrpDressAt = RealTime() + 0.5
			ent:SetSkin(hands:GetSkin())

			for i = 0, hands:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, hands:GetBodygroup(i)) end

			ent:SetMaterial(hands:GetMaterial())

			for i = 0, #(hands:GetMaterials() or {}) - 1 do
				local s = hands:GetSubMaterial(i) or ""
				if ent:GetSubMaterial(i) ~= s then ent:SetSubMaterial(i, s) end
			end
		end

		return ent
	end

	







	local function drawFirstPerson(wep, vm)
		local pos, ang = vm:GetPos(), vm:GetAngles()
		local R = T.Tablet3D
		local raise = R and R.Frac and R.Frac() or 0
		local tpos, tang

		if raise > 0 then
			tpos, tang, pos, ang = R.Pose(pos, ang)
		else
			local tune = T.TabletTune.vm

			tpos, tang = LocalToWorld(tune.pos, tune.ang, pos, ang)
		end

		local ent = handsDouble(wep)

		if ent then
			local base = ent.mrpBase or Matrix()

			base:SetTranslation(pos)
			base:SetAngles(ang)
			ent.mrpBase = base

			ent:SetPos(pos)
			ent:SetAngles(ang)
			ent:InvalidateBoneCache()
			ent:SetupBones()
			ent:DrawModel()
		end

		drawTablet(wep, tpos, tang, true)

		if raise >= 1 then R.Measure(tpos, tang) end
	end

	 
	T.DrawTabletFirstPerson = drawFirstPerson

	




	function SWEP:PreDrawViewModel(vm)
		if not IsValid(vm) then return true end
		if (self.mrpLower or 0) >= 0.999 then return true end

		drawFirstPerson(self, vm)

		return true
	end

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()

		if IsValid(owner) and drawInHand(self, owner) then return end

		 
		self:DrawModel()
	end

	






	local function stepAside()
		if isfunction(T.TabletIsOpen) and T.TabletIsOpen()
			and not (isfunction(T.TabletOnModel) and T.TabletOnModel()) then
			return true
		end

		return isfunction(T.GarageIsPlacing) and T.GarageIsPlacing() or false
	end

	





	function SWEP:GetViewModelPosition(pos, ang)
		local o = T.TabletTune.vm.view

		self.mrpLower = math.Approach(self.mrpLower or 0, stepAside() and 1 or 0, FrameTime() * 4)

		 
		if T.Tablet3D and T.Tablet3D.Step then T.Tablet3D.Step() end

		local e = self.mrpLower
		e = e * e * (3 - 2 * e)

		local breath = math.sin(CurTime() * 1.4) * 0.12

		return pos + ang:Forward() * o.x - ang:Right() * o.y + ang:Up() * (o.z + breath - 20 * e), ang
	end

	 
	function SWEP:DrawHUD() end

	function SWEP:OnRemove()
		if IsValid(self.mrpTablet) then self.mrpTablet:Remove() end
		if IsValid(self.mrpHands) then self.mrpHands:Remove() end
		if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
	end

	














	concommand.Add("mrp_tuning_tablet_tune", function(_, _, args)
		local which = T.TabletTune[args[1] or ""]
		local key = args[2]
		local n = {}

		for i = 3, 5 do n[#n + 1] = tonumber(args[i]) or 0 end

		if which then
			if key == "pos" then
				which.pos = Vector(n[1], n[2], n[3])
			elseif key == "ang" then
				which.ang = Angle(n[1], n[2], n[3])
			elseif key == "view" and which.view then
				which.view = Vector(n[1], n[2], n[3])
			end
		end

		for _, name in ipairs({ "vm", "world" }) do
			local t = T.TabletTune[name]
			local v = t.view

			print(("%s | pos %.2f %.2f %.2f | ang %.1f %.1f %.1f%s"):format(name, t.pos.x, t.pos.y, t.pos.z,
				t.ang.p, t.ang.y, t.ang.r, v and (" | view %.1f %.1f %.1f"):format(v.x, v.y, v.z) or ""))
		end
	end)
end

weapons.Register(SWEP, T.TabletClass)

