-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/cl_view.lua















MRP_Drone = MRP_Drone or {}

local ZOOMS = { 86, 52, 30 }            
local ZOOM_SPEED = 9

 
 
 
local ROLL_SMOOTH = 7

local CAM_HULL_MIN = Vector(-0.6, -0.6, -0.6)
local CAM_HULL_MAX = Vector(0.6, 0.6, 0.6)

local View = MRP_Drone.View or {}
MRP_Drone.View = View

View.Night = View.Night or false
View.Zoom = View.Zoom or 1
View.Fov = View.Fov or ZOOMS[1]
View.Drone = nil
View.EnterAt = 0
View.ExitAt = 0

local function piloted()
	return MRP_Drone.GetPiloted(LocalPlayer())
end

 
 
 
 
 
 
 
 
 
 
 
 

local JAM_SOUND    = "modernlyrp/drone/drone_jam_loop_01.wav"
local JAM_FALLBACK = "ambient/atmosphere/noise2.wav"
local JAM_START    = 0.5      
local JAM_MAX      = 0.6      
local JAM_BURST    = 0.45     
local JAM_RISE     = 2.5      
local JAM_FALL     = 5        

local jamPath

local function jamSound()
	if jamPath == nil then
		jamPath = file.Exists("sound/" .. JAM_SOUND, "GAME") and JAM_SOUND or JAM_FALLBACK
	end

	return jamPath
end

 
 
 
local function jamTarget(drone)
	local state = drone:GetState()
	if state == MRP_Drone.STATE_LOST then return 1 end
	if state == MRP_Drone.STATE_EMPTY then return 0 end

	local sig = drone:GetSignal()
	local weak = math.Clamp((JAM_START - sig) / (JAM_START - MRP_Drone.SignalLost), 0, 1)

	return math.max(weak ^ 1.5, (drone.GetJam and drone:GetJam() or 0) * 0.85)
end

local function jamStart()
	if View.Jam then View.Jam:Stop() end

	View.Jam = CreateSound(LocalPlayer(), jamSound())
	View.JamLevel = 0

	if View.Jam then
		View.Jam:SetSoundLevel(0)
		View.Jam:PlayEx(0, 100)
	end
end

local function jamUpdate(drone)
	local patch = View.Jam
	if not patch then return end

	local target = jamTarget(drone)
	local boot = 1 - (RealTime() - View.EnterAt) / MRP.Feed.Transition

	local level = MRP.Approach(View.JamLevel or 0, target, target > (View.JamLevel or 0) and JAM_RISE or JAM_FALL)
	View.JamLevel = level

	local vol = math.max(level * JAM_MAX, boot > 0 and boot * JAM_BURST or 0)

	patch:ChangeVolume(vol, 0.1)
	patch:ChangePitch(94 + level * 14, 0.1)
end

local function jamStop()
	local patch = View.Jam
	View.Jam = nil
	if not patch then return end

	 
	patch:ChangeVolume(math.max(JAM_BURST, (View.JamLevel or 0) * JAM_MAX), 0)
	patch:FadeOut(MRP.Feed.Transition)
end

 
 
 

local function onEnter(drone)
	View.Drone = drone
	View.EnterAt = RealTime()
	View.Zoom = 1
	View.Fov = ZOOMS[1]
	View.Roll = nil

	if MRP.Overlay then MRP.Overlay.Enter("mrp_police_drone") end

	surface.PlaySound("npc/scanner/combat_scan1.wav")
	jamStart()
end

local function onExit()
	View.Drone = nil
	View.ExitAt = RealTime()

	if MRP.Overlay then MRP.Overlay.Leave("mrp_police_drone") end

	surface.PlaySound("npc/scanner/scanner_electric2.wav")
	jamStop()
end

 
 
hook.Add("Think", "mrp_police_drone.view", function()
	local drone = piloted()

	if drone ~= View.Drone then
		if View.Drone ~= nil then onExit() end
		if drone then onEnter(drone) end
	end

	if not drone then return end

	View.Fov = MRP.Approach(View.Fov, ZOOMS[View.Zoom], ZOOM_SPEED)
	jamUpdate(drone)

	 
	if View.Night then
		local light = DynamicLight(drone:EntIndex())

		if light then
			light.pos = MRP_Drone.CamPos(drone) + MRP_Drone.Forward(drone) * 6
			light.r, light.g, light.b = 255, 255, 255
			light.brightness = 1.2
			light.size = 520
			light.decay = 2000
			light.dietime = CurTime() + 0.2
		end
	end
end)

 
 
 

