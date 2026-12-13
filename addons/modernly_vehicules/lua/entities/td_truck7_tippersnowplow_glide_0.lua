-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td_truck7_tippersnowplow_glide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"  

ENT.PrintName = "Camion-benne chasse-neige"  
ENT.GlideCategory = "ModernlyRP - Engins de chantier"  
ENT.ChassisModel = "models/props_vehicles/thedivision/truck07_tippersnowplowglide.mdl"  

ENT.Author = "Exidnost"  

ENT.IconOverride = "gui/glide/td1/Truck 7 Tipper Snow Plow.png"  

 
DEFINE_BASECLASS( "base_glide_car" )

function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "ArmAngle" )
    self:NetworkVar( "Float", "ToolValue" )
end

if SERVER then
    function ENT:GetInputGroups( seatIndex )
        if seatIndex > 1 then return { "general_controls" } end
        return { "general_controls", "land_controls", "td_construction_controls" }
    end

    function ENT:OnPostThink( dt, selfTbl )
        BaseClass.OnPostThink( self, dt, selfTbl )
        TDConstruction.ThinkHydraulics( self, TDConstruction.TIPPER_TD1, dt )
    end
end

if CLIENT then
    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        TDConstruction.UpdateBones( self, TDConstruction.TIPPER_TD1 )
    end
end


 

if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -5, -80, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 5, -80, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 50, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 50, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_2.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -500, 0, 80 )  
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )  
    ENT.ExhaustAlpha = 50  
    ENT.ExhaustOffsets = {  
        { pos = Vector( 58,48,90 ), angle = Angle( 30, -40, 0 ), scale = 2 },
        { pos = Vector( 58,-48,90 ), angle = Angle( 30, 40, 0 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {  
        { offset = Vector( 188, 0, 10 ), angle = Angle( -20, 0, 0 ), width = 45 },
        { offset = Vector( 188, 0, -3 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {  
        { offset = Vector( 180, 0, -3 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {  
        { offset = Vector( 189,44,-3 ) },  
        { offset = Vector( 189,-44,-3 ) },  
    }

    ENT.LightSprites = {  
 
        { type = "reverse", offset = Vector( -182,31.5,-30.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -182,-31.5,-30.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
 
        { type = "brake", offset = Vector( -182,35,-30.5 ), dir = Vector( -1, 0, 0 ), size = 50 },
        { type = "brake", offset = Vector( -182,-35,-30.5 ), dir = Vector( -1, 0, 0 ), size = 50 },   
 
		{ type = "taillight", offset = Vector( -182,43,-30.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40 },   
		{ type = "taillight", offset = Vector( -182,-43,-30.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40},		
 
        { type = "headlight", offset = Vector( 189,35,-3 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 189,-35,-3 ), dir = Vector( 1, 0, 0 ), size = 40  },	
        { type = "headlight", offset = Vector( 189,44,-3 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 189,-44,-3 ), dir = Vector( 1, 0, 0 ), size = 40  },	
 
		 
		{ type = "signal_left", offset = Vector( 190,51,0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( 190,-51,0 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },

		 
		{ type = "signal_left", offset = Vector( -182,39.5,-30.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -182,-39.5,-30.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )  
        stream:LoadPreset( "td_truck7glide" )  
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )  
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )  
    ENT.ChassisMass = 1500  
    ENT.IsHeavyVehicle = true  
    ENT.BurnoutForce = 5
    ENT.UnflipForce = 50  

     
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )  

     
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )  

    function ENT:GetGears()  
        return {
		
		 
		
            [-1] = 2,  
            [0] = 0,  
            [1] = 1.6,
            [2] = 1.15,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.9,
            [6] = 0.85
        }
    end
	
    function ENT:CreateFeatures()
		self:SetColor( Color( 220, 80, 30, 255 ) )
        self.engineBrakeTorque = 600

        self:SetSpringStrength( 800 )  
        self:SetSpringDamper( 3000 )  

        self:SetSuspensionLength( 15 )  

        self:SetDifferentialRatio( 1.9 )  
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.9 )  
        self:SetBrakePower( 2500 )  

        self:SetMinRPMTorque( 1600 )
        self:SetMaxRPMTorque( 2600 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 20000 ) 

        self:SetMaxSteerAngle( 45 )  
        self:SetSteerConeChangeRate( 6 )  
        self:SetSteerConeMaxSpeed( 1000 )  
        self:SetSteerConeMaxAngle( 0.20 )  
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 2600 )  
        self:SetSideTractionMultiplier( 20 )  
        self:SetSideTractionMaxAng( 25 )  
        self:SetSideTractionMax( 2400 )  
        self:SetSideTractionMin( 800 )  
		
		self:SetTurboCharged( false )  
		self:SetFastTransmission( false ) 



 

	 
	
        self:CreateSeat( Vector( 67,17,8 ), Angle( 0, -90, 0 ), Vector( 80.0,90,0 ), true )  
		
        self:CreateSeat( Vector( 82, -16, 9 ), Angle( 0, -90, 18 ), Vector( 80.0,-90,0 ), true )       
 
 

	 

         
        self:CreateWheel( Vector( 160,46,-21 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = 1,
        } )

         
        self:CreateWheel( Vector( 160,-46,-21 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = 1,
        } )

         
        self:CreateWheel( Vector( -98,48,-21), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )

         
        self:CreateWheel( Vector(-98,-48,-21 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )     
		
         
        self:CreateWheel( Vector( -150,48,-21 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )

         
        self:CreateWheel( Vector(-150,-48,-21 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )      
        self:ChangeWheelRadius( 23 )  
    end
	
end


