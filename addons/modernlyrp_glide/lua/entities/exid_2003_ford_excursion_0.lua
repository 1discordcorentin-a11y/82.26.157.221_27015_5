-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/exid_2003_ford_excursion.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Excursion 2003"
ENT.GlideCategory = "ModernlyRP 6"
ENT.ChassisModel = "models/glide/exid/2003_ford_excursion.mdl"
ENT.ExplosionGibs = { "models/glide/exid/2003_ford_excursion.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/2003_ford_excursion.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_7.wav"
    ENT.CameraOffset = Vector( -300, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -124,31,-12 ), scale = 2 },
        { pos = Vector( -124,-31,-12 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 123, 0, 5 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 123, 0, 5 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,35,12 ) },
        { offset = Vector( 114,-35,12 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -117,38,7.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -117,-38,7.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
		{ type = "brake", offset = Vector( -117,38,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -117,-38,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )},	
 
		{ type = "taillight", offset = Vector( -117,38,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -117,-38,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )},	
 
	 
        { type = "headlight", offset = Vector( 114,35,12 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 114,-35,12 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	 
        { type = "headlight", offset = Vector( 114,35,12 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 114,-35,12 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
 
		 
		{ type = "signal_left", offset = Vector( 109,41.5,11 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 109,-41.5,11 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		 
		{ type = "signal_left", offset = Vector( -117,38,7.5 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -117,-38,7.5 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "granger" )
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
        local targetSpeed = math.Clamp(speed / 3500, 0, 0.7)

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
            pos[3] = avgZ + 14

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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1750
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.5,
            [2] = 0.7,
            [3] = 0.4,
            [4] = 0.2,
            [5] = 0.1,
            [6] = 0.05
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
		self:SetBodygroup(7, math.random(0, 1))
		self:SetBodygroup(8, math.random(0, 1))
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 17 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 3 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 5000 )

        self:SetMinRPMTorque( 3500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 3.5 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 8000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 5000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 6,20.5,-2 ), Angle( 0, -90, 0 ), Vector( 30,80,30 ), true )
		
        self:CreateSeat( Vector( 20, -21, -2 ), Angle( 0, -90, 18 ), Vector( 30,-80,30 ), true )       
		self:CreateSeat( Vector( -25, -21, -2 ), Angle( 0, -90, 10 ), Vector( -40,-80,50 ), true )
		self:CreateSeat( Vector( -25, 21, -2 ), Angle( 0, -90, 10 ), Vector( -40,80,50  ), true )
		self:CreateSeat( Vector( -70, -17, -2 ), Angle( 0, -90, 10 ), Vector( -40,-80,50 ), true )
		self:CreateSeat( Vector( -70, 17, -2 ), Angle( 0, -90, 10 ), Vector( -40,80,50  ), true )

        self:CreateWheel( Vector( 84,38,-2 ), {
            model = "models/glide/exid/2003_ford_excursion_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 84,-38,-2 ), {
            model = "models/glide/exid/2003_ford_excursion_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -68,38,-2 ), {
            model = "models/glide/exid/2003_ford_excursion_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -68,-38,-2 ), {
            model = "models/glide/exid/2003_ford_excursion_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


