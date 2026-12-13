-- oink.industries
-- lua source: addons/mrp_colonne/lua/mrp_colonne/cl_main.lua























local C = MRP_Colonne

local IsValid = IsValid

 
 
 
 
 
 
 
 
 
 
 

C.Grip = C.Grip or {}
local G = C.Grip

 
 
G.Up = 1.5
G.Inward = 2.5
G.Forward = 0
G.Radius = 4

 
 
 
 
G.Knuckle = Vector(1, 0, 5.2)
G.Fingers = Vector(1, -0.2, -0.35)
G.Index = Vector(0, -1, 0)

 
 
G.Reach = 8

 
 
G.ViewShoulder = Vector(12, 5, -4)
G.ViewDepthShare = 0.75
 
G.ViewCone = 58

 
G.Speed = 4

local SPINE_LOW, SPINE_HIGH = "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4"
local SHOULDER_L, SHOULDER_R = "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm"

local function S() return MW2TFA and MW2TFA.Shield end

local function bonePos(ent, name)
	local id = S().BoneId(ent, name)
	local m = id and ent:GetBoneMatrix(id)
	return m and m:GetTranslation()
end











function C.ShoulderFrame(front)
	if not IsValid(front) then return nil end

	front:SetupBones()

	local lo, hi = bonePos(front, SPINE_LOW), bonePos(front, SPINE_HIGH)
	local sl, sr = bonePos(front, SHOULDER_L), bonePos(front, SHOULDER_R)
	if not (lo and hi and sl and sr) then return nil end

	local up = hi - lo
	if up:LengthSqr() < 1 then return nil end
	up:Normalize()

	local left = sl - sr
	left = left - up * left:Dot(up)
	if left:LengthSqr() < 0.01 then return nil end
	left:Normalize()

	local fwd = left:Cross(up)
	local center = sr + up * G.Up + left * G.Inward + fwd * G.Forward

	return center, fwd:AngleEx(up), fwd, left, up
end

 
local frames = setmetatable({}, { __mode = "k" })

 
 
function C.ShoulderFrameLu(front)
	local f = IsValid(front) and frames[front]
	if not f or FrameNumber() - f.frame > 1 or not f.center then return nil end

	return f.center, f.ang, f.fwd, f.left, f.up
end

 
local function lireRepere(front)
	if not IsValid(front) then return nil end

	local f = frames[front]
	if f and f.frame == FrameNumber() then return f.center, f.ang, f.fwd, f.left, f.up end

	f = f or {}
	f.frame = FrameNumber()
	f.center, f.ang, f.fwd, f.left, f.up = C.ShoulderFrame(front)
	frames[front] = f

	return f.center, f.ang, f.fwd, f.left, f.up
end

C.LireRepere = lireRepere

 
local cfgCache = {}

local function gripCfg(base)
	local c = cfgCache[base]
	if c and c.knuckle == G.Knuckle and c.fingers == G.Fingers then return c end

	c = table.Copy(base)
	c.knuckle, c.fingers, c.index = G.Knuckle, G.Fingers, G.Index
	c.barRadius = G.Radius + 0.4
	if c.wrapThumb then c.wrapThumb = table.Copy(c.wrapThumb) c.wrapThumb.radius = G.Radius + 0.5 end
	cfgCache[base] = c

	return c
end

local function shoulderBar(center, fwd, left, up)
	return { center = center, dir = left, near = -fwd, up = up, radius = G.Radius + 0.4 }
end

 
local function wantsGrip(ply)
	if not C.IsFollower(ply) then return false end

	local wep = ply:GetActiveWeapon()
	if not C.IsFirearm(wep) then return false end
	if wep.GetIronSights and wep:GetIronSights() then return false end
	if wep.GetCustomizing and wep:GetCustomizing() then return false end

	local status = wep.GetStatus and wep:GetStatus()
	if status and TFA and TFA.Enum then
		if TFA.Enum.ReloadStatus and TFA.Enum.ReloadStatus[status] then return false end
		if TFA.Enum.HolsterStatus and TFA.Enum.HolsterStatus[status] then return false end
	end

	return true
end

 
 
local weights = setmetatable({}, { __mode = "k" })

local function gripState(ply)
	local st = weights[ply]
	if not st then
		st = { w = 0, reach = true }
		weights[ply] = st
	end
	return st
end

local function gripWeight(ply)
	local st = gripState(ply)

	if st.frame ~= FrameNumber() then
		st.frame = FrameNumber()

		local front = C.FrontOf(ply)
		if front then st.front = front end

		local want = wantsGrip(ply) and st.reach
		st.w = math.Approach(st.w, want and 1 or 0, FrameTime() * G.Speed)
	end

	if not IsValid(st.front) then st.front = nil end

	return st.w, st.front
