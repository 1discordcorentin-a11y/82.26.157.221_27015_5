-- oink.industries
-- lua source: addons/rde_glide_vehicules/lua/entities/rde_brute_centurion.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lenco BearCat G3 RPD"
ENT.GlideCategory = "Rockford - Urgences"
ENT.ChassisModel = "models/glide/gtav/rde/brute_centurion/brute_centurion.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/rde/brute_centurion/brute_centurion.mdl" }
ENT.Author = "Rockstar Games, ThatsPella, Exidnost"
ENT.IconOverride = "gui/gtav/rde_brute_centurion.png"
ENT.MaxChassisHealth = 4000
ENT.CanSwitchSiren = true

function ENT:GetFirstPersonOffset( seatIndex, localEyePos )
     
    if seatIndex == 1 then
        localEyePos[1] = localEyePos[1] + 16
        localEyePos[3] = localEyePos[3] + 4
        return localEyePos
    end
    localEyePos[3] = localEyePos[3] + 9
    return localEyePos
end

if CLIENT then
    ENT.StartSound = "Glide.Engine.TruckStart"
    ENT.StartedSound = "glide/engines/start_tail_truck.wav"
    ENT.StoppedSound = "glide/engines/shut_down_truck_1.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -390, 0, 120 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -116, -52, 7.5 ), angle = Angle( -10, 90, 0 ), scale = 2 },
        { pos = Vector( -121, -52, 7.5 ), angle = Angle( -10, 90, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 120, 0, 36 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 120, 0, 36 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 113,36,45 ) },
        { offset = Vector( 113,-36,45 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -148,39,40 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -148,-39,40 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
		{ type = "brake", offset = Vector( -148,39,82 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -148,-39,82 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
 
		{ type = "taillight", offset = Vector( -148,39,32 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -148,-39,32 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
        { type = "headlight", offset = Vector( 113,36,45 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 113,-36,45 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	 
        { type = "headlight", offset = Vector( 113,36,45 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 113,-36,45 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
 
		 
		{ type = "signal_left", offset = Vector( 111,45,45 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 111,-45,45 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    ENT.SirenLights = {
         
        { offset = Vector( 8, 23, 102 ), time = 0.5, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 8, 23, 102 ), time = 0.75, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 11, 21, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 11, 21, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 5, 21, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 5, 21, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 14, 17, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 14, 17, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2, 17, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2, 17, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16, 12, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16, 12, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, 12, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, 12, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, 7.5, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, 7.5, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -0.5, 7.5, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -0.5, 7.5, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 124, 13, 42 ), time = 0.0, size = 40, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 124, 13, 42 ), time = 0.25, size = 40, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 115, 31.5, 40 ), time = 0.0, size = 20, lightRadius = 30, dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 115, 31.5, 40 ), time = 0.25, size = 20, lightRadius = 30, dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 121.5, 18.5, 42 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 121.5, 18.5, 42 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -150, 23, 91 ), time = 0.0, size = 40, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -150, 23, 91 ), time = 0.25, size = 40, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

         
        { offset = Vector( 8, -23, 102 ), time = 0.0, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 8, -23, 102 ), time = 0.25, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 11, -21, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 11, -21, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 5, -21, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 5, -21, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 14, -17, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 14, -17, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2, -17, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2, -17, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16, -12, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16, -12, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, -12, 102 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, -12, 102 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, -7.5, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, -7.5, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -0.5, -7.5, 102 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -0.5, -7.5, 102 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 124, -13, 42 ), time = 0.5, size = 40, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 124, -13, 42 ), time = 0.75, size = 40, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 115, -31.5, 40 ), time = 0.5, size = 20, lightRadius = 30, dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 115, -31.5, 40 ), time = 0.75, size = 20, lightRadius = 30, dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 121.5, -18.5, 42 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 121.5, -18.5, 42 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -150, -23, 91 ), time = 0.5, size = 40, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -150, -23, 91 ), time = 0.75, size = 40, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { bodygroup = 7, time = 0.0, duration = 0.5 },
        { bodygroup = 8, time = 0.5, duration = 0.5 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "hauler" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.transBoneF = self:LookupBone( "transmission_f" )   
        self.transBoneR = self:LookupBone( "transmission_r" )  
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 4500, 0, 0.7)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = math.Clamp( self:GetEngineRPM() / (self:GetMaxRPM() or 8000), 0, 0.7 )
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

        local ROLL_SCALE = 1.0

        local function UpdateTransmissionBone( boneId, offsetLeft, offsetRight )
            if not boneId then return end

            local avgZ  = ( offsetLeft + offsetRight ) * 0.5
            local diff  = offsetRight - offsetLeft   

            pos[1] = 0
            pos[2] = 0
            pos[3] = avgZ + 10

            ang[1] = -diff * ROLL_SCALE  
            ang[2] = 0           
            ang[3] = 0

            self:ManipulateBonePosition( boneId, pos )
            self:ManipulateBoneAngles( boneId, ang )
        end

        UpdateTransmissionBone(
            self.transBoneF,
            self:GetWheelOffset( 1 ),
            self:GetWheelOffset( 2 )
        )

        UpdateTransmissionBone(
            self.transBoneR,
            self:GetWheelOffset( 3 ),
            self:GetWheelOffset( 4 )
        )
    end


if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 10 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
	    { type = "brake", bodyGroupId = 3, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 2500
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 10
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
    ENT.SuspensionHeavySound = "Glide.Suspension.CompressTruck"
    ENT.SuspensionDownSound = "Glide.Suspension.Stress"
	
    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.8,
            [3] = 0.55,
            [4] = 0.35,
            [5] = 0.25,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1.0, 1.0, 1.0 ) )
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 2)
        self:SetSkin(randomSkin)
		self:SetBodygroup(9, math.random(0, 1))
		self:SetBodygroup(10, math.random(0, 1))
		self:SetBodygroup(11, math.random(0, 1))
		self:SetBodygroup(12, math.random(0, 1))
		self:SetBodygroup(13, math.random(0, 1))
		self:SetBodygroup(14, math.random(0, 1))

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 20 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 3 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 5000 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 8000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 50 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -2,22,31 ), Angle( 0, -90, 0 ), Vector( 20.0,90,50 ), true )
		
        self:CreateSeat( Vector( 15, -23, 33 ), Angle( 0, -90, 12 ), Vector( 20.0,-90,50 ), true )       
		 
		 
		for _, x in ipairs{ -64, -84, -104, -124 } do
			self:CreateSeat( Vector( x, -41, 28 ), Angle( 0, 0, 0 ), Vector( -180, -40, 50 ), true )
			self:CreateSeat( Vector( x, 41, 28 ), Angle( 0, 180, 0 ), Vector( -180, 40, 50 ), true )
		end

        self:CreateWheel( Vector( 78.5,49,21 ), {
            model = "models/glide/gtav/rde/brute_centurion/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 78.5,-49,21 ), {
            model = "models/glide/gtav/rde/brute_centurion/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -78.5,49,21 ), {
            model = "models/glide/gtav/rde/brute_centurion/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -78.5,-49,21 ), {
            model = "models/glide/gtav/rde/brute_centurion/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )          

        timer.Simple( 0, function()
            if not IsValid( self ) then return end
            for i = 1, 4 do
                local wheel = self.wheels and self.wheels[i]
                if IsValid( wheel ) then
                    wheel:SetColor( Color( 25, 25, 25 ) )
                end
            end
        end )

    end
	
end
