-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/cl_retouches.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

 
 
local GAUNTLET = "glide/streams/gauntlet_classic/"

GL.Retouches = {
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	raptorsvt = {
		cameraOffset = Vector( -350, 0, 35 ),
		cameraCenterOffset = Vector( 0, 0, 25 ),
		cameraAngleOffset = Angle( 3, 0, 0 ),

		headlights = {
			{ offset = Vector( 129, 41, 15 ), angles = Angle( 10, 0, 0 ), color = Color( 208, 249, 255 ) },
			{ offset = Vector( 129, -41, 15 ), angles = Angle( 10, 0, 0 ), color = Color( 208, 249, 255 ) },
		},

		streamOffset = Vector( 50, 0, 50 ),
		stream = {
			kv = {
				volume = 1.15,
				redlineFrequency = 40,
				redlineStrength = 0.2,
				wobbleStrength = 0.15,
				wa_PunchStrength = 1.4,
				wa_PunchAttack = 0.1,
				wa_PunchRelease = 1.2,
			},
			layers = {
				idle = {
					path = GAUNTLET .. "idle.wav",
					controllers = {
						{ "rpmFraction", 0, 0.2, "volume", 1, 0 },
						{ "rpmFraction", 0, 0.2, "pitch", 1, 1.3 },
					},
					redline = false,
				},
				 
				throttle_low = {
					path = GAUNTLET .. "throttle_low.wav",
					controllers = {
						{ "throttle", 0, 0.6, "volume", 0.9, 0 },
						{ "rpmFraction", 0, 0.12, "volume", 0, 1 },
						{ "rpmFraction", 0, 1, "pitch", 0.75, 1.2 },
					},
					redline = false,
				},
				low = {
					path = GAUNTLET .. "low.wav",
					controllers = {
						{ "throttle", 0, 1, "volume", 0.35, 1 },
						{ "rpmFraction", 0, 0.12, "volume", 0, 1 },
						{ "rpmFraction", 0.38, 0.58, "volume", 1, 0 },
						{ "rpmFraction", 0, 0.58, "pitch", 0.8, 1.3 },
					},
					redline = false,
				},
				mid = {
					path = GAUNTLET .. "mid.wav",
					controllers = {
						{ "throttle", 0, 1, "volume", 0.3, 1 },
						{ "rpmFraction", 0.35, 0.55, "volume", 0, 1 },
						{ "rpmFraction", 0.75, 0.92, "volume", 1, 0 },
						{ "rpmFraction", 0.35, 0.92, "pitch", 0.72, 1.12 },
					},
					redline = false,
				},
				high = {
					path = GAUNTLET .. "high.wav",
					controllers = {
						{ "throttle", 0, 1, "volume", 0.25, 1 },
						{ "rpmFraction", 0.72, 0.9, "volume", 0, 1 },
						{ "rpmFraction", 0.72, 1, "pitch", 0.8, 1.02 },
					},
					redline = true,
				},
				 
				 
				rumble = {
					path = GAUNTLET .. "low.wav",
					controllers = {
						{ "throttle", 0, 1, "volume", 0.2, 0.55 },
						{ "rpmFraction", 0, 0.1, "volume", 0, 1 },
						{ "rpmFraction", 0, 1, "pitch", 0.62, 0.95 },
					},
					redline = false,
				},
			},
		},
	},
}

local function restartStreams( class )
	for _, ent in ipairs( ents.FindByClass( class ) ) do
		if ent.stream and ent.stream.Destroy then ent.stream:Destroy() end
		ent.stream = nil
	end
end

 
 
local function restartHeadlights( class )
	for _, ent in ipairs( ents.FindByClass( class ) ) do
		ent.headlightState = 0
	end
end

function GL.ApplyRetouches()
	for class, r in pairs( GL.Retouches ) do
		local stored = scripted_ents.GetStored( class )
		local ENT = stored and stored.t

		if ENT then
			if r.cameraOffset then ENT.CameraOffset = r.cameraOffset end
			if r.cameraCenterOffset then ENT.CameraCenterOffset = r.cameraCenterOffset end
			if r.cameraAngleOffset then ENT.CameraAngleOffset = r.cameraAngleOffset end

			if r.headlights then
				ENT.Headlights = r.headlights
				restartHeadlights( class )
			end

			if r.stream then
				local json = util.TableToJSON( r.stream )
				local offset = r.streamOffset

				ENT.OnCreateEngineStream = function( _, stream )
					if offset then stream.offset = offset end
					stream:LoadJSON( json )
				end

				restartStreams( class )
			end
		end
	end
end

 
hook.Add( "InitPostEntity", "MRP_Glide.Retouches", GL.ApplyRetouches )

 
if scripted_ents.GetStored( "base_glide" ) then GL.ApplyRetouches() end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
local FEET = "vehicle_feet_passenger0"
local SEAT_TURN = Angle( 0, 90, 0 )

 
 
 
 
 
 
 
 
 
local function seatBody( seat )
	local id = seat:LookupAttachment( FEET )
	if id and id > 0 then
		local att = seat:GetAttachment( id )
		if att then return att.Pos, att.Ang end
	end

	return nil, seat:LocalToWorldAngles( SEAT_TURN )
end

local originForced = false

 
 
 
local function releaseOrigin( ply, rebuild )
	if not originForced then return end

	originForced = false
	if IsValid( ply ) then
		ply:SetRenderOrigin( nil )
		if rebuild then ply:InvalidateBoneCache() end
	end
end

function GL.FixLocalSeatAngles( ply )
	if ply ~= LocalPlayer() then return end

	local seat = ply:GetVehicle()
	local veh = IsValid( seat ) and seat:GetParent()

	if not IsValid( veh ) or not veh.IsGlideVehicle then
		releaseOrigin( ply, true )
		return
	end

	 
	 
	 
	 
	 
	local pos, ang = seatBody( seat )

	ply:SetRenderAngles( ang )
	if pos then
		ply:SetRenderOrigin( pos )
		originForced = true
	end

	ply:InvalidateBoneCache()
end

 
 
hook.Add( "PrePlayerDraw", "MRP_Glide.SeatAngles", GL.FixLocalSeatAngles, HOOK_HIGH )

hook.Add( "PostPlayerDraw", "MRP_Glide.SeatAngles", function( ply )
	if ply == LocalPlayer() then releaseOrigin( ply, false ) end
end )

