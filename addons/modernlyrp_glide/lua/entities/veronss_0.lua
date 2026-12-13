-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/veronss.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bugatti Veyron Super Sport"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/bugatti/veronss.mdl"
ENT.ExplosionGibs = { "models/bugatti/veronss.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/veronss.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-96.6586,8.40763,1.04274), scale = 2 },
        { pos = Vector(-96.6586,-8.40763,1.04274), scale = 2 },
        { pos = Vector(-96.6586,3.76732,1.04277), scale = 2 },
        { pos = Vector(-96.6586,-3.76732,1.04277), scale = 2 },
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
 
        { type = "reverse", offset = Vector(-101.425,20.1464,21.896), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-101.425,-20.1464,21.896), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-101.425,20.1464,21.896), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-101.425,-20.1464,21.896), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-98.6856,28.5729,22.0002), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },   
	{ type = "taillight", offset = Vector(-98.6856,-28.5729,22.0002), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	 
        { type = "headlight", offset = Vector(106.195,35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(106.195,-35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 25  },	
        { type = "headlight", offset = Vector(106.195,35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(106.195,-35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 25  },
	 
        { type = "headlight", offset = Vector(106.195,35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(106.195,-35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },	
        { type = "headlight", offset = Vector(106.195,35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },
        { type = "headlight", offset = Vector(106.195,-35.9448,14.1541),color = Color(208,249,255,155), dir = Vector( 1, 0, 0 ), size = 35, beamType = "high"   },	
 
	{ type = "signal_left", offset = Vector( -99.425,28.449,22.896 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 25 },
        { type = "signal_right", offset = Vector( -99.425,-28.449,22.896 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 25 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "veronss" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 0.55 )
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( -0.25 )
        self:SetBrakePower( 4000 )

        self:SetMinRPM( 700 ) 
        self:SetMaxRPM( 15000 ) 
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 6300 )

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 8 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.20 )
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 5500 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4500 ) 
        self:SetSideTractionMin( 1500 )

		self:SetTurboCharged( true )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 9,20,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 24,-20,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(75.869,41.9955,8 ), {
            model = "models/bugatti/wheel_veronss.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(75.869,-41.9955,8 ), {
            model = "models/bugatti/wheel_veronss.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(-64.3414,41.9955,8 ), {
            model = "models/bugatti/wheel_veronss.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 19
        } )

        self:CreateWheel( Vector(-64.3414,-41.9955,8 ), {
            model = "models/bugatti/wheel_veronss.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 19
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


