-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/gtav_cheval_marshall.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Cheval Marshall"
ENT.GlideCategory = "ModernlyRP 9"
ENT.ChassisModel = "models/glide/gtav/cheval_marshall/cheval_marshall.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/cheval_marshall/cheval_marshall.mdl" }
ENT.Author = "Rockstar Games, Exidnost"
ENT.IconOverride = "gui/gtav/cheval_marshall.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 9
    return localEyePos
end

if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -3, 0, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 3, 0, -0 ),				

    }
	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/large_truck_horn_1.wav"
    ENT.StartedSound = "glide/streams/marshall/started.wav"
    ENT.StoppedSound = "glide/streams/marshall/stop.wav"
    ENT.CameraOffset = Vector( -500, 0, 100 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -55, -20, -2 ), angle = Angle( -70, 30, 0 ), scale = 2 },
        { pos = Vector( -55, 20, -2 ), angle = Angle( -70, -30, 0 ), scale = 2 },
        { pos = Vector( -47, -20, -2 ), angle = Angle( -70, 30, 0 ), scale = 2 },
        { pos = Vector( -47, 20, -2 ), angle = Angle( -70, -30, 0 ), scale = 2 },
        { pos = Vector( -38, -20, -2 ), angle = Angle( -70, 30, 0 ), scale = 2 },
        { pos = Vector( -38, 20, -2 ), angle = Angle( -70, -30, 0 ), scale = 2 },
        { pos = Vector( -31, -20, -2 ), angle = Angle( -70, 30, 0 ), scale = 2 },
        { pos = Vector( -31, 20, -2 ), angle = Angle( -70, -30, 0 ), scale = 2 },
	}
    ENT.EngineSmokeStrips = {
        { offset = Vector( 123, 0, 33 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 123, 0, 33 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 121,36,35 ) },
        { offset = Vector( 121,-36,35 ) },
    }

    ENT.LightSprites = {
 
		{ type = "brake", offset = Vector( -138,32,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "sprites/light_glow02_add" ) },   
		{ type = "brake", offset = Vector( -138,-32,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "sprites/light_glow02_add" )},	
 
		{ type = "taillight", offset = Vector( -137,43,33 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "sprites/light_glow02_add" ) },   
		{ type = "taillight", offset = Vector( -137,-43,33 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "sprites/light_glow02_add" ) },	
 
        { type = "headlight", offset = Vector( 121,36,35 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "sprites/light_glow02_add" ) },
        { type = "headlight", offset = Vector( 121,-36,35 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "sprites/light_glow02_add" )  },	
        { type = "headlight", offset = Vector( 121,26,35 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "sprites/light_glow02_add" ) },
        { type = "headlight", offset = Vector( 121,-26,35 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "sprites/light_glow02_add" )  },	
	 
        { type = "headlight", offset = Vector( 121,36,35 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "sprites/light_glow02_add" )  },
        { type = "headlight", offset = Vector( 121,-36,35 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "sprites/light_glow02_add" )   },				
        { type = "headlight", offset = Vector( 121,26,35 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "sprites/light_glow02_add" )  },
        { type = "headlight", offset = Vector( 121,-26,35 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "sprites/light_glow02_add" )   },				
 
		 
		{ type = "signal_left", offset = Vector( 121,27,20 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "sprites/light_glow02_add" ) },
        { type = "signal_right", offset = Vector( 121,-27,20 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "sprites/light_glow02_add" ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "marshall" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.transBoneF = self:LookupBone( "transmission_f" )   
        self.transBoneR = self:LookupBone( "transmission_r" )
        self.throttleBone = self:LookupBone( "throttle" )

         
        self._throttleAngle = 0
        self._idleJitter = 0
        self._jitterTimer = 0
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 5000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

        local ROLL_SCALE = 1.0

        local function UpdateTransmissionBone( boneId, offsetLeft, offsetRight )
            if not boneId then return end

            local avgZ  = ( offsetLeft + offsetRight ) * 0.5
            local diff  = offsetRight - offsetLeft   

            pos[1] = 0
            pos[2] = 0
            pos[3] = avgZ + 11

            ang[1] = -diff * ROLL_SCALE  
            ang[2] = 0           
            ang[3] = 0

            self:ManipulateBonePosition( boneId, pos )
            self:ManipulateBoneAngles( boneId, ang )
        end

        UpdateTransmissionBone(
            self.transBoneF,
            self:GetWheelOffset( 1 ),
            self:GetWheelOffset( 2 )
        )

        UpdateTransmissionBone(
            self.transBoneR,
            self:GetWheelOffset( 3 ),
            self:GetWheelOffset( 4 )
        )

         
        if self.throttleBone then
            local dt = FrameTime()
            local isEngineOn = self:GetEngineState() and self:IsEngineOn()

            local IDLE_ANGLE     = 25  
            local MAX_OPEN_ANGLE = 100 

            local targetAngle

            if isEngineOn then
                local throttle = self:GetEngineThrottle()

                targetAngle = IDLE_ANGLE + throttle * ( MAX_OPEN_ANGLE - IDLE_ANGLE )

                self._jitterTimer = ( self._jitterTimer or 0 ) - dt

                if self._jitterTimer <= 0 then
                    if throttle < 0.05 then
                         
                        self._jitterTimer = 0.02 + math.random() * 0.05 
                        self._idleJitter  = ( math.random() - 0.5 ) * 40  
                    else
                         
                        self._jitterTimer = 0.01 + math.random() * 0.03   
                        self._idleJitter  = ( math.random() - 0.5 ) * 180 * throttle 
                    end
                end

                targetAngle = targetAngle + self._idleJitter

            else
                targetAngle       = 0
                self._idleJitter  = 0
                self._jitterTimer = 0
            end

            local speed = targetAngle > self._throttleAngle and 40 or 20
            self._throttleAngle = Lerp( dt * speed, self._throttleAngle, targetAngle )

            local throttleAng = Angle( 0, 0, self._throttleAngle )
            self:ManipulateBoneAngles( self.throttleBone, throttleAng )
        end
    end


if SERVER then

local function ApplySimpleMaterials( self )
    local materials = self:GetMaterials()
    if not materials then return end

    for index, materialName in ipairs( materials ) do
        local name = string.lower( materialName or "" )
        local replacement

         
        if name == "headlight"
        or name == "indicator left"
        or name == "indicator right"
        or string.find( name, "picador_lights", 1, true ) then

            replacement = "models/rendertarget"

         
        elseif name == "brakelight"
            or name == "taillight" then

            replacement = "models/rendertarget"
        end

        if replacement then
            self:SetSubMaterial( index - 1, replacement )
        end
    end
end

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -30 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
	    { type = "brake", bodyGroupId = 3, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 80 )
    ENT.ChassisMass = 3000
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.6,
            [0] = 0,
            [1] = 1.7,
            [2] = 1.2,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.4,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 0.75, 0.85, 1.0 ) )
        local randomSkin = math.random(0, 9)
        self:SetSkin(randomSkin)
		self:SetBodygroup(6, math.random(0, 1))
		self:SetBodygroup(7, math.random(0, 1))
		self:SetBodygroup(8, math.random(0, 1))
		self:SetBodygroup(9, math.random(0, 30))

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 400 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 4 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 5000 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 8500 )
        self:SetSideTractionMultiplier( 25 )
        self:SetSideTractionMaxAng( 20 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        ApplySimpleMaterials( self )

        self:CreateSeat( Vector( 3,19,13 ), Angle( 0, -90, 0 ), Vector( 0,80,0 ), true )
		
        self:CreateSeat( Vector( 15, -19, 15 ), Angle( 0, -90, 18 ), Vector( 0,-80,0 ), true )       

        self:CreateWheel( Vector( 80,61,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),
            radius = 38,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 80,-61,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),
            radius = 38,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -80,61,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),
            radius = 38,
            steerMultiplier = -0.7,
        } )

        self:CreateWheel( Vector( -80,-61,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.6, 1 ),
            radius = 38,
            steerMultiplier = -0.7,
        } )        
 
        self:CreateWheel( Vector( 80,30,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 0.01, 0.01, 0.01 ),
            radius = 38,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 80,-30,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 0.01, 0.01, 0.01 ),
            radius = 38,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -80,30,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 0.01, 0.01, 0.01 ),
            radius = 38,
            steerMultiplier = -0.7,
        } )

        self:CreateWheel( Vector( -80,-30,-18 ), {
            model = "models/glide/gtav/cheval_marshall/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 0.01, 0.01, 0.01 ),
            radius = 38,
            steerMultiplier = -0.7,
        } )     
    end
	
end


