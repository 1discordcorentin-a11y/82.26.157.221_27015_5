-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/focusst.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Focus RS"
ENT.GlideCategory = "ModernlyRP 1"
ENT.ChassisModel = "models/ford/focusst.mdl"
ENT.ExplosionGibs = { "models/ford/focusst.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/focusst.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -165, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -79.837,18.0733,-3.29608 ), scale = 2 },
        { pos = Vector( -79.837,-18.0733,-3.29608 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 110.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -63.1206,24.6139,30.0146 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -63.1206,-24.6139,30.0146 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -64.8295,24.8061,28.6112 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -64.8295,-24.8061,28.6112  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -64.8295,24.8061,28.6112 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -64.8295,-24.8061,28.6112 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(71.4544,22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(71.4544,-22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(71.4544,22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(71.4544,-22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(71.4544,22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(71.4544,-22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(71.4544,22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(71.4544,-22.7259,11.1367),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -55.2127,23.7558,33.0718 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 74.9262,18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 74.9262,18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 74.9262,18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 74.9262,18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
	{ type = "signal_right", offset = Vector( -55.2127,-23.7558,33.0718 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 74.9262,-18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 74.9262,-18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 74.9262,-18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 74.9262,-18.8804,10.5065 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "focusrs" )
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
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {
		
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.9,
            [3] = 0.6,
            [4] = 0.5,
            [5] = 0.4,
            [6] = 0.25
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 3200 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

	self:CreateSeat( Vector( -10,-15,-10), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( 10,15,-8), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 49.0216,30.3744,6 ), {
            model = "models/ford/wheel_focusst.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.43, 0.5, 1.43 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( 49.0216,-30.3744,6 ), {
            model = "models/ford/wheel_focusst.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.43, 0.5, 1.43 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( -51.6128,30.6528,6 ), {
            model = "models/ford/wheel_focusst.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.43, 0.5, 1.43 ),
           useModelSize = false,
			radius = 14
        } )

        self:CreateWheel( Vector( -51.6128,-30.6528,6 ), {
            model = "models/ford/wheel_focusst.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.43, 0.5, 1.43 ),
           useModelSize = false,
			radius = 14
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


