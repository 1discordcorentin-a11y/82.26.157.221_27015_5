-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_heli/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide_aircraft"

ENT.PrintName = "Glide Helicopter"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true

 
ENT.VehicleType = Glide.VEHICLE_TYPE.HELICOPTER

 
ENT.MainRotorOffset = Vector()
ENT.MainRotorAngle = Angle()

ENT.TailRotorOffset = Vector()
ENT.TailRotorAngle = Angle()

DEFINE_BASECLASS( "base_glide_aircraft" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Bool", "OutOfControl" )
    self:NetworkVar( "Bool", "IsEngineDying" )

    self:SetOutOfControl( false )
    self:SetIsEngineDying( false )

    if CLIENT then
         
        self:NetworkVarNotify( "OutOfControl", self.OnOutOfControlChange )
    end
end

if CLIENT then

     
    ENT.StartSound = "glide/helicopters/start_1.wav"

     
    ENT.TailSoundPath = "glide/helicopters/tail_rotor_1.wav"
    ENT.TailSoundLevel = 60

     
    ENT.EngineSoundPath = "glide/helicopters/howl_1.wav"
    ENT.EngineSoundLevel = 75
    ENT.EngineSoundVolume = 0.9

     
    ENT.JetSoundPath = "glide/helicopters/jet_2.wav"
    ENT.JetSoundLevel = 60
    ENT.JetSoundVolume = 0.4

     
    ENT.DistantSoundPath = "glide/helicopters/distant_loop_2.wav"

     
    ENT.RotorBeatInterval = 0.08

     
    ENT.BassSoundSet = "Glide.GenericRotor.Bass"
    ENT.MidSoundSet = "Glide.GenericRotor.Mid"
    ENT.HighSoundSet = "Glide.GenericRotor.High"

    ENT.BassSoundVol = 1.0
    ENT.MidSoundVol = 0.4
    ENT.HighSoundVol = 0.8

     
    ENT.EngineFailSound = "glide/ui/stall_beep.wav"
    ENT.EngineFailVolume = 1.0
end

if SERVER then
    ENT.CollisionDamageMultiplier = 3
    ENT.AngularDrag = Vector( -10, -18, -10 )  

     
    ENT.MainRotorRadius = 210
    ENT.TailRotorRadius = 10

     
    ENT.MainRotorModel = "models/gta5/vehicles/frogger/frogger_rmain_slow.mdl"
    ENT.MainRotorFastModel = "models/gta5/vehicles/frogger/frogger_rmain_fast.mdl"  

     
    ENT.TailRotorModel = "models/gta5/vehicles/frogger/frogger_rrear_slow.mdl"
    ENT.TailRotorFastModel = "models/gta5/vehicles/frogger/frogger_rrear_fast.mdl"  

     
     
     
    ENT.HelicopterParams = {
         
         
        basePower = 0,

        drag = Vector( 0.3, 0.5, 0.5 ),      
        maxForwardDrag = 200,                
        maxSideDrag = 300,                   

        turbulanceForce = 50,    
        pushUpForce = 250,       
        pitchForce = 700,        
        yawForce = 700,          
        rollForce = 700,         

        pushForwardForce = 10,   
        maxSpeed = 2000,         

        uprightForce = 1000,     
        maxPitch = 70,           
         
    }

     
     

    function ENT:ShouldAllowRotorSpin( selfTbl )
        if selfTbl.MainRotorModel == "" then return true end
        return IsValid( selfTbl.mainRotor )
    end

    function ENT:ShouldGoOutOfControl( selfTbl )
        return not IsValid( selfTbl.tailRotor ) and selfTbl.TailRotorModel ~= ""
    end

    function ENT:HandleOutOfControl( power, dt )
        local phys = self:GetPhysicsObject()
        local force = self:GetRight() * power * phys:GetMass() * -100

        phys:ApplyForceOffset( force * dt, self:LocalToWorld( self.TailRotorOffset ) )
    end

    function ENT:CreateRotors()
         
        if not IsValid( self.mainRotor ) and self.MainRotorModel ~= "" then
            self.mainRotor = self:CreateRotor( self.MainRotorOffset, self.MainRotorRadius, self.MainRotorModel, self.MainRotorFastModel )
            self.mainRotor:SetBaseAngles( self.MainRotorAngle )
        end

         
        if not IsValid( self.tailRotor ) and self.TailRotorModel ~= "" then
            self.tailRotor = self:CreateRotor( self.TailRotorOffset, self.TailRotorRadius, self.TailRotorModel, self.TailRotorFastModel )
            self.tailRotor:SetBaseAngles( self.TailRotorAngle )
            self.tailRotor:SetSpinAxis( "Right" )
        end
    end
end

