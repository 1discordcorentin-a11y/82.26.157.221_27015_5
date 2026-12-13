-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/arnage.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bentley Arnage T"
ENT.GlideCategory = "ModernlyRP 2"
ENT.ChassisModel = "models/bentley/arnage.mdl"
ENT.ExplosionGibs = { "models/bentley/arnage.mdl" }
ENT.Author = "Ubisoft Reflection"
ENT.IconOverride = "materials/entities/arnage.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -245, 0, 70 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -136.957,33.428,6.96353 ), scale = 2 },
        { pos = Vector( -136.957,-33.428,6.96353 ), scale = 2 },
        { pos = Vector( -137.899,27.6489,7.35895 ), scale = 2 },
        { pos = Vector( -137.899,-27.6489,7.35895 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 110.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -139.975,18.4166,27.0962 ), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "reverse", offset = Vector( -139.975,-18.4166,27.0962 ), dir = Vector( -1, 0, 0 ), size = 25 },
 
	{ type = "brake", offset = Vector( -139.539,18.4166,30.287 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -139.539,-18.4166,30.287 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -137.27,35.5393,24.0229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 17 },
        { type = "brake", offset = Vector( -137.27,-35.5393,24.0229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 17 },
 
	{ type = "taillight", offset = Vector( -136.716,35.5393,28.0331 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -136.716,-35.5393,28.0331 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(112.886,35.1512,26.311),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(112.886,-35.1512,26.311),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(115.702,24.202,26.0429),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(115.702,-24.202,26.0429),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	 
        { type = "headlight", offset = Vector(112.886,35.1512,26.311),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(112.886,-35.1512,26.311),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
        { type = "headlight", offset = Vector(115.702,24.202,26.0429),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(115.702,-24.202,26.0429),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
 
	 
	{ type = "signal_left", offset = Vector( -134.473,36.8396,32.0139 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 11 },
        { type = "signal_right", offset = Vector( -134.473,-36.8396,32.0139 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 11 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "arnage" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 15000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

		self:CreateSeat( Vector( -10,19,12), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -10,-19,12), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true ) 
		self:CreateSeat( Vector( -50,19,12), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -50,-19,12), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )         

         
         
         
         
         
        self:CreateWheel( Vector( 79.2244,38.3121,19 ), {
            model = "models/bentley/wheel_arnage.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 5.6006, 2.3567, 2.3375 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( 79.2244,-38.3121,19 ), {
            model = "models/bentley/wheel_arnage.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 5.6006, 2.3567, 2.3375 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( -77.0071,40.2363,17 ), {
            model = "models/bentley/wheel_arnage.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 5.6006, 2.3567, 2.3375 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -77.0071,-40.2363,17 ), {
            model = "models/bentley/wheel_arnage.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 5.6006, 2.3567, 2.3375 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


