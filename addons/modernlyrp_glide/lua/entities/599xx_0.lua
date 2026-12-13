-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/599xx.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ferrari 599xx"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/ferrari/599xx.mdl"
ENT.ExplosionGibs = { "models/ferrari/599xx.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/599xx.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -101.864,9.80825,7.88523 ), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector( -101.864,-9.80825,7.88523 ), angle = Angle( 20, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 110.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -96.9298,-27.7717,5.29991 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -96.9298,27.7716,5.29991 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -97.4451,25.445,5.29957 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -97.4451,-25.445,5.29957 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(87.0395,30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.0395,-30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(87.0395,30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.0395,-30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(87.0395,30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(87.0395,-30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(87.0395,30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(87.0395,-30.6821,12.5441),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "458" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
	    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 3.4,
            [2] = 2.2,
            [3] = 1.8,
            [4] = 1.6,
            [5] = 1.2,
            [6] = 0.6,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false )

	self:CreateSeat( Vector( -28,17,-11), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -13,-18,-8), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 59.8757,34.0152,5 ), {
            model = "models/ferrari/wheel_599xx.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 59.8757,-34.0152,5 ), {
            model = "models/ferrari/wheel_599xx.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -56.5525,33.1636,4 ), {
            model = "models/ferrari/wheel_599xx.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -56.5525,-33.1636,4 ), {
            model = "models/ferrari/wheel_599xx.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


