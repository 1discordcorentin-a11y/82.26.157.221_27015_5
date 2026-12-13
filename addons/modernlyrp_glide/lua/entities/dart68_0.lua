-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/dart68.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Dart HEMI Super Stock'68"
ENT.GlideCategory = "ModernlyRP 4"
ENT.ChassisModel = "models/dodge/dart68.mdl"
ENT.ExplosionGibs = { "models/dodge/dart68.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/dart68.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-42.6605,7.46844,-9.65634), scale = 2 },
        { pos = Vector(-42.6605,-7.46844,-9.65634), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 98,25,1 ) },
        { offset = Vector( 98,-25,1 ) },
    }

    ENT.LightSprites = {
 
	{ type = "reverse", offset = Vector(-102.697,32.4196,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-102.697,30.6495,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},
	{ type = "reverse", offset = Vector(-102.697,28.9546,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-102.697,-32.4196,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-102.697,-30.6495,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},
	{ type = "reverse", offset = Vector(-102.697,-28.9546,14.5529), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},
 
	{ type = "brake", offset = Vector(-102.697,32.4196,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-102.697,30.6495,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-102.697,28.9546,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-102.697,-32.4196,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-102.697,-30.6495,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-102.697,-28.9546,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   	
 
	{ type = "taillight", offset = Vector(-102.697,32.4196,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-102.697,30.6495,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-102.697,28.9546,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-102.697,-32.4196,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-102.697,-30.6495,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-102.697,-28.9546,16.7724), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
 
	 
        { type = "headlight", offset = Vector(95.7229,29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(95.7229,-29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(95.7229,29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(95.7229,-29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	 
        { type = "headlight", offset = Vector(95.7229,29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(95.7229,-29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(95.7229,29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(95.7229,-29.0403,7.69469), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
 
	{ type = "signal_left", offset = Vector(-102.697,32.4196,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_left", offset = Vector(-102.697,30.6495,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_left", offset = Vector(-102.697,28.9546,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-102.697,-32.4196,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-102.697,-30.6495,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_right", offset = Vector(-102.697,-28.9546,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_left", offset = Vector(92.96,17.4289,7.8675), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},
	{ type = "signal_right", offset = Vector(92.96,-17.4289,7.8675), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},			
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

            [-1] = 1.5,
            [0] = 0,
            [1] = 2.1,
            [2] = 1.1,
            [3] = 0.55,
            [4] = 0.35,
        }
    end

    function ENT:CreateFeatures()
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 1.8 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.4 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 50 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -5,14,-12 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 8,-14,-12 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(64.3829,29.913,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(64.3829,-29.913,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(-53.0217,31.2227,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-53.0217,-31.2227,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 38, 38, 38 )
end


