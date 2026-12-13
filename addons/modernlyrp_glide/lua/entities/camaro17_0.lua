-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/camaro17.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Camaro ZL1'17"
ENT.GlideCategory = "ModernlyRP 4"
ENT.ChassisModel = "models/chevrolet/camaro17.mdl"
ENT.ExplosionGibs = { "models/chevrolet/camaro17.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/camaro17.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 47 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-101.951,24.4988,1.97669), scale = 2 },
        { pos = Vector(-103.582,19.6839,2.09297), scale = 2 },
        { pos = Vector(-101.951,-24.4988,1.97669), scale = 2 },
        { pos = Vector(-103.582,-19.6839,2.09297), scale = 2 },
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
 
        { type = "reverse", offset = Vector(-100.568,18.8039,27.0266), dir = Vector( -1, 0, 0 ), size = 25,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-100.568,-18.8039,27.0266), dir = Vector( -1, 0, 0 ), size = 25,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-96.4511,29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-96.4511,-29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-96.4511,29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-96.4511,-29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(84.5916,30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(84.5916,-30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(84.5916,30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(84.5916,-30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(84.5916,30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(84.5916,-30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
        { type = "headlight", offset = Vector(84.5916,30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(84.5916,-30.2434,17.3849),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },		
 
	{ type = "signal_left", offset = Vector(-96.4511,29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-96.4511,-29.0568,27.1326), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector( 90.5552,24.1386,16.9297 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector( 90.5552,-24.1386,16.9297 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },			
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
            [1] = 2.5,
            [2] = 1.1,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.4 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4800 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 4200 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( -15,17,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 2,-20,-3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(62.1137,35.0817,7 ), {
            model = "models/chevrolet/wheel_camaro17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(62.1137,-35.0817,7 ), {
            model = "models/chevrolet/wheel_camaro17.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(-62.0768,35.6292,8 ), {
            model = "models/chevrolet/wheel_camaro17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-62.0768,-35.6292,8 ), {
            model = "models/chevrolet/wheel_camaro17.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 16.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


