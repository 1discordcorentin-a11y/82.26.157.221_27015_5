-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/glide_mt25.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle" 
ENT.PrintName = "Yamaha MT25"
ENT.GlideCategory = "ModernlyRP 8"
ENT.ChassisModel = "models/glide/mt25.mdl"
ENT.ExplosionGibs = { "models/glide/mt25.mdl" }
ENT.Author = "Travis"
ENT.IconOverride = "materials/gui/glide/mt25/mt25.png"

DEFINE_BASECLASS( "base_glide_motorcycle" )

 
function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] - 5
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -170, 0, 50 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 7, 0, -8 ), angle = Angle( 0, 90, 0 ), width = 15 },
        { offset = Vector( 7, 0, -8 ), angle = Angle( 0, -90, 0 ), width = 15 }

    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -5, 0, 0 ), angle = Angle( -45, 0, 0 ), scale = 0.8 }
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 32.3, 0, 12.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "brake", offset = Vector( -34, 0, 18 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "taillight", offset = Vector( -34, 0, 18 ), dir = Vector( -1, 0, 0 ), size = 20 },
    }

    ENT.TurnSignalVolume = 0

    ENT.Headlights = {
        { offset = Vector( 33, 0, 13 ) }
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "bati801" )
        stream.offset = Vector( 5, 0, 0 )
    end

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.frontBoneId = self:LookupBone( "wheelf" )
        self.rearBoneId = self:LookupBone( "wheelr" )
    end

    local Remap = math.Remap
    local spinAng = Angle()

    function ENT:OnUpdateAnimations()
         
         
        BaseClass.OnUpdateAnimations( self )

         
        self:SetPoseParameter( "suspension_front", Remap( self:GetWheelOffset( 1 ), -9, 0, 0, 1.3 ) )
        self:SetPoseParameter( "suspension_rear", Remap( self:GetWheelOffset( 2 ), -9, 0, 0, 1 ) )
        self:InvalidateBoneCache()

        if not self.frontBoneId then return end

         
         
        spinAng[3] = -self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.frontBoneId, spinAng, false )

        spinAng[3] = -self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.rearBoneId, spinAng, false )
    end

    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_Spine"] = Angle( 0, 20, 0 ),
        ["ValveBiped.Bip01_Spine1"] = Angle( 0, -6.3, 0 ),
        ["ValveBiped.Bip01_Spine2"] = Angle( 0, -24.2, 0 ),

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 10, 22, 0 ),
        ["ValveBiped.Bip01_L_Forearm"] = Angle( -12, -9, -20 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 10, 22, 0 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( -5, -8, 50 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -5, 0, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -20, 50, 0 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 5, 0, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 20, 50, 0 ),

        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, -20, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, -20, 0 )
    }

    local FrameTime = FrameTime
    local ExpDecayAngle = Glide.ExpDecayAngle

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex > 1 then
            return BaseClass.GetSeatBoneManipulations( self, seatIndex )
        end

        local dt = FrameTime()
        local resting = self:GetVelocity():Length() < 50

        local thigh = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
        local calf = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]

        thigh[1] = ExpDecayAngle( thigh[1], resting and -30 or -5, 5, dt )
        thigh[2] = ExpDecayAngle( thigh[2], resting and 50 or -7, 5, dt )
        thigh[3] = ExpDecayAngle( thigh[3], resting and -5 or 0, 5, dt )

        calf[1] = ExpDecayAngle( calf[1], resting and 5 or -20, 5, dt )
        calf[2] = ExpDecayAngle( calf[2], resting and -40 or 70, 5, dt )

        return DRIVER_POSE_DATA
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 0 )
    ENT.StartupTime = 0.3
    ENT.BurnoutForce = 50
    ENT.TiltForce = 700

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -23 ) )
    end
	
	function ENT:GetGears()  
    return {
	
	 
	
        [-1] = 800,  
        [0] = 0,  
        [1] = 4.7,
        [2] = 3.8,
        [3] = 3.2,
        [4] = 2.6,
        [5] = 2.1,
		[6] = 1.5,
		
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )

        self:SetSteerConeMaxAngle( 0.7 )
        self:SetForwardTractionMax( 2400 )
        self:SetSideTractionMax( 2700 )

        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 1500 )

        self:SetTransmissionEfficiency( 0.3 )
        self:SetDifferentialRatio( 1 )
        self:SetBrakePower( 2400 )

        self:SetMaxRPM( 12000 )
        self:SetMinRPMTorque( 1800 )
        self:SetMaxRPMTorque( 2600 )

        self:CreateSeat( Vector( -17, 0, 14 ), Angle( 0, 270, -35 ), Vector( 0, 60, 0 ), true )
        self:CreateSeat( Vector( -27, 0, 15 ), Angle( 0, 270, -5 ), Vector( 0, -60, 0 ), true )

        self:CreateWheel( Vector( 40, -0, 3 ), { steerMultiplier = 1 } )  
        self:CreateWheel( Vector( -27, 0, 3 ) )  

         
         
        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end

        self:ChangeWheelRadius( 20 )
    end
end

