-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/honnsx17.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Honda NSX'17"
ENT.GlideCategory = "ModernlyRP 3"
ENT.ChassisModel = "models/honda/honnsx17.mdl"
ENT.ExplosionGibs = { "models/honda/honnsx17.mdl" }
ENT.Author = "Turn 10,Ubisoft Reflection,MoonLight"
ENT.IconOverride = "materials/entities/honnsx17.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -112.155,1.98507,-3.56755 ), scale = 2 },
        { pos = Vector( -112.155,-1.98507,-3.56755 ), scale = 2 },
        { pos = Vector( -112.155,5.50749,-3.69193 ), scale = 2 },
        { pos = Vector( -112.155,-5.50749,-3.69193 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110.5,29.2,20),color = Color(255,255,255) },
        { offset = Vector( 110.5,-29.2,20),color = Color(255,255,255) },
    }

    ENT.LightSprites = {
 
	{ type = "reverse", offset = Vector(-107.4803,22.6708,24.3063), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector(-107.4803,23.6781,24.2026), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector(-107.4803,21.3049,24.2026), dir = Vector( -1, 0, 0 ), size = 10 },
	{ type = "reverse", offset = Vector(-107.4803,-22.6708,24.3063), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector(-107.4803,-23.6781,24.2026), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector(-107.4803,-21.3049,24.2026), dir = Vector( -1, 0, 0 ), size = 10 },		
 
	{ type = "brake", offset = Vector(-110.699,21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-109.244,25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector(-107.585,29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-105.922,33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-103.827,36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-101.307,38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-97.9238,39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-100.777,36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-102.017,33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-103.473,30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-104.903,27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-106.821,22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-105.611,25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector(-110.699,-21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-109.244,-25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector(-107.585,-29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-105.922,-33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-103.827,-36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-101.307,-38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-97.9238,-39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-100.777,-36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-102.017,-33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-103.473,-30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-104.903,-27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-106.821,-22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector(-105.611,-25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector(-110.699,21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-109.244,25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector(-107.585,29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-105.922,33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-103.827,36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-101.307,38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-97.9238,39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-100.777,36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-102.017,33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-103.473,30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-104.903,27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-106.821,22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-105.611,25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector(-110.699,-21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-109.244,-25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector(-107.585,-29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-105.922,-33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-103.827,-36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-101.307,-38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-97.9238,-39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-100.777,-36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-102.017,-33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-103.473,-30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-104.903,-27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-106.821,-22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector(-105.611,-25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "signal_left", offset = Vector(-110.699,21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-109.244,25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "signal_left", offset = Vector(-107.585,29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-105.922,33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-103.827,36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-101.307,38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-97.9238,39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-100.777,36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-102.017,33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-103.473,30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-104.903,27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-106.821,22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector(-105.611,25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_left", offset = Vector( 74.1808,44.4358,14.7629),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 15 },
	{ type = "signal_right", offset = Vector(-110.699,-21.4327,21.0599), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-109.244,-25.5201,21.3889), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "signal_right", offset = Vector(-107.585,-29.5599,21.7466), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-105.922,-33.055,22.0814), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-103.827,-36.6371,22.6115), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-101.307,-38.6458,24.1213), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-97.9238,-39.5244,26.6798), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-100.777,-36.2449,26.4534), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-102.017,-33.6985,26.6089), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-103.473,-30.5624,26.7457), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-104.903,-27.2229,26.8494), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-106.821,-22.2738,26.9879), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector(-105.611,-25.467,26.8983), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "signal_right", offset = Vector( 74.1808,-44.4358,14.7629),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(86.1301,29.0052,11.9201),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(84.4385,31.5774,12.3629),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
        { type = "headlight", offset = Vector(82.5331,34.1446,12.8057),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(80.4385,36.7168,13.2485),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
        { type = "headlight", offset = Vector(78.1499,39.2889,13.6913),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(75.5977,42.0054,14.1341),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
        { type = "headlight", offset = Vector(86.1301,-29.0052,11.9201),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(84.4385,-31.5774,12.3629),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
        { type = "headlight", offset = Vector(82.5331,-34.1446,12.8057),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(80.4385,-36.7168,13.2485),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
        { type = "headlight", offset = Vector(78.1499,-39.2889,13.6913),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(75.5977,-42.0054,14.1341),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10   },
	 
        { type = "headlight", offset = Vector(86.1301,29.0052,11.9201),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(84.4385,31.5774,12.3629),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
        { type = "headlight", offset = Vector(82.5331,34.1446,12.8057),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(80.4385,36.7168,13.2485),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
        { type = "headlight", offset = Vector(78.1499,39.2889,13.6913),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(75.5977,42.0054,14.1341),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
        { type = "headlight", offset = Vector(86.1301,-29.0052,11.9201),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(84.4385,-31.5774,12.3629),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
        { type = "headlight", offset = Vector(82.5331,-34.1446,12.8057),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(80.4385,-36.7168,13.2485),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
        { type = "headlight", offset = Vector(78.1499,-39.2889,13.6913),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(75.5977,-42.0054,14.1341),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"   },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "honnsx17" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {
		
            [-1] = 1.4,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.6,
            [4] = 1.3,
            [5] = 0.8,
            [6] = 0.4,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 5500 )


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

	self:CreateSeat( Vector( -19,-18,-8), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -6,18,-8), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 55.3092,40.6789,5 ), {
            model = "models/honda/wheel_honnsx17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 55.3092,-40.6789,5 ), {
            model = "models/honda/wheel_honnsx17.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -75.6585,39.6789,6 ), {
            model = "models/honda/wheel_honnsx17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
			radius = 18.6
        } )

        self:CreateWheel( Vector( -75.6585,-39.6789,6 ), {
            model = "models/honda/wheel_honnsx17.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
			radius = 18.6
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