hook.Add("CalcView", "mrp_police_drone.view", function(ply, _, angles)
	local drone = View.Drone
	if not drone or not IsValid(drone) then return end

	local ang = MRP_Drone.CamAngles(angles)

	 
	 
	local side = ang:Right()
	local roll = -math.deg(math.asin(math.Clamp(drone:GetUp():Dot(side), -1, 1)))

	 
	 
	 
	 
	View.Roll = MRP.Approach(View.Roll or roll, roll, ROLL_SMOOTH)
	ang.r = View.Roll

	 
	local speed = drone:GetVelocity():Length2D()

	if speed > 5 then
		local k = math.min(speed / 220, 1)
		ang.p = ang.p + math.sin(RealTime() * 41) * 0.35 * k
		ang.r = ang.r + math.sin(RealTime() * 29) * 0.25 * k
	end

	 
	 
	 
	 
	local center = drone:LocalToWorld(MRP_Drone.Center)
	local tr = util.TraceHull({
		start = center,
		endpos = MRP_Drone.CamPos(drone),
		mins = CAM_HULL_MIN,
		maxs = CAM_HULL_MAX,
		filter = drone,
		mask = MASK_SOLID,
	})

	return {
		origin = tr.HitPos,
		angles = ang,
		fov = View.Fov,
		drawviewer = false,
		znear = 0.1,
	}
end)

 
 
hook.Add("AdjustMouseSensitivity", "mrp_police_drone.view", function()
	if View.Drone then return View.Fov / ZOOMS[1] end
end)

 
 
 
 
 
 
 
 
 

 
hook.Add("ShouldDrawLocalPlayer", "mrp_police_drone.view", function()
	if View.Drone then return true end
end)

local POSE = {
	aim_yaw = 0, head_yaw = 0, body_yaw = 0, spine_yaw = 0,
	aim_pitch = 28, head_pitch = 30,    
}

hook.Add("PrePlayerDraw", "mrp_police_drone.body", function(ply)
	if not MRP_Drone.GetPiloted(ply) then return end

	local yaw = ply:GetNW2Float(MRP_Drone.NW_BODYYAW, ply:GetAngles().y)

	ply.MRPDronePrevRender = ply:GetRenderAngles()
	ply:SetRenderAngles(Angle(0, yaw, 0))

	for name, value in pairs(POSE) do
		if ply:LookupPoseParameter(name) >= 0 then ply:SetPoseParameter(name, value) end
	end

	ply:InvalidateBoneCache()
	ply.MRPDroneRendered = true
end)

 
 
 
hook.Add("PostPlayerDraw", "mrp_police_drone.body", function(ply)
	if not ply.MRPDroneRendered then return end

	ply.MRPDroneRendered = nil

	if ply.MRPDronePrevRender then
		ply:SetRenderAngles(ply.MRPDronePrevRender)
		ply.MRPDronePrevRender = nil
	end
end)

local HIDDEN = {
	CHudCrosshair = true,
	CHudWeaponSelection = true,
	CHudHealth = true,
	CHudBattery = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
	CHudDamageIndicator = true,
	CHudZoom = true,
}

hook.Add("HUDShouldDraw", "mrp_police_drone.view", function(name)
	if View.Drone and HIDDEN[name] then return false end
end)

 
 
 

local cm = {}

local function colorModify(src)
	cm["$pp_colour_brightness"] = src.brightness
	cm["$pp_colour_contrast"]   = src.contrast
	cm["$pp_colour_colour"]     = src.colour
	cm["$pp_colour_mulr"]       = src.mulr
	cm["$pp_colour_mulg"]       = src.mulg
	cm["$pp_colour_mulb"]       = src.mulb
	cm["$pp_colour_addr"]       = src.addr
	cm["$pp_colour_addg"]       = src.addg
	cm["$pp_colour_addb"]       = src.addb

	DrawColorModify(cm)
end

hook.Add("RenderScreenspaceEffects", "mrp_police_drone.view", function()
	if not View.Drone then return end

	colorModify(View.Night and MRP.Feed.Night or MRP.Feed.Day)
end)

 
 
 
 
 
 
 

local function setZoom(z)
	z = math.Clamp(z, 1, #ZOOMS)
	if z == View.Zoom then return end

	View.Zoom = z
	surface.PlaySound("npc/scanner/scanner_scan1.wav")
end

hook.Add("PlayerBindPress", "mrp_police_drone.view", function(_, bind, pressed)
	if not View.Drone then return end

	bind = string.lower(bind)

	if bind == "+reload" or bind == "impulse 100" then
		if pressed then
			View.Night = not View.Night
			surface.PlaySound(View.Night and "buttons/button24.wav" or "buttons/button16.wav")
		end

		return true
	end

	if bind == "+attack2" then
		if pressed then setZoom(View.Zoom % #ZOOMS + 1) end
		return true
	end

	if bind == "invprev" then
		if pressed then setZoom(View.Zoom + 1) end
		return true
	end

	if bind == "invnext" then
		if pressed then setZoom(View.Zoom - 1) end
		return true
	end

	 
	 
	if bind == "+zoom" or bind == "lastinv" or string.find(bind, "^slot%d") then
		return true
	end
end)

