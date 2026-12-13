-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Glide Base Vehicle"
ENT.Author = "ModernlyRP"  
ENT.Purpose = "Se déplacer"
ENT.Instructions = ( "Visez-le, puis appuyez sur %s pour monter" ):format( CLIENT and MRP and MRP.Keys and MRP.Keys.Bind( "+use" ) or "E" )
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.VJ_ID_Destructible = true
ENT.VJ_ID_Vehicle = true

 
ENT.IsGlideVehicle = true
ENT.VehicleType = Glide.VEHICLE_TYPE.UNDEFINED

 
ENT.MaxChassisHealth = 1000

 
ENT.CanSwitchHeadlights = false

 
ENT.CanSwitchTurnSignals = false

 
ENT.TurnSignalCycle = 0.8










function ENT:SetupDataTables()
     
     
     
    self:NetworkVar( "Entity", "Driver" )
    self:NetworkVar( "Int", "EngineState" )
    self:NetworkVar( "Bool", "IsEngineOnFire" )
    self:NetworkVar( "Bool", "IsLocked" )

    self:NetworkVar( "Int", "LockOnState" )
    self:NetworkVar( "Entity", "LockOnTarget" )

    self:NetworkVar( "Float", "ChassisHealth" )
    self:NetworkVar( "Float", "EngineHealth" )

    self:NetworkVar( "Float", "BrakeValue" )
    self:NetworkVar( "Int", "HeadlightState" )
    self:NetworkVar( "Int", "TurnSignalState" )
    self:NetworkVar( "Int", "ConnectedReceptacleCount" )

    





    self:NetworkVar( "Int", "WaterState" )

    if CLIENT then
        self:NetworkVarNotify( "WaterState", self.OnWaterStateChange )
    end

     
    local editData = nil

    if self.CanSwitchHeadlights then
        editData = { KeyName = "HeadlightColor", Edit = { type = "VectorColor", order = 0, category = "#glide.settings" } }
    end

    self:NetworkVar( "Vector", "HeadlightColor", editData )

     
    self:SetDriver( NULL )
    self:SetEngineState( 0 )
    self:SetIsEngineOnFire( false )

    self:SetLockOnState( 0 )
    self:SetLockOnTarget( NULL )

    self:SetBrakeValue( 0 )
    self:SetHeadlightState( 0 )
    self:SetTurnSignalState( 0 )

     
    self:NetworkVarNotify( "EngineState", self.OnEngineStateChange )

    if CLIENT then
         
        self:NetworkVarNotify( "LockOnState", self.OnLockOnStateChange )

         
        self:NetworkVarNotify( "HeadlightColor", self.OnHeadlightColorChange )
    end
end

function ENT:GravGunPickupAllowed( _ply )
    return false
end

do
    local gravGunPuntCvar = GetConVar( "glide_allow_gravity_gun_punt" )

    function ENT:GravGunPunt( _ply )
        return gravGunPuntCvar:GetBool()
    end
end

 
function ENT:IsEngineOn()
    return self:GetEngineState() > 1
end

 
 
function ENT:IsReversing()
    return false
end

 
 
function ENT:IsBraking()
    return self:GetBrakeValue() > 0.1
end

 
function ENT:OnPostInitialize() end
function ENT:OnEntityReload() end
function ENT:OnTurnOn() end
function ENT:OnTurnOff() end
function ENT:UpdatePlayerPoseParameters( _ply ) return false end

function ENT:GetPlayerSitSequence( seatIndex )
     
     
    return seatIndex > 1 and "sit" or "drive_jeep"
end

function ENT:GetFirstPersonOffset( _seatIndex, localEyePos )
    localEyePos[1] = localEyePos[1] + 10
    localEyePos[3] = localEyePos[3] + 5

    return localEyePos
end

