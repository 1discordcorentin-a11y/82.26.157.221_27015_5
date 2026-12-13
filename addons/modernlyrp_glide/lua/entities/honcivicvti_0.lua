-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/honcivicvti.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Honda Civic 1.5 VTi"
ENT.GlideCategory = "ModernlyRP 1"
ENT.ChassisModel = "models/honda/honcivicvti.mdl"
ENT.ExplosionGibs = { "models/honda/honcivicvti.mdl" }
ENT.Author = "Turn 10,Ubisoft Reflection,MoonLight"
ENT.IconOverride = "materials/entities/honcivicvti.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -10, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 10, -50, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 30, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 30, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -165, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -83.3096,-17.0212,4.94795 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 80.5,29.2,20),color = Color(255,255,255) },
        { offset = Vector( 80.5,-29.2,20),color = Color(255,255,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -78.9077,20.7341,25.6819 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -78.9077,-20.7341,25.6819 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -79.6588,19.7143,22.5938 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -79.6588,-19.7143,22.5938 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
 
	{ type = "taillight", offset = Vector( -76.5025,29.4331,22.5938 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -76.5025,-29.4331,22.5938 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
 
	 
        { type = "headlight", offset = Vector(73.6845,22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(73.6845,-22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(73.6845,22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(73.6845,-22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20 },		
	 
        { type = "headlight", offset = Vector(73.6845,22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(73.6845,-22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
        { type = "headlight", offset = Vector(73.6845,22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(73.6845,-22.2562,17.5945),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
 
         
    { type = "signal_left", offset = Vector(-76.6706,27.3827,25.6414), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    { type = "signal_left", offset = Vector(68.834,31.3274,17.7146), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
    { type = "signal_right", offset = Vector(-76.6706,-27.3827,25.6414), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    { type = "signal_right", offset = Vector(68.834,-31.3274,17.7146), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "honfit" )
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
        self:SetPoseParameter("vehicle_gauge", self._SmoothSpeed)


         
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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1250
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
		
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 8, subModelId = 1 },
	{ type = "brake", bodyGroupId = 9, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 12, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 11, subModelId = 1 },
        { type = "reverse", bodyGroupId = 10, subModelId = 1 },
    }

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
		
        self:SetSuspensionLength( 8 )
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
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false ) 

	self:CreateSeat( Vector( -17,-13,-2), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( 3,13,-2), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )        

        self:CreateWheel( Vector( 50.3307,30.0047,10 ), {
            model = "models/honda/wheel_honcivicvti.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.45, 0.7, 1.45 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( 50.3307,-30.0047,10 ), {
            model = "models/honda/wheel_honcivicvti.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.45, 0.7, 1.45 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( -55.8081,30.0047,10 ), {
            model = "models/honda/wheel_honcivicvti.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.45, 0.7, 1.45 ),
           useModelSize = false,
			radius = 13
        } )

        self:CreateWheel( Vector( -55.8081,-30.0047,10 ), {
            model = "models/honda/wheel_honcivicvti.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.45, 0.7, 1.45 ),
           useModelSize = false,
			radius = 13
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


