-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/impala64.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Impala'64"
ENT.GlideCategory = "ModernlyRP 4"
ENT.ChassisModel = "models/chevrolet/impala64.mdl"
ENT.ExplosionGibs = { "models/chevrolet/impala64.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/impala64.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-88.0156,36.6684,-8.79861), scale = 2 },
        { pos = Vector(-88.0156,-36.6684,-8.79861), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 )},
        { offset = Vector( 114,-25,8 )},
    }

    ENT.LightSprites = {	
 
	{ type = "brake", offset = Vector( -119.506,33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -120.057,26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -120.423,18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -119.506,-33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -120.057,-26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -120.423,-18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
 
	{ type = "taillight", offset = Vector( -119.506,33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -120.057,26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -120.423,18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -119.506,-33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -120.057,-26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -120.423,-18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
 
        { type = "headlight", offset = Vector(102.122,34.4158,10.0104), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(102.122,-34.4158,10.0104), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(102.122,25.626,10.0104), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(102.122,-25.626,10.0104), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(102.122,34.4158,10.0104), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(102.122,-34.4158,10.0104), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(102.122,25.626,10.0104), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(102.122,-25.626,10.0104), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
 
	{ type = "signal_left", offset = Vector( -119.506,33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "signal_left", offset = Vector( -120.057,26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "signal_left", offset = Vector( -120.423,18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "signal_right", offset = Vector( -119.506,-33.4984,8.0097 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "signal_right", offset = Vector( -120.057,-26.3255,8.10347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "signal_right", offset = Vector( -120.423,-18.9982,8.09267 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "camaro69" )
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
            [-1] = 1.4,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.4,
            [4] = 1.0,
        }
    end

    function ENT:CreateFeatures()
		
        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 1500 )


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

        self:CreateSeat( Vector( -8,18,-10 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 9,-18,-10 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true ) 
        self:CreateSeat( Vector( -27,18,-10 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -17,-18,-10 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true )  

        self:CreateWheel( Vector(70.0112,33.4736,-3 ), {
            model = "models/chevrolet/wheel_impala64.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(70.0112,-33.4736,-3 ), {
            model = "models/chevrolet/wheel_impala64.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(-61.593,34.5005,-3 ), {
            model = "models/chevrolet/wheel_impala64.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-61.593,-34.5005,-3 ), {
            model = "models/chevrolet/wheel_impala64.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