if CLIENT then
    ENT.Spawnable = false  

     
    ENT.CameraOffset = Vector( -200, 0, 50 )
    ENT.CameraCenterOffset = Vector( 0, 0, 0 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )

     
     
    ENT.CameraTrailerDistanceMultiplier = 0.3

     
    ENT.CameraTrailerOffset = Vector( -150, 0, 10 )  

     
     
     
     
     
     
    ENT.MaxFeaturesDistance = 3000

     
    ENT.StartSound = ""
    ENT.StartTailSound = ""

     
     
     
     
     
    ENT.EngineFireOffsets = {}

     
    ENT.WheelSkidmarkScale = 0.5

     
    ENT.LightSprites = {}

     
    ENT.Headlights = {}

     
    ENT.TurnSignalPitch = 90
    ENT.TurnSignalVolume = 0.75
    ENT.TurnSignalTickOnSound = ")glide/headlights_on.wav"
    ENT.TurnSignalTickOffSound = ")glide/headlights_off.wav"

    



    ENT.FallOnWaterSound = "Glide.Collision.BoatLandOnWater"

    ENT.WaterSideSlideLoop = ")ambient/levels/canals/dam_water_loop2.wav"
    ENT.WaterSideSlideVolume = 0.8
    ENT.WaterSideSlidePitch = 255

    ENT.FastWaterLoop = "vehicles/airboat/pontoon_fast_water_loop1.wav"
    ENT.FastWaterPitch = 110
    ENT.FastWaterVolume = 0.5

    ENT.CalmWaterLoop = ")vehicles/airboat/pontoon_stopped_water_loop1.wav"
    ENT.CalmWaterPitch = 100
    ENT.CalmWaterVolume = 0.9

     
     
    ENT.PropellerPositions = {}

     
     
    ENT.WaterParticlesScale = 1

     
    function ENT:ShouldActivateSounds() return true end
    function ENT:OnActivateSounds() end
    function ENT:OnDeactivateSounds() end
    function ENT:OnUpdateSounds() end
    function ENT:OnUpdateAnimations() end

    function ENT:OnLocalPlayerEnter( _seatIndex ) end
    function ENT:OnLocalPlayerExit() end

    function ENT:OnActivateMisc() end
    function ENT:OnDeactivateMisc() end
    function ENT:OnUpdateMisc() end
    function ENT:OnUpdateParticles() end
    function ENT:OnActivateWheel( _wheel, _index ) end

    function ENT:GetSeatBoneManipulations( _seatIndex ) end
    function ENT:AllowFirstPersonMuffledSound( _seatIndex ) return true end
    function ENT:AllowWindSound( _seatIndex ) return false, 0 end

    function ENT:GetCameraType( _seatIndex )
        return 0  
    end

     
     
     
     
    function ENT:OverrideWheelSound( _soundType, _surfaceType )
        return nil
    end
end

