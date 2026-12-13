-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/corvete20.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Corvette StinGray coupe"
ENT.GlideCategory = "ModernlyRP 3"
ENT.ChassisModel = "models/chevrolet/corvete20.mdl"
ENT.ExplosionGibs = { "models/chevrolet/corvete20.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/corvete20.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-93.2161,30.7957,1.05001), scale = 2 },
        { pos = Vector(-91.0666,35.9401,0.990995), scale = 2 },
        { pos = Vector(-93.2161,-30.7957,1.05001), scale = 2 },
        { pos = Vector(-91.0666,-35.9401,0.990995), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 114,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-94.9929,22.0645,24.5346), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-94.9929,-22.0645,24.5346), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-95.8808,22.6727,22.1001), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-92.1689,33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-95.8808,-22.6727,22.1001), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-92.1689,-33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-95.8808,22.6727,22.1001), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-92.1689,33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-95.8808,-22.6727,22.1001), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-92.1689,-33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(85.4158,32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(85.4158,-32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(85.4158,32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(85.4158,-32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(85.4158,32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(85.4158,-32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
        { type = "headlight", offset = Vector(85.4158,32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(85.4158,-32.2305,16.6083),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },		
 
	{ type = "signal_left", offset = Vector(-92.1689,33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-92.1689,-33.8391,22.4821), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "camaro10" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.4,
            [4] = 1.2,
            [5] = 1.1,
            [6] = 0.7
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.4 )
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

        self:CreateSeat( Vector( -11,16,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 6,-20,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(61.8247,37.2427,5 ), {
            model = "models/chevrolet/wheel_corvete20.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(61.8247,-37.2427,5 ), {
            model = "models/chevrolet/wheel_corvete20.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(-61.8204,37.2427,6 ), {
            model = "models/chevrolet/wheel_corvete20.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 17
        } )

        self:CreateWheel( Vector(-61.8204,-37.2427,6 ), {
            model = "models/chevrolet/wheel_corvete20.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


