-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/fusion.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Fusion Sport"
ENT.GlideCategory = "ModernlyRP 2"
ENT.ChassisModel = "models/ford/fusion.mdl"
ENT.ExplosionGibs = { "models/ford/fusion.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/fusion.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -165, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -95.1623,17.9053,-3.27801 ), scale = 2 },
        { pos = Vector( -95.1623,-17.9053,-3.27801 ), scale = 2 },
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
 
        { type = "reverse", offset = Vector( -91.0704,25.9273,21.4375 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -91.0704,-25.9273,21.4375 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -90.0431,24.5943,17.5481 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -90.0431,-24.5943,17.5481  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -88.894,27.0201,17.9838 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -88.894,-27.0201,17.9838 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(81.1793,28.6303,12.5152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(81.1793,-28.6303,12.5152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(83.3928,23.9131,11.6369),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(83.3928,-23.9131,11.6369),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(81.1793,28.6303,12.5152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(81.1793,-28.6303,12.5152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(83.3928,23.9131,11.6369),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(83.3928,-23.9131,11.6369),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -86.7465,31.2908,17.9285 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
	{ type = "signal_left", offset = Vector( 90.7491,20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 90.7491,20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 90.7491,20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 90.7491,20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
	{ type = "signal_right", offset = Vector( -86.7465,-31.2908,17.9285 ), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
	{ type = "signal_right", offset = Vector( 90.7491,-20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 90.7491,-20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 90.7491,-20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 90.7491,-20.1016,9.18462 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "fusion" )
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
            [1] = 1.6,
            [2] = 1.2,
            [3] = 0.8,
            [4] = 0.6,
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
        self:SetPowerDistribution( 0 )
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
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false ) 

	self:CreateSeat( Vector( -10,15,-10), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( 10,-15,-8), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )   
	self:CreateSeat( Vector( -30,15,-10), Angle( 0, -90, 20 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -30,-15,-8), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 58.4975,31.4492,6 ), {
            model = "models/ford/wheel_fusion.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( 58.4975,-31.4492,6 ), {
            model = "models/ford/wheel_fusion.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( -53.7724,32.0606,6 ), {
            model = "models/ford/wheel_fusion.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
			radius = 15
        } )

        self:CreateWheel( Vector( -53.7724,-32.0606,6 ), {
            model = "models/ford/wheel_fusion.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
			radius = 15
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


