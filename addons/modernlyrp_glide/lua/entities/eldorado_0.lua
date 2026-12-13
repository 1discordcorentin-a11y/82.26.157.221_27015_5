-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/eldorado.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Cadillac Eldorado Biarritz"
ENT.GlideCategory = "ModernlyRP 2"
ENT.ChassisModel = "models/cadillac/eldorado.mdl"
ENT.ExplosionGibs = { "models/cadillac/eldorado.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/eldorado.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-104.449,19.5048,-7.83256), scale = 2 },
        { pos = Vector(-104.449,-19.5048,-7.83256), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 )},
        { offset = Vector( 114,-25,8 )},
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-123.157,36.385,4.76199), dir = Vector( -1, 0, 0 ), size = 35,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-123.157,-36.385,4.76199), dir = Vector( -1, 0, 0 ), size = 35,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-121.961,38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-121.961,-38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-121.961,34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-121.961,-34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},	
 
	{ type = "taillight", offset = Vector(-121.961,38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },   
	{ type = "taillight", offset = Vector(-121.961,-38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-121.961,34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },   
	{ type = "taillight", offset = Vector(-121.961,-34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
 
	 
        { type = "headlight", offset = Vector(118.75,38.125,10.7616), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(118.75,-38.125,10.7616), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(118.75,28.7668,10.7616), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(118.75,-28.7668,10.7616), dir = Vector( 1, 0, 0 ), size = 25  },
	 
        { type = "headlight", offset = Vector(118.75,38.125,10.7616), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(118.75,-38.125,10.7616), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(118.75,28.7668,10.7616), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(118.75,-28.7668,10.7616), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(119.485,38.1214,-1.81516), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(119.485,-38.1214,-1.81516), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
 
	{ type = "signal_left", offset = Vector(-121.961,38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
        { type = "signal_right", offset = Vector(-121.961,-38.3837,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
	{ type = "signal_left", offset = Vector(-121.961,34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
        { type = "signal_right", offset = Vector(-121.961,-34.4283,20.4309), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
	{ type = "signal_left", offset = Vector( 119.62,28.7483,-1.96214 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 25 },
        { type = "signal_right", offset = Vector( 119.62,-28.7483,-1.96214 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 25 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "eldorado" )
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
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 1.1 ) 
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3000 )

        self:SetMinRPMTorque( 2800 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( 2,19,-8 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 15,-17,-8 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true ) 

        self:CreateWheel( Vector(84.3709,34.0878,1 ), {
            model = "models/cadillac/wheel_eldorado.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(84.3709,-34.0878,1 ), {
            model = "models/cadillac/wheel_eldorado.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(-59.5044,33.3148,1 ), {
            model = "models/cadillac/wheel_eldorado.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-59.5044,-33.3148,1 ), {
            model = "models/cadillac/wheel_eldorado.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


