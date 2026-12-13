-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td_truck3_glide.lua
AddCSLuaFile()

 
 
 
 

ENT.Type = "anim"
ENT.Base = "base_glide_car"

ENT.PrintName = "Fourgon de livraison"
ENT.GlideCategory = "Rockford - Services"
ENT.ChassisModel = "models/props_vehicles/thedivision/truck03glide.mdl"

ENT.Author = "Exidnost"

ENT.IconOverride = "gui/glide/td1/truck 3.png"
 

if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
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
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -350, 0, 40 )  
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )  
    ENT.ExhaustAlpha = 40  
    ENT.ExhaustOffsets = {  
        { pos = Vector( -100,-40,-30 ), angle = Angle( -30, 70, 0 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {  
        { offset = Vector( 142, 0, -3 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {  
        { offset = Vector( 142, 0, -3 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {  
        { offset = Vector( 130,38,4 ) },  
        { offset = Vector( 130,-38,4 ) },  
    }

    ENT.LightSprites = {  

 
        { type = "reverse", offset = Vector( -132,24,-14 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -132,-24,-14 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
 
        { type = "brake", offset = Vector( -137,35,8 ), dir = Vector( -1, 0, 0 ), size = 50 },
        { type = "brake", offset = Vector( -137,-35,8 ), dir = Vector( -1, 0, 0 ), size = 50 },   
        { type = "brake", offset = Vector( -132,18,-14 ), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -132,-18,-14 ), dir = Vector( -1, 0, 0 ), size = 20 },   
 
		{ type = "taillight", offset = Vector( -137,35,34 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40 },   
		{ type = "taillight", offset = Vector( -137,-35,34 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40},		
 
        { type = "headlight", offset = Vector( 130,38,4 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 130,-38,4 ), dir = Vector( 1, 0, 0 ), size = 40  },	
	
 
		 
		{ type = "signal_left", offset = Vector( 130,40,-2.3 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( 130,-40,-2.3 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
		{ type = "signal_left", offset = Vector( 142,35,-14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( 142,-35,-14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },

		 
		{ type = "signal_left", offset = Vector( -137,35,46 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -137,-35,46 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
		{ type = "signal_left", offset = Vector( -137,35,21 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -137,-35,21 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )  
        stream:LoadPreset( "td_truck3glide" )  
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )  
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )  
    ENT.ChassisMass = 1400  
    ENT.IsHeavyVehicle = true  
    ENT.BurnoutForce = 10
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
		self:SetColor( Color( 255, 255, 255, 255 ) )
		 
		 
		if ( self:SkinCount() or 1 ) > 1 then self:SetSkin( 1 ) end
        self.engineBrakeTorque = 600

        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )

        self:SetSuspensionLength( 15 )

        self:SetDifferentialRatio( 1.9 )
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.9 ) 
        self:SetBrakePower( 2500 ) 

        self:SetMinRPMTorque( 1200 )
        self:SetMaxRPMTorque( 1600 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 ) 
        self:SetSteerConeChangeRate( 6 ) 
        self:SetSteerConeMaxSpeed( 1000 ) 
        self:SetSteerConeMaxAngle( 0.20 ) 
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3000 ) 
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false ) 
		self:SetFastTransmission( false ) 



 

	 
	
        self:CreateSeat( Vector( 43,25,1 ), Angle( 0, -90, 0 ), Vector( 70.0,90,50 ), true )  
		
        self:CreateSeat( Vector( 62, -32, 2 ), Angle( 0, -90, 18 ), Vector( 70.0,-90,50 ), true )       
        self:CreateSeat( Vector( 62, -10, 2 ), Angle( 0, -90, 18 ), Vector( 70.0,-90,50 ), true )   
 

	 

         
        self:CreateWheel( Vector( 107,41,-10 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = 1,
        } )

         
        self:CreateWheel( Vector( 107,-41,-10 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = 1,
        } )

         
        self:CreateWheel( Vector( -68,41,-10 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )

         
        self:CreateWheel( Vector(-68,-41,-10 ), {
            model = "models/props_vehicles/thedivision/vehicle_heavywheel_03a.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),

        } )        

        self:ChangeWheelRadius( 18 )  
    end
	
end


