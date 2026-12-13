-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/dirt_s_zenden_cup.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Zenden Cup"
ENT.GlideCategory = "ModernlyRP 9"
ENT.ChassisModel = "models/glide/dirt_s/zenden_cup/zenden_cup.mdl"
ENT.Author = "Exidnost, Codemasters"
ENT.IconOverride = "gui/dirt_s/zenden_cup.png"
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
    ENT.CameraOffset = Vector( -250, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -93,13,-6 ), angle = Angle( 0, 90, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 75, 0, 4 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 75, 0, 4 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 64,29,7 ) },
        { offset = Vector( 64,-29,7 ) },
    }

    ENT.LightSprites = {
 
        { type = "brake", offset = Vector( -50,17,30 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "l4d/corona" ) },
        { type = "brake", offset = Vector( -50,-17,30 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "l4d/corona" ) },             		
        { type = "brake", offset = Vector( -50,0,30 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "l4d/corona" ) },             		
 
		{ type = "taillight", offset = Vector( -50,17,30 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "l4d/corona" ) },   
		{ type = "taillight", offset = Vector( -50,-17,30 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "l4d/corona" ) },	
		{ type = "taillight", offset = Vector( -50,0,30 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "l4d/corona" ) },	
 
	 
        { type = "headlight", offset = Vector( 64,29,7 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "l4d/corona" ) },
        { type = "headlight", offset = Vector( 64,-29,7 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "l4d/corona" )  },	
        { type = "headlight", offset = Vector( 69,23,5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "l4d/corona" ) },
        { type = "headlight", offset = Vector( 69,-23,5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "l4d/corona" )  },	
	 
        { type = "headlight", offset = Vector( 64,29,7 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "l4d/corona" )  },
        { type = "headlight", offset = Vector( 64,-29,7 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "l4d/corona" )   },				
        { type = "headlight", offset = Vector( 69,23,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "l4d/corona" )  },
        { type = "headlight", offset = Vector( 69,-23,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "l4d/corona" )   },				
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-rotary" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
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
            [1] = 1.5,
            [2] = 1.0,
            [3] = 0.6,
            [4] = 0.45,
            [5] = 0.3,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
        local randomSkin = math.random(0, 11)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 3000 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12500 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.4 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -29,15.5,-11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )

        self:CreateWheel( Vector( 45,37,5 ), {
            model = "models/glide/dirt_s/zenden_cup/zenden_cup_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 45,-37,5 ), {
            model = "models/glide/dirt_s/zenden_cup/zenden_cup_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -68,37,5 ), {
            model = "models/glide/dirt_s/zenden_cup/zenden_cup_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector(-68,-37,5 ), {
            model = "models/glide/dirt_s/zenden_cup/zenden_cup_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end


