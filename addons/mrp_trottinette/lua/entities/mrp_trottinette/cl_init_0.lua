-- oink.industries
-- lua source: addons/mrp_trottinette/lua/entities/mrp_trottinette/cl_init.lua
include( "shared.lua" )
include( "cl_pose.lua" )

DEFINE_BASECLASS( "base_glide_motorcycle" )

ENT.CameraOffset = Vector( -120, 0, 52 )
ENT.CameraCenterOffset = Vector( 0, 0, 30 )

 
ENT.ExhaustOffsets = {}
ENT.EngineSmokeStrips = {}
ENT.EngineFireOffsets = {}
ENT.ExhaustPopSound = ""
ENT.StartSound = ""
ENT.StartTailSound = ""
ENT.StartedSound = "modernlyrp/trottinette/bip_marche.wav"
ENT.StoppedSound = "modernlyrp/trottinette/bip_arret.wav"
ENT.HornSound = "modernlyrp/trottinette/sonnette.wav"
ENT.ExternalGearSwitchSound = ""
ENT.InternalGearSwitchSound = ""
ENT.WheelSkidmarkScale = 0.15

ENT.LightSprites = {
	{ type = "headlight", offset = Vector( 8.6, 0, 42.6 ), dir = Vector( 1, 0, -0.18 ), size = 12 },
	{ type = "taillight", offset = Vector( -22.2, 0, 7.95 ), dir = Vector( -1, 0, -0.12 ), size = 8 },
	{ type = "brake", offset = Vector( -22.2, 0, 7.95 ), dir = Vector( -1, 0, -0.12 ), lightRadius = 40 }
}

ENT.Headlights = {
	{ offset = Vector( 9.5, 0, 42.4 ) }
}

 
local STREAM = util.TableToJSON( {
	kv = { volume = 0.55, fadeDist = 900 },
	layers = {
		bas = {
			path = "modernlyrp/trottinette/moteur_bas.wav",
			controllers = { { "rpmFraction", 0, 1, "pitch", 0.6, 1.5 }, { "rpmFraction", 0, 0.08, "volume", 0, 1 },
				{ "rpmFraction", 0.45, 1, "volume", 1, 0.35 }, { "throttle", 0, 1, "volume", 0.45, 1 } },
			redline = false
		},
		haut = {
			path = "modernlyrp/trottinette/moteur_haut.wav",
			controllers = { { "rpmFraction", 0, 1, "pitch", 0.55, 1.45 }, { "rpmFraction", 0.08, 0.7, "volume", 0, 0.9 },
				{ "throttle", 0, 1, "volume", 0.35, 1 } },
			redline = false
		},
		roulement = {
			path = "modernlyrp/trottinette/roulement.wav",
			controllers = { { "rpmFraction", 0, 1, "pitch", 0.8, 1.3 }, { "rpmFraction", 0.03, 0.5, "volume", 0, 0.8 } },
			redline = false
		}
	}
} )

function ENT:OnCreateEngineStream( stream )
	stream:LoadJSON( STREAM )
end

 
function ENT:AllowWindSound()
	return true, 1
end

 

local Approach = math.Approach
local spinAng = Angle()
local kickAng = Angle()
local leverAng = Angle()
local thumbAng = Angle()

 
local KICK_PITCH, KICK_YAW = -26, -26

function ENT:OnActivateMisc()
	BaseClass.OnActivateMisc( self )

	self.trotBones = {
		dir = self:LookupBone( "direction" ),
		av = self:LookupBone( "roue_av" ),
		ar = self:LookupBone( "roue_ar" ),
		kick = self:LookupBone( "bequille" ),
		brake = self:LookupBone( "frein" ),
		thumb = self:LookupBone( "gachette" )
	}

	self.trotKick = 1
	self.trotSteer = 0
end

function ENT:OnUpdateAnimations()
	BaseClass.OnUpdateAnimations( self )

	local b = self.trotBones
	if not b or not b.dir then return end

	local dt = FrameTime()

	 
	local steer = self:GetSteering() * self:GetMaxSteerAngle()
	self.trotSteer = Lerp( math.min( 1, dt * 18 ), self.trotSteer, steer )
	local dirAng = Angle()
	dirAng:RotateAroundAxis( self.TrotSteerAxis, -self.trotSteer )
	self:ManipulateBoneAngles( b.dir, dirAng, false )

	 
	 
	spinAng[1] = -self:GetWheelSpin( 1 )
	self:ManipulateBoneAngles( b.av, spinAng, false )
	spinAng[1] = -self:GetWheelSpin( 2 )
	self:ManipulateBoneAngles( b.ar, spinAng, false )

	 
	local parked = not IsValid( self:GetDriver() ) and self:GetVelocity():LengthSqr() < 400
	self.trotKick = Approach( self.trotKick, parked and 1 or 0, dt * 4 )
	local k = math.ease.InOutSine( self.trotKick )
	kickAng[1], kickAng[2] = KICK_PITCH * k, KICK_YAW * k
	self:ManipulateBoneAngles( b.kick, kickAng, false )

	 
	local brake = self:IsEngineOn() and self:GetBrakeValue() or 0
	leverAng[2] = 13 * brake
	self:ManipulateBoneAngles( b.brake, leverAng, false )
	thumbAng[1] = -16 * ( self:GetEngineThrottle() or 0 )
	self:ManipulateBoneAngles( b.thumb, thumbAng, false )

	self:InvalidateBoneCache()
