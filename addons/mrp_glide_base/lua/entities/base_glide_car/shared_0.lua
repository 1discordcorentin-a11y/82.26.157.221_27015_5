-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_car/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide"

ENT.PrintName = "Glide Car"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.Editable = true

 
ENT.VehicleType = Glide.VEHICLE_TYPE.CAR

 
ENT.UneditableNWVars = {}

 
ENT.CanSwitchSiren = false

 
ENT.CanSwitchHeadlights = true

 
ENT.CanSwitchTurnSignals = true

 
ENT.IsAmphibious = false

 
 
 
 
 
ENT.MRPSteerGrip = Glide.MRP_Direction and Glide.MRP_Direction.DefaultGrip or nil

 
 
ENT.MRPDownforce = 0
 
ENT.MRPCdgDrop = 0

 
 
ENT.MRPTrailBrake = 0.4

 
 
 
 
ENT.MRPArcade = 3
ENT.MRPYawAssist = 1
ENT.MRPSlipMax = 20

DEFINE_BASECLASS( "base_glide" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

     
     
    self:NetworkVar( "Bool", "IsRedlining" )
    self:NetworkVar( "Bool", "IsHonking" )
    self:NetworkVar( "Int", "SirenState" )

    self:NetworkVar( "Int", "Gear" )
    self:NetworkVar( "Float", "Steering" )
    self:NetworkVar( "Float", "EngineRPM" )
    self:NetworkVar( "Float", "EngineThrottle" )

     
    self:NetworkVar( "Vector", "TireSmokeColor", { KeyName = "TireSmokeColor", Edit = { type = "VectorColor", order = 0, category = "#glide.editvar.wheels" } } )

    local order = 0
    local uneditable = self.UneditableNWVars

     
    local function AddFloatVar( key, min, max, category )
        order = order + 1

        local editData = Either( uneditable[key] == true or category == nil, nil, {
            KeyName = key,
            Edit = { type = "Float", order = order, min = min, max = max, category = category }
        } )

        self:NetworkVar( "Float", key, editData )
    end

    local function AddBoolVar( key, category )
        order = order + 1

        self:NetworkVar( "Bool", key, {
            KeyName = key,
            Edit = { type = "Bool", order = order, category = category }
        } )
    end

     
    AddFloatVar( "MaxSteerAngle", 10, 80, "#glide.editvar.steering" )
    AddFloatVar( "SteerConeChangeRate", 2, 20, "#glide.editvar.steering" )
    AddFloatVar( "SteerConeMaxSpeed", 100, 5000, "#glide.editvar.steering" )
    AddFloatVar( "SteerConeMaxAngle", 0.05, 0.9, "#glide.editvar.steering" )
    AddFloatVar( "CounterSteer", 0, 1, "#glide.editvar.steering" )

     
    AddBoolVar( "TurboCharged", "#glide.editvar.engine" )
    AddBoolVar( "FastTransmission", "#glide.editvar.engine" )

    AddFloatVar( "MinRPM", 500, 5000, "#glide.editvar.engine" )
    AddFloatVar( "MaxRPM", 6000, 30000, "#glide.editvar.engine" )
    AddFloatVar( "MinRPMTorque", 10, 20000, "#glide.editvar.engine" )
    AddFloatVar( "MaxRPMTorque", 10, 20000, "#glide.editvar.engine" )
    AddFloatVar( "DifferentialRatio", 0.05, 4, "#glide.editvar.engine" )
    AddFloatVar( "TransmissionEfficiency", 0.3, 1, "#glide.editvar.engine" )
    AddFloatVar( "PowerDistribution", -1, 1, "#glide.editvar.engine" )

     
    AddFloatVar( "WheelRadius", 10, 40, "#glide.editvar.wheels" )
    AddFloatVar( "BrakePower", 500, 5000, "#glide.editvar.wheels" )

    AddFloatVar( "SuspensionLength", 5, 50, "#glide.editvar.suspension" )
    AddFloatVar( "SpringStrength", 100, 5000, "#glide.editvar.suspension" )
    AddFloatVar( "SpringDamper", 100, 10000, "#glide.editvar.suspension" )

    AddFloatVar( "ForwardTractionMax", 1000, 10000, "#glide.editvar.traction" )
    AddFloatVar( "ForwardTractionBias", -1, 1, "#glide.editvar.traction" )

    AddFloatVar( "SideTractionMultiplier", 5, 100, "#glide.editvar.traction" )
    AddFloatVar( "SideTractionMaxAng", 5, 90, "#glide.editvar.traction" )
    AddFloatVar( "SideTractionMax", 100, 5000, "#glide.editvar.traction" )
    AddFloatVar( "SideTractionMin", 100, 5000, "#glide.editvar.traction" )

    if SERVER then
         
        self:NetworkVarNotify( "WheelRadius", self.OnWheelRadiusChange )

         
        self:NetworkVarNotify( "PowerDistribution", self.OnPowerDistributionChange )
    end

    if CLIENT then
         
        self:NetworkVarNotify( "Gear", self.OnGearChange )
    end
end

 
function ENT:UpdatePlayerPoseParameters( ply )
    ply:SetPlaybackRate( 1 )

    if CLIENT and ply == self:GetDriver() then
        ply:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        ply:InvalidateBoneCache()
    end

    return true
end

 
function ENT:IsReversing()
    return self:GetGear() == -1
end

if CLIENT then
    ENT.CameraOffset = Vector( -230, 0, 50 )
    ENT.CameraAngleOffset = Angle( 4, 0, 0 )

     
    ENT.StartSound = "Glide.Engine.CarStart"
    ENT.StartTailSound = "Glide.Engine.CarStartTail"
    ENT.ExhaustPopSound = "Glide.ExhaustPop.Sport"
    ENT.StartedSound = ""
    ENT.StoppedSound = "glide/engines/shut_down_1.wav"

    ENT.ExternalGearSwitchSound = "Glide.GearSwitch.External"
    ENT.InternalGearSwitchSound = "Glide.GearSwitch.Internal"
    ENT.HornSound = ")glide/horns/police_horn_1.wav"

    ENT.SirenLoopSound = ")glide/alarms/police_siren_3.wav"
    ENT.SirenLoopAltSound = ")glide/horns/police_horn_2.wav"
    ENT.SirenInterruptSound = "Glide.Wail.Interrupt"
    ENT.SirenVolume = 0.8

    ENT.TurboLoopSound = "glide/engines/turbo_spin.wav"
    ENT.TurboBlowoffSound = "glide/engines/turbo_blowoff.wav"
    ENT.TurboVolume = 0.95
    ENT.TurboBlowoffVolume = 0.3
    ENT.TurboPitch = 100

    ENT.ReverseSound = ""
    ENT.BrakeReleaseSound = ""
    ENT.BrakeSqueakSound = ""

    ENT.BrakeLoopSound = "Glide.BrakeDisk.Car"
    ENT.BrakeLoopVolume = 0.6

     
    ENT.ExhaustOffsets = {}
    ENT.ExhaustAlpha = 50

     
    ENT.EngineSmokeStrips = {}

     
    ENT.EngineSmokeMaxZVel = 100

     
    ENT.SirenCycle = 0.8

     
     
     
     
     
     
    ENT.SirenLights = {}

     
     
    function ENT:OnCreateEngineStream( _stream ) end

     
     
    function ENT:OnUpdateAnimations()
        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end
end

if SERVER then
    ENT.CollisionParticleSize = 0.9
    ENT.AngularDrag = Vector( -0.5, -0.5, -3 )  

     
    ENT.StartupTime = 0.6

     
    ENT.BurnoutForce = 25

     
    ENT.UnflipForce = 6

     
    ENT.AirControlForce = Vector( 0.8, 0.3, 0.2 )  

     
    ENT.AirMaxAngularVelocity = Vector( 150, 200, 150 )  

     
    ENT.SuspensionLandFromFall = "Glide.OnLand.Car"

     
     
    function ENT:GetAirInputs()
        return self:GetInputFloat( 1, "steer" ), self:GetInputFloat( 1, "lean_pitch" ), 0
    end

     
     
     
    function ENT:GetGears()
        return {
            [-1] = 2.5,  
            [0] = 0,  
            [1] = 2.8,
            [2] = 1.7,
            [3] = 1.2,
            [4] = 0.9,
            [5] = 0.75,
            [6] = 0.7
        }
    end

     
    function ENT:GetInputGroups( seatIndex )
        return seatIndex > 1 and { "general_controls" } or { "general_controls", "land_controls" }
    end

     
    ENT.DuplicatorNetworkVariables = {
        HeadlightColor = true,
        TireSmokeColor = true,
        WheelRadius = true,

        MaxSteerAngle = true,
        SteerConeChangeRate = true,
        SteerConeMaxSpeed = true,
        SteerConeMaxAngle = true,
        CounterSteer = true,

        BrakePower = true,
        SuspensionLength = true,
        SpringStrength = true,
        SpringDamper = true,

        ForwardTractionMax = true,
        ForwardTractionBias = true,

        SideTractionMultiplier = true,
        SideTractionMaxAng = true,
        SideTractionMin = true,
        SideTractionMax = true,

        MinRPM = true,
        MaxRPM = true,
        MinRPMTorque = true,
        MaxRPMTorque = true,
        DifferentialRatio = true,
        TransmissionEfficiency = true,
        PowerDistribution = true,

        TurboCharged = true,
        FastTransmission = true
    }
end

