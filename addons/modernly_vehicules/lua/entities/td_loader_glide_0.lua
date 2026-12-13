-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td_loader_glide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"  

ENT.PrintName = "Chargeuse sur pneus"  
ENT.GlideCategory = "ModernlyRP - Engins de chantier"  
ENT.ChassisModel = "models/props_vehicles/thedivision/loaderglide.mdl"  

ENT.Author = "Exidnost"  

ENT.IconOverride = "gui/glide/td1/Loader.png"  

 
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
        TDConstruction.ThinkHydraulics( self, TDConstruction.LOADER, dt )
    end
end

if CLIENT then
    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        TDConstruction.UpdateBones( self, TDConstruction.LOADER )
    end
end


 

if CLIENT then
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"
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
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_2.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -400, 0, 60 )  
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )  
    ENT.ExhaustAlpha = 90  
    ENT.ExhaustOffsets = {  
        { pos = Vector( -98,8,65 ), angle = Angle( 10, 0, 0 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {  
        { offset = Vector( -138, 0, 2 ), angle = Angle( 0, 180, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {  
        { offset = Vector( -138, 0, 2 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {  
        { offset = Vector( 34,49,32 ) },  
        { offset = Vector( 34,-49,32 ) },  
    }

    ENT.LightSprites = {  

 
        { type = "reverse", offset = Vector( -140,31,-18 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -140,-31,-18 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
 
        { type = "brake", offset = Vector( -149,31,-14 ), dir = Vector( -1, 0, 0 ), size = 50 },
        { type = "brake", offset = Vector( -149,-31,-14 ), dir = Vector( -1, 0, 0 ), size = 50 },   
 
		{ type = "taillight", offset = Vector( -149,31,-7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40 },   
		{ type = "taillight", offset = Vector( -149,-31,-7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40},		
 
        { type = "headlight", offset = Vector( 34,49,32 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 34,-49,32 ), dir = Vector( 1, 0, 0 ), size = 40  },	
	
 
		 
		{ type = "signal_left", offset = Vector( 34,53,32 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( 34,-53,32 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },

		 
		{ type = "signal_left", offset = Vector( -149,35,-7 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -149,-35,-7 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )  
        stream:LoadPreset( "td_loaderglide" )  
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -30 ) )  
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )  
    ENT.ChassisMass = 2000  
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
		self:SetColor( Color( 210, 160, 60, 255 ) )
        self.engineBrakeTorque = 600

        self:SetSpringStrength( 1200 )  
        self:SetSpringDamper( 3000 )  

        self:SetSuspensionLength( 15 )  

        self:SetDifferentialRatio( 1.6 )  
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.7 )  
        self:SetBrakePower( 2500 )  

        self:SetMinRPM( 1000 )
        self:SetMaxRPM( 8000 )
        self:SetMinRPMTorque( 1700 )
        self:SetMaxRPMTorque( 2200 )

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



 

	 
	
        self:CreateSeat( Vector( -35,0,18 ), Angle( 0, -90, -20 ), Vector( -30.0,60,40 ), true )  
    
 
 

	 

         
        self:CreateWheel( Vector( 65,32,-20 ), {
            model = "models/props_vehicles/thedivision/loader_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.5, 1 ),
            steerMultiplier = 0.75,
        } )

         
        self:CreateWheel( Vector( 65,-32,-20 ), {
            model = "models/props_vehicles/thedivision/loader_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.5, 1 ),
            steerMultiplier = 0.75,
        } )

         
        self:CreateWheel( Vector( -64,32,-20 ), {
            model = "models/props_vehicles/thedivision/loader_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.5, 1 ),

        } )

         
        self:CreateWheel( Vector(-64,-32,-20 ), {
            model = "models/props_vehicles/thedivision/loader_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.5, 1 ),

        } )        

        self:ChangeWheelRadius( 35 )  
    end
	
end


