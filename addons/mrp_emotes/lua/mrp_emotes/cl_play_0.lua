-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/cl_play.lua





































MRP_Emotes = MRP_Emotes or {}






MRP_Emotes.Playing = MRP_Emotes.Playing or {}

local Playing = MRP_Emotes.Playing

local ZERO = Angle(0, 0, 0)






CreateClientConVar("mrp_emotes_thirdperson", "1", true, false,
	"Reculer la caméra pendant une émote, pour se voir la jouer")

 
 
 

 
 
 
 
 
 
 
local function prepare(ply, pose)
	local bones, angles = {}, {}

	for i = 1, pose.count do
		local id = ply:LookupBone(pose.bones_[i])

		





		bones[i] = id or false
		angles[i] = Angle(0, 0, 0)
	end

	return {
		pose = pose,
		start = 0,
		bones = bones,
		angles = angles,
		buf = {},    
		snap = {},   
	}
end

 
 
 
 
 
 
 
 
 
 
local function hideWeapon(ply, entry)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	





	entry.weapon = wep
	entry.weaponDrawn = wep:GetNoDraw()

	wep:SetNoDraw(true)
end

 
 
 
 
local function showWeapon(entry)
	local wep = entry.weapon
	if not wep then return end

	if IsValid(wep) then wep:SetNoDraw(entry.weaponDrawn or false) end

	entry.weapon = nil
end

 
 
 
 
 
 
local function clear(ply, entry)
	showWeapon(entry)

	 
	if entry.dance then MRP_Emotes.DanceRemove(ply) end

	if not IsValid(ply) then return end

	for i = 1, #entry.bones do
		local id = entry.bones[i]

		if id then ply:ManipulateBoneAngles(id, ZERO) end
	end
end

 
 
 
 
function MRP_Emotes.Begin(ply, pose, start)
	if not (IsValid(ply) and ply:IsPlayer() and pose) then return end

	local old = Playing[ply]

	 
	 
	 
	if old then clear(ply, old) end

	local entry = prepare(ply, pose)
	entry.start = start or CurTime()

	hideWeapon(ply, entry)

	





	if MRP_Emotes.IsDance(pose) then
		entry.dance = MRP_Emotes.DanceStart(ply, pose, entry.start)
	end

	Playing[ply] = entry
end

 
 
 
function MRP_Emotes.Release(ply, instant)
	local entry = Playing[ply]
	if not entry then return end

	if instant or entry.pose.exitTime <= 0 then
		clear(ply, entry)
		Playing[ply] = nil

		return
	end

	 
	 
	local buf, snap = entry.buf, entry.snap

	for i = 1, entry.pose.count * 3 do snap[i] = buf[i] or 0 end

	entry.stop = CurTime()

	if entry.dance then MRP_Emotes.DanceStop(ply) end
end

 
 
 

 
 
local function apply(ply, entry)
	local buf = entry.buf
	local bones, angles = entry.bones, entry.angles

	for i = 1, entry.pose.count do
		local id = bones[i]

		if id then
			local o = (i - 1) * 3
			local ang = angles[i]

			 
			 
			ang:SetUnpacked(buf[o + 1], buf[o + 2], buf[o + 3])

			ply:ManipulateBoneAngles(id, ang)
		end
	end
end

hook.Add("Think", "MRP_Emotes.Play", function()
	if not next(Playing) then return end

	local now = CurTime()

	for ply, entry in pairs(Playing) do
		if not (IsValid(ply) and ply:IsPlayer()) then
			Playing[ply] = nil
		elseif entry.stop then
			



			local k = 1 - (now - entry.stop) / entry.pose.exitTime

			if k <= 0 then
				clear(ply, entry)
				Playing[ply] = nil
			elseif not ply:IsDormant() then
				local buf, snap = entry.buf, entry.snap

				for i = 1, entry.pose.count * 3 do buf[i] = snap[i] * k end

				apply(ply, entry)
			end
		elseif not ply:IsDormant() then
			local alive = MRP_Emotes.Sample(entry.pose, now - entry.start, entry.buf)

			apply(ply, entry)

			





			if not alive then
				clear(ply, entry)
				Playing[ply] = nil
			end
		end
	end
end)

 
 
 

net.Receive("mrp_emotes.State", function()
	local ply = net.ReadEntity()
	local index = net.ReadUInt(MRP_Emotes.Bits)

	if index == 0 then
		 
		 
		if IsValid(ply) then MRP_Emotes.Release(ply) end

		return
	end

	local start = net.ReadFloat()

	MRP_Emotes.Begin(ply, MRP_Emotes.Get(index), start)
end)

net.Receive("mrp_emotes.Sync", function()
	local count = net.ReadUInt(8)

	for _ = 1, count do
		local ply = net.ReadEntity()
		local index = net.ReadUInt(MRP_Emotes.Bits)
		local start = net.ReadFloat()

		MRP_Emotes.Begin(ply, MRP_Emotes.Get(index), start)
	end
end)









hook.Add("InitPostEntity", "MRP_Emotes.Ready", function()
	timer.Simple(1, function()
		net.Start("mrp_emotes.Ready")
		net.SendToServer()
	end)
end)

 
 
 












local camFrac = 0

local traceHull = { mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) }

local function wants()
	if not MRP_Emotes.Setting("thirdperson", MRP_Emotes.Config.ThirdPerson) then
		return false
	end

	local cv = GetConVar("mrp_emotes_thirdperson")
	if cv and not cv:GetBool() then return false end

	 
	 
	 
	if MRP.Cam and MRP.Cam.Active() then return false end

	local ply = LocalPlayer()
	if not IsValid(ply) then return false end

	local entry = Playing[ply]

	return entry ~= nil and not entry.stop
end

hook.Add("CalcView", "MRP_Emotes.View", function(ply, pos, ang, fov)
	local target = wants() and 1 or 0
	local time = MRP_Emotes.Config.CamTime

	 
	 
	 
	camFrac = MRP.Approach(camFrac, target, time > 0 and (3 / time) or 100)

	if camFrac <= 0.001 then
		camFrac = 0

		return
	end

	local C = MRP_Emotes.Config

	local want = pos
		- ang:Forward() * (C.CamDist * camFrac)
		+ ang:Right() * (C.CamRight * camFrac)
		+ ang:Up() * (C.CamUp * camFrac)

	




	traceHull.start = pos
	traceHull.endpos = want
	traceHull.filter = ply

	local tr = util.TraceHull(traceHull)

	return {
		origin = tr.Hit and tr.HitPos or want,
		angles = ang,
		fov = fov,
		drawviewer = true,
	}
end)

