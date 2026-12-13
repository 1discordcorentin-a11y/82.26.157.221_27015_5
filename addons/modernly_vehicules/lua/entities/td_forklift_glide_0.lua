-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td_forklift_glide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"  

ENT.PrintName = "Chariot élévateur"  
ENT.GlideCategory = "ModernlyRP - Engins de chantier"  
ENT.ChassisModel = "models/props_vehicles/thedivision/forkliftglide.mdl"  

ENT.Author = "Exidnost"  

ENT.IconOverride = "gui/glide/td1/Forklift.png"  

 
 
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
        TDConstruction.ThinkHydraulics( self, TDConstruction.FORKLIFT, dt )
    end
end

if CLIENT then
    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        TDConstruction.UpdateBones( self, TDConstruction.FORKLIFT )
    end
end


 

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
    ENT.CameraOffset = Vector( -250, 0, 20 )  
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )  
    ENT.ExhaustAlpha = 10  
    ENT.ExhaustOffsets = {  
        { pos = Vector( -54,7,-20 ), scale = 2 },
        { pos = Vector( -54,-7,-20 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {  
        { offset = Vector( -48, 0, -8 ), angle = Angle( -20, 180, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {  
        { offset = Vector( 107, 0, -2 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {  
        { offset = Vector( 20,27,37 ) },  
        { offset = Vector( 20,-27,37 ) },  
    }

    ENT.LightSprites = {  

 
        { type = "brake", offset = Vector( -27,16,45.5 ), dir = Vector( -1, 0, 0 ), size = 50 },
        { type = "brake", offset = Vector( -27,-16,45.5 ), dir = Vector( -1, 0, 0 ), size = 50 },       

 
		{ type = "taillight", offset = Vector( -27,16,45.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40 },   
		{ type = "taillight", offset = Vector( -27,-16, 45.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40},

 
        { type = "headlight", offset = Vector( 20,27,37 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 20,-27,37 ), dir = Vector( 1, 0, 0 ), size = 40  },	

   }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )  
        stream:LoadPreset( "td_forkliftglide" )  
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -30 ) )  
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )  
    ENT.ChassisMass = 1000  
    ENT.IsHeavyVehicle = false  
    ENT.BurnoutForce = 10
    ENT.UnflipForce = 50  

     
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )  

     
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )  

    function ENT:GetGears()  
        return {
		
		 
		
            [-1] = 2,  
            [0] = 0,  
            [1] = 1.6,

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
        self:SetPowerDistribution( 0.9 )  
        self:SetBrakePower( 2500 )  

        self:SetMinRPMTorque( 1600 )
        self:SetMaxRPMTorque( 1900 )  
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 4000 )  

        self:SetMaxSteerAngle( 35 )  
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



 

	 
        self:CreateSeat( Vector( -23,0,0 ), Angle( 0, -90, -20 ), Vector( -0,60,50 ), true )  
 

	 

         
        self:CreateWheel( Vector( -41,24,-19.0 ), {
            model = "models/props_vehicles/thedivision/forklift_wheel_small.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = -1,
           useModelSize = true,
        } )

         
        self:CreateWheel( Vector( -41,-24,-19.0 ), {
            model = "models/props_vehicles/thedivision/forklift_wheel_small.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
            steerMultiplier = -1,
           useModelSize = true,
        } )

         
        self:CreateWheel( Vector( 33,24,-16.0 ), {
            model = "models/props_vehicles/thedivision/forklift_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
           useModelSize = true,
        } )

         
        self:CreateWheel( Vector(33,-24,-16.0 ), {
            model = "models/props_vehicles/thedivision/forklift_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.35, 1 ),
           useModelSize = true,
        } )        


    end
	
end