end

C.GripWeight = gripWeight

 
 
 

local ARM_WORLD = { "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand" }
local WRAP_DIST = 700

local function identity(p) return p end

local function playerArmIK(ply)
	local Sh = S()
	if not Sh or not Sh.SolveArmIK then return end
	if not ply:Alive() or ply:InVehicle() then return end

	local st = weights[ply]
	if not C.IsFollower(ply) and not (st and st.w > 0) then return end

	local bones = {}
	for i, name in ipairs(ARM_WORLD) do
		bones[i] = Sh.BoneId(ply, name)
		if not bones[i] then return end
	end

	local su, sh = Sh.ArmSignature(ply, bones)
	if Sh.ReuseArm(ply, su, sh) then return end

	local w, front = gripWeight(ply)
	local center, ang, fwd, left, up = C.ShoulderFrameLu(front)
	if not center then return end

	local cfg = gripCfg(Sh.HandWorld)
	local wrist, handAng = Sh.ResolveHand(ply, bones[3], cfg, Sh.HandGoal(cfg, center, ang))
	if not wrist then return end

	 
	 
	local mU, mF, mH = ply:GetBoneMatrix(bones[1]), ply:GetBoneMatrix(bones[2]), ply:GetBoneMatrix(bones[3])
	if mU and mF and mH then
		local len = mU:GetTranslation():Distance(mF:GetTranslation()) + mF:GetTranslation():Distance(mH:GetTranslation())
		gripState(ply).reach = mU:GetTranslation():Distance(wrist) <= len + G.Reach + 2
	end

	if w <= 0.001 then return end

	local yaw = Angle(0, ply:EyeAngles().y, 0)
	local pole = Vector(0, 0, -1) - yaw:Right() * 0.6 - yaw:Forward() * 0.2

	Sh.SolveArmIK(ply, bones, wrist, handAng, pole, w, nil, G.Reach)

	if w > 0.5 and EyePos():DistToSqr(center) < WRAP_DIST * WRAP_DIST then
		local bar = shoulderBar(center, fwd, left, up)
		bar.toView, bar.toWorld = identity, identity
		Sh.WrapHand(ply, cfg, bar)
	end

	Sh.StoreArm(ply, bones[1], su, sh)
end

 
 
C.PlayerArmIK = playerArmIK

 
 
hook.Add("PreRender", "MRP_Colonne.Reperes", function()
	if C.Active and not C.Active() then return end

	for _, ply in player.Iterator() do
		local st = weights[ply]

		if C.IsFollower(ply) or (st and st.w > 0) then
			local _, front = gripWeight(ply)
			if front then lireRepere(front) end
		end
	end
end)

hook.Add("Think", "MRP_Colonne.IKCallbacks", function()
	 
	 
	if C.Active and not C.Active() then return end

	for _, ply in player.Iterator() do
		if not ply.MRPColIK and C.IsFollower(ply) then
			ply.MRPColIK = true
			ply:AddCallback("BuildBonePositions", function(ent) if C.PlayerArmIK then C.PlayerArmIK(ent) end end)
		end
	end
end)

 
 
 

local MW_RIG_ARM = { "j_shoulder_le", "j_elbow_le", "j_wrist_le" }

local function viewModelIK(vm)
	local Sh = S()
	local t = C.VMTarget
	if not Sh or not t or t.hidden or FrameNumber() - t.frame > 2 or t.weight <= 0.001 then return end

	local bones = {}
	for i, name in ipairs(MW_RIG_ARM) do
		bones[i] = Sh.BoneId(vm, name)
		if not bones[i] then return end
	end

	 
	local su, sh = Sh.ArmSignature(vm, bones)
	if Sh.ReuseArm(vm, su, sh) then return end

	local cfg = gripCfg(Sh.HandView)
	local wrist, handAng = Sh.ResolveHand(vm, bones[3], cfg, t.knuckle, t.fingers, t.index)
	if not wrist then return end

	Sh.SolveArmIK(vm, bones, wrist, handAng, t.pole, t.weight, t.shoulder, 30)
	if t.weight > 0.5 then Sh.WrapHand(vm, cfg, t.bar) end

	Sh.StoreArm(vm, bones[1], su, sh)
end

C.ViewModelIK = viewModelIK







local ARM_PARTS = { "clavicle", "shoulder", "teres", "elbow", "wrist", "ulna", "upperarm", "forearm",
	"hand", "finger", "thumb", "index", "mid", "pinky", "ring", "webbing", "knuckle", "meta" }

