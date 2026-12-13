-- oink.industries
-- lua source: addons/rde_glide_vehicules/lua/entities/rde_declasse_angora_police.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Tahoe RPD"
ENT.GlideCategory = "Rockford - Urgences"
ENT.ChassisModel = "models/glide/gtav/rde/declasse_angora/declasse_angora_police.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/rde/declasse_angora/declasse_angora_police.mdl" }
ENT.Author = "Rockstar Games, ThatsPella, Exidnost"
ENT.IconOverride = "gui/gtav/rde_declasse_angora_police.png"
ENT.CanSwitchSiren = true

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 9
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -320, 0, 70 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -110, 30, -8.5 ), scale = 1 },
        { pos = Vector( -110, -30, -8.5 ), scale = 1 },
        { pos = Vector( -110, 25, -8.5 ), scale = 1 },
        { pos = Vector( -110, -25, -8.5 ), scale = 1 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 122, 0, 10 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 122, 0, 10 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 112,36.5,17 ) },
        { offset = Vector( 112,-36.5,17 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -108,42,18 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -108,-42,18 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
		{ type = "brake", offset = Vector( -108,42,23 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -108,-42,23 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
 
		{ type = "taillight", offset = Vector( -108,42,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -108,-42,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
 
        { type = "headlight", offset = Vector( 112,36.5,17 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 112,-36.5,17 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 114,30,17 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 114,-30,17 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	 
        { type = "headlight", offset = Vector( 112,36.5,17 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 112,-36.5,17 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 114,30,17 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 114,-30,17 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
 
		 
		{ type = "signal_left", offset = Vector( 114,39,12 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 114,-39,12 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    ENT.SirenLights = {
         
        { offset = Vector( 9.5, 26, 58 ), time = 0.5, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 9.5, 26, 58 ), time = 0.75, size = 40, lightRadius = 30, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 13, 24, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 13, 24, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 6, 24, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 6, 24, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, 19.5, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, 19.5, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5, 19.5, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5, 19.5, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 18.5, 14, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 18.5, 14, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0.5, 14, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0.5, 14, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 19, 8.5, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 19, 8.5, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, 8.5, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, 8.5, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 119, 12.5, 18 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 119, 12.5, 18 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 22.5, 57 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 22.5, 57 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

         
        { offset = Vector( 9.5, -26, 58 ), time = 0.0, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 9.5, -26, 58 ), time = 0.25, size = 40, lightRadius = 30, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 13, -24, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 13, -24, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 6, -24, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 6, -24, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, -19.5, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 16.5, -19.5, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5, -19.5, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5, -19.5, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 18.5, -14, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 18.5, -14, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0.5, -14, 58 ), time = 0.0, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0.5, -14, 58 ), time = 0.25, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 19, -8.5, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 19, -8.5, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, -8.5, 58 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 0, -8.5, 58 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 119, -12.5, 18 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 119, -12.5, 18 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -22.5, 57 ), time = 0.5, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -22.5, 57 ), time = 0.75, size = 30, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

         
        { offset = Vector( -91, 16, 57 ), time = 0.0, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 16, 57 ), time = 0.25, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -16, 57 ), time = 0.5, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -16, 57 ), time = 0.75, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 9.5, 57 ), time = 0.0, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 9.5, 57 ), time = 0.25, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -9.5, 57 ), time = 0.5, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -9.5, 57 ), time = 0.75, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 3, 57 ), time = 0.0, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, 3, 57 ), time = 0.25, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -3, 57 ), time = 0.5, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -91, -3, 57 ), time = 0.75, size = 20, lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { bodygroup = 7, time = 0.0, duration = 0.5 },
        { bodygroup = 8, time = 0.5, duration = 0.5 },
		}
		
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "granger" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.transBoneF = self:LookupBone( "transmission_f" )   
        self.transBoneR = self:LookupBone( "transmission_r" )  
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
            pos[3] = avgZ + 10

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
    end


if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 10, 0, -15 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
	    { type = "brake", bodyGroupId = 3, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1800
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
    ENT.Sockets = {
        { offset = Vector( -112, 0, -7 ), id = "TruckSocket", isReceptacle = true }
    }
    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.8,
            [3] = 0.55,
            [4] = 0.35,
            [5] = 0.25,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetHeadlightColor( Vector( 1.0, 1.0, 1.0 ) )

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 3 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 5000 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 8000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 20 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 5,20,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 20, -20, -3 ), Angle( 0, -90, 12 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -32, -20, -3 ), Angle( 0, -90, 8 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -32, 20, -3 ), Angle( 0, -90, 8 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 82,38.5,1 ), {
            model = "models/glide/gtav/rde/declasse_angora/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 82,-38.5,1 ), {
            model = "models/glide/gtav/rde/declasse_angora/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -60,38.5,1 ), {
            model = "models/glide/gtav/rde/declasse_angora/wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -60,-38.5,1 ), {
            model = "models/glide/gtav/rde/declasse_angora/wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )          

    end
	
end


