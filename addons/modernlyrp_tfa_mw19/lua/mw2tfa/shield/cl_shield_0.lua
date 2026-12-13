-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/shield/cl_shield.lua
 
 

local S = MW2TFA.Shield

 
 
 

 
 
local function subtree(ent, root)
	return MRP.BoneSubtree(ent, root) or { root }
end

 
local function applyDelta(ent, root, newMatrix)
	local old = ent:GetBoneMatrix(root)
	if not old then return end

	local delta = newMatrix * old:GetInverseTR()

	for _, i in ipairs(subtree(ent, root)) do
		local m = ent:GetBoneMatrix(i)
		if m then ent:SetBoneMatrix(i, delta * m) end
	end
end

 
 
local function axisAngleMatrix(axis, rad, pivot)
	local c, s = math.cos(rad), math.sin(rad)
	local t = 1 - c
	local x, y, z = axis.x, axis.y, axis.z
	local r = Matrix({
		{t * x * x + c, t * x * y - s * z, t * x * z + s * y, 0},
		{t * x * y + s * z, t * y * y + c, t * y * z - s * x, 0},
		{t * x * z - s * y, t * y * z + s * x, t * z * z + c, 0},
		{0, 0, 0, 1}
	})
	r:SetTranslation(pivot - r * pivot)
	return r
end

 
local function rotateBone(ent, root, pivot, axis, rad)
	if rad == 0 or rad ~= rad or not ent:GetBoneMatrix(root) then return end

	local d = axisAngleMatrix(axis, rad, pivot)
	for _, i in ipairs(subtree(ent, root)) do
		local m = ent:GetBoneMatrix(i)
		if m then ent:SetBoneMatrix(i, d * m) end
	end
end

S.RotateBone = rotateBone

local function rotationBetween(u, v)
	u, v = u:GetNormalized(), v:GetNormalized()
	local axis = u:Cross(v)
	local s = axis:Length()
	if s < 1e-5 then return nil, 0 end
	return axis / s, math.atan2(s, u:Dot(v))
end

 
 
 
 
 
 
function S.SolveArmIK(ent, bones, target, handAng, pole, weight, shoulderShift, maxReachShift)
	if weight <= 0.001 then return end

	local iU, iF, iH = bones[1], bones[2], bones[3]

	if shoulderShift then
		local m = ent:GetBoneMatrix(iU)
		if m then
			local n = Matrix(m)
			n:SetTranslation(m:GetTranslation() + shoulderShift * weight)
			applyDelta(ent, iU, n)
		end
	end

	local mU, mF, mH = ent:GetBoneMatrix(iU), ent:GetBoneMatrix(iF), ent:GetBoneMatrix(iH)
	if not mU or not mF or not mH then return end

	local sh, el, wr = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
	local a, b = sh:Distance(el), el:Distance(wr)
	if a < 0.1 or b < 0.1 then return end

	if maxReachShift and maxReachShift > 0 then
		local goal0 = LerpVector(weight, wr, target)
		local need = goal0:Distance(sh) - (a + b) * 0.95

		if need > 0 then
			local move = (goal0 - sh):GetNormalized() * math.min(need, maxReachShift)
			local n = Matrix(mU)
			n:SetTranslation(sh + move)
			applyDelta(ent, iU, n)
			sh, el, wr = sh + move, el + move, wr + move
		end
	end

	local goal = LerpVector(weight, wr, target)
	local toGoal = goal - sh
	local dist = math.Clamp(toGoal:Length(), math.abs(a - b) + 0.05, a + b - 0.05)
	local dir = toGoal:GetNormalized()

	local cosA = math.Clamp((a * a + dist * dist - b * b) / (2 * a * dist), -1, 1)
	local bend = pole - dir * pole:Dot(dir)

	if bend:LengthSqr() < 1e-4 then
		bend = (el - sh) - dir * (el - sh):Dot(dir)
	end

	bend:Normalize()
	local elbow = sh + dir * (a * cosA) + bend * (a * math.sqrt(1 - cosA * cosA))
	local wrist = sh + dir * dist

	 
	local axis, rad = rotationBetween(el - sh, elbow - sh)
	if axis then rotateBone(ent, iU, sh, axis, rad) end

	 
	mH = ent:GetBoneMatrix(iH)
	axis, rad = rotationBetween(mH:GetTranslation() - elbow, wrist - elbow)
	if axis then rotateBone(ent, iF, elbow, axis, rad) end

	 
	if handAng then
		mH = ent:GetBoneMatrix(iH)
		local cur = mH:GetAngles()
		local n = Matrix(mH)
		n:SetAngles(weight >= 0.999 and handAng or LerpAngle(weight, cur, handAng))
		applyDelta(ent, iH, n)
	end
