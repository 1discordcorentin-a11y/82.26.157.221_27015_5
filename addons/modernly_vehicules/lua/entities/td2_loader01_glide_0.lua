-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/td2_loader01_glide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chariot porte-conteneurs"
ENT.GlideCategory = "ModernlyRP - Engins de chantier"
ENT.ChassisModel = "models/props_vehicles/thedivision2/loader01glide.mdl"
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/td2/Loader.png"
ENT.CanSwitchSiren = true

 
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
        TDConstruction.ThinkHydraulics( self, TDConstruction.REACH_STACKER, dt )
    end
end

if CLIENT then
    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        TDConstruction.UpdateBones( self, TDConstruction.REACH_STACKER )
    end
end

if CLIENT then
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_2.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.SirenLoopSound = ""
    ENT.SirenInterruptSound = ""
    ENT.CameraOffset = Vector( -530, 0, 170 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 138, 0, 52 ), angle = Angle( -70, 0, 0 ), width = 45 },

    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 138, 0, 52 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.LightSprites = {
 
        { type = "brake", offset = Vector( -174,46,83 ), dir = Vector( -1, 0, 0 ), size = 60 },
        { type = "brake", offset = Vector( -174,-46,83 ), dir = Vector( -1, 0, 0 ), size = 60 },             		
 
		{ type = "taillight", offset = Vector( -174,46,83 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -174,-46,83 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
 
		 
		{ type = "signal_left", offset = Vector( -3,29.5,120 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -3,-29.5,120 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
    	 
		{ type = "signal_left", offset = Vector( -174,55.5,83 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -174,-55.5,83 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
}
    ENT.SirenLights = {
         
        { offset = Vector( -37, 25, 148 ), time = 0.25, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( -37, 25, 148 ), time = 0.5, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( -37, -25, 148 ), time = 0.25, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( -37, -25, 148 ), time = 0.5, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( 38, 49, 64 ), time = 0.25, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( 36, 49, 64 ), time = 0.5, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( 38, -49, 64 ), time = 0.25, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( 36, -49, 64 ), time = 0.5, color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "td2_loader01glide" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -20, 0, 0 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1200
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 15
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
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 700 )
        self:SetMaxRPMTorque( 1000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 7000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 3 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.20 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 2400 )
        self:SetSideTractionMin( 800 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -36,0,87 ), Angle( 0, -90, -15 ), Vector( 70.0,100,50 ), true )
		
        self:CreateWheel( Vector( 98,52,50.0 ), {
            model = "models/props_vehicles/thedivision2/loader01_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 0.5,
        } )

        self:CreateWheel( Vector( 98,-52,50.0 ), {
            model = "models/props_vehicles/thedivision2/loader01_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 0.5,
        } )

        self:CreateWheel( Vector( -126,52,50.0 ), {
            model = "models/props_vehicles/thedivision2/loader01_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = -0.5,
        } )

        self:CreateWheel( Vector(-126,-52,50.0 ), {
            model = "models/props_vehicles/thedivision2/loader01_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = -0.5,
        } )        
        self:ChangeWheelRadius( 50 )
    end
	
end