if SERVER then
    ENT.Spawnable = true  

     
    ENT.DuplicatorNetworkVariables = {}

     
    ENT.ChassisMass = 700
    ENT.ChassisModel = "models/props_phx/construct/metal_plate1.mdl"
    ENT.AngularDrag = Vector( -0.1, -0.1, -3 )  

     
    ENT.SpawnPositionOffset = Vector( 0, 0, 10 )
    ENT.SpawnAngleOffset = Angle( 0, 90, 0 )

     
    ENT.BulletDamageMultiplier = 1.0
    ENT.BlastDamageMultiplier = 5
    ENT.CollisionDamageMultiplier = 0.5

    ENT.SoftCollisionSound = "Glide.Collision.VehicleHard"
    ENT.HardCollisionSound = "Glide.Collision.VehicleSoft"

     
    ENT.EngineDamageMultiplier = 1.3

     
    ENT.BlastForceMultiplier = 0.01

     
    ENT.ChassisFireDamageMultiplier = 0.01

     
     
     
    ENT.LockOnThreshold = 0.95

     
    ENT.LockOnMaxDistance = 20000

     
    ENT.IsHeavyVehicle = false

     
    ENT.CanCatchOnFire = true

     
    ENT.CollisionParticleSize = 1

     
    ENT.FallOnCollision = false

     
    ENT.FallWhileUnderWater = false

     
     
    ENT.SlowWaterSinkingBuoyancy = 600

     
    ENT.ExplosionRadius = 500

     
     
     
     
    ENT.MRPBulletDamage = 1
    ENT.MRPOccupantDamage = 1
     
     
    ENT.MRPCrashResist = 1

     
    ENT.ExplosionGibs = {}

     
     
     
     
     
    ENT.CanExplode = false

     
    ENT.SuspensionHeavySound = "Glide.Suspension.CompressHeavy"
    ENT.SuspensionDownSound = "Glide.Suspension.Down"
    ENT.SuspensionUpSound = "Glide.Suspension.Up"

     
    ENT.LightBodygroups = {}

    














    ENT.Sockets = {}

    




     
     
    ENT.BuoyancyPointsZOffset = 5

     
     
    ENT.BuoyancyPointsXSpacing = 0.6

     
     
    ENT.BuoyancyPointsYSpacing = 0.6

     
    ENT.BoatParams = {
        waterLinearDrag = Vector( 0.2, 1.5, 0.02 ),  
        waterAngularDrag = Vector( -5, -20, -15 ),  

        buoyancy = 6,            
        buoyancyDepth = 30,      

        turbulanceForce = 100,   
        alignForce = 800,        
        maxSpeed = 1000,         

        engineForce = 500,
        engineLiftForce = 1300,  
        turnForce = 1200,
        rollForce = 200          
    }

     
     
     
     
     
    function ENT:SetupWiremodPorts( inputs, outputs )
         
        inputs[#inputs + 1] = { "EjectDriver", "NORMAL", "When set to 1, kicks the driver out of the vehicle" }
        inputs[#inputs + 1] = { "LockVehicle", "NORMAL", "When set to 1, only the vehicle creator and friends can enter the vehicle" }

        if self.CanSwitchHeadlights then
            inputs[#inputs + 1] = { "Headlights", "NORMAL", "0: Off\n1: Low beams\n2: High beams" }
        end

        if self.CanSwitchTurnSignals then
            inputs[#inputs + 1] = { "TurnSignal", "NORMAL", "0: Off\n1: Left-turn signal\n2: Right-turn signal\n3: Hazard lights" }
        end

         
        outputs[#outputs + 1] = { "MaxChassisHealth", "NORMAL", "Max. chassis health" }
        outputs[#outputs + 1] = { "ChassisHealth", "NORMAL", "Current chassis health (between 0.0 and MaxChassisHealth)" }
        outputs[#outputs + 1] = { "EngineHealth", "NORMAL", "Current engine health (between 0.0 and 1.0)" }
        outputs[#outputs + 1] = { "EngineState", "NORMAL", "0: Off\n1: Starting\n2: Running\n3: Shutting down/Ignition cut-off" }
        outputs[#outputs + 1] = { "Active", "NORMAL", "0: No driver\n1: Has a driver" }
        outputs[#outputs + 1] = { "Driver", "ENTITY", "The current driver" }
        outputs[#outputs + 1] = { "DriverSeat", "ENTITY", "The driver seat" }
        outputs[#outputs + 1] = { "PassengerSeats", "ARRAY", "All other seats" }
    end

     
     
     
    function ENT:CanFallOnCollision( _seatIndex )
        return true
    end

     
     
    function ENT:GetInputGroups( _seatIndex )
        return { "general_controls" }
    end

     
    function ENT:CreateFeatures() end

    function ENT:OnDriverEnter() end
    function ENT:OnDriverExit() end
    function ENT:OnSeatInput( _seatIndex, _action, _pressed ) end
    function ENT:OnHoldInputAction( _action, _data ) end

    function ENT:OnWeaponFire( _weapon, _weaponIndex )
        return true  
    end

    function ENT:OnWeaponStart( _weapon, _weaponIndex ) end
    function ENT:OnWeaponStop( _weapon, _weaponIndex ) end

    function ENT:OnPostThink( _dt, _selfTbl ) end
    function ENT:OnSimulatePhysics( _phys, _dt, _outLin, _outAng, _selfTbl ) end
    function ENT:OnUpdateFeatures( _dt ) end

    function ENT:OnSocketConnect( _socket, _otherVehicle ) end
    function ENT:OnSocketDisconnect( _socket ) end
end