end

 
 
local solved = setmetatable({}, {__mode = "k"})

function S.ArmSignature(ent, bones)
	local mu, mh = ent:GetBoneMatrix(bones[1]), ent:GetBoneMatrix(bones[3])
	if not mu or not mh then return nil end
	return mu:GetTranslation(), mh:GetTranslation()
end

function S.ReuseArm(ent, su, sh)
	local c = solved[ent]
	if not su or not c or c.frame ~= FrameNumber() or c.su ~= su or c.sh ~= sh then return false end

	 
	 
	 
	for i, m in pairs(c.mats) do
		if ent:GetBoneMatrix(i) then ent:SetBoneMatrix(i, m) end
	end
	return true
end

function S.StoreArm(ent, root, su, sh)
	if not su then return end

	local mats = {}
	for _, i in ipairs(subtree(ent, root)) do mats[i] = ent:GetBoneMatrix(i) end
	solved[ent] = {frame = FrameNumber(), su = su, sh = sh, mats = mats}
end

 
 
 

 
 
 
 
 
 
 
 
 
 
S.HandWorld = {knuckle = Vector(0.9, 0, -0.6), fingers = Vector(1, 0, 0.4), index = Vector(0, 1, 0),
	bones = {"ValveBiped.Bip01_L_Finger2", "ValveBiped.Bip01_L_Finger1", "ValveBiped.Bip01_L_Finger4"},
	barRadius = 0.75,
	wrapFingers = {
		{bones = {"ValveBiped.Bip01_L_Finger1", "ValveBiped.Bip01_L_Finger11", "ValveBiped.Bip01_L_Finger12"}},
		{bones = {"ValveBiped.Bip01_L_Finger2", "ValveBiped.Bip01_L_Finger21", "ValveBiped.Bip01_L_Finger22"}},
		{bones = {"ValveBiped.Bip01_L_Finger3", "ValveBiped.Bip01_L_Finger31", "ValveBiped.Bip01_L_Finger32"}},
		{bones = {"ValveBiped.Bip01_L_Finger4", "ValveBiped.Bip01_L_Finger41", "ValveBiped.Bip01_L_Finger42"}}},
	fingerLimits = {90, 105, 90},
	wrapThumb = {bones = {"ValveBiped.Bip01_L_Finger0", "ValveBiped.Bip01_L_Finger01", "ValveBiped.Bip01_L_Finger02"}, radius = 0.85}}
S.HandView = {knuckle = Vector(0.5, 0, -0.9), fingers = Vector(1, 0, 0.4), index = Vector(0, 1, 0),
	bones = {"j_mid_le_1", "j_index_le_1", "j_pinky_le_1"},
	barRadius = 0.75,  
	wrapFingers = {
		{bones = {"j_index_le_1", "j_index_le_2", "j_index_le_3"}, tip = "j_index_le_4", extra = {0, 0, 20}},
		{bones = {"j_mid_le_1", "j_mid_le_2", "j_mid_le_3"}},
		{bones = {"j_ring_le_1", "j_ring_le_2", "j_ring_le_3"}},
		{bones = {"j_pinky_le_1", "j_pinky_le_2", "j_pinky_le_3"}}},
	fingerLimits = {90, 105, 90},
	 
	 
	wrapThumb = {bones = {"j_thumb_le_1", "j_thumb_le_2", "j_thumb_le_3"}, tip = "j_thumb_le_4", radius = 0.85,
		shift = 0.25, shiftTip = 0.55}}

 
 
 
 
 
 

 
local idCache = {}

