-- oink.industries
-- lua source: addons/rde_glide_vehicules/lua/entities/rde_vapid_interceptor_police.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Police Interceptor RPD"
ENT.GlideCategory = "Rockford - Urgences"
ENT.ChassisModel = "models/glide/gtav/rde/vapid_interceptor/vapid_interceptor_police.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/rde/vapid_interceptor/vapid_interceptor_police.mdl" }
ENT.Author = "Rockstar Games, ThatsPella, Exidnost"
ENT.IconOverride = "gui/gtav/rde_vapid_interceptor_police.png"
ENT.CanSwitchSiren = true

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -270, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 10
    ENT.ExhaustOffsets = {
        { pos = Vector( -117, 23, -19 ), scale = 1 },
        { pos = Vector( -117, -23, -19 ), scale = 1 },
        { pos = Vector( -117, 18.5, -19 ), scale = 1 },
        { pos = Vector( -117, -18.5, -19 ), scale = 1 },	
	}
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, -2 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, -2 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 94,33,0.5 ) },
        { offset = Vector( 94,-33,0.5 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -112,26,11 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -112,-26,11 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
		{ type = "brake", offset = Vector( -110,30,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -110,-30,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
 
		{ type = "taillight", offset = Vector( -112,31,8 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -112,-31,8 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
        { type = "headlight", offset = Vector( 94,33,0.5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 94,-33,0.5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	 
        { type = "headlight", offset = Vector( 94,33,0.5 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 94,-33,0.5 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
 
		 
		{ type = "signal_left", offset = Vector( 88,36,1 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 88,-36,1 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 100,26,-0.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 100,-26,-0.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		 
		{ type = "signal_left", offset = Vector( -108,34,11 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -108,-34,11 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    ENT.SirenLights = {
         
        { offset = Vector( -11, 23, 37.5 ), time = 0.5, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11, 23, 37.5 ), time = 0.75, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -7, 21, 37.5 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -7, 21, 37.5 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -14.5, 21, 38 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -14.5, 21, 38 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -4, 17, 37.5 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -4, 17, 37.5 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -17, 17, 38 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -17, 17, 38 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -3, 12, 37 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -3, 12, 37 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, 12, 38 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, 12, 38 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -2.5, 7, 37 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -2.5, 7, 37 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, 7, 38 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, 7, 38 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -112,31,8 ), time = 0.0, size = 40, lightRadius = 60, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -112,31,8 ), time = 0.25, size = 40, lightRadius = 60, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -112,-31,8 ), time = 0.5, size = 40, lightRadius = 60, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -112,-31,8 ), time = 0.75, size = 40, lightRadius = 60, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

         
        { offset = Vector( -11, -23, 37.5 ), time = 0.0, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11, -23, 37.5 ), time = 0.25, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -7, -21, 37.5 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -7, -21, 37.5 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -14.5, -21, 38 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -14.5, -21, 38 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -4, -17, 37.5 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -4, -17, 37.5 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -17, -17, 38 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -17, -17, 38 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -3, -12, 37 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -3, -12, 37 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, -12, 38 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, -12, 38 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -2.5, -7, 37 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -2.5, -7, 37 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, -7, 38 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19, -7, 38 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

         
        { offset = Vector( 94,33,0.5 ), time = 0.0, size = 20, lightRadius = 30, color = Color (175, 185, 255, 255), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 94,33,0.5 ), time = 0.25, size = 20, lightRadius = 30, color = Color (175, 185, 255, 255), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 94,-33,0.5 ), time = 0.5, size = 20, lightRadius = 30, color = Color (175, 185, 255, 255), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 94,-33,0.5 ), time = 0.75, size = 20, lightRadius = 30, color = Color (175, 185, 255, 255), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { bodygroup = 7, time = 0.0, duration = 0.5 },
        { bodygroup = 8, time = 0.5, duration = 0.5 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "police_interceptor" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.suspLF = self:LookupBone( "suspension_lf" )
        self.suspRF = self:LookupBone( "suspension_rf" )
        self.suspLR = self:LookupBone( "suspension_lr" )
        self.suspRR = self:LookupBone( "suspension_rr" )
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 7000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
		
         
		
        pos[3] = 10 + self:GetWheelOffset( 1 )
        self:ManipulateBonePosition( self.suspLF, pos )

        pos[3] = 10 + self:GetWheelOffset( 2 )
        self:ManipulateBonePosition( self.suspRF, pos )

        pos[3] = 10 + self:GetWheelOffset( 3 )
        self:ManipulateBonePosition( self.suspLR, pos )

        pos[3] = 10 + self:GetWheelOffset( 4 )
        self:ManipulateBonePosition( self.suspRR, pos ) 
    end


if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
	    { type = "brake", bodyGroupId = 3, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1450
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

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
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetHeadlightColor( Vector( 0.75, 0.85, 1.0 ) )
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 20 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -6,19,-19 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 9, -20, -18 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -33, -20, -11 ), Angle( 0, -90, 20 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -33, 20, -11 ), Angle( 0, -90, 20 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -33, 0, -11 ), Angle( 0, -90, 20 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 64,37,-7 ), {
            model = "models/glide/gtav/rde/vapid_interceptor/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 64,-37,-7 ), {
            model = "models/glide/gtav/rde/vapid_interceptor/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -63,37,-7 ), {
            model = "models/glide/gtav/rde/vapid_interceptor/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -63,-37,-7 ), {
            model = "models/glide/gtav/rde/vapid_interceptor/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


