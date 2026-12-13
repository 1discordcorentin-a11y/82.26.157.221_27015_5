-- oink.industries
-- lua source: addons/mrp_rappel/lua/mrp_rappel/cl_rappel.lua
















local R = MRP_Rappel
local NW = R.NW

local IsValid = IsValid
local Clamp, abs = math.Clamp, math.abs

 
 
 

local boneCache = {}

local function pelvisOf(ply)
	local mdl = ply:GetModel()
	local b = boneCache[mdl]
	if b == nil then
		b = ply:LookupBone(R.PelvisBone) or false
		boneCache[mdl] = b
	end
	return b or nil
end






local posed = {}

for _, ply in player.Iterator() do
	if ply.mrpRapClientBone then
		posed[ply] = ply.mrpRapClientBone
		ply.mrpRapClientBone = nil
	end
end

hook.Add("PrePlayerDraw", "MRP_Rappel.Body", function(ply)
	local bone = posed[ply]

	 
	if not bone and R.MayRide and not R.MayRide(ply) then return end

	if not R.On(ply) then
		 
		if bone then
			ply:ManipulateBoneAngles(bone, angle_zero)
			ply:InvalidateBoneCache()
			posed[ply] = nil
		end
		return
	end

	bone = pelvisOf(ply)
	if not bone then return end

	local body = R.BodyWorldAngles(ply)
	if not body then return end

	ply:ManipulateBoneAngles(bone, R.PelvisManip(ply:GetRenderAngles().y, body))

	 
	R.ApplyLegs(ply)

	ply:InvalidateBoneCache()
	posed[ply] = bone
end)

 
 
 

local HEAR = 2200 * 2200

local states = {}

local function stopAll(st)
	for _, k in ipairs({ "loop", "fast", "wind" }) do
		if st[k] then st[k]:Stop() st[k] = nil end
	end
end

local function patch(st, key, ent, snd)
	local p = st[key]
	if not p then
		p = CreateSound(ent, snd)
		p:SetSoundLevel(70)
		p:PlayEx(0, 100)
		st[key] = p
	end
	return p
end

local STEP = { "mrp_rappel/botte_1.wav", "mrp_rappel/botte_2.wav", "mrp_rappel/botte_3.wav", "mrp_rappel/botte_4.wav" }

hook.Add("Think", "MRP_Rappel.Sounds", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	for ply in pairs(posed) do
		if not IsValid(ply) then posed[ply] = nil end
	end

	 
	 
	 
	if R.MayRide and not R.MayRide(me) then
		for ply, st in pairs(states) do
			stopAll(st)
			states[ply] = nil
		end
		return
	end

	local now = CurTime()
	local eye = EyePos()

	for ply, st in pairs(states) do
		if not IsValid(ply) or not R.On(ply) or ply:GetPos():DistToSqr(eye) > HEAR then
			stopAll(st)
			states[ply] = nil
		end
	end

	for _, ply in player.Iterator() do
		local rope = R.RopeOf(ply)

		if rope and ply:GetPos():DistToSqr(eye) <= HEAR then
			local st = states[ply]
			if not st then
				st = { step = now }
				states[ply] = st
			end

			local vel = ply:GetVelocity()
			local vz = vel.z
			local down = math.max(0, -vz)
			local moving = ply:GetNW2Int(NW.TrKind, 0) == R.TR_NONE

			 
			local loop = patch(st, "loop", ply, "mrp_rappel/descendeur.wav")
			local vol = moving and (Clamp(down / R.SpeedDown(), 0, 1) * 0.6 + Clamp(vz / R.SpeedUp(), 0, 1) * 0.18) or 0
			loop:ChangeVolume(vol, 0.08)
			loop:ChangePitch(Clamp(85 + down / R.SpeedFast() * 40, 70, 135), 0.08)

			local fast = patch(st, "fast", ply, "mrp_rappel/rapide.wav")
			fast:ChangeVolume(moving and Clamp((down - R.SpeedDown() * 1.3) / (R.SpeedFast() - R.SpeedDown() * 1.3 + 1), 0, 1) * 0.55 or 0, 0.1)

			 
			local walking, wallSpeed = R.Walking(ply)
			if walking and wallSpeed > 25 then
				local every = Clamp(45 / wallSpeed, 0.2, 0.75)
				if now - st.step >= every then
					st.step = now
					ply:EmitSound(STEP[math.random(#STEP)], 62, math.random(92, 108), 0.55)
				end
			end

			 
			local vx = vel:Dot(rope:GetWallNormal())
			if vx > 150 and (st.vx or 0) < 100 then ply.mrpRapBondAt = now end
			st.vx = vx

			 
			if ply == me then
				local wind = patch(st, "wind", ply, "mrp_rappel/vent.wav")
				local h = ply:GetPos().z - R.BottomZ(rope)
				wind:ChangeVolume(Clamp((h - 4 * R.M) / (14 * R.M), 0, 0.35), 0.5)
			end
		end
	end
end)

 
 
 

local shake = 0
local lastVx = 0

local function layer(ply, off, dt, active)
	if not active or not R.On(ply) then
		shake = 0
		return
	end

	local now = CurTime()
	local rope = R.RopeOf(ply)

	 
	local vx = ply:GetVelocity():Dot(rope:GetWallNormal())
	if (vx > 150 and lastVx < 100) or (lastVx < -70 and abs(vx) < 5) then shake = 1 end
	lastVx = vx

	




	local body = R.BodyWorldAngles(ply, now)
	if body then
		local full = R.ViewOffsetFor(ply, body)
		local d = Vector(full.x, full.y, 0)
		local ang = ply:EyeAngles()

		off.forward = off.forward + d:Dot(ang:Forward())
		off.right = off.right + d:Dot(ang:Right())
		off.up = off.up + d:Dot(ang:Up())
	end

	shake = shake * math.exp(-7 * dt)

	if shake > 0.01 then
		off.p = off.p + math.sin(now * 41) * shake * 1.6
		off.r = off.r + math.cos(now * 33) * shake * 1.1
	end

	 
	local k = R.PoseProgress(ply, now)
	if k < 1 then
		local from = ply:GetNW2Int(NW.PoseFrom, 0)
		local to = ply:GetNW2Int(NW.Pose, 0)
		if from ~= to then off.r = off.r + math.sin(k * math.pi) * 7 * (to == R.POSE_TETE and 1 or -1) end
	end
end

local function install()
	if MRP_ViewFX and MRP_ViewFX.Layer then MRP_ViewFX.Layer("mrp_rappel", layer) end
end

install()
hook.Add("InitPostEntity", "MRP_Rappel.ViewFX", install)

