-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_voice/cl_mode.lua

















local V = MRP_Voice

 
 
 

 
 
 
MRP.IconImage("voice_whisper", MRP.IconFile("voice_whisper", "voice_whisper.png"))
MRP.IconImage("voice_talk",    MRP.IconFile("voice_talk",    "voice_talk.png"))
MRP.IconImage("voice_shout",   MRP.IconFile("voice_shout",   "voice_shout.png"))
MRP.IconImage("voice_megaphone", MRP.IconFile("voice_megaphone", "voice_megaphone.png"))
 
 
MRP.IconImage("voice_cabin", V.Modes[V.MODE_CABIN].file)

local iconsReady







function V.IconsReady()
	if iconsReady == nil then
		iconsReady = true

		 
		 
		 
		for _, m in pairs(V.Modes) do
			local mat = Material("modernlyrp/icons/" .. (m.file or (m.icon .. ".png")))
			if not mat or mat:IsError() then iconsReady = false end
		end
	end

	return iconsReady
end

 
 
 

 
function V.LocalMode()
	if not V.Opt("enabled") or not V.Opt("modes") then return nil end

	return V.ModeOf(LocalPlayer())
end

 
function V.FlashTime()
	return math.Clamp(tonumber(V.Opt("ring_time")) or V.Defaults.ring_time, 1, 6)
end

 
function V.RecentlyChanged()
	return V.ModeChangedAt ~= nil and RealTime() - V.ModeChangedAt < V.FlashTime()
end

local ring = { start = nil }
local lastMode





hook.Add("Think", "MRP_Voice.ModeWatch", function()
	local mode = V.LocalMode()

	if mode ~= lastMode then
		if lastMode ~= nil and mode ~= nil then
			V.ModeChangedAt = RealTime()

			 
			if V.Opt("ring") and mode ~= V.MODE_CABIN then ring.start = RealTime() end

			hook.Run("MRP_Voice.ModeChanged", mode)
		end

		lastMode = mode
	end
end)

 
 
 

local R = {
	Segments = 72,      
	Height   = 22,      
	Lift     = 1.5,     
	Inset    = 6,       
	Refresh  = 0.05,    
	Floor    = 160,     
	Alpha    = 200,     
}

 
local DIRS = {}
for i = 1, R.Segments do
	local a = (i - 1) / R.Segments * math.pi * 2
	DIRS[i] = Vector(math.cos(a), math.sin(a), 0)
end

local floorResult = {}
local floorTrace = { mask = MASK_SOLID_BRUSHONLY, output = floorResult }

local points = {}
local nextRefresh = 0






local function computePoints(ply, radius)
	local eye = ply:EyePos()
	local feetZ = ply:GetPos().z
	 
	 
	local clip = V.Opt("walls") == "cut"
		and not (V.IsMegaphone and V.IsMegaphone(ply) and V.MegaphoneWalls and V.MegaphoneWalls())

	for i = 1, R.Segments do
		local dir = DIRS[i]
		local dist = radius

		if clip then
			local frac = V.WallFraction(eye, eye + dir * radius, ply)

			if frac then
				dist = math.max(radius * frac - R.Inset, 0)
			end
		end

		local p = eye + dir * dist

		floorTrace.start = p
		floorTrace.endpos = p - Vector(0, 0, (eye.z - feetZ) + R.Floor)
		util.TraceLine(floorTrace)

		local z = (floorResult.Hit and not floorResult.StartSolid) and floorResult.HitPos.z or feetZ

		local pt = points[i] or Vector()
		pt:SetUnpacked(p.x, p.y, z + R.Lift)
		points[i] = pt
	end
end

 
 
 

local mat = CreateMaterial("mrp_voice_ring", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
})







local RING_COLOR = MRP.Color.Primary

 
local function envelope(age, life)
	local grow = MRP.Duration.Slow
	local fade = MRP.Duration.Slow * 1.5

	if age < grow then return MRP.Ease.OutCubic(age / grow), MRP.Ease.OutCubic(age / grow) end
	if age > life - fade then return math.Clamp((life - age) / fade, 0, 1), 1 end

	return 1, 1
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Voice.Ring", function(depth, skybox)
	if depth or skybox or not ring.start then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then ring.start = nil return end

	local age = RealTime() - ring.start
	local life = V.FlashTime()

	if age >= life or not V.Opt("enabled") or V.InCabin(ply) then
		ring.start = nil
		return
	end

	local alpha, grow = envelope(age, life)
	local radius = V.RangeOf(ply) * grow

	 
	if grow < 1 or RealTime() >= nextRefresh then
		computePoints(ply, radius)
		nextRefresh = RealTime() + R.Refresh
	end

	local foot = R.Alpha * alpha
	local c = RING_COLOR
	local up = Vector(0, 0, R.Height)

	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, R.Segments)

	for i = 1, R.Segments do
		local j = i % R.Segments + 1
		local a, b = points[i], points[j]

		mesh.Position(a)
		mesh.Color(c.r, c.g, c.b, foot)
		mesh.AdvanceVertex()

		mesh.Position(b)
		mesh.Color(c.r, c.g, c.b, foot)
		mesh.AdvanceVertex()

		mesh.Position(b + up)
		mesh.Color(c.r, c.g, c.b, 0)
		mesh.AdvanceVertex()

		mesh.Position(a + up)
		mesh.Color(c.r, c.g, c.b, 0)
		mesh.AdvanceVertex()
	end

	mesh.End()
end)





concommand.Add("mrp_voice_range", function()
	if not V.Opt("enabled") then return end

	V.ModeChangedAt = RealTime()
	ring.start = RealTime()
end, nil, "Montre la portée de la voix au sol, quelques secondes")

 
 
 
 
 
 
 

local MEGA_ON  = "modernlyrp/police/megaphone_ouverture_01.ogg"
local MEGA_OFF = "modernlyrp/police/megaphone_fermeture_01.ogg"

local megaTalking = {}

local function megaPos(ply)
	local veh = ply.GlideGetVehicle and ply:GlideGetVehicle()
	if not IsValid(veh) then veh = ply:GetVehicle() end

	return IsValid(veh) and veh:WorldSpaceCenter() or ply:EyePos()
end

 
 
 
timer.Create("MRP_Voice.Megaphone", 0.1, 0, function()
	for ply in pairs(megaTalking) do
		if not IsValid(ply) then megaTalking[ply] = nil end
	end

	for _, ply in player.Iterator() do
		local on = ply:IsSpeaking() and V.ModeOf(ply) == V.MODE_MEGAPHONE

		if on and not megaTalking[ply] then
			megaTalking[ply] = true
			sound.Play(MEGA_ON, megaPos(ply), 85, 100, 0.9)
		elseif not on and megaTalking[ply] then
			megaTalking[ply] = nil
			sound.Play(MEGA_OFF, megaPos(ply), 85, 100, 0.9)
		end
	end
end)

 
hook.Remove("Think", "MRP_Voice.Vitres")
if MRP.Keys and MRP.Keys.Entries then MRP.Keys.Entries.voice_vitres = nil end

