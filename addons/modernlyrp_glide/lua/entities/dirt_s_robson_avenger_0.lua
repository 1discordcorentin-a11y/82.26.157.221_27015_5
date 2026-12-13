-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/dirt_s_robson_avenger.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Robson Avenger"
ENT.GlideCategory = "ModernlyRP 9"
ENT.ChassisModel = "models/glide/dirt_s/robson_avenger/robson_avenger.mdl"
ENT.Author = "Exidnost, Codemasters"
ENT.IconOverride = "gui/dirt_s/robson_avenger.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -5, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 5, -50, 0 ),	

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
    ENT.CameraOffset = Vector( -240, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( 13,31,1 ), angle = Angle( -5, -10, 0 ), scale = 2 },
        { pos = Vector( 13,-31,1 ), angle = Angle( -5, 10, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 71, 0, 8 ), angle = Angle( -20, 0, 0 ), width = 15 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 71, 0, 8 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 61,18,5 ) },
        { offset = Vector( 61,-18,5 ) },
    }

    ENT.LightSprites = {
 
		{ type = "brake", offset = Vector( -78,17,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 50 },   
		{ type = "brake", offset = Vector( -78,-17,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 50},	
 
		{ type = "taillight", offset = Vector( -78,17,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 50 },   
		{ type = "taillight", offset = Vector( -78,-17,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 50 },   
 
	 
        { type = "headlight", offset = Vector( 61,18,5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material "l4d/corona" },
        { type = "headlight", offset = Vector( 61,-18,5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material "l4d/corona"  },	
	 
        { type = "headlight", offset = Vector( 61,18,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material "l4d/corona"   },
        { type = "headlight", offset = Vector( 61,-18,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material "l4d/corona"    },				
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "wolfsbane" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.5,
            [0] = 0,
            [1] = 1.8,
            [2] = 1.0,
            [3] = 0.6,
            [4] = 0.3,
            [5] = 0.2,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 11)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 500 )
        self:SetSpringDamper( 1000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 2200 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 600 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -30,12,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )

        self:CreateSeat( Vector( -16, -12, -3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector( 58,30,0 ), {
            model = "models/glide/dirt_s/robson_avenger/robson_avenger_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 58,-30,0 ), {
            model = "models/glide/dirt_s/robson_avenger/robson_avenger_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -55.5,34,2 ), {
            model = "models/glide/dirt_s/robson_avenger/robson_avenger_wheel_2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-55.5,-34,2 ), {
            model = "models/glide/dirt_s/robson_avenger/robson_avenger_wheel_2.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


