-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td2_truck01_garbage_glide.lua
AddCSLuaFile()

 
 
 
 

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Camion-poubelle"
ENT.GlideCategory = "Rockford - Services"
ENT.ChassisModel = "models/props_vehicles/thedivision2/truck01garbageglide.mdl"
ENT.ExplosionGibs = { "models/props_vehicles/thedivision2/truck01_garbageburned.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/td2/truck 1 garbage.png"
if CLIENT then
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_2.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -500, 0, 100 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 225, 0, 8 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 225, 0, 8 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 221,30,2.5 ) },
        { offset = Vector( 221,-30,2.5 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -175,22,-7.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -175,-22,-7.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
 
        { type = "brake", offset = Vector( -132,23,93 ), dir = Vector( -1, 0, 0 ), size = 60 },
        { type = "brake", offset = Vector( -132,-23,93 ), dir = Vector( -1, 0, 0 ), size = 60 },             		
        { type = "brake", offset = Vector( -175,27,-7.5 ), dir = Vector( -1, 0, 0 ), size = 60 },
        { type = "brake", offset = Vector( -175,-27,-7.5 ), dir = Vector( -1, 0, 0 ), size = 60 },             		
 
		{ type = "taillight", offset = Vector( -175,27,-7.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -175,-27,-7.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
		{ type = "taillight", offset = Vector( -132,30,93 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -132,-30,93 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	

 
        { type = "headlight", offset = Vector( 221,30,2.5 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 221,-30,2.5 ), dir = Vector( 1, 0, 0 ), size = 30  },	
 
		 
		{ type = "signal_left", offset = Vector( 217,42.5,3.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( 217,-42.5,3.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
	
		 
		{ type = "signal_left", offset = Vector( -175,31,-7.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -175,-31,-7.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },

    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "td2_truck01glide" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1800
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 15
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 2,
            [0] = 0,
            [1] = 1.6,
            [2] = 1.15,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.9,
            [6] = 0.85
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 16 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 1500 )
        self:SetMaxRPMTorque( 1800 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 20000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.20 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 2400 )
        self:SetSideTractionMin( 800 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 115,18,23 ), Angle( 0, -90, -10 ), Vector( 140.0,100,50 ), true )
        self:CreateSeat( Vector( 137, -17, 23 ), Angle( 0, -90, 18 ), Vector( 140.0,-100,50 ), true )  

        self:CreateWheel( Vector( 180,44,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 180,-44,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -56,35.5,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03a.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.45, 1 ),

        } )

        self:CreateWheel( Vector(-56,-35.5,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03a.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.45, 1 ),

        } )        
        self:CreateWheel( Vector( -105,35.5,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03a.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.45, 1 ),

        } )

        self:CreateWheel( Vector(-105,-35.5,0.0 ), {
            model = "models/props_vehicles/thedivision2/wheel_heavy03a.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.45, 1 ),

        } )   
        self:ChangeWheelRadius( 20 )
    end
	
end


