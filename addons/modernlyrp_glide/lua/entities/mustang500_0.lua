-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/mustang500.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Shelby GT500"
ENT.GlideCategory = "ModernlyRP 4"
ENT.ChassisModel = "models/ford/mustang500.mdl"
ENT.ExplosionGibs = { "models/ford/mustang500.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/mustang500.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -99.2551,25.3081,-2.04838 ), scale = 2 },
        { pos = Vector( -99.2551,-25.3081,-2.04838 ), scale = 2 },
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
 
        { type = "reverse", offset = Vector( -96.748,21.3883,22.1806 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -96.748,-21.3883,22.1806 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -92.8828,30.0928,21.8412 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -95.7447,24.6009,21.7832  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -97.4765,18.9699,21.8169 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -92.8828,-30.0928,21.8412 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -95.7447,-24.6009,21.7832  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -97.4765,-18.9699,21.8169 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -92.8828,30.0928,21.8412 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -95.7447,24.6009,21.7832  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -97.4765,18.9699,21.8169 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -92.8828,-30.0928,21.8412 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -95.7447,-24.6009,21.7832  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -97.4765,-18.9699,21.8169 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(86.8251,26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(86.8251,-26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(86.8251,26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(86.8251,-26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(86.8251,26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(86.8251,-26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(86.8251,26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(86.8251,-26.5273,11.8038),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -94.1156,27.1002,22.0459 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 83.3866,31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 83.3866,31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 83.3866,31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 83.3866,31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
	{ type = "signal_right", offset = Vector( -94.1156,-27.1002,22.0459 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 83.3866,-31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 83.3866,-31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 83.3866,-31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 83.3866,-31.7808,12.0414 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "mustang500" )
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

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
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
		
	self:SetTurboCharged( true )
	self:SetFastTransmission( false )

	self:CreateSeat( Vector( -13,16,-8), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -13,-16,-8), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 62.9631,33.6732,6 ), {
            model = "models/ford/wheel_mustang500.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 62.9631,-33.6732,6 ), {
            model = "models/ford/wheel_mustang500.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -54.637,34.2326,7 ), {
            model = "models/ford/wheel_mustang500.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -54.637,-34.2326,7 ), {
            model = "models/ford/wheel_mustang500.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.5, 1.17 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


