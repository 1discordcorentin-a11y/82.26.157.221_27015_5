-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_plane/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide_aircraft"

ENT.PrintName = "Glide Plane"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true

 
ENT.VehicleType = Glide.VEHICLE_TYPE.PLANE

 
ENT.PropOffset = Vector()

DEFINE_BASECLASS( "base_glide_aircraft" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "Throttle" )
    self:NetworkVar( "Float", "ExtraPitch" )

    self:NetworkVar( "Float", "Elevator" )
    self:NetworkVar( "Float", "Rudder" )
    self:NetworkVar( "Float", "Aileron" )

    self:NetworkVar( "Bool", "IsStalling" )
end

if CLIENT then
     
    ENT.StartSound = "glide/aircraft/start_3.wav"

     
    ENT.DistantSoundPath = "glide/aircraft/distant_stunt.wav"
    ENT.DistantSoundLevel = 120

     
    ENT.PropSoundPath = "glide/aircraft/prop_stunt.wav"
    ENT.PropSoundLevel = 80
    ENT.PropSoundVolume = 0.7
    ENT.PropSoundMinPitch = 62
    ENT.PropSoundMaxPitch = 105

     
    ENT.EngineSoundPath = "glide/aircraft/engine_velum.wav"
    ENT.EngineSoundLevel = 80
    ENT.EngineSoundVolume = 0.6
    ENT.EngineSoundMinPitch = 165
    ENT.EngineSoundMaxPitch = 190

    ENT.ExhaustSoundPath = "glide/aircraft/exhaust_stunt.wav"
    ENT.ExhaustSoundLevel = 80
    ENT.ExhaustSoundVolume = 0.7
    ENT.ExhaustSoundMinPitch = 100
    ENT.ExhaustSoundMaxPitch = 115

    ENT.ThrustSound = ""
    ENT.ThrustSoundLevel = 90
    ENT.ThrustSoundLowVolume = 0.4
    ENT.ThrustSoundHighVolume = 0.7
    ENT.ThrustSoundMinPitch = 80
    ENT.ThrustSoundMaxPitch = 90

     
    ENT.EngineRattleSound = "glide/aircraft/rattle.wav"

     
    ENT.StallHornSound = "glide/ui/stall_beep.wav"
    ENT.StallHornVolume = 1.0
end

if SERVER then
    ENT.AngularDrag = Vector( -2, -2, -10 )  
    ENT.DamagedEngineSound = "Glide.Damaged.AircraftEngineBreakdown"
    ENT.DamagedEngineVolume = 1.0
    ENT.CollisionDamageMultiplier = 7

     
    ENT.PropRadius = 50

     
     
    ENT.PropModel = ""
    ENT.PropFastModel = ""   

     
    ENT.MaxSteerAngle = 40
    ENT.SteerConeMaxSpeed = 800
    ENT.ReverseTorque = 1000
    ENT.MaxReverseSpeed = -300

     
    ENT.PlaneParams = {
         
         
        liftAngularDrag = Vector( -5, -10, -3 ),  
        liftForwardDrag = 0.1,
        liftSideDrag = 3,

        liftFactor = 0.15,        
        maxSpeed = 1800,         
        liftSpeed = 1600,        
        controlSpeed = 1200,     

        engineForce = 200,
        alignForce = 300,

        pitchForce = 1000,
        yawForce = 500,
        rollForce = 1200
    }
end

