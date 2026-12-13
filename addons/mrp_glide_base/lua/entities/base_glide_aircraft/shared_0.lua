-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_aircraft/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide"

ENT.PrintName = "Glide Aircraft"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true
ENT.VJ_ID_Aircraft = true

DEFINE_BASECLASS( "base_glide" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "Power" )
    self:SetPower( 0 )
end

 
function ENT:GetPlayerSitSequence( _seatIndex )
    return "sit"
end

if CLIENT then
    ENT.MaxFeaturesDistance = 10000

     
    ENT.ExhaustPositions = {}

     
     
     
     
     
     
     
     
    ENT.StrobeLights = {}

    ENT.StrobeLightRadius = 80
    ENT.StrobeLightSpriteSize = 30

    ENT.StrobeLightColors = {
        Color( 255, 255, 255 ),
        Color( 255, 0, 0 ),
        Color( 0, 255, 0 )
    }

     
     
     
     
     
     
     
    ENT.RotorBeatInterval = nil

     
    function ENT:GetCameraType( _seatIndex )
        return 2  
    end
end

if SERVER then
    ENT.IsHeavyVehicle = true
    ENT.ExplosionRadius = 700
    ENT.SuspensionHeavySound = "Glide.Suspension.CompressBike"

    ENT.CollisionDamageMultiplier = 4

     
    ENT.DamagedEngineSound = "Glide.Damaged.GearGrind"
    ENT.DamagedEngineVolume = 0.4

     
    ENT.HasLandingGear = false

     
     
     
     
     
    ENT.CountermeasureCount = 0

     
     
    ENT.CanExplode = true

     
    ENT.CountermeasureCooldown = 8

     
    ENT.LandingGearAnims = {
        [0] = "gear_down",
        [1] = "move_gear_up",
        [2] = "gear_up",
        [3] = "move_gear_down"
    }

     
    ENT.LandingGearSounds = {
         
        [0] = { "", 1.0, 100 },
        [1] = { "glide/aircraft/gear_down.wav", 0.65, 100 },
        [2] = { "physics/metal/metal_barrel_impact_soft4.wav", 0.5, 100 },
        [3] = { "glide/aircraft/gear_down.wav", 0.65, 90 }
    }

     
    function ENT:GetInputGroups( seatIndex )
        return seatIndex > 1 and { "general_controls" } or { "general_controls", "aircraft_controls" }
    end

     
    function ENT:OnLandingGearStateChange( _state ) end

    function ENT:ShouldRotorsSpinFast()
        return self:GetPower() > 0.65
    end

    function ENT:RotorStartSpinningFast( rotor )
        rotor:SetModel( rotor.modelFast == "" and rotor.modelSlow or rotor.modelFast )
    end

    function ENT:RotorStopSpinningFast( rotor )
        rotor:SetModel( rotor.modelSlow )
    end
end