local function boneId(ent, name)
	local mdl = ent:GetModel() or ""
	local c = idCache[mdl]
	if not c then
		c = {}
		idCache[mdl] = c
	end

	local id = c[name]
	if id == nil then
		id = ent:LookupBone(name) or false
		c[name] = id
	end

	return id or nil
end

S.BoneId = boneId

local function bonePos(ent, name)
	local i = boneId(ent, name)
	local m = i and ent:GetBoneMatrix(i)
	return m and m:GetTranslation(), i
end

 
 
 
local function chainEnd(ent, names, tip)
	if tip then
		local t = bonePos(ent, tip)
		if t then return t end
	end

	local ia, ib = boneId(ent, names[#names - 1]), boneId(ent, names[#names])
	local ma, mb = ia and ent:GetBoneMatrix(ia), ib and ent:GetBoneMatrix(ib)
	if not ma or not mb then return nil end

	local rel = ma:GetInverseTR() * mb:GetTranslation()
	return mb * (rel * 0.8)
end

 
 
local cos, sin, atan2 = math.cos, math.sin, math.atan2

 
local function barNumbers(bar)
	local B = bar.num
	if B then return B end

	local c, d = bar.center, bar.dir
	B = {m = bar.toWorldMatrix and bar.toWorldMatrix:ToTable(), cx = c.x, cy = c.y, cz = c.z, dx = d.x, dy = d.y, dz = d.z}
	bar.num = B
	return B
end

 
local function insideBar(B, x, y, z, r)
	local m = B.m
	if m then
		x, y, z = m[1][1] * x + m[1][2] * y + m[1][3] * z + m[1][4],
			m[2][1] * x + m[2][2] * y + m[2][3] * z + m[2][4],
			m[3][1] * x + m[3][2] * y + m[3][3] * z + m[3][4]
	end

	x, y, z = x - B.cx, y - B.cy, z - B.cz
	local t = x * B.dx + y * B.dy + z * B.dz
	x, y, z = x - B.dx * t, y - B.dy * t, z - B.dz * t
	return x * x + y * y + z * z < r * r
end

 
local function bendChain(ent, chain, B, radius, ax, ay, az, limits)
	local names = chain.bones
	local n = #names
	local X, Y, Z, ids, turn = {}, {}, {}, {}, {}

	for j = 1, n + 1 do
		local p, id
		if j <= n then
			p, id = bonePos(ent, names[j])
		else
			p = chainEnd(ent, names, chain.tip)
		end
		if not p then return end
		X[j], Y[j], Z[j], ids[j], turn[j] = p.x, p.y, p.z, id, 0
	end

	 
	local function rot(j, a)
		turn[j] = turn[j] + a
		local c, s = cos(a), sin(a)
		local t = 1 - c
		local px, py, pz = X[j], Y[j], Z[j]

		for k = j + 1, n + 1 do
			local vx, vy, vz = X[k] - px, Y[k] - py, Z[k] - pz
			local d = (ax * vx + ay * vy + az * vz) * t
			X[k] = px + vx * c + (ay * vz - az * vy) * s + ax * d
			Y[k] = py + vy * c + (az * vx - ax * vz) * s + ay * d
			Z[k] = pz + vz * c + (ax * vy - ay * vx) * s + az * d
		end
	end

	 
	 
	local function touches(j)
		local k = j + 1
		return insideBar(B, X[k], Y[k], Z[k], radius)
			or insideBar(B, (X[j] + X[k]) * 0.5, (Y[j] + Y[k]) * 0.5, (Z[j] + Z[k]) * 0.5, radius * 0.7)
	end

	 
	 
	for j = 2, n do
		local ux, uy, uz = X[j + 1] - X[j], Y[j + 1] - Y[j], Z[j + 1] - Z[j]
		local vx, vy, vz = X[j] - X[j - 1], Y[j] - Y[j - 1], Z[j] - Z[j - 1]
		local du, dv = ux * ax + uy * ay + uz * az, vx * ax + vy * ay + vz * az
		ux, uy, uz = ux - ax * du, uy - ay * du, uz - az * du
		vx, vy, vz = vx - ax * dv, vy - ay * dv, vz - az * dv
		local cx, cy, cz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		rot(j, atan2(ax * cx + ay * cy + az * cz, ux * vx + uy * vy + uz * vz))
	end

	for j = 1, n do
		 
		local done = 0
		while done > -40 and touches(j) do
			rot(j, -0.13962634)  
			done = done - 8
		end

		 
		local limit, step = limits[j] or 90, 12
		while step >= 1.5 do
			if done + step <= limit then
				local a = step * 0.017453293
				rot(j, a)
				if touches(j) then
					rot(j, -a)
					step = step * 0.5
				else
					done = done + step
				end
			else
				step = step * 0.5
			end
		end

		local more = chain.extra and chain.extra[j]
		if more and more ~= 0 then rot(j, more * 0.017453293) end
	end

	 
	local axis = Vector(ax, ay, az)
	for j = 1, n do
		if turn[j] ~= 0 then rotateBone(ent, ids[j], (bonePos(ent, names[j])), axis, turn[j]) end
	end
end

function S.WrapHand(ent, cfg, bar)
	local idx = bonePos(ent, cfg.wrapFingers[1].bones[1])
	local pky = bonePos(ent, cfg.wrapFingers[#cfg.wrapFingers].bones[1])
	if not idx or not pky then return end

	 
	 
	local axis = (pky - idx):GetNormalized()
	local B = barNumbers(bar)
	for _, chain in ipairs(cfg.wrapFingers) do
		bendChain(ent, chain, B, chain.radius or bar.radius, axis.x, axis.y, axis.z, cfg.fingerLimits)
	end

	 
	S.WrapThumb(ent, cfg.wrapThumb, bar, idx)
end

 
local function circlePoint(c, near, up, r, phi)
	return c + near * (r * math.cos(phi)) + up * (r * math.sin(phi))
end

 
local function circleAtDistance(c, near, up, r, p, phi0, phiMax, len)
	local best, bestErr = phi0, math.huge
	for phi = phi0, phiMax, math.rad(2) do
		local err = math.abs(circlePoint(c, near, up, r, phi):Distance(p) - len)
		if err < bestErr then best, bestErr = phi, err end
	end
	return best
end

 
 
 
 
function S.WrapThumb(ent, th, bar, indexKnuckle)
	local p2, id2 = bonePos(ent, th.bones[2])
	local p3, id3 = bonePos(ent, th.bones[3])
	local p4 = chainEnd(ent, th.bones, th.tip)
	if not (p2 and p3 and p4 and bar.near and bar.up) then return end

	local W = bar.toWorld
	local w2 = W(p2)
	local l1, l2 = w2:Distance(W(p3)), W(p3):Distance(W(p4))
	local r = th.radius or bar.radius

	local c = bar.center + bar.dir * (w2 - bar.center):Dot(bar.dir)
	local rel = w2 - c
	local phiBase = math.atan2(rel:Dot(bar.up), rel:Dot(bar.near))

	 
	local along = 0
	if indexKnuckle then
		along = math.Clamp((W(indexKnuckle) - w2):Dot(bar.dir), -1, 1) * 0.3
	end

	local phi3 = circleAtDistance(c, bar.near, bar.up, r, w2, math.max(phiBase, -math.pi / 2) + 0.1, math.rad(60), l1)
	local shift = bar.dir * (th.shift or 0)
	local shiftTip = bar.dir * (th.shiftTip or th.shift or 0)
	local t3 = circlePoint(c, bar.near, bar.up, r, phi3) + bar.dir * (along * l1) + shift
	local phi4 = circleAtDistance(c, bar.near, bar.up, r, t3, phi3 + 0.1, math.rad(100), l2)
	local t4 = circlePoint(c, bar.near, bar.up, r, phi4) + bar.dir * (along * (l1 + l2)) + shiftTip

	local axis, rad = rotationBetween(p3 - p2, bar.toView(t3) - p2)
	if axis then rotateBone(ent, id2, p2, axis, rad) end

	p3, p4 = bonePos(ent, th.bones[3]), chainEnd(ent, th.bones, th.tip)
	if not p3 or not p4 then return end
	axis, rad = rotationBetween(p4 - p3, bar.toView(t4) - p3)
	if axis then rotateBone(ent, id3, p3, axis, rad) end
end

 
function S.HandGoal(cfg, shieldPos, shieldAng)
	local fingers, index = Vector(cfg.fingers), Vector(cfg.index)
	fingers:Rotate(shieldAng)
	index:Rotate(shieldAng)
	return LocalToWorld(cfg.knuckle, angle_zero, shieldPos, shieldAng), fingers, index
end

 
 
 
 
 
local knuckleCache = {}

function S.ResolveHand(ent, handBone, cfg, knuckle, fingers, index)
	local mH = ent:GetBoneMatrix(handBone)
	if not mH then return nil end

	local inv = mH:GetInverseTR()
	local key = (ent:GetModel() or "") .. "|" .. cfg.bones[1]
	local local3 = {}

	for i, name in ipairs(cfg.bones) do
		local id = boneId(ent, name)
		local m = id and ent:GetBoneMatrix(id)
		local3[i] = m and inv * m:GetTranslation()
	end

	if local3[1] and local3[2] and local3[3] then
		knuckleCache[key] = local3
	else
		local3 = knuckleCache[key]
		if not local3 then return nil end
	end

	local mid, idx, pky = local3[1], local3[2], local3[3]

	 
	local fL = mid:GetNormalized()
	local aL = idx - pky
	aL = (aL - fL * aL:Dot(fL)):GetNormalized()
	local nL = fL:Cross(aL)

	 
	local fW = fingers:GetNormalized()
	local aW = (index - fW * index:Dot(fW)):GetNormalized()
	local nW = fW:Cross(aW)

	 
	local function axis(i) return fW * fL[i] + aW * aL[i] + nW * nL[i] end
	local X, Z = axis(1), axis(3)

	local toKnuckle = fW * mid:Dot(fL) + aW * mid:Dot(aL) + nW * mid:Dot(nL)
	return knuckle - toKnuckle, X:AngleEx(Z)
end

 
 
 

local models = {}  
local smooth = {}  

local function shieldModel(ply)
	local m = models[ply]

	if not IsValid(m) then
		m = ClientsideModel(S.Model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		models[ply] = m
	end

	return m
end

 
function S.SmoothedState(ply, wep)
	local st = S.StateOf(ply, wep)
	local sm = smooth[ply] or {aim = st.aim, crouch = st.crouch, frame = 0}
	smooth[ply] = sm

	if sm.frame ~= FrameNumber() then
		sm.frame = FrameNumber()
		local ft = FrameTime()
		sm.aim = math.Approach(sm.aim, st.aim, ft * 6)
		sm.crouch = math.Approach(sm.crouch, st.crouch, ft * 5)
	end

	st.aim, st.crouch = sm.aim, sm.crouch
	return st
end

 
 
 
 
local frameCache = {}

 
 
 
local carriedCache = setmetatable({}, {__mode = "k"})

local function carriedShield(ply)
	local now = RealTime()
	local c = carriedCache[ply]

	if c and now < c.t then return IsValid(c.w) and c.w or nil end

	local w = S.GetCarriedShield(ply)

	if c then
		c.w, c.t = w, now + 0.5
	else
		carriedCache[ply] = {w = w, t = now + 0.5}
	end

	return w
end

function S.ThirdPersonTransform(ply)
	local origin = ply:GetPos()
	local c = frameCache[ply]
	if c and c.frame == FrameNumber() and c.origin == origin then return c.pos, c.ang, c.held end

	local pos, ang, held
	local wep = S.GetActiveShield(ply)

	if wep then
		 
		 
		local st = S.SmoothedState(ply, wep)
		local bp, ba = S.BodyPose(ply, st)
		local want = S.BodyPush(ply, st, bp, ba)
		local sm = smooth[ply]

		if sm.pushFrame ~= FrameNumber() then
			sm.pushFrame = FrameNumber()
			sm.pushFrom = sm.push or want
		end

		local from = sm.pushFrom
		sm.push = want > from and math.min(want, from + FrameTime() * 60) or math.Approach(from, want, FrameTime() * 20)
		pos, ang = S.HeldTransform(ply, st, nil, false, sm.push)
		held = true
	elseif S.CV.Back:GetBool() and carriedShield(ply) then
		pos, ang = S.BackTransform(ply)
		held = false
	end

	 
	if c then
		c.frame, c.origin, c.pos, c.ang, c.held = FrameNumber(), origin, pos, ang, held
	else
		frameCache[ply] = {frame = FrameNumber(), origin = origin, pos = pos, ang = ang, held = held}
	end
	return pos, ang, held
end

hook.Add("PostPlayerDraw", "MW2TFA_Shield_Draw", function(ply, flags)
	if not ply:Alive() then return end

	local pos, ang = S.ThirdPersonTransform(ply)
	if not pos then return end

	local m = shieldModel(ply)
	if not m then return end

	S.DrawModelAt(m, pos, ang, flags)
end)

 
local ARM_WORLD = {"ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand"}
local WRAP_DIST = 700

local function identity(p) return p end

local function playerArmIK(ply)
	if not ply:Alive() or ply:InVehicle() then return end
	local wep = S.GetActiveShield(ply)
	if not wep then return end

	local pos, ang, held = S.ThirdPersonTransform(ply)
	if not pos or not held then return end

	local bones = {}
	for i, name in ipairs(ARM_WORLD) do
		bones[i] = boneId(ply, name)
		if not bones[i] then return end
	end

	 
	 
	 
	local bash = S.Pulse(wep:GetShieldBash(), S.BashTime)
	if bash > 0 then
		local spine = boneId(ply, "ValveBiped.Bip01_Spine2")
		local m = spine and ply:GetBoneMatrix(spine)
		if m then S.RotateBone(ply, spine, m:GetTranslation(), Vector(0, 0, 1), -math.rad(S.BashTwist) * bash) end
	end

	local su, sh = S.ArmSignature(ply, bones)
	if S.ReuseArm(ply, su, sh) then return end

	local wrist, handAng = S.ResolveHand(ply, bones[3], S.HandWorld, S.HandGoal(S.HandWorld, pos, ang))
	if not wrist then return end

	local eye = ply:EyeAngles()
	eye.p = 0
	local pole = -eye:Up() + eye:Right() * -0.7 + eye:Forward() * -0.3

	 
	S.SolveArmIK(ply, bones, wrist, handAng, pole, 1, nil, 4)

	 
	if EyePos():DistToSqr(pos) < WRAP_DIST * WRAP_DIST then
		S.WrapHand(ply, S.HandWorld, {center = pos, dir = ang:Right() * -1, near = ang:Forward() * -1, up = ang:Up(),
			radius = S.HandWorld.barRadius, toView = identity, toWorld = identity})
	end

	S.StoreArm(ply, bones[1], su, sh)
end

 
 
S.PlayerArmIK = playerArmIK

hook.Add("Think", "MW2TFA_Shield_IKCallbacks", function()
	for _, ply in ipairs(player.GetAll()) do
		if not ply.MW2TFA_ShieldIKv2 and S.GetActiveShield(ply) then
			ply.MW2TFA_ShieldIKv2 = true
			ply:AddCallback("BuildBonePositions", function(ent) if S.PlayerArmIK then S.PlayerArmIK(ent) end end)
		end
	end
end)

 
hook.Add("EntityRemoved", "MW2TFA_Shield_Cleanup", function(ent)
	if models[ent] then
		if IsValid(models[ent]) then models[ent]:Remove() end
		models[ent] = nil
	end
	smooth[ent] = nil
	frameCache[ent] = nil
end)

timer.Create("MW2TFA_Shield_GC", 10, 0, function()
	for ply, m in pairs(models) do
		if not IsValid(ply) then
			if IsValid(m) then m:Remove() end
			models[ply] = nil
			smooth[ply] = nil
			frameCache[ply] = nil
		end
	end
end)

 
 
 

net.Receive("mw2tfa_shield_hit", function()
	local ply = net.ReadEntity()
	local pos = net.ReadVector()
	local normal = net.ReadNormal()
	local back = net.ReadBool()

	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetNormal(normal)
	ed:SetMagnitude(1)
	ed:SetScale(1)
	ed:SetRadius(2)
	util.Effect("MetalSpark", ed)
	sound.Play("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", pos, 80, math.random(92, 108), 0.9)

	if ply == LocalPlayer() and not back then
		local wep = S.GetActiveShield(ply)
		if wep and wep.Shield_OnBlocked then wep:Shield_OnBlocked(pos, normal) end
	end
end)

