-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/chalengerdemon.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Challenger Demon"
ENT.GlideCategory = "ModernlyRP 4"
ENT.ChassisModel = "models/dodge/chalengerdemon.mdl"
ENT.ExplosionGibs = { "models/dodge/chalengerdemon.mdl" }
ENT.Author = "CSR2"
ENT.IconOverride = "materials/entities/chalengerdemon.png"

 
 
 
 
 
local SND = "modernlyrp/challenger_hellcat/"

if Glide and Glide.AddSoundSet then
    Glide.AddSoundSet( "MRP.Hellcat.StartTail", 80, 97, 103, { SND .. "start_tail_1.wav" } )
    Glide.AddSoundSet( "MRP.Hellcat.GearExternal", 75, 96, 104, {
        SND .. "gear_external_1.wav", SND .. "gear_external_2.wav", SND .. "gear_external_3.wav", SND .. "gear_external_4.wav"
    } )
    Glide.AddSoundSet( "MRP.Hellcat.GearInternal", 70, 96, 104, {
        SND .. "gear_internal_1.wav", SND .. "gear_internal_2.wav", SND .. "gear_internal_3.wav", SND .. "gear_internal_4.wav"
    } )
end

if CLIENT then
    ENT.HornSound = SND .. "horn.wav"
    ENT.StartSound = SND .. "start_crank.wav"
    ENT.StartTailSound = "MRP.Hellcat.StartTail"
    ENT.StoppedSound = SND .. "shutdown.wav"
    ENT.ExhaustPopSound = ""    
    ENT.ExternalGearSwitchSound = "MRP.Hellcat.GearExternal"
    ENT.InternalGearSwitchSound = "MRP.Hellcat.GearInternal"
    ENT.TurboBlowoffSound = SND .. "blower_bypass.wav"
    ENT.TurboLoopSound = SND .. "whine_a.wav"
    ENT.CameraOffset = Vector( -205, 0, 65 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-126.74,26.2468,7.1185), scale = 2 },
        { pos = Vector(-126.74,-26.2468,7.1185), scale = 2 },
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
 
        { type = "reverse", offset = Vector(-127.003,17.5346,35.7414), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-127.003,-17.5346,35.7414), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
 
	{ type = "brake", offset = Vector(-125.65,35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-125.65,27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-125.65,-35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-125.65,-27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-125.65,35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-125.65,27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-125.65,-35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-125.65,-27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(103.48,37.8478,30.2102),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.48,-37.8478,30.2102),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(103.48,29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.48,-29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(103.48,29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.48,-29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	 
        { type = "headlight", offset = Vector(103.48,37.8478,30.2102),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(103.48,-37.8478,30.2102),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(103.48,29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(103.48,-29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(103.48,29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(103.48,-29.175,30.2102),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
 
	{ type = "signal_left", offset = Vector(-125.65,35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-125.65,-35.1798,35.6496), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(-125.65,27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-125.65,-27.6114,35.7383 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(103.48,29.175,30.2102), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },
        { type = "signal_right", offset = Vector(103.48,-29.175,30.2102), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "challenger_hellcat" )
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
		
        self:SetSuspensionLength( 8 )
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
		self:SetFastTransmission( true )  

        self:CreateSeat( Vector( -25,19,11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -15,-19,11 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(69.9015,39.5519,15 ), {
            model = "models/dodge/wheel_chalengerdemon.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(69.9015,-39.5519,15 ), {
            model = "models/dodge/wheel_chalengerdemon.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(-78.8243,39.5519,15 ), {
            model = "models/dodge/wheel_chalengerdemon.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 19
        } )

        self:CreateWheel( Vector(-78.8243,-39.5519,15 ), {
            model = "models/dodge/wheel_chalengerdemon.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 19
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


