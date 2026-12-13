-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/jagcx75.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Jaguar C-X75"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/jaguar/jagcx75.mdl"
ENT.ExplosionGibs = { "models/jaguar/jagcx75.mdl" }
ENT.Author = "Scetchfab,Ubisoft Reflection,MoonLight"
ENT.IconOverride = "materials/entities/jagcx75.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-90.4032,26.3524,9.40149), scale = 2 },
        { pos = Vector(-90.4032,-26.3524,9.40149), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 115,36,0 ),color = Color(255,255,255) },
        { offset = Vector( 115,-36,0 ),color = Color(255,255,255) },
    }

         

    if not surface.HasFont or not surface.HasFont("cx75font") then
        surface.CreateFont("cx75font", {
            font = "Liber Struct",
            size = 25,
            weight = 700,
            antialias = true,
        })
    end


    local speedometerPos = Vector(38.1917,19.7604,30.6678)
    local speedometerAng = Angle(0, -90, 90)


    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.06858)  

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.03)
            draw.SimpleText(speed .. "", "cx75font", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-98.5815,27.9706,28.1871), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-98.5815,-27.9706,28.1871), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-99.9685,26.2582,30.235), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-99.9685,-26.2582,30.235), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	{ type = "taillight", offset = Vector(-99.9685,26.2582,30.235), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-99.9685,-26.2582,30.235), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
 
	 
        { type = "headlight", offset = Vector(84.173,36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(84.173,-36.5668,25.886),color = Color(255,255,255) , dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(84.173,36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(84.173,-36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(84.173,36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(84.173,-36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
        { type = "headlight", offset = Vector(84.173,36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },
        { type = "headlight", offset = Vector(84.173,-36.5668,25.886),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "jagcx75" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1650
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
            [2] = 1.8,
            [3] = 1.4,
            [4] = 1.1,
            [5] = 0.6,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 25 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.4 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false )  

        self:CreateSeat( Vector( -10,16,2 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 4,-16,2 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true ) 

        self:CreateWheel( Vector(67.2581,37.4936,17 ), {
            model = "models/jaguar/wheel_jagcx75.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(67.2581,-37.4936,17 ), {
            model = "models/jaguar/wheel_jagcx75.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-61.1497,40.8189,17 ), {
            model = "models/jaguar/wheel_jagcx75.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            radius = 17.5
        } )

        self:CreateWheel( Vector(-61.1497,-40.8189,17 ), {
            model = "models/jaguar/wheel_jagcx75.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            radius = 17.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


