-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/dirt_s_duke_coupe.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Duke Coupe"
ENT.GlideCategory = "ModernlyRP 9"
ENT.ChassisModel = "models/glide/dirt_s/duke_coupe/duke_coupe.mdl"
ENT.Author = "Exidnost, Codemasters"
ENT.IconOverride = "gui/dirt_s/duke_coupe.png"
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
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( 21,33,17 ), angle = Angle( 50, -35, 0 ), scale = 2 },
        { pos = Vector( 21,-33,17 ), angle = Angle( 50, 35, 0 ), scale = 2 },
        { pos = Vector( 15,34,18 ), angle = Angle( 50, -35, 0 ), scale = 2 },
        { pos = Vector( 15,-34,18 ), angle = Angle( 50, 35, 0 ), scale = 2 },
        { pos = Vector( 9,34,19 ), angle = Angle( 45, -35, 0 ), scale = 2 },
        { pos = Vector( 9,-34,19 ), angle = Angle( 45, 35, 0 ), scale = 2 },
        { pos = Vector( 5,33,19 ), angle = Angle( 40, -35, 0 ), scale = 2 },
        { pos = Vector( 5,-33,19 ), angle = Angle( 40, 35, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 27, 19, 9 ), angle = Angle( 0, 90, 0 ), width = 25 },
        { offset = Vector( 27, -19, 9 ), angle = Angle( 0, -90, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 27, 19, 9 ), angle = Angle( 0, 90, 0 ) }, 
        { offset = Vector( 27, -19, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 92,10,6 ) },
        { offset = Vector( 92,-10,6 ) },
    }

    ENT.LightSprites = {
 
		{ type = "brake", offset = Vector( -88,12,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 40 },   
		{ type = "brake", offset = Vector( -88,-12,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 40},	
 
		{ type = "taillight", offset = Vector( -88,12,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 30 },   
		{ type = "taillight", offset = Vector( -88,-12,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, spriteMaterial = Material "l4d/corona" , size = 30 },   
 
	 
        { type = "headlight", offset = Vector( 92,10,6 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material "l4d/corona" },
        { type = "headlight", offset = Vector( 92,-10,6 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material "l4d/corona"  },	
        { type = "headlight", offset = Vector( 92,0,6 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material "l4d/corona"  },	
	 
        { type = "headlight", offset = Vector( 92,10,6 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material "l4d/corona"   },
        { type = "headlight", offset = Vector( 92,-10,6 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material "l4d/corona"    },				
        { type = "headlight", offset = Vector( 92,0,6 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material "l4d/corona"    },				
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-predator_v8" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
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
        local randomSkin = math.random(0, 10)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 500 )
        self:SetSpringDamper( 1500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3800 )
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

        self:CreateSeat( Vector( -43,14,-10 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )

        self:CreateWheel( Vector( 74,37,12 ), {
            model = "models/glide/dirt_s/duke_coupe/ford_model_a_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 74,-37,12 ), {
            model = "models/glide/dirt_s/duke_coupe/ford_model_a_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -64,39,13 ), {
            model = "models/glide/dirt_s/duke_coupe/ford_model_a_wheel_2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-64,-39,13 ), {
            model = "models/glide/dirt_s/duke_coupe/ford_model_a_wheel_2.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


