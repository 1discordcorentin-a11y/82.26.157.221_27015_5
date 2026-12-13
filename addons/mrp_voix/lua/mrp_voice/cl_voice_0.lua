-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_voice/cl_voice.lua




















local V = MRP_Voice

local RETARGET = 0.1      
local SPEED    = 4        

local target = {}         
local current = {}        

 
 
 







local MASK = bit.band(MASK_SOLID, bit.bnot(bit.bor(CONTENTS_MONSTER, CONTENTS_GRATE)))

local obstacleResult = {}
local obstacleFilter = {}
local obstacleTrace = { mask = MASK, filter = obstacleFilter, output = obstacleResult }

 
 
local function vehicleOf(ply)
	local seat = ply:GetVehicle()
	if not IsValid(seat) then return nil, nil end

	return seat, V.CabinOf(ply)
end

 
 
local function passThrough(me, from, talker)
	local muffle = math.Clamp((tonumber(V.Opt("muffle")) or 35) / 100, 0, 1)

	if me:WaterLevel() >= 3 or talker:WaterLevel() >= 3 then return muffle end

	local mySeat, myCar = vehicleOf(me)
	local hisSeat, hisCar = vehicleOf(talker)

	 
	if myCar and myCar == hisCar then return 1 end

	obstacleFilter[1] = me
	obstacleFilter[2] = talker
	obstacleFilter[3] = mySeat
	obstacleFilter[4] = myCar
	obstacleFilter[5] = hisSeat
	obstacleFilter[6] = hisCar

	obstacleTrace.start = from
	obstacleTrace.endpos = talker:EyePos()

	util.TraceLine(obstacleTrace)

	for i = 1, 6 do obstacleFilter[i] = nil end

	if not obstacleResult.Hit then return 1 end

	 
	 
	if obstacleResult.HitWorld and V.Opt("walls") ~= "muffle" then return 1 end

	if obstacleResult.MatType == MAT_GLASS then return (1 + muffle) / 2 end

	return muffle
end

 
 
 

local function volumeFor(me, from, talker)
	 
	if V.LinkOf(me) == talker then return 1 end

	 
	if V.Bridged(me, talker) then return 1 end

	local range = V.RangeOf(talker)
	if range <= 0 then return 1 end

	local dist = from:Distance(talker:EyePos())

	local start = range * math.Clamp((tonumber(V.Opt("fade_start")) or 60) / 100, 0, 1)
	local edge = math.Clamp((tonumber(V.Opt("edge_volume")) or 35) / 100, 0, 1)

	local byDistance = 1

	if dist >= range then
		byDistance = edge
	elseif dist > start then
		byDistance = Lerp((dist - start) / (range - start), 1, edge)
	end

	 
	 
	 
	 
	if V.ModeOf(talker) == V.MODE_MEGAPHONE or (V.IsMegaphone and V.IsMegaphone(talker)) then
		return byDistance
	end

	return byDistance * passThrough(me, from, talker)
end

 
local function earOf(me)
	local obs = me:GetObserverTarget()
	if IsValid(obs) and obs:IsPlayer() then return obs, obs:EyePos() end

	return me, me:EyePos()
end

local function reset(ply)
	if IsValid(ply) and not ply:IsBot() then ply:SetVoiceVolumeScale(1) end

	target[ply] = nil
	current[ply] = nil
end

local function resetAll()
	for ply in pairs(current) do reset(ply) end
	for ply in pairs(target) do reset(ply) end
end

local wasEnabled = false

timer.Create("MRP_Voice.Target", RETARGET, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	if not V.Opt("enabled") then
		if wasEnabled then resetAll() end
		wasEnabled = false
		return
	end

	wasEnabled = true

	local ear, from = earOf(me)

	for ply in pairs(target) do
		 
		 
		if not IsValid(ply) or not ply:IsSpeaking() then
			target[ply] = nil
			current[ply] = nil
		end
	end

	for _, ply in player.Iterator() do
		if ply ~= me and not ply:IsBot() and ply:IsSpeaking() and not ply:IsMuted() then
			target[ply] = volumeFor(ear, from, ply)
		end
	end
end)

 
 
 

hook.Add("Think", "MRP_Voice.Volume", function()
	if not wasEnabled then return end

	local step = FrameTime() * SPEED

	for ply, want in pairs(target) do
		if IsValid(ply) then
			 
			 
			local cur = current[ply]
			local new = cur and math.Approach(cur, want, step) or want

			if new ~= cur then
				ply:SetVoiceVolumeScale(new)
				current[ply] = new
			end
		end
	end
end)

hook.Add("EntityRemoved", "MRP_Voice.Forget", function(ent)
	if target[ent] or current[ent] then
		target[ent] = nil
		current[ent] = nil
	end
end)





hook.Add("ShutDown", "MRP_Voice.Reset", resetAll)

