-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/vipersrt10.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Viper SRT10 ACR"
ENT.GlideCategory = "ModernlyRP 3"
ENT.ChassisModel = "models/dodge/vipersrt10.mdl"
ENT.ExplosionGibs = { "models/dodge/vipersrt10.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/vipersrt10.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-33.3801,44.9909,-4.33455),angle = Angle( 0, 0, 180 ), scale = 2 },
        { pos = Vector(-33.3801,-44.9909,-4.33455),angle = Angle( 0, 0, 180 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 114,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-100.14,27.9239,17.0475), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-100.14,-27.9239,17.0475), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-99.684,28.6154,22.4868), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-97.6737,32.9185,22.4015), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-93.8285,37.9958,22.5725), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-99.684,-28.6154,22.4868), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-97.6737,-32.9185,22.4015), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-93.8285,-37.9958,22.5725), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-103.669,0,28.3909), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},	
 
	{ type = "taillight", offset = Vector(-99.684,28.6154,22.4868), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "taillight", offset = Vector(-97.6737,32.9185,22.4015), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-93.8285,37.9958,22.5725), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},  
	{ type = "taillight", offset = Vector(-99.684,-28.6154,22.4868), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "taillight", offset = Vector(-97.6737,-32.9185,22.4015), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-93.8285,-37.9958,22.5725), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},  
 
	 
        { type = "headlight", offset = Vector(86.6077,35.8173,15.1227),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(86.6077,-35.8173,15.1227),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(89.2242,30.2181,14.7849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(89.2242,-30.2181,14.7849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	 
        { type = "headlight", offset = Vector(86.6077,35.8173,15.1227),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(86.6077,-35.8173,15.1227),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(89.2242,30.2181,14.7849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(89.2242,-30.2181,14.7849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
 
	{ type = "signal_left", offset = Vector(90.7889,25.4027,13.8072), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector(90.7889,-25.4027,13.8072), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
	{ type = "signal_left", offset = Vector(-96.2093,35.3072,16.8397), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector(-96.2093,-35.3072,16.8397), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger09" )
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
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.8,
            [2] = 1.5,
            [3] = 1.1,
            [4] = 0.8,
            [5] = 0.6,
            [6] = 0.4
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.35 )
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
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )   

        self:CreateSeat( Vector( -28,19,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -10,-19,-7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(63.819,36.0771,5 ), {
            model = "models/dodge/wheel_vipersrt10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.14, 0.4, 1.14 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(63.819,-36.0771,5 ), {
            model = "models/dodge/wheel_vipersrt10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.14, 0.4, 1.14 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-57.1172,37.1523,4 ), {
            model = "models/dodge/wheel_vipersrt10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.14, 0.4, 1.14 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-57.1172,-37.1523,4 ), {
            model = "models/dodge/wheel_vipersrt10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.14, 0.4, 1.14 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