end

 

local poseCache = {}

 
local function PoseFor( key, scale )
	local rows = MRP_Trottinette.Poses[key] or MRP_Trottinette.Poses.homme
	scale = math.Clamp( math.Round( scale, 2 ), rows[1].scale, rows[#rows].scale )

	local id = key .. scale
	local cached = poseCache[id]
	if cached then return cached end

	local lo, hi = rows[1], rows[#rows]
	for i = 1, #rows - 1 do
		if scale >= rows[i].scale and scale <= rows[i + 1].scale then
			lo, hi = rows[i], rows[i + 1]
			break
		end
	end

	local f = hi.scale > lo.scale and ( scale - lo.scale ) / ( hi.scale - lo.scale ) or 0
	local pose = {}

	for bone, a in pairs( lo.bones ) do
		local c = hi.bones[bone] or a
		pose[bone] = Angle( Lerp( f, a[1], c[1] ), Lerp( f, a[2], c[2] ), Lerp( f, a[3], c[3] ) )
	end

	poseCache[id] = pose
	return pose
end

function ENT:GetSeatBoneManipulations( seatIndex )
	if seatIndex ~= 1 then return end

	local driver = self:GetDriver()
	if not IsValid( driver ) then return PoseFor( "homme", 1 ) end

	local key = string.find( driver:GetModel() or "", "femme", 1, true ) and "femme" or "homme"
	return PoseFor( key, driver:GetModelScale() )
end

 

local DRAW_DIST = 220 * 220

 
 
 
 
 
local fontVitesse, fontPetit
local function dash()
	local D = MRP and MRP.Dash
	if not ( D and MRP.FontCustom and MRP.S ) then return nil end
	if not fontVitesse then
		fontVitesse = MRP.FontCustom( D.Speed[1], D.Speed[2] )
		fontPetit = MRP.FontCustom( D.Small[1], D.Small[2] )
	end
	return D, fontVitesse, fontPetit, MRP.S( 1 )
end

 
 
 
local SCREEN_POS = Vector( 6.519, 0, 46.404 )
local SCREEN_ANG = Vector( 0, -1, 0 ):AngleEx( Vector( -0.40674, 0, 0.91355 ) )
local DIR_PIVOT = Vector( 14.6, 0, 12.08 )

function ENT:Draw( flags )
	BaseClass.Draw( self, flags )

	if not self:IsEngineOn() then return end
	if EyePos():DistToSqr( self:GetPos() ) > DRAW_DIST then return end

	local b = self.trotBones
	local m = b and b.dir and self:GetBoneMatrix( b.dir )
	if not m then return end

	 
	local pos, ang = LocalToWorld( SCREEN_POS - DIR_PIVOT, SCREEN_ANG, m:GetTranslation(), m:GetAngles() )
	pos = pos + ang:Up() * 0.02

	local kmh = math.floor( self:GetVelocity():Length() * 0.06858 + 0.5 )
	local level = self:GetNW2Float( "MRPFuel", 0 )
	local capacity = self:GetNW2Float( "MRPFuelMax", 0 )
	local frac = capacity > 0 and math.Clamp( level / capacity, 0, 1 ) or 1

	local D, fVitesse, fPetit, k = dash()
	if not D then return end

	cam.Start3D2D( pos, ang, 0.012 / k )
		 
		draw.SimpleText( tostring( kmh ), fVitesse, 0, -14 * k, D.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( "km/h", fPetit, 0, 26 * k, D.Off, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		 
		local bars = math.ceil( frac * 5 )
		for i = 1, 5 do
			surface.SetDrawColor( i <= bars and ( bars <= 1 and D.Accent or D.Ink ) or D.Off )
			surface.DrawRect( ( -55 + ( i - 1 ) * 23 ) * k, 46 * k, 18 * k, 7 * k )
		end
		 
		draw.SimpleText( "S", fPetit, 92 * k, -30 * k, D.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	cam.End3D2D()
end

