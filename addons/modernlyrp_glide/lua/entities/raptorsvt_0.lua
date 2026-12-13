-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/raptorsvt.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Raptor SVT"
ENT.GlideCategory = "ModernlyRP 6"
ENT.ChassisModel = "models/ford/raptorsvt.mdl"
ENT.ExplosionGibs = { "models/ford/raptorsvt.mdl" }
ENT.Author = "Kunos Sim."
ENT.IconOverride = "materials/entities/raptorsvt.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -245, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -125.535,-50.913,-11.7535 ), angle = Angle( 0, 90, 0 ), scale = 2 },
        { pos = Vector( -130.458,-49.6818,-11.9359 ), angle = Angle( 0, 90, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 120.5,29.2,0),color = Color(208,249,255) },
        { offset = Vector( 120.5,-29.2,0),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -142.33,45.7267,24.7625 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -142.33,-45.7267,24.7625 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -142.223,46.6609,28.5834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -142.223,46.2802,19.3891  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -142.223,-46.6609,28.5834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -142.223,-46.2802,19.3891  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -142.223,46.6609,28.5834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -142.223,46.2802,19.3891 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -142.223,-46.6609,28.5834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -142.223,-46.2802,19.3891 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(117.789,37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(117.789,-37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(117.789,37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(117.789,-37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(117.789,37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(117.789,-37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(117.789,37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(117.789,-37.9965,18.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( 113.938,45.4462,18.3998 ), dir = Vector( 1, 1, 0 ), color = Color(255,93,0), size = 15 },
         
	{ type = "signal_right", offset = Vector( 113.938,-45.4462,18.3998 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "mustang15" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 35 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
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
		
        self:SetSuspensionLength( 20 )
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
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false )  

	self:CreateSeat( Vector( -4,24,6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
	self:CreateSeat( Vector( -4,-24,6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
	self:CreateSeat( Vector( -34,24,6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
	self:CreateSeat( Vector( -34,-24,6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )       

        self:CreateWheel( Vector( 87.6761,44.9516,7 ), {
            model = "models/ford/wheel_raptorsvt.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 23
        } )

        self:CreateWheel( Vector( 87.6761,-44.9516,7 ), {
            model = "models/ford/wheel_raptorsvt.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 23
        } )

        self:CreateWheel( Vector( -87.2507,46.9077,12 ), {
            model = "models/ford/wheel_raptorsvt.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
			radius = 25
        } )

        self:CreateWheel( Vector( -87.2507,-46.9077,12 ), {
            model = "models/ford/wheel_raptorsvt.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
			radius = 25
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


