-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/cl_belt.lua
 
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

GL.Belt = GL.Belt or {}
local Belt = GL.Belt

local NW_BELT = "MRPGlideBelt"
local NET = "MRP_Glide.Belt"
local KEY_ID = "glide_belt"
 
 
 
 
local AUTO_CVAR = "mrp_glide_belt_auto_v2"

local IsValid = IsValid

if MRP and MRP.IconImage then
	MRP.IconImage( "vehicle_seatbelt", MRP.IconFile( "seatbelt", GL.CFG.Assets.BeltIcon ) )
end

if MRP and MRP.Keys then
	MRP.Keys.Register({
		id = KEY_ID,
		group = "Véhicules",
		label = "Boucler la ceinture",
		help = "Bouclée, un accident ne vous éjecte pas de la voiture.",
		convar = "mrp_glide_belt_key",
		default = 0,
		order = 5,
		 
		context = "vehicule",
	})

	MRP.Keys.Option({
		id = "glide_belt_auto",
		group = "Véhicules",
		label = "Boucler la ceinture en montant",
		convar = AUTO_CVAR,
		default = 1,
		order = 6,
	})
end

 
 
 

local function cfg() return GL.CFG.Belt end

 
local function beltVehicle()
	local veh = Glide and Glide.currentVehicle
	if not ( IsValid( veh ) and veh.IsGlideVehicle and cfg().Enabled ) then return nil end

	local name = GL.VehicleTypeName( veh )
	if name and cfg().Types[name] then return veh end
end

 
 
function Belt.Applies( veh )
	return IsValid( veh ) and veh == beltVehicle()
end

function Belt.IsFastened( ply )
	ply = ply or LocalPlayer()
	return IsValid( ply ) and ply:GetNW2Bool( NW_BELT, false )
end

local function send( wanted )
	net.Start( NET )
	net.WriteBool( wanted )
	net.SendToServer()
end

 
 
local speed, lastPos, lastTime = 0, nil, 0

local function measure( veh )
	local now = RealTime()
	local pos = veh:GetPos()
	local dt = now - lastTime

	if lastPos and dt > 0 and dt < 0.5 then
		speed = Lerp( math.min( dt * 5, 1 ), speed, lastPos:Distance( pos ) / dt )
	end

	lastPos, lastTime = pos, now
	return speed
end

 
 
 

local function busy()
	if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() or vgui.CursorVisible() then return true end
	local ply = LocalPlayer()
	return not IsValid( ply ) or ( ply.IsTyping and ply:IsTyping() )
end

local wasDown, nextSend = false, 0
local seatedIn, autoAt, fastenedWas = nil, nil, false
local predicted, predictedUntil = nil, 0

local function click( fastened )
	surface.PlaySound( fastened and GL.CFG.Assets.BeltFasten or GL.CFG.Assets.BeltRelease )
end

 
 
local function request( wanted )
	send( wanted )
	click( wanted )
	predicted, predictedUntil = wanted, RealTime() + 1
end
local chime

local function stopChime()
	if chime then chime:Stop() chime = nil end
end

hook.Add( "Think", "MRP_Glide.Belt", function()
	local veh = beltVehicle()

	if not veh then
		wasDown, seatedIn, autoAt, fastenedWas, predicted = false, nil, nil, false, nil
		lastPos = nil
		stopChime()
		return
	end

	local now = RealTime()

	 
	 
	if seatedIn ~= veh then
		seatedIn = veh
		fastenedWas = Belt.IsFastened()
		local auto = GetConVar( AUTO_CVAR )
		autoAt = ( auto and auto:GetBool() ) and now + 1 or nil
	end

	 
	 
	local fastened = Belt.IsFastened()

	if fastened ~= fastenedWas then
		fastenedWas = fastened
		if not ( predicted == fastened and now < predictedUntil ) then click( fastened ) end
		predicted = nil
	elseif predicted ~= nil and now >= predictedUntil then
		predicted = nil
	end

	if autoAt and now >= autoAt then
		autoAt = nil
		if not Belt.IsFastened() then request( true ) end
	end

	 
	local code = MRP.Keys and MRP.Keys.Get( KEY_ID ) or 0
	local down = code > 0 and not busy() and input.IsButtonDown( code )

	if down and not wasDown and now >= nextSend then
		nextSend = now + cfg().Cooldown
		autoAt = nil
		request( not Belt.IsFastened() )
	end
	wasDown = down

	 
	 
	local moving = measure( veh ) > GL.KmhToUnits( cfg().ChimeKmh )
	local ring = moving and not Belt.IsFastened() and veh.IsEngineOn and veh:IsEngineOn()

	if ring then
		if not ( chime and chime:IsPlaying() ) then
			chime = CreateSound( LocalPlayer(), GL.CFG.Assets.BeltChime )
			chime:SetSoundLevel( 0 )
			chime:PlayEx( 0.5, 100 )
		end
	else
		stopChime()
	end
end )

 
 
 

 
 
 
function Belt.Warning( veh )
	if not IsValid( veh ) or veh ~= beltVehicle() then return nil end
	if Belt.IsFastened() then return nil end

	return {
		icon = "vehicle_seatbelt",
		fallback = "warning",
		danger = speed > GL.KmhToUnits( cfg().MinEjectKmh ),
	}
end

