-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_cigarette_bras.lua











local T = MRP_Tabac
local IC = T.Cig

if IC.CleanupWorldPose then IC.CleanupWorldPose() end

local callbacks = {}

local function length(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
local function dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end

local function transform(pos, ang)
	local m = Matrix()
	m:SetTranslation(pos)
	m:SetAngles(ang)
	return m
end

local function smooth(t)
	t = math.Clamp(t, 0, 1)
	return t * t * t * (t * (t * 6 - 15) + 10)
end

 
function IC.SolveElbow(shoulder, target, oldElbow, l1, l2)
	local d = target - shoulder
	local distance = length(d)
	if distance < 0.001 or l1 < 0.001 or l2 < 0.001 then return end

	local axis = d * (1 / distance)
	distance = math.Clamp(distance, math.abs(l1 - l2) + 0.01, l1 + l2 - 0.01)
	target = shoulder + axis * distance

	local pole = oldElbow - shoulder
	pole = pole - axis * dot(pole, axis)

	if length(pole) < 0.001 then
		pole = Vector(0, 0, -1) - axis * dot(Vector(0, 0, -1), axis)
		if length(pole) < 0.001 then pole = Vector(1, 0, 0) - axis * axis.x end
	end

	pole = pole * (1 / length(pole))

	local along = (l1 * l1 - l2 * l2 + distance * distance) / (2 * distance)
	local radius = math.sqrt(math.max(0, l1 * l1 - along * along))

	return shoulder + axis * along + pole * radius, target
end

 
function IC.AlignArmSegment(old, startPos, endPos, newStart, newEnd)
	local a, b = endPos - startPos, newEnd - newStart
	if length(a) < 0.001 or length(b) < 0.001 then return end

	a = a * (1 / length(a))
	b = b * (1 / length(b))

	local cross = Vector(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
	local sine = length(cross)
	local cosine = math.Clamp(dot(a, b), -1, 1)
	local rotation = Matrix()

	if sine < 0.00001 and cosine < 0 then
		cross = Vector(0, -a.z, a.y)
		if length(cross) < 0.001 then cross = Vector(-a.z, 0, a.x) end
		cross = cross * (1 / length(cross))
		sine, cosine = 0, -1
	elseif sine > 0.00001 then
		cross = cross * (1 / sine)
	end

	if sine > 0.00001 or cosine < 0 then
		local v = { cross.x, cross.y, cross.z }
		local skew = { { 0, -v[3], v[2] }, { v[3], 0, -v[1] }, { -v[2], v[1], 0 } }

		for i = 1, 3 do
			for j = 1, 3 do
				rotation:SetField(i, j, cosine * (i == j and 1 or 0) + (1 - cosine) * v[i] * v[j] + sine * skew[i][j])
			end
		end
	end

	local result = rotation * old
	result:SetTranslation(newStart)
	return result
end

 
local function mouthTarget(ply)
	local ang = Angle(ply.ICArmMouth.ang.p, ply.ICArmMouth.ang.y, ply.ICArmMouth.ang.r)
	ang:RotateAroundAxis(ang:Forward(), T.Config.Cigarette.RoulisBouche)
	return transform(ply.ICArmMouth.pos, ang)
end

local function curl(ply, old, posed, digits, amount)
	for digit = digits[1], digits[2] do
		for segment, suffix in ipairs({ "", "1", "2" }) do
			local id = ply:LookupBone("ValveBiped.Bip01_R_Finger" .. digit .. suffix)
			local parent = id and ply:GetBoneParent(id)

			if id and parent and posed[parent] and old[parent] and old[id] then
				local inverse = old[parent]:GetInverse()

				if inverse then
					local localBone = inverse * old[id]
					localBone:Rotate(Angle(0, amount(digit, segment), 0))
					posed[id] = posed[parent] * localBone
				end
			end
		end
	end
end

IC.Curl = curl

 
 
 
 
 
function IC.WriteArm(ply, count, old, posed, target, handAng)
	local upper = ply:LookupBone("ValveBiped.Bip01_R_UpperArm")
	local fore = ply:LookupBone("ValveBiped.Bip01_R_Forearm")
	local hand = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if not upper or not fore or not hand or not old[upper] or not old[fore] or not old[hand] then return false end

	local shoulder = old[upper]:GetTranslation()
	local elbow = old[fore]:GetTranslation()
	local wrist = old[hand]:GetTranslation()

	local newElbow, newWrist = IC.SolveElbow(shoulder, target, elbow, length(elbow - shoulder), length(wrist - elbow))
	if not newElbow then return false end

	local replacement = {
		[upper] = IC.AlignArmSegment(old[upper], shoulder, elbow, shoulder, newElbow),
		[fore] = IC.AlignArmSegment(old[fore], elbow, wrist, newElbow, newWrist),
		[hand] = transform(newWrist, handAng),
	}

	local delta = {}

	for bone, m in pairs(replacement) do
		local inverse = old[bone]:GetInverse()
		if not m or not inverse then return false end
		delta[bone] = m * inverse
	end

	for i = 0, count - 1 do
		if old[i] and ply:GetBoneName(i) ~= "__INVALIDBONE__" then
			local ancestor = i

			for _ = 1, count do
				if delta[ancestor] then ply:SetBoneMatrix(i, delta[ancestor] * posed[i]) break end
				ancestor = ply:GetBoneParent(ancestor)
				if not ancestor or ancestor < 0 then break end
			end
		end
	end

	return true
end

function IC.ApplyWorldArm(ply, count)
	ply.ICArmPosed = nil

	local w = ply:GetWeapon(IC.Class)
	if ply.ICSamplingMouth or not IsValid(w) or not ply:Alive() or not T.EnMain(ply, w) then return end
	if not T.BrasCalcules(ply) then return end  

	 
	local lift = IC.WorldLift(w)
	local bike = ply:InVehicle() and T.AMoto(ply)
	if lift <= 0 and not bike then return end
	if lift > 0 and not ply.ICArmMouth then return end

	local hand = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if not hand then return end

	local old = {}
	for i = 0, count - 1 do old[i] = ply:GetBoneMatrix(i) end
	if not old[hand] then return end

	local rest = bike and T.ReposMain(ply, old)
	if lift <= 0 and not rest then return end

	local posed = {}
	for i, m in pairs(old) do posed[i] = m end

	local base = rest or old[hand]:GetTranslation()
	local target, handAng = base, old[hand]:GetAngles()

	if lift > 0 then
		 
		 
		curl(ply, old, posed, { 1, 4 }, function(digit, segment)
			local bend = digit <= 2 and ({ 18, 28, 18 })[segment] or ({ 42, 48, 30 })[segment]
			return -bend * lift
		end)

		local hp, ha = IC.HandSocket(ply, posed)
		local handInverse = old[hand]:GetInverse()
		if not handInverse then return end

		local gripInverse = (handInverse * transform(hp, ha)):GetInverse()
		if not gripInverse then return end

		 
		 
		local mouth = mouthTarget(ply) * gripInverse
		local wanted = mouth

		if w:GetSmokeState() == IC.DISCARD then
			local elapsed = CurTime() - w:GetDiscardAt()
			local fromMouth = w:GetDiscardFromMouth()
			local flickAt = fromMouth and IC.DiscardRetrieve or 0

			if fromMouth and elapsed < IC.DiscardContact then
				 
				local t = smooth(elapsed / IC.DiscardContact)
				wanted = transform(LerpVector(t, base, mouth:GetTranslation()),
					LerpAngle(t, old[hand]:GetAngles(), mouth:GetAngles()))
			else
				local a = ply:EyeAngles()
				local flick = IC.FlickMotion(elapsed - flickAt)
				local p = base + a:Forward() * (6 * flick) - a:Up() * (2 * flick)
				local rotation = old[hand]:GetAngles()
				rotation:RotateAroundAxis(a:Right(), 25 * flick)
				wanted = transform(p, rotation)

				if fromMouth and elapsed < IC.DiscardRetrieve then
					local t = smooth((elapsed - IC.DiscardContact) / (IC.DiscardRetrieve - IC.DiscardContact))
					wanted = transform(LerpVector(t, mouth:GetTranslation(), p), LerpAngle(t, mouth:GetAngles(), rotation))
				end

				 
				local _, release = IC.DiscardTiming(w)
				if elapsed >= release - 0.1 then curl(ply, old, posed, { 0, 4 }, function() return 20 end) end
			end
		end

		target = LerpVector(lift, base, wanted:GetTranslation())
		handAng = LerpAngle(lift, handAng, wanted:GetAngles())
	end

	if IC.WriteArm(ply, count, old, posed, target, handAng) then ply.ICArmPosed = w end
end

 
 
local function cigaretteOf(ply)
	local map = IC.Fumeurs and IC.Fumeurs()
	if map then return map[ply] end
	return ply:GetWeapon(IC.Class)
end

hook.Add("PrePlayerDraw", "mrp_tabac.CigaretteBras", function(ply)
	local w = cigaretteOf(ply)

	if IsValid(w) and not callbacks[ply] then
		callbacks[ply] = ply:AddCallback("BuildBonePositions", IC.ApplyWorldArm)
		ply:InvalidateBoneCache()
	elseif not IsValid(w) and callbacks[ply] then
		ply:RemoveCallback("BuildBonePositions", callbacks[ply])
		callbacks[ply] = nil
		ply.ICArmPosed = nil
		ply:InvalidateBoneCache()
	end

	if IsValid(w) and T.EnMain(ply, w) and IC.WorldLift(w) > 0 and T.BrasCalcules(ply) then
		 
		 
		ply.ICSamplingMouth = true
		ply:InvalidateBoneCache()

		local pos, ang = IC.MouthSocket(ply)

		ply.ICSamplingMouth = nil
		ply.ICArmMouth = { pos = pos, ang = ang }
		ply:InvalidateBoneCache()
	else
		ply.ICArmMouth = nil
	end
end)

hook.Add("EntityRemoved", "mrp_tabac.CigaretteBras", function(ent)
	callbacks[ent] = nil
end)

IC.CleanupWorldPose = function()
	for ply, id in pairs(callbacks) do
		if IsValid(ply) then
			ply:RemoveCallback("BuildBonePositions", id)
			ply.ICArmPosed, ply.ICArmMouth, ply.ICSamplingMouth = nil, nil, nil
			ply:InvalidateBoneCache()
		end
	end

	callbacks = {}
end

