-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/cobaltss.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Cobalt SS Turbocharged"
ENT.GlideCategory = "ModernlyRP 1"
ENT.ChassisModel = "models/chevrolet/cobaltss.mdl"
ENT.ExplosionGibs = { "models/chevrolet/cobaltss.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/cobaltss.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -180, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-87.4742,19.7502,-6.76195), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 84,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 84,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-92.5904,16.3316,17.4355), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-92.5904,-16.3316,17.4355), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-89.5092,25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-89.5092,-25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-89.5092,25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-89.5092,-25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(73.1423,22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(73.1423,-22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },
        { type = "headlight", offset = Vector(73.1423,22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(73.1423,-22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25  },	
	 
        { type = "headlight", offset = Vector(73.1423,22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(73.1423,-22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(73.1423,22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(73.1423,-22.3368,9.13914),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
 
	{ type = "signal_left", offset = Vector(-89.5092,25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-89.5092,-25.3537,16.8106), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector( 68.7677,27.7542,10.4936 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector( 68.7677,-27.7542,10.4936 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "cobaltss" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
	    function ENT:GetGears()
        return {
            [-1] = 2.0,
            [0] = 0,
            [1] = 1.6,
            [2] = 1.0,
            [3] = 0.7,
            [4] = 0.4,
            [5] = 0.1,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 6 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.4 )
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
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -15,16,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -3,-16,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(45.4063,29.5509,-2 ), {
            model = "models/chevrolet/wheel_cobaltss.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(45.4063,-29.5509,-2 ), {
            model = "models/chevrolet/wheel_cobaltss.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14
        } )

        self:CreateWheel( Vector(-60.1085,29.5509,-1 ), {
            model = "models/chevrolet/wheel_cobaltss.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 14
        } )

        self:CreateWheel( Vector(-60.1085,-29.5509,-1 ), {
            model = "models/chevrolet/wheel_cobaltss.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 14
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


