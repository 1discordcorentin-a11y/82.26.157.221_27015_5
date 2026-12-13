-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/exid_1992_harley_davidson_fat_boy_lo_vintage.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"
ENT.PrintName = "Harley Davidson Fat Boy Lo Vintage 1992"
ENT.GlideCategory = "ModernlyRP 8"
ENT.ChassisModel = "models/glide/exid/1992_harley_davidson_fat_boy_lo_vintage.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1992_harley_davidson_fat_boy_lo_vintage.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/1992_harley_davidson_fat_boy_lo_vintage.png"
DEFINE_BASECLASS( "base_glide_motorcycle" )

function ENT:GetFirstPersonOffset( _, localEyePos )
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -180, 0, 60 )
    ENT.StartSound = "Glide.Engine.BikeStart2"
    ENT.WheelSkidmarkScale = 0.45

    ENT.ExhaustOffsets = {
        { pos = Vector( -36, -8, 1.5 ), scale = 1 },
        { pos = Vector( -34, -8, -3 ), scale = 1 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 6, 0, 7 ), angle = Angle( 40, 180, 0 ), width = 20 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 6, 9, 7 ), angle = Angle( 90, 90, 0 ), scale = 0.4 },
        { offset = Vector( 6, -9, 7 ), angle = Angle( 90, 270, 0 ), scale = 0.4 }
    }

    ENT.LightSprites = {
 
		{ type = "brake", offset = Vector( -48,0,8 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
 
		{ type = "taillight", offset = Vector( -48,0,8 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
 
        { type = "headlight", offset = Vector( 31,0,25.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
	 
        { type = "headlight", offset = Vector( 31,0,25.5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 31,6,25 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 31,-6,25 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
 
		 
		{ type = "signal_left", offset = Vector( 30,6,21 ), dir = Vector( 1, 0, 0 ), lightRadius = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 30,-6,21 ), dir = Vector( 1, 0, 0 ), lightRadius = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		 
		{ type = "signal_left", offset = Vector( -45.5,6,7.5 ), dir = Vector( -1, 0, 0 ), lightRadius = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -45.5,-6,7.5 ), dir = Vector( -1, 0, 0 ), lightRadius = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }

    ENT.Headlights = {
        { offset = Vector( 31,0,25.5 ), texture = "glide/effects/headlight_circle2" }
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 5, 0, 0 )
        stream:LoadPreset( "exid_gt350" )
    end

    local POSE_DATA = {
        ["ValveBiped.Bip01_L_Thigh"] = Angle( -5, -25, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -8, 30, 25 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 5, -25, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 8, 30, -25 )
    }

    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 4, -30 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 10, 8, 15 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -8, 4, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -1, 12, 0 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, -40, 0 ),

        ["ValveBiped.Bip01_R_Thigh"] = Angle( 10, -4, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 3, 19, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, -40, 0 ),
    }

    local FrameTime = FrameTime
    local ExpDecayAngle = Glide.ExpDecayAngle

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex > 1 then
            return POSE_DATA
        end

        local decay = 5
        local dt = FrameTime()
        local resting = self:GetVelocity():Length() < 30

        local thigh = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
        local calf = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]
        local foot = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Foot"]

        thigh[1] = ExpDecayAngle( thigh[1], resting and -25 or -3, decay, dt )
        thigh[2] = ExpDecayAngle( thigh[2], resting and 15 or -5, decay, dt )
        thigh[3] = ExpDecayAngle( thigh[3], resting and -5 or 0, decay, dt )

        calf[1] = ExpDecayAngle( calf[1], resting and -3 or -15, decay, dt )
        calf[2] = ExpDecayAngle( calf[2], resting and 3 or 20, decay, dt )

        foot[2] = ExpDecayAngle( foot[2], resting and 0 or -45, decay, dt )

        return DRIVER_POSE_DATA
    end

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.frontBoneId = self:LookupBone( "wheel_front" )
        self.rearBoneId = self:LookupBone( "wheel_rear" )
        self.beltTextureScroll = Vector()
    end

    local Remap = math.Remap
    local spinAng = Angle()

    function ENT:OnUpdateAnimations()

        BaseClass.OnUpdateAnimations( self )

        self:SetPoseParameter( "suspension_front", Remap( self:GetWheelOffset( 1 ), -9, 0, 0, 1.3 ) )
        self:SetPoseParameter( "suspension_rear", Remap( self:GetWheelOffset( 2 ), -9, 0, 0, 1 ) )
        self:InvalidateBoneCache()

        if not self.frontBoneId then return end

        spinAng[3] = self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.frontBoneId, spinAng, false )

        spinAng[3] = self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.rearBoneId, spinAng, false )
		
         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 5500, 0, 1.0)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.StartupTime = 0.5
    ENT.ChassisMass = 400
    ENT.BurnoutForce = 50
    ENT.WheelieForce = 400
    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1, beamType = "high" },
        { type = "brake_or_taillight", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
    }

    function ENT:CreateFeatures()
        local randomSkin = math.random(0, 4)
        self:SetSkin(randomSkin)
		self:SetBodygroup(6, math.random(0, 1))
		self:SetBodygroup(7, math.random(0, 1))
		self:SetBodygroup(8, math.random(0, 1))

        self:SetTransmissionEfficiency( 0.65 )
        self:SetDifferentialRatio( 0.6 )
        self:SetBrakePower( 3000 )
        self:SetMaxSteerAngle( 25 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetMinRPM( 900 )
        self:SetMaxRPM( 6000 )
        self:SetMinRPMTorque( 1500 )
        self:SetMaxRPMTorque( 2000 )

        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )
        self:SetSuspensionLength( 10 )
		
        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )

        self:CreateSeat( Vector( -20, 0, 10 ), Angle( 0, 270, -16 ), Vector( 0, 60, 0 ), true )

         
        self:CreateWheel( Vector( 37.5, 0, 10 ), {
            steerMultiplier = 1
        } )

         
        self:CreateWheel( Vector( -33.5, 0, 10 ) )

        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end

        self:ChangeWheelRadius( 15 )
    end
end

