-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_boat/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide"

ENT.PrintName = "Glide Boat"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true

 
ENT.VehicleType = Glide.VEHICLE_TYPE.BOAT
ENT.CanSwitchHeadlights = true

DEFINE_BASECLASS( "base_glide" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "Steering" )
    self:NetworkVar( "Float", "EngineThrottle" )
    self:NetworkVar( "Float", "EnginePower" )
    self:NetworkVar( "Bool", "IsHonking" )
end

 
function ENT:UpdatePlayerPoseParameters( ply )
    ply:SetPlaybackRate( 1 )

    if CLIENT and ply == self:GetDriver() then
        ply:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        ply:InvalidateBoneCache()
    end

    return true
end

if CLIENT then
     
    ENT.StartSound = "Glide.Engine.BikeStart2"
    ENT.StartTailSound = "Glide.Engine.CarStartTail"
    ENT.StartedSound = ""
    ENT.StoppedSound = "glide/engines/shut_down_1.wav"
    ENT.HornSound = "glide/horns/car_horn_med_8.wav"

     
    function ENT:GetCameraType( _seatIndex )
        return 0  
    end

    function ENT:AllowFirstPersonMuffledSound( _seatIndex )
        return false
    end

    function ENT:AllowWindSound( _seatIndex )
        return true, 0.8
    end

     
    ENT.EngineSmokeStrips = {}
    ENT.EngineSmokeMaxZVel = 40

     
     
    function ENT:OnUpdateAnimations()
        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

     
     
    function ENT:OnCreateEngineStream( _stream ) end
end

if SERVER then
    ENT.ChassisMass = 1000
    ENT.CollisionDamageMultiplier = 0.4
    ENT.SoftCollisionSound = "Glide.Collision.BoatHard"

     
    ENT.SlowWaterSinkingBuoyancy = 0

     
    ENT.StartupTime = 0.9

     
    function ENT:GetInputGroups( seatIndex )
        return seatIndex > 1 and { "general_controls" } or { "general_controls", "land_controls" }
    end
end

