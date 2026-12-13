-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/ramsrt10.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Ram SRT10"
ENT.GlideCategory = "ModernlyRP 6"
ENT.ChassisModel = "models/dodge/ramsrt10.mdl"
ENT.ExplosionGibs = { "models/dodge/ramsrt10.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/ramsrt10.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -220, 0, 50 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-124.368,-24.1386,-6.74103), scale = 2 },
        { pos = Vector(-124.368,-29.6162,-6.74103), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 114,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-117.051,40.9769,15.149), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-117.051,-40.9769,15.149), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-117.304,40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-117.304,40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-117.304,-40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-117.304,-40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
 
	{ type = "taillight", offset = Vector(-117.304,40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-117.304,40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-117.304,-40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-117.304,-40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(106.045,35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(106.045,-35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(106.045,35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(106.045,-35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	 
        { type = "headlight", offset = Vector(106.045,35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(106.045,-35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(106.045,35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(106.045,-35.1526,17.8274),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
 
	{ type = "signal_left", offset = Vector(-117.304,40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-117.304,-40.9769,20.0462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(-117.304,40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-117.304,-40.9769,26.1779), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(101.71,41.2875,17.8274), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },
        { type = "signal_right", offset = Vector(101.71,-41.2875,17.8274), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger09" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 6000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.1,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.4 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4800 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 4200 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( 3,23,5 ), Angle( 0, -90, 5 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 21,-23,5 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(74.8631,39.4062,1 ), {
            model = "models/dodge/wheel_ramsrt10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(74.8631,-39.4062,1 ), {
            model = "models/dodge/wheel_ramsrt10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(-68.0757,39.4062,1 ), {
            model = "models/dodge/wheel_ramsrt10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 20
        } )

        self:CreateWheel( Vector(-68.0757,-39.4062,1 ), {
            model = "models/dodge/wheel_ramsrt10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            radius = 20
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


