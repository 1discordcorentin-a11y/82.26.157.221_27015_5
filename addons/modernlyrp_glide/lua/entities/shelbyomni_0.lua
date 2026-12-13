-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/shelbyomni.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Omni Shelby GLH-S"
ENT.GlideCategory = "ModernlyRP 1"
ENT.ChassisModel = "models/dodge/shelbyomni.mdl"
ENT.ExplosionGibs = { "models/dodge/shelbyomni.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/shelbyomni.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -165, 0, 35 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-80.7933,16.765,-7.87918), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 81,25,1 ) },
        { offset = Vector( 81,-25,1 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-81.669,24.5899,5.8643), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-81.669,-24.5899,5.8643), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-81.3732,27.2236,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-81.3732,-27.2236,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-81.3732,21.092,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-81.3732,-21.092,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-81.3732,27.2236,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-81.3732,-27.2236,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-81.3732,21.092,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-81.3732,-21.092,9.60826), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(79.9698,21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(79.9698,-21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(79.9698,21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(79.9698,-21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	 
        { type = "headlight", offset = Vector(79.9698,21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(79.9698,-21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(79.9698,21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(79.9698,-21.5442,8.22119), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },					
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger70" )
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
            [1] = 2.6,
            [2] = 1.6,
            [3] = 1.0,
            [4] = 0.6,
        }
    end

    function ENT:CreateFeatures()
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.7 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.4 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )

        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -13,15,-10 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 4,-15,-10 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(54.5291,28.8185,-1 ), {
            model = "models/dodge/wheel_shelbyomni.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.4, 0.5, 1.4 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 13
        } )

        self:CreateWheel( Vector(54.5291,-28.8185,-1 ), {
            model = "models/dodge/wheel_shelbyomni.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.4, 0.5, 1.4 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 13
        } )

        self:CreateWheel( Vector(-53.649,29.5784,-1 ), {
            model = "models/dodge/wheel_shelbyomni.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.4, 0.5, 1.4 ),
           useModelSize = false,
            radius = 13
        } )

        self:CreateWheel( Vector(-53.649,-29.5784,-1 ), {
            model = "models/dodge/wheel_shelbyomni.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.4, 0.5, 1.4 ),
           useModelSize = false,
            radius = 13
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 0, 0, 0 )
end