local armBones = {}

local function leftArmBones(e)
	local model = e:GetModel()
	if not model then return {} end

	local list = armBones[model]
	if list then return list end

	list = {}

	for i = 0, e:GetBoneCount() - 1 do
		local n = string.lower(e:GetBoneName(i) or "")
		local isLeft = n:find("bip01_l_", 1, true) or n:find("_le_", 1, true) or n:sub(-3) == "_le"

		if isLeft and not n:find("tag_", 1, true) then
			for _, part in ipairs(ARM_PARTS) do
				if n:find(part, 1, true) then list[#list + 1] = i break end
			end
		end
	end

	armBones[model] = list

	return list
end

local HIDDEN, SHOWN = Vector(0.001, 0.001, 0.001), Vector(1, 1, 1)
local ARM_ROOTS = { "j_clavicle_le", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_L_UpperArm" }

local function armRoot(e)
	for _, n in ipairs(ARM_ROOTS) do
		local b = e:LookupBone(n)
		if b then return b end
	end
end

local function hideArm(vm, ply, hide)
	if not hide and not vm.MRPColHidden then return end

	 
	if vm.MRPColHidden and vm.MRPColModel ~= vm:GetModel() then
		for i = 0, vm:GetBoneCount() - 1 do
			vm:ManipulateBoneScale(i, SHOWN)
			vm:ManipulateBonePosition(i, vector_origin)
		end
	end
	vm.MRPColModel = vm:GetModel()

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
			local away = ea:Up() * -30 - ea:Forward() * 20
			offset = WorldToLocal(away, angle_zero, vector_origin, pm:GetAngles())
		end

		vm:ManipulateBonePosition(root, offset)
	end

	vm.MRPColHidden = hide or nil
end

hook.Add("PreDrawViewModel", "MRP_Colonne.Hand", function(vm, ply, wep)
	if not IsValid(vm) or not IsValid(ply) or ply ~= LocalPlayer() then return end

	local Sh = S()
	local st = weights[ply]

	if not Sh or not Sh.SolveArmIK or not C.IsFirearm(wep) or (not C.IsFollower(ply) and not (st and st.w > 0)) then
		C.VMTarget = nil
		hideArm(vm, ply, false)
		return
	end

	if not vm.MRPColIK then
		vm.MRPColIK = true
		vm:AddCallback("BuildBonePositions", function(ent) if C.ViewModelIK then C.ViewModelIK(ent) end end)
	end

	local w, front = gripWeight(ply)
	local center, ang, fwd, left, up = lireRepere(front)

	if not center then
		C.VMTarget = nil
		hideArm(vm, ply, false)
		return
	end

	local eyePos, eyeAng = EyePos(), EyeAngles()

	 
	 
	local toShoulder = (center - eyePos):GetNormalized()
	local outside = toShoulder:Dot(eyeAng:Forward()) < math.cos(math.rad(G.ViewCone))
	local hidden = outside and w > 0.5

	hideArm(vm, ply, hidden)

	 
	 
	local vs = render.GetViewSetup and render.GetViewSetup()
	local fov = vs and vs.fov or ply:GetFOV()
	local vmFov = vs and vs.fovviewmodel or wep.ViewModelFOV or 64
	local k = math.tan(math.rad(vmFov) * 0.5) / math.tan(math.rad(fov) * 0.5)

	local eyeM = Matrix()
	eyeM:SetTranslation(eyePos)
	eyeM:SetAngles(eyeAng)
	local a = G.ViewDepthShare
	local squeeze = Matrix()
	squeeze:Scale(Vector(1 / k ^ a, k ^ (1 - a), k ^ (1 - a)))
	local view = eyeM * squeeze * eyeM:GetInverseTR()
	local viewInv = view:GetInverse()

	local cfg = gripCfg(Sh.HandView)
	local knuckle, fingers, index = Sh.HandGoal(cfg, center, ang)

	local bar = shoulderBar(center, fwd, left, up)
	bar.toWorldMatrix = viewInv
	bar.toView = function(p) return view * p end
	bar.toWorld = function(p) return viewInv * p end

	local sh = G.ViewShoulder

	C.VMTarget = {
		frame = FrameNumber(),
		hidden = hidden,
		knuckle = view * knuckle,
		fingers = fingers,
		index = index,
		bar = bar,
		pole = -eyeAng:Up() + eyeAng:Right() * -0.8,
		shoulder = eyeAng:Forward() * sh.x + eyeAng:Right() * -sh.y + eyeAng:Up() * sh.z,
		weight = w,
	}
end)

