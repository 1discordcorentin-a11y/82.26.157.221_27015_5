-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/cumtinentalsuperpuper.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bentley Platinum Motorsports Continental GT"
ENT.GlideCategory = "ModernlyRP 3"
ENT.ChassisModel = "models/bentley/cumtinentalsuperpuper.mdl"
ENT.ExplosionGibs = { "models/bentley/cumtinentalsuperpuper.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/cumtinentalsuperpuper.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -105.424,29.5972,1.9184 ), scale = 2 },
        { pos = Vector( -105.424,-29.5972,1.9184 ), scale = 2 },
        { pos = Vector( -105.418,25.9106,2.0827 ), scale = 2 },
        { pos = Vector( -105.418,-25.9106,2.0827 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110,26.9267,20),color = Color(208,249,255) },
        { offset = Vector( 110,-26.9267,20),color = Color(208,249,255) },
        { offset = Vector( 110,36.6997,20),color = Color(208,249,255) },
        { offset = Vector( 110,-36.6997,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -117.316,14.6291,12.2245 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -117.316,-14.6291,12.2245 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -105.514,32.4573,26.8117 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector( -105.514,-32.4573,26.8117 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
 
	{ type = "taillight", offset = Vector( -107.241,31.9341,23.0508 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "taillight", offset = Vector( -107.241,-31.9341,23.0508 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
 
	 
        { type = "headlight", offset = Vector(99.2358,36.6997,18.8414),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(99.2358,-36.6997,18.8414),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(104.939,26.9267,18.8267),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(104.939,-26.9267,18.8267),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	 
        { type = "headlight", offset = Vector(99.2358,36.6997,18.8414),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(99.2358,-36.6997,18.8414),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
        { type = "headlight", offset = Vector(104.939,26.9267,18.8267),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(104.939,-26.9267,18.8267),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
 
	 
	{ type = "signal_left", offset = Vector( -108.241,32.449,18.8984 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 11 },
        { type = "signal_right", offset = Vector( -108.241,-32.449,18.8984 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 11 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "cumtinentalsuperpuper" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "brake", bodyGroupId = 13, subModelId = 1 },
        { type = "reverse", bodyGroupId = 14, subModelId = 1 },
        { type = "headlight", bodyGroupId = 11, subModelId = 1 },  
        { type = "headlight", bodyGroupId = 12, subModelId = 1 },  
        { type = "signal_left", bodyGroupId = 15, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 16, subModelId = 1 },
    }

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


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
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

		self:CreateSeat( Vector( -10,19,1), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -10,-19,1), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 73.8292,40.9758,10 ), {
            model = "models/bentley/wheel_cumtinentalsuperpuper.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 5.8, 2.45, 1.91 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( 73.8292,-40.9758,10 ), {
            model = "models/bentley/wheel_cumtinentalsuperpuper.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 5.8, 2.45, 1.91 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( -65.6066,41.858,10 ), {
            model = "models/bentley/wheel_cumtinentalsuperpuper.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 5.8, 2.45, 1.91 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -65.6066,-41.858,10 ), {
            model = "models/bentley/wheel_cumtinentalsuperpuper.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 5.8, 2.45, 1.91 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


