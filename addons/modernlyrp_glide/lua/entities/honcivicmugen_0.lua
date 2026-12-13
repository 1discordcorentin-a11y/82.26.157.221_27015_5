-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/honcivicmugen.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Honda Mugen Civic type-R 3D"
ENT.GlideCategory = "ModernlyRP 1"
ENT.ChassisModel = "models/honda/honcivicmugen.mdl"
ENT.ExplosionGibs = { "models/honda/honcivicmugen.mdl" }
ENT.Author = "Turn 10,Ghost Games,MoonLight"
ENT.IconOverride = "materials/entities/honcivicmugen.png"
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
    ENT.CameraOffset = Vector( -175, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -82.295,24.9443,6.97351 ), scale = 2 },
        { pos = Vector( -82.295,-24.9443,6.97351 ), scale = 2 },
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
 
        { type = "reverse", offset = Vector( -81.426,12.6542,30.1451 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "reverse", offset = Vector( -81.426,-12.6542,30.1451 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 25 },
 
	{ type = "brake", offset = Vector( -71.3705,27.7025,31.1625 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -71.3705,-27.7025,31.1625 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "taillight", offset = Vector( -76.6718,20.08,31.109 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -76.6718,-20.08,31.109 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -75.2104,23.1818,31.1085 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -75.2104,-23.1818,31.1085 ),color = Color(255,0,0,100), dir = Vector( -1, 0, 0 ), size = 15 },
 
	 
        { type = "headlight", offset = Vector(69.1015,24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(69.1015,-24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25  },
        { type = "headlight", offset = Vector(69.1015,24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector(69.1015,-24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25 },		
	 
        { type = "headlight", offset = Vector(69.1015,24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(69.1015,-24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
        { type = "headlight", offset = Vector(69.1015,24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(69.1015,-24.4487,19.8968),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
 
         
    { type = "signal_left", offset = Vector( 67.8172,30.6715,20.2145 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
    { type = "signal_right", offset = Vector( 67.8172,-30.6715,20.2145 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "honcivicr" )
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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 5 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 7, subModelId = 1 },
	{ type = "brake", bodyGroupId = 8, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
        { type = "reverse", bodyGroupId = 9, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1250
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
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 6000 )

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

	self:CreateSeat( Vector( -15,-14,2), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( 3,14,2), Angle( 0, -90, 20 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 51.2227,29.5083,11 ), {
            model = "models/honda/wheel_honcivicmugen.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.36, 0.5, 1.36 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 14
        } )

        self:CreateWheel( Vector( 51.2227,-29.5083,11 ), {
            model = "models/honda/wheel_honcivicmugen.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.36, 0.5, 1.36 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 14
        } )

        self:CreateWheel( Vector( -55.3954,30.7083,11 ), {
            model = "models/honda/wheel_honcivicmugen.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.36, 0.5, 1.36 ),
           useModelSize = false,
			radius = 14
        } )

        self:CreateWheel( Vector( -55.3954,-30.7083,11 ), {
            model = "models/honda/wheel_honcivicmugen.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.36, 0.5, 1.36 ),
           useModelSize = false,
			radius = 14
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 127, 0, 0 )
end


